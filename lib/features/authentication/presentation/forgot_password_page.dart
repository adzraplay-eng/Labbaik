import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/validators.dart';
import 'auth_providers.dart';
import 'widgets/auth_form.dart';

/// Sends Firebase's password reset email. The new password is chosen on the
/// page that link opens.
class ForgotPasswordPage extends ConsumerStatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  ConsumerState<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends ConsumerState<ForgotPasswordPage> {
  final _email = TextEditingController();
  bool _sent = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    setState(() => _sent = false);
    await ref
        .read(authRepositoryProvider)
        .sendPasswordReset(_email.text.trim());
    if (mounted) setState(() => _sent = true);
  }

  @override
  Widget build(BuildContext context) {
    return AuthForm(
      title: 'Lupa sandi',
      subtitle: 'Kami kirim tautan ke emailmu.',
      submitLabel: 'Kirim tautan',
      onSubmit: _send,
      fields: [EmailField(controller: _email, validator: Validators.email)],
      footer: [
        if (_sent)
          const Text(
            'Jika email itu terdaftar, tautan sudah dikirim. '
            'Cek juga folder spam.',
            textAlign: TextAlign.center,
          ),
      ],
    );
  }
}
