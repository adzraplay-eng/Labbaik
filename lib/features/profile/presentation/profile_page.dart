import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/services/backend/account_cloud.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/feature_tile.dart';
import '../../../shared/widgets/illustrations.dart';
import '../../../shared/widgets/labbaik_button.dart';
import '../../../shared/widgets/labbaik_card.dart';
import '../../../shared/widgets/pattern_banner.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/state_views.dart';
import '../../authentication/domain/app_user.dart';
import '../../authentication/domain/auth_failure.dart';
import '../../authentication/domain/validators.dart';
import '../../authentication/presentation/auth_providers.dart';
import '../../worship_journal/application/journal_provider.dart';
import '../application/gender_provider.dart';
import '../../authentication/presentation/widgets/auth_form.dart';

/// The signed-in user's own account. Bookmarks, histories and settings join
/// this page in later phases.
class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authStateProvider);
    final user = session.value;

    return Scaffold(
      body: SafeArea(
        child: switch (session) {
          _ when user != null => _Account(user: user),
          _ when session.hasError => ErrorView(
            message: 'Profil tidak bisa dimuat.',
            onRetry: () => ref.invalidate(authStateProvider),
          ),
          _ => const LoadingView(),
        },
      ),
    );
  }
}

class _Account extends ConsumerStatefulWidget {
  const _Account({required this.user});

  final AppUser user;

  @override
  ConsumerState<_Account> createState() => _AccountState();
}

class _AccountState extends ConsumerState<_Account> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() action, [String? done]) async {
    if (_busy) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await action();
      if (done != null) messenger.showSnackBar(SnackBar(content: Text(done)));
    } on AuthFailure catch (failure) {
      messenger.showSnackBar(SnackBar(content: Text(failure.message)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirmSignOut() async {
    final repository = ref.read(authRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    // Leave the protected page first, otherwise signing out would redirect to
    // the login page.
    router.go(AppRoutes.home);
    try {
      await repository.signOut();
    } on AuthFailure catch (failure) {
      messenger.showSnackBar(SnackBar(content: Text(failure.message)));
    }
  }

  Future<void> _confirmDelete() async {
    final repository = ref.read(authRepositoryProvider);
    final router = GoRouter.of(context);
    final password = await showDialog<String>(
      context: context,
      builder: (context) => const _DeleteAccountDialog(),
    );
    if (password == null || !mounted) return;
    // Taken now: the page is gone once the account is.
    final journal = ref.read(journalStoreProvider);
    final cloud = ref.read(accountCloudProvider);
    final uid = widget.user.id;
    await _run(() async {
      await repository.deleteAccount(
        password,
        beforeDelete: cloud == null
            ? null
            : () async {
                try {
                  await cloud
                      .deleteAll(uid)
                      .timeout(const Duration(seconds: 20));
                } catch (_) {
                  throw const AuthFailure(
                    'Data belum bisa dihapus. '
                    'Periksa internet, lalu coba lagi.',
                  );
                }
              },
      );
      router.go(AppRoutes.home);
      // Not awaited: a storage problem must not hold up leaving the page.
      unawaited(journal.delete(uid));
    }, 'Akun sudah dihapus.');
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final user = widget.user;
    final repository = ref.watch(authRepositoryProvider);
    final name = (user.name?.isNotEmpty ?? false) ? user.name! : 'Sahabat';

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        PatternBanner(
          gradient: AppTone.sky.gradient,
          patternColor: AppTone.sky.foreground.withValues(alpha: 0.13),
          trailing: LanternIllustration(
            size: 70,
            glass: AppTone.sky.background,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppStrings.profile,
                style: textTheme.bodyMedium?.copyWith(
                  color: AppTone.sky.foreground,
                ),
              ),
              Text(name, style: textTheme.headlineMedium),
              Text(user.email, style: textTheme.bodySmall),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        LabbaikCard(
          tone: user.emailVerified ? AppTone.mint : AppTone.sand,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                user.emailVerified
                    ? 'Email sudah terverifikasi'
                    : 'Email belum terverifikasi',
                style: textTheme.titleSmall,
              ),
              if (!user.emailVerified) ...[
                const SizedBox(height: AppSpacing.xs),
                const Text('Buka tautan di emailmu, lalu tekan "Sudah".'),
                const SizedBox(height: AppSpacing.md),
                LabbaikButton(
                  label: 'Sudah, periksa lagi',
                  isLoading: _busy,
                  onPressed: () => _run(repository.reloadUser),
                ),
                TextButton(
                  onPressed: _busy
                      ? null
                      : () => _run(
                          repository.sendEmailVerification,
                          'Email verifikasi dikirim.',
                        ),
                  child: const Text('Kirim ulang email'),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        const SectionHeader(title: 'Akun saya'),
        FeatureTile(
          title: 'Riwayat konsultasi',
          icon: Icons.forum_outlined,
          onTap: () => context.go(AppRoutes.consultation),
        ),
        const SizedBox(height: AppSpacing.sm + AppSpacing.xs),
        for (final (icon, title) in _upcoming) ...[
          FeatureTile(title: title, icon: icon, comingSoon: true),
          const SizedBox(height: AppSpacing.sm + AppSpacing.xs),
        ],
        const _GenderCard(),
        const SizedBox(height: AppSpacing.md),
        LabbaikButton(
          label: 'Keluar',
          icon: Icons.logout,
          outlined: true,
          onPressed: _busy ? null : _confirmSignOut,
        ),
        const SizedBox(height: AppSpacing.sm),
        TextButton(
          onPressed: _busy ? null : _confirmDelete,
          style: TextButton.styleFrom(foregroundColor: AppColors.error),
          child: const Text('Hapus akun'),
        ),
      ],
    );
  }
}

/// Lets a wrong first answer be corrected, once.
class _GenderCard extends ConsumerWidget {
  const _GenderCard();

  Future<void> _change(
    BuildContext context,
    WidgetRef ref,
    Gender gender,
  ) async {
    final answer = ref.read(genderProvider);
    if (gender == answer.gender) return;
    final notifier = ref.read(genderProvider.notifier);
    // The first answer needs no warning here: nothing is being replaced.
    if (answer.gender != null) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text('Ubah menjadi ${gender.label}?'),
          content: const Text(
            'Perubahan ini hanya bisa dilakukan satu kali. Setelah diubah, '
            'jenis kelamin tidak bisa diganti lagi.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Ubah'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }
    await notifier.choose(gender);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final answer = ref.watch(genderProvider);
    final text = Theme.of(context).textTheme;
    return LabbaikCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Jenis kelamin', style: text.titleSmall),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            children: [
              for (final gender in Gender.values)
                ChoiceChip(
                  label: Text(gender.label),
                  selected: answer.gender == gender,
                  onSelected: answer.changed
                      ? null
                      : (_) => _change(context, ref, gender),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            answer.changed
                ? 'Sudah diubah satu kali, tidak bisa diubah lagi.'
                : 'Hanya bisa diubah satu kali.',
            style: text.bodySmall,
          ),
        ],
      ),
    );
  }
}

/// Account features that arrive in later phases. They are shown, labelled
/// "Segera", and cannot be opened yet.
const _upcoming = [
  (Icons.bookmark_border, 'Bookmark'),
  (Icons.receipt_long_outlined, 'Riwayat donasi'),
  (Icons.notifications_none_outlined, 'Pengaturan notifikasi'),
];

/// Asks for the password and returns it, or null if the user cancels.
class _DeleteAccountDialog extends StatefulWidget {
  const _DeleteAccountDialog();

  @override
  State<_DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<_DeleteAccountDialog> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  void _confirm() {
    if (_formKey.currentState!.validate()) {
      Navigator.pop(context, _password.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Hapus akun?'),
      scrollable: true,
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Akun, email, dan kata sandimu akan dihapus permanen. '
              'Ini tidak bisa dibatalkan.',
            ),
            const SizedBox(height: AppSpacing.md),
            PasswordField(
              controller: _password,
              validator: Validators.loginPassword,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.error),
          onPressed: _confirm,
          child: const Text('Hapus'),
        ),
      ],
    );
  }
}
