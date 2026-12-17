import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/routing/auth_redirect.dart';
import '../domain/validators.dart';
import 'auth_providers.dart';
import 'widgets/auth_form.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key, this.from});

  /// The protected page the guest tried to open, if any.
  final String? from;

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    final router = GoRouter.of(context);
    await ref
        .read(authRepositoryProvider)
        .signIn(email: _email.text.trim(), password: _password.text);
    router.go(afterLoginLocation(widget.from));
  }

  @override
  Widget build(BuildContext context) {
    final from = widget.from;
    return AuthForm(
      title: 'Masuk',
      subtitle: 'Selamat datang kembali di Labbaik.',
      submitLabel: 'Masuk',
      onSubmit: _signIn,
      fields: [
        EmailField(controller: _email, validator: Validators.email),
        PasswordField(
          controller: _password,
          validator: Validators.loginPassword,
        ),
      ],
      footer: [
        TextButton(
          onPressed: () => context.push(AppRoutes.forgotPassword),
          child: const Text('Lupa kata sandi?'),
        ),
        TextButton(
          onPressed: () => context.pushReplacement(
            Uri(
              path: AppRoutes.register,
              queryParameters: {AppRoutes.fromParameter: ?from},
            ).toString(),
          ),
          child: const Text('Belum punya akun? Daftar'),
        ),
      ],
    );
  }
}
