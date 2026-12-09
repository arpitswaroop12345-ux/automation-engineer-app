import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// Enter the 6-digit SMS code. On success the AuthGate shows Home.
class OtpScreen extends StatefulWidget {
  const OtpScreen({super.key, required this.pending});
  final PhonePending pending;

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _code = TextEditingController();
  late PhonePending _pending = widget.pending;
  bool _busy = false;
  String? _error;
  int _resendIn = 30;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    setState(() => _resendIn = 30);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_resendIn <= 1) t.cancel();
      if (mounted) setState(() => _resendIn--);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    if (_code.text.length != 6) {
      setState(() => _error = 'Enter the 6-digit code');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _pending.confirm(_code.text);
      if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    } catch (e) {
      if (mounted) setState(() => _error = AuthFailure.from(e).message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resend() async {
    setState(() => _error = null);
    try {
      final next = await AuthService.sendOtp(_pending.phoneNumber);
      if (!mounted) return;
      if (next == null) {
        Navigator.of(context).popUntil((r) => r.isFirst);
      } else {
        _pending = next;
        _startTimer();
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('New code sent.')));
      }
    } catch (e) {
      if (mounted) setState(() => _error = AuthFailure.from(e).message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: SquareIconButton(icon: Icons.arrow_back, tooltip: 'Change number', onPressed: () => Navigator.pop(context)),
            ),
            const SizedBox(height: 24),
            const Text('Enter the code', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text('We sent a 6-digit code by SMS to ${_pending.phoneNumber}.',
                style: const TextStyle(fontSize: 15, color: AppColors.grey, height: 1.5)),
            const SizedBox(height: 24),
            TextField(
              controller: _code,
              autofocus: true,
              keyboardType: TextInputType.number,
              textAlign: TextAlign.center,
              autofillHints: const [AutofillHints.oneTimeCode],
              inputFormatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
              style: const TextStyle(fontFamily: mono, fontSize: 28, letterSpacing: 12),
              decoration: InputDecoration(hintText: '······', errorText: _error, errorMaxLines: 3),
              onChanged: (v) {
                if (v.length == 6) _verify();
              },
            ),
            const SizedBox(height: 16),
            AppButton(label: 'Verify and continue', loading: _busy, onPressed: _verify),
            const SizedBox(height: 8),
            Center(
              child: TextButton(
                onPressed: _resendIn > 0 ? null : _resend,
                child: Text(_resendIn > 0 ? 'Resend code in ${_resendIn}s' : 'Resend code'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
