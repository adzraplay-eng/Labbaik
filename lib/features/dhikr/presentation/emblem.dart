import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../domain/tasbih.dart';

/// The heart (Astaghfirullah) and the moon (La ilaha illa Allah). Both get
/// brighter with every count, with a short flash on the tap.
class Emblem extends StatelessWidget {
  const Emblem({
    super.key,
    required this.scene,
    required this.count,
    required this.level,
  });

  final TasbihScene scene;
  final int count;
  final double level;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      // A new count restarts the flash.
      key: ValueKey(count),
      tween: Tween(begin: count == 0 ? 0 : 1, end: 0),
      duration: const Duration(milliseconds: 600),
      builder: (context, flash, _) => TweenAnimationBuilder<double>(
        tween: Tween(end: level),
        duration: const Duration(milliseconds: 500),
        builder: (context, light, _) => CustomPaint(
          size: Size.infinite,
          painter: _EmblemPainter(scene, light, flash),
        ),
      ),
    );
  }
}

class _EmblemPainter extends CustomPainter {
  const _EmblemPainter(this.scene, this.light, this.flash);

  final TasbihScene scene;
  final double light;
  final double flash;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.shortestSide / 2;
    final glow = (light + flash * 0.15).clamp(0.0, 1.0);
    if (scene == TasbihScene.heart) {
      _heart(canvas, size.center(Offset.zero), r, glow);
    } else {
      _moon(canvas, size.center(Offset(0, -r * 0.24)), r * 0.38, glow);
    }
  }

  void _halo(Canvas canvas, Path shape, Color color, double blur) {
    canvas.drawPath(
      shape,
      Paint()
        ..color = color
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur),
    );
  }

  void _heart(Canvas canvas, Offset c, double r, double glow) {
    final s = r * 0.78;
    final path = Path()
      ..moveTo(c.dx, c.dy + s * 0.85)
      ..cubicTo(
        c.dx - s * 1.5,
        c.dy - s * 0.1,
        c.dx - s * 0.7,
        c.dy - s * 1.15,
        c.dx,
        c.dy - s * 0.45,
      )
      ..cubicTo(
        c.dx + s * 0.7,
        c.dy - s * 1.15,
        c.dx + s * 1.5,
        c.dy - s * 0.1,
        c.dx,
        c.dy + s * 0.85,
      )
      ..close();
    if (glow > 0) {
      _halo(
        canvas,
        path,
        const Color(0xFFFF5E7A).withValues(alpha: 0.85 * glow),
        8 + 40 * glow,
      );
      // Rays of light that lengthen as the heart shines.
      final ray = Paint()
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFFFFD9A0).withValues(alpha: 0.7 * glow);
      for (var i = 0; i < 16; i++) {
        final a = i * math.pi / 8;
        final d = Offset(math.cos(a), math.sin(a));
        canvas.drawLine(
          c + d * (r * 1.04),
          c + d * (r * (1.04 + (i.isEven ? 0.3 : 0.16) * glow)),
          ray,
        );
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = Color.lerp(
          const Color(0xFF3A0F18),
          const Color(0xFFD93A5C),
          glow,
        )!,
    );
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Color.lerp(
          const Color(0xFF7A3040),
          const Color(0xFFFFE1C4),
          glow,
        )!,
    );
  }

  void _moon(Canvas canvas, Offset c, double r, double glow) {
    final disc = Path()..addOval(Rect.fromCircle(center: c, radius: r));
    if (glow > 0) {
      for (final (spread, alpha) in [(2.6, 0.18), (1.7, 0.3), (1.15, 0.6)]) {
        _halo(
          canvas,
          Path()..addOval(Rect.fromCircle(center: c, radius: r * spread)),
          const Color(0xFFFFF1C2).withValues(alpha: alpha * glow),
          r * 0.5,
        );
      }
    }
    canvas.drawPath(
      disc,
      Paint()
        ..color = Color.lerp(
          const Color(0xFF3B4A63),
          const Color(0xFFFFF6D8),
          glow,
        )!,
    );
    final crater = Paint()
      ..color = const Color(0xFF8C8064).withValues(alpha: 0.22);
    for (final (dx, dy, size) in [
      (-0.35, -0.2, 0.22),
      (0.25, 0.1, 0.15),
      (-0.05, 0.45, 0.12),
      (0.3, -0.45, 0.09),
    ]) {
      canvas.drawCircle(c.translate(dx * r, dy * r), size * r, crater);
    }
  }

  @override
  bool shouldRepaint(_EmblemPainter old) =>
      old.scene != scene || old.light != light || old.flash != flash;
}
