import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// A tiled Islamic geometric pattern: eight-pointed stars (two overlapping
/// squares, the "khatam" shape) with a small circle in each centre.
///
/// It is drawn in code with a CustomPainter, so it needs no image files,
/// stays sharp on every screen, and can take any colour.
/// Keep the colour faint (about 10% opacity) so text stays readable on top.
class IslamicPattern extends StatelessWidget {
  const IslamicPattern({
    super.key,
    required this.color,
    this.tileSize = 46,
    this.strokeWidth = 1.3,
  });

  final Color color;
  final double tileSize;
  final double strokeWidth;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        painter: IslamicPatternPainter(
          color: color,
          tileSize: tileSize,
          strokeWidth: strokeWidth,
        ),
      ),
    );
  }
}

class IslamicPatternPainter extends CustomPainter {
  IslamicPatternPainter({
    required this.color,
    required this.tileSize,
    required this.strokeWidth,
  });

  final Color color;
  final double tileSize;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    final radius = tileSize * 0.38;

    var row = 0;
    for (var y = 0.0; y < size.height + tileSize; y += tileSize, row++) {
      // Every other row is shifted half a tile, like tiles on a mosque wall.
      final shift = row.isOdd ? tileSize / 2 : 0.0;
      for (var x = -tileSize / 2; x < size.width + tileSize; x += tileSize) {
        _drawStar(canvas, Offset(x + shift, y), radius, paint);
      }
    }
  }

  void _drawStar(Canvas canvas, Offset center, double r, Paint paint) {
    // Two squares, the second turned 45 degrees, make an 8-pointed star.
    for (final startAngle in [math.pi / 4, 0.0]) {
      final path = Path();
      for (var i = 0; i < 4; i++) {
        final angle = startAngle + i * math.pi / 2;
        final point = center + Offset(math.cos(angle) * r, math.sin(angle) * r);
        i == 0
            ? path.moveTo(point.dx, point.dy)
            : path.lineTo(point.dx, point.dy);
      }
      path.close();
      canvas.drawPath(path, paint);
    }
    canvas.drawCircle(center, r * 0.38, paint);
  }

  @override
  bool shouldRepaint(IslamicPatternPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.tileSize != tileSize ||
      oldDelegate.strokeWidth != strokeWidth;
}
