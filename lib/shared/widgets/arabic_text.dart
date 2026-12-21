import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_typography.dart';
import '../../core/theme/theme_providers.dart';

/// Displays Arabic text correctly: right-to-left, right-aligned, in the
/// Amiri font, and with tall lines so the harakat stay readable.
///
/// Use it for every piece of Arabic (ayat, hadith, doa, dzikir) so the
/// typography stays consistent. The Arabic text itself must always come
/// from a reliable source, never be typed in from memory.
class ArabicText extends ConsumerWidget {
  const ArabicText(
    this.text, {
    super.key,
    this.fontSize = 26,
    this.color,
    this.textAlign = TextAlign.right,
    this.maxLines,
  });

  final String text;
  final double fontSize;
  final Color? color;
  final TextAlign textAlign;

  /// Cuts long text with an ellipsis, for previews on cards.
  final int? maxLines;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final style = AppTypography.arabic(
      fontSize: fontSize,
      color: color ?? Theme.of(context).colorScheme.onSurface,
      useGoogleFonts: ref.watch(useGoogleFontsProvider),
    );
    return Text(
      text,
      style: style,
      textAlign: textAlign,
      textDirection: TextDirection.rtl,
      maxLines: maxLines,
      overflow: maxLines == null ? null : TextOverflow.ellipsis,
    );
  }
}
