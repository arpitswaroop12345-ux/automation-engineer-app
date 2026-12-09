import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'feedback_admin_screen.dart';
import 'pro_requests_admin_screen.dart';
import '../data/bundled.dart';
import '../data/tracks.dart';
import '../main.dart';
import '../services/app_check_service.dart';
import '../services/app_data.dart';
import '../services/auth_service.dart';
import '../services/content_service.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../l10n/lang.dart';
import '../widgets/language_switch.dart';
import 'onboarding_screen.dart';

/// Profile tab: who is signed in, plan, progress, sign out, and (admin only) content upload.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _uploading = false;

  Future<void> _signOut() async {
    if (!AuthService.firebaseReady) {
      Navigator.of(context).pushReplacementNamed(Routes.login);
      return;
    }
    await AuthService.signOut(); // AuthGate shows the sign-in screen
  }

  Future<void> _upload() async {
    setState(() => _uploading = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      final n = await ContentService.instance.uploadSeedContent();
      messenger.showSnackBar(SnackBar(content: Text('Uploaded $n documents to Firebase.')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('Upload failed: $e')));
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = AppData.of(context);
    final user = AuthService.currentUser;
    final name = user?.displayName ?? data.progress.name ?? (user?.phoneNumber != null ? tr('Engineer') : tr('Test user'));
    final detail = user?.email ?? user?.phoneNumber ?? tr('Not signed in');
    final method = user == null
        ? tr('Test mode')
        : user.providerData.any((p) => p.providerId == 'google.com')
            ? tr('Signed in with Google')
            : tr('Signed in with phone number');
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
        children: [
          Text(tr('Profile'), style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),
          AppCard(
            child: Row(children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: AppColors.amberSoft,
                foregroundImage: user?.photoURL != null ? NetworkImage(user!.photoURL!) : null,
                child: Text(name.isEmpty ? '?' : name.characters.first.toUpperCase(),
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: AppColors.ink)),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(detail, style: const TextStyle(fontSize: 13, color: AppColors.grey)),
                  const SizedBox(height: 2),
                  Text(method, style: const TextStyle(fontSize: 12, color: AppColors.grey)),
                ]),
              ),
            ]),
          ),
          const SizedBox(height: 16),
          const _StatGrid(),
          const SizedBox(height: 16),
          AppCard(
            child: Row(children: [
              const IconTile(icon: Icons.workspace_premium_outlined, background: AppColors.amberSoft),
              const SizedBox(width: 12),
              Expanded(
                child: Text(data.progress.isPro ? tr('Pro plan') : tr('Free plan'),
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              ),
              Text(trf('{n} modules done', {'n': data.doneCount}), style: const TextStyle(fontSize: 13, color: AppColors.grey)),
            ]),
          ),
          const SizedBox(height: 16),
          AppCard(
            child: Row(children: [
              const IconTile(icon: Icons.translate, background: AppColors.blueSoft),
              const SizedBox(width: 12),
              Expanded(child: Text(tr('App language'), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600))),
              const LanguageSwitch(),
            ]),
          ),
          const SizedBox(height: 16),
          AppCard(
            child: InkWell(
              onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                settings: const RouteSettings(name: 'profile-questions'),
                builder: (_) => OnboardingScreen(initial: data.progress.profile),
              )),
              child: Row(children: [
                const IconTile(icon: Icons.person_outline, background: AppColors.amberSoft),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(tr('My learning profile'), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text(tr('Change your answers about study, work and goals'),
                        style: const TextStyle(fontSize: 12.5, color: AppColors.grey)),
                  ]),
                ),
                const Icon(Icons.chevron_right, color: AppColors.grey),
              ]),
            ),
          ),
          if (AppCheckService.usesDebugCode && AppCheckService.debugToken != null) ...[
            const SizedBox(height: 16),
            const _TesterCodeCard(),
          ],
          if (AuthService.isAdmin) ...[
            const SizedBox(height: 16),
            AppCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('Admin', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(
                    kBundledContent
                        ? 'Publishes all built-in courses, lessons, quizzes and BOPs to Firebase. Running it again overwrites them.'
                        : 'This app has no built-in content: lessons come only from Firebase. To publish new content, use the admin APK.',
                    style: const TextStyle(fontSize: 13, color: AppColors.grey, height: 1.4)),
                if (kBundledContent) ...[
                  const SizedBox(height: 12),
                  AppButton(label: 'Upload learning content', leading: Icons.cloud_upload_outlined, loading: _uploading, onPressed: _upload),
                ],
                const SizedBox(height: 10),
                AppButton(
                  label: 'Feedback and testers',
                  leading: Icons.bug_report_outlined,
                  background: Colors.white,
                  outlined: true,
                  onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const FeedbackAdminScreen())),
                ),
                const SizedBox(height: 10),
                AppButton(
                  label: 'Pro access requests',
                  leading: Icons.key_outlined,
                  background: Colors.white,
                  outlined: true,
                  onPressed: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const ProRequestsAdminScreen())),
                ),
              ]),
            ),
          ],
          const SizedBox(height: 24),
          AppButton(label: tr('Sign out'), leading: Icons.logout, background: Colors.white, outlined: true, onPressed: _signOut),
        ],
      ),
    );
  }
}

/// Tester builds only: this phone's App Check debug code, to send to the admin.
class _TesterCodeCard extends StatefulWidget {
  const _TesterCodeCard();

  @override
  State<_TesterCodeCard> createState() => _TesterCodeCardState();
}

class _TesterCodeCardState extends State<_TesterCodeCard> {
  String? _status;
  bool _checking = false;

  Future<void> _check() async {
    setState(() => _checking = true);
    final s = await AppCheckService.check();
    if (mounted) {
      setState(() {
        _status = s;
        _checking = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final code = AppCheckService.debugToken!;
    return AppCard(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Icon(Icons.verified_user_outlined, size: 20),
          SizedBox(width: 8),
          Text(tr('Tester code'), style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
        ]),
        const SizedBox(height: 6),
        Text(
          tr('Send this code to the app admin so this phone is allowed to use the AI tutor. Keep it private.'),
          style: TextStyle(fontSize: 13, color: AppColors.grey, height: 1.4),
        ),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: AppColors.ground, borderRadius: BorderRadius.circular(10)),
          child: SelectableText(code, style: const TextStyle(fontFamily: mono, fontSize: 13)),
        ),
        const SizedBox(height: 10),
        Row(children: [
          OutlinedButton.icon(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: code));
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(tr('Tester code copied.'))));
            },
            icon: const Icon(Icons.copy, size: 18),
            label: Text(tr('Copy')),
          ),
          const SizedBox(width: 10),
          OutlinedButton.icon(
            onPressed: _checking ? null : _check,
            icon: const Icon(Icons.shield_outlined, size: 18),
            label: Text(_checking ? tr('Checking…') : tr('Check access')),
          ),
        ]),
        if (_status != null) ...[
          const SizedBox(height: 8),
          Text(_status!, style: const TextStyle(fontSize: 13)),
        ],
      ]),
    );
  }
}

/// Four round-badge tiles: modules done, modules still to learn, and progress in each field.
class _StatGrid extends StatelessWidget {
  const _StatGrid();

  @override
  Widget build(BuildContext context) {
    final data = AppData.of(context);
    String pct(Domain d) {
      final ts = tracks.where((t) => t.domain == d);
      final total = ts.fold<int>(0, (n, t) => n + data.modulesOf(t.id).length);
      final done = ts.fold<int>(0, (n, t) => n + data.doneIn(t.id));
      return total == 0 ? '0%' : '${(100 * done / total).round()}%';
    }

    final tiles = [
      (Icons.task_alt_rounded, AppColors.primarySoft, AppColors.primary, tr('Modules done'), '${data.doneCount}'),
      (Icons.flag_outlined, AppColors.orangeSoft, AppColors.orange, tr('Still to learn'), '${data.modules.length - data.doneCount}'),
      (Icons.bolt_rounded, AppColors.amberSoft, AppColors.amberDark, Domain.electrical.title, pct(Domain.electrical)),
      (Icons.settings_rounded, AppColors.violetSoft, AppColors.violet, Domain.mechanical.title, pct(Domain.mechanical)),
    ];
    Widget tile((IconData, Color, Color, String, String) t) => AppCard(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              IconTile(icon: t.$1, background: t.$2, color: t.$3, size: 38),
              const SizedBox(width: 10),
              Expanded(child: Text(t.$4, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, color: AppColors.grey))),
            ]),
            const SizedBox(height: 16),
            Text(t.$5, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800)),
          ]),
        );
    return Column(children: [
      Row(children: [Expanded(child: tile(tiles[0])), const SizedBox(width: 12), Expanded(child: tile(tiles[1]))]),
      const SizedBox(height: 12),
      Row(children: [Expanded(child: tile(tiles[2])), const SizedBox(width: 12), Expanded(child: tile(tiles[3]))]),
    ]);
  }
}
