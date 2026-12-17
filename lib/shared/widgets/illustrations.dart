import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';

/// Small decorative illustrations drawn in code (no image files needed).
/// They are purely decorative, so screen readers skip them.

/// A simple Kaaba: dark cube with a gold band (kiswah) and a gold door.
class KaabaIllustration extends StatelessWidget {
  const KaabaIllustration({super.key, this.size = 72});

  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(size: Size.square(size), painter: _KaabaPainter()),
  );
}

class _KaabaPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final shadow = Paint()..color = AppColors.darkGreen.withValues(alpha: 0.12);
    canvas.drawOval(
      Rect.fromLTWH(w * 0.08, w * 0.84, w * 0.84, w * 0.12),
      shadow,
    );

    // Front and side faces give a light 3D look.
    final front = Rect.fromLTWH(w * 0.12, w * 0.28, w * 0.52, w * 0.6);
    final side = Path()
      ..moveTo(front.right, front.top)
      ..lineTo(w * 0.88, w * 0.2)
      ..lineTo(w * 0.88, w * 0.8)
      ..lineTo(front.right, front.bottom)
      ..close();
    final top = Path()
      ..moveTo(front.left, front.top)
      ..lineTo(w * 0.36, w * 0.2)
      ..lineTo(w * 0.88, w * 0.2)
      ..lineTo(front.right, front.top)
      ..close();
    canvas.drawRect(front, Paint()..color = const Color(0xFF26262B));
    canvas.drawPath(side, Paint()..color = const Color(0xFF17171A));
    canvas.drawPath(top, Paint()..color = const Color(0xFF3A3A40));

    // Gold band across both faces.
    final gold = Paint()..color = AppColors.mutedGold;
    final bandTop = front.top + front.height * 0.18;
    final bandHeight = front.height * 0.1;
    canvas.drawRect(
      Rect.fromLTWH(front.left, bandTop, front.width, bandHeight),
      gold,
    );
    final sideBand = Path()
      ..moveTo(front.right, bandTop)
      ..lineTo(w * 0.88, bandTop - w * 0.08)
      ..lineTo(w * 0.88, bandTop - w * 0.08 + bandHeight)
      ..lineTo(front.right, bandTop + bandHeight)
      ..close();
    canvas.drawPath(sideBand, Paint()..color = AppColors.goldDeep);

    // Door.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          front.left + front.width * 0.58,
          front.top + front.height * 0.45,
          front.width * 0.24,
          front.height * 0.4,
        ),
        const Radius.circular(2),
      ),
      gold,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// A hanging lantern (fanous) with a star-shaped window.
class LanternIllustration extends StatelessWidget {
  const LanternIllustration({super.key, this.size = 64, this.glass});

  final double size;

  /// Colour of the lantern glass. Defaults to a soft mint.
  final Color? glass;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size(size * 0.7, size),
      painter: _LanternPainter(glass ?? const Color(0xFFBFE8D8)),
    ),
  );
}

class _LanternPainter extends CustomPainter {
  _LanternPainter(this.glass);

  final Color glass;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final gold = Paint()..color = AppColors.mutedGold;
    final outline = Paint()
      ..color = AppColors.goldDeep
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;

    // Ring and cap.
    canvas.drawCircle(Offset(w / 2, h * 0.06), w * 0.08, outline);
    final cap = Path()
      ..moveTo(w * 0.5, h * 0.1)
      ..lineTo(w * 0.85, h * 0.26)
      ..lineTo(w * 0.15, h * 0.26)
      ..close();
    canvas.drawPath(cap, gold);

    // Glass body.
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.16, h * 0.26, w * 0.68, h * 0.56),
      Radius.circular(w * 0.18),
    );
    canvas.drawRRect(body, Paint()..color = glass);
    canvas.drawRRect(body, outline);

    // Star window glowing in the middle.
    final center = Offset(w / 2, h * 0.54);
    final star = Path();
    for (var i = 0; i < 10; i++) {
      final r = i.isEven ? w * 0.2 : w * 0.09;
      final a = -math.pi / 2 + i * math.pi / 5;
      final p = center + Offset(math.cos(a) * r, math.sin(a) * r);
      i == 0 ? star.moveTo(p.dx, p.dy) : star.lineTo(p.dx, p.dy);
    }
    star.close();
    canvas.drawPath(star, Paint()..color = AppColors.goldLight);
    canvas.drawPath(star, outline);

    // Base.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.22, h * 0.82, w * 0.56, h * 0.1),
        const Radius.circular(3),
      ),
      gold,
    );
  }

  @override
  bool shouldRepaint(_LanternPainter oldDelegate) => oldDelegate.glass != glass;
}
