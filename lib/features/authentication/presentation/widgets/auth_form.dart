import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/routing/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../shared/widgets/illustrations.dart';
import '../../../../shared/widgets/labbaik_button.dart';
import '../../../../shared/widgets/pattern_banner.dart';
import '../../domain/auth_failure.dart';
import '../auth_providers.dart';

/// The shared layout of the login, register and reset pages: a patterned
/// banner, the fields, an error message and the main button.
///
/// It runs [onSubmit] only when every field is valid, shows a spinner while
/// waiting (so the form cannot be sent twice) and shows any [AuthFailure].
class AuthForm extends ConsumerStatefulWidget {
  const AuthForm({
    super.key,
    required this.title,
    required this.subtitle,
    required this.fields,
    required this.submitLabel,
    required this.onSubmit,
    this.footer = const [],
  });

  final String title;
  final String subtitle;
  final List<Widget> fields;
  final String submitLabel;
  final Future<void> Function() onSubmit;
  final List<Widget> footer;

  @override
  ConsumerState<AuthForm> createState() => _AuthFormState();
}

class _AuthFormState extends ConsumerState<AuthForm> {
  final _formKey = GlobalKey<FormState>();
  bool _busy = false;
  String? _error;

  Future<void> _submit() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.onSubmit();
    } on AuthFailure catch (failure) {
      if (mounted) setState(() => _error = failure.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final available = ref.watch(authRepositoryProvider).isAvailable;
    final message = available ? _error : AuthFailure.notConfiguredMessage;

    // With no page behind this one (a deep link, or the redirect for a guest
    // who opened Profil), the phone's back button goes Home instead of
    // closing the app.
    return PopScope(
      canPop: context.canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) context.go(AppRoutes.home);
      },
      child: _buildPage(context, textTheme, available, message),
    );
  }

  Widget _buildPage(
    BuildContext context,
    TextTheme textTheme,
    bool available,
    String? message,
  ) {
    return Scaffold(
      appBar: AppBar(
        // Go back if there is a page behind this one, otherwise go home.
        leading: BackButton(
          onPressed: () =>
              context.canPop() ? context.pop() : context.go(AppRoutes.home),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Form(
                key: _formKey,
                child: AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      PatternBanner(
                        trailing: const LanternIllustration(size: 70),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.title,
                              style: textTheme.headlineMedium?.copyWith(
                                color: AppColors.darkGreen,
                              ),
                            ),
                            Text(widget.subtitle, style: textTheme.bodyMedium),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      for (final field in widget.fields) ...[
                        field,
                        const SizedBox(height: AppSpacing.md),
                      ],
                      if (message != null) ...[
                        Semantics(
                          liveRegion: true,
                          child: Text(
                            message,
                            textAlign: TextAlign.center,
                            style: textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).colorScheme.error,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.md),
                      ],
                      LabbaikButton(
                        label: widget.submitLabel,
                        isLoading: _busy,
                        onPressed: available ? _submit : null,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      ...widget.footer,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A password box with a show/hide button.
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    required this.validator,
    this.label = 'Kata sandi',
    this.isNewPassword = false,
  });

  final TextEditingController controller;
  final FormFieldValidator<String> validator;
  final String label;
  final bool isNewPassword;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      validator: widget.validator,
      obscureText: _hidden,
      autocorrect: false,
      enableSuggestions: false,
      autofillHints: [
        widget.isNewPassword
            ? AutofillHints.newPassword
            : AutofillHints.password,
      ],
      decoration: InputDecoration(
        labelText: widget.label,
        prefixIcon: const Icon(Icons.lock_outline),
        suffixIcon: IconButton(
          tooltip: _hidden ? 'Tampilkan kata sandi' : 'Sembunyikan kata sandi',
          icon: Icon(
            _hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          ),
          onPressed: () => setState(() => _hidden = !_hidden),
        ),
      ),
    );
  }
}

/// An email box with the right keyboard and autofill.
class EmailField extends StatelessWidget {
  const EmailField({
    super.key,
    required this.controller,
    required this.validator,
  });

  final TextEditingController controller;
  final FormFieldValidator<String> validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: TextInputType.emailAddress,
      autocorrect: false,
      autofillHints: const [AutofillHints.email],
      decoration: const InputDecoration(
        labelText: 'Email',
        prefixIcon: Icon(Icons.mail_outline),
      ),
    );
  }
}
