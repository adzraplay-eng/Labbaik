import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';

/// The big ring: the arc eases forward on every count.
class TasbihRing extends StatelessWidget {
  const TasbihRing({
    super.key,
    required this.count,
    required this.progress,
    required this.round,
    required this.caption,
    this.dark = false,
    this.emblem,
    this.lowerCount = false,
  });

  final int count;
  final double progress;
  final int round;
  final String caption;
  final bool dark;

  /// Drawn inside the ring, behind the number.
  final Widget? emblem;

  /// Moves the number down, to leave room for the moon.
  final bool lowerCount;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 260, maxHeight: 260),
      child: AspectRatio(
        aspectRatio: 1,
        child: TweenAnimationBuilder<double>(
          // A new round starts its arc from the top again.
          key: ValueKey(round),
          tween: Tween(begin: 0, end: progress),
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) => CustomPaint(
            painter: _RingPainter(value, dark: dark),
            child: child,
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              ?emblem,
              Align(
                alignment: Alignment(0, lowerCount ? 0.75 : 0),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Padding(
                    padding: EdgeInsets.all(lowerCount ? 4 : 28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$count',
                          key: const Key('tasbih-count'),
                          style: text.titleLarge?.copyWith(
                            fontSize: lowerCount ? 48 : 68,
                            height: 1.2,
                            fontWeight: FontWeight.w700,
                            color: dark ? AppColors.white : AppColors.darkGreen,
                            shadows: dark
                                ? const [Shadow(blurRadius: 8)]
                                : null,
                          ),
                        ),
                        Text(
                          caption,
                          style: text.bodySmall?.copyWith(
                            color: dark ? Colors.white70 : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter(this.progress, {this.dark = false});

  final bool dark;

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2 - 10;
    final rect = Rect.fromCircle(center: center, radius: radius);
    canvas.drawCircle(
      center,
      radius,
      Paint()..color = AppColors.white.withValues(alpha: dark ? 0.03 : 0.4),
    );
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(
      center,
      radius,
      stroke..color = AppColors.mutedGold.withValues(alpha: 0.22),
    );
    if (progress <= 0) return;
    stroke.shader = const SweepGradient(
      colors: [AppColors.goldDeep, AppColors.mutedGold, Color(0xFFE9CF7F)],
      transform: GradientRotation(-math.pi / 2),
    ).createShader(rect);
    stroke.color = AppColors.mutedGold;
    canvas.drawArc(rect, -math.pi / 2, 2 * math.pi * progress, false, stroke);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.progress != progress || old.dark != dark;
}

/// The eight-pointed star used for the target button, the "After prayer"
/// badge and the streak.
class StarBadge extends StatelessWidget {
  const StarBadge({
    super.key,
    required this.label,
    this.semanticLabel,
    this.onTap,
    this.size = 52,
  });

  final String label;
  final String? semanticLabel;
  final VoidCallback? onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: onTap != null,
      label: semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: CustomPaint(
          painter: const _StarPainter(),
          child: SizedBox.square(
            dimension: size,
            child: Padding(
              padding: EdgeInsets.all(size * 0.2),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(color: AppColors.goldDeep),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StarPainter extends CustomPainter {
  const _StarPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final path = Path();
    for (var i = 0; i < 16; i++) {
      final r = size.shortestSide / 2 * (i.isEven ? 1 : 0.78);
      final a = i * math.pi / 8 - math.pi / 2;
      final p = center + Offset(math.cos(a), math.sin(a)) * r;
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    path.close();
    canvas.drawPath(path, Paint()..color = AppColors.white);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = AppColors.mutedGold,
    );
  }

  @override
  bool shouldRepaint(_StarPainter old) => false;
}
