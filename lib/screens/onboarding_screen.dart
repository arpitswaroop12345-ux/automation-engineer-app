import 'package:material_ui/material_ui.dart';

import '../data/learner_profile.dart';
import '../l10n/lang.dart';
import '../services/content_service.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/language_switch.dart';

/// Asked once after signing in (also of people who signed in before this existed):
/// who the learner is and what they want, one question per page. English or Hindi.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, this.initial, this.onDone});

  /// Earlier answers, when editing from the profile.
  final Map<String, dynamic>? initial;

  /// Called after saving; when null the screen pops itself.
  final VoidCallback? onDone;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _a = <String, Object>{};
  int _i = 0;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    widget.initial?.forEach((k, v) {
      if (v is String) _a[k] = v;
      if (v is List) _a[k] = List<String>.from(v);
    });
  }

  List<ProfileQuestion> get _qs => activeQuestions(_a);

  bool _answered(ProfileQuestion q) {
    final v = _a[q.id];
    return v is String || (v is List && v.isNotEmpty);
  }

  void _pick(ProfileQuestion q, String id) {
    setState(() {
      if (q.multi) {
        final list = List<String>.from((_a[q.id] as List?) ?? const []);
        list.contains(id) ? list.remove(id) : list.add(id);
        _a[q.id] = list;
      } else {
        _a[q.id] = id;
      }
    });
    // Single-choice questions move on by themselves, except the last one, which waits for Finish.
    if (!q.multi && _i < _qs.length - 1) {
      Future<void>.delayed(const Duration(milliseconds: 220), () => mounted ? _next() : null);
    }
  }

  Future<void> _next() async {
    final qs = _qs;
    if (_i < qs.length - 1) {
      setState(() => _i++);
      return;
    }
    setState(() => _saving = true);
    // Keep only answers to questions that still apply (an earlier answer may have changed the path).
    final keep = {for (final q in qs) q.id};
    final answers = {for (final e in _a.entries) if (keep.contains(e.key)) e.key: e.value};
    try {
      await ContentService.instance.saveProfile({...answers, 'lang': appLang.value.name});
      if (!mounted) return;
      if (widget.onDone != null) {
        widget.onDone!();
      } else {
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(tr('Could not save your answers. Check your internet connection and try again.'))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final qs = _qs;
    if (_i >= qs.length) _i = qs.length - 1;
    final q = qs[_i];
    final last = _i == qs.length - 1;
    return PopScope(
      canPop: widget.onDone == null,
      child: Scaffold(
        body: SafeArea(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Row(children: [
                if (_i > 0)
                  SquareIconButton(icon: Icons.arrow_back, tooltip: tr('Back'), onPressed: () => setState(() => _i--))
                else if (widget.onDone == null)
                  SquareIconButton(icon: Icons.close, tooltip: tr('Close'), onPressed: () => Navigator.pop(context))
                else
                  const SizedBox(width: 44, height: 44),
                const Spacer(),
                const LanguageSwitch(),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(sentence(trf('STEP {n} OF {total}', {'n': _i + 1, 'total': qs.length})),
                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: AppColors.primary)),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: (_i + 1) / qs.length,
                    minHeight: 6,
                    backgroundColor: AppColors.line,
                    color: AppColors.primary,
                  ),
                ),
              ]),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
                children: [
                  if (_i == 0) ...[
                    Text(tr('Set up your learning'), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    Text(
                      tr('A few short questions help us choose the right level, examples and order of lessons for you. It takes about one minute.'),
                      style: const TextStyle(fontSize: 14, height: 1.5, color: AppColors.grey),
                    ),
                    const SizedBox(height: 24),
                  ],
                  Text(q.title, style: const TextStyle(fontSize: 20, height: 1.3, fontWeight: FontWeight.w700)),
                  if (q.hint != null) ...[
                    const SizedBox(height: 4),
                    Text(q.hint!, style: const TextStyle(fontSize: 13, color: AppColors.grey)),
                  ],
                  const SizedBox(height: 16),
                  for (final o in q.options) ...[
                    _OptionTile(
                      label: o.label,
                      multi: q.multi,
                      selected: q.multi ? ((_a[q.id] as List?)?.contains(o.id) ?? false) : _a[q.id] == o.id,
                      onTap: _saving ? null : () => _pick(q, o.id),
                    ),
                    const SizedBox(height: 10),
                  ],
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              decoration: const BoxDecoration(color: Colors.white, border: Border(top: BorderSide(color: AppColors.line))),
              child: AppButton(
                label: last ? tr('Finish') : tr('Continue'),
                loading: _saving,
                onPressed: _answered(q) && !_saving ? _next : null,
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({required this.label, required this.selected, required this.multi, this.onTap});
  final String label;
  final bool selected;
  final bool multi;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? AppColors.primarySoft : Colors.white,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: selected ? AppColors.primary : AppColors.line, width: selected ? 2 : 1),
            ),
            child: Row(children: [
              Expanded(child: Text(label, style: TextStyle(fontSize: 15.5, fontWeight: selected ? FontWeight.w600 : FontWeight.w500))),
              const SizedBox(width: 10),
              Icon(
                multi
                    ? (selected ? Icons.check_box : Icons.check_box_outline_blank)
                    : (selected ? Icons.radio_button_checked : Icons.radio_button_unchecked),
                color: selected ? AppColors.primary : AppColors.placeholder,
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
