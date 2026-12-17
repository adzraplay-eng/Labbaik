import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/app_routes.dart';
import '../../../core/routing/auth_redirect.dart';
import '../domain/validators.dart';
import 'auth_providers.dart';
import 'widgets/auth_form.dart';

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key, this.from});

  final String? from;

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    for (final controller in [_name, _email, _password, _confirm]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _register() async {
    final router = GoRouter.of(context);
    await ref
        .read(authRepositoryProvider)
        .register(
          name: _name.text.trim(),
          email: _email.text.trim(),
          password: _password.text,
        );
    router.go(afterLoginLocation(widget.from));
  }

  @override
  Widget build(BuildContext context) {
    final from = widget.from;
    return AuthForm(
      title: 'Daftar',
      subtitle: 'Buat akun untuk menyimpan ibadahmu.',
      submitLabel: 'Buat akun',
      onSubmit: _register,
      fields: [
        TextFormField(
          controller: _name,
          validator: Validators.name,
          textCapitalization: TextCapitalization.words,
          autofillHints: const [AutofillHints.name],
          decoration: const InputDecoration(
            labelText: 'Nama',
            prefixIcon: Icon(Icons.person_outline),
          ),
        ),
        EmailField(controller: _email, validator: Validators.email),
        PasswordField(
          controller: _password,
          validator: Validators.newPassword,
          isNewPassword: true,
        ),
        PasswordField(
          controller: _confirm,
          label: 'Ulangi kata sandi',
          validator: (value) =>
              Validators.confirmPassword(value, _password.text),
          isNewPassword: true,
        ),
      ],
      footer: [
        TextButton(
          onPressed: () => context.pushReplacement(
            Uri(
              path: AppRoutes.login,
              queryParameters: {AppRoutes.fromParameter: ?from},
            ).toString(),
          ),
          child: const Text('Sudah punya akun? Masuk'),
        ),
      ],
    );
  }
}
