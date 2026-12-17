import 'package:material_ui/material_ui.dart';

/// Rounded button with a built-in loading state.
///
/// While [isLoading] is true the button shows a spinner and cannot be pressed
/// again. This stops a form (login, donation confirmation) being sent twice.
class LabbaikButton extends StatelessWidget {
  const LabbaikButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.outlined = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool outlined;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final action = isLoading ? null : onPressed;
    final Widget child = isLoading
        ? const SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          )
        : Text(label);

    final Widget button;
    if (icon != null && !isLoading) {
      button = outlined
          ? OutlinedButton.icon(
              onPressed: action,
              icon: Icon(icon),
              label: child,
            )
          : FilledButton.icon(
              onPressed: action,
              icon: Icon(icon),
              label: child,
            );
    } else {
      button = outlined
          ? OutlinedButton(onPressed: action, child: child)
          : FilledButton(onPressed: action, child: child);
    }

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}
