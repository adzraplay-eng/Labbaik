import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../domain/tasbih.dart';

/// Draws the scenes behind the counter: hands that collect drops of light, a
/// blossoming garden, a road of lanterns, the night sky for the heart and the
/// moon, and the road to Madinah.
class ScenePainter extends CustomPainter {
  ScenePainter({
    required this.scene,
    required this.growth,
    required this.count,
    required this.level,
    required this.drift,
    required this.ripple,
  }) : super(repaint: Listenable.merge([drift, ripple]));

  final TasbihScene scene;

  /// The count, eased, so things grow instead of jumping.
  final double growth;
  final int count;

  /// From 0 at the start to 1 when the target is reached.
  final double level;
  final Animation<double> drift;
  final Animation<double> ripple;

  static const _horizon = 0.70;

  @override
  void paint(Canvas canvas, Size size) {
    switch (scene) {
      case TasbihScene.hands:
        _hands(canvas, size);
      case TasbihScene.garden:
        _garden(canvas, size);
        _ripples(canvas, size);
      case TasbihScene.lanterns:
        _lanterns(canvas, size);
        _ripples(canvas, size);
      case TasbihScene.heart:
        _sky(canvas, size, const [Colors.black, Colors.black]);
      case TasbihScene.moon:
        _night(canvas, size);
      case TasbihScene.madinah:
        _madinah(canvas, size);
    }
  }

  /// A fixed "random" number from 0 to 1, the same on every frame.
  static double _noise(int i, [int salt = 0]) {
    final v = math.sin(i * 12.9898 + salt * 78.233) * 43758.5453;
    return v - v.floorToDouble();
  }

  void _sky(Canvas canvas, Size size, List<Color> colors) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colors,
        ).createShader(rect),
    );
  }

  void _rays(Canvas canvas, Size size, Color color) {
    final centre = Offset(size.width / 2, size.height * _horizon);
    final paint = Paint()..color = color;
    final turn = math.sin(drift.value * 2 * math.pi) * 0.03;
    for (var i = 0; i < 9; i++) {
      final a = -math.pi + (i + 0.5) * math.pi / 9 + turn;
      final length = size.height * 0.45;
      canvas.drawPath(
        Path()
          ..moveTo(centre.dx, centre.dy)
          ..lineTo(
            centre.dx + math.cos(a - 0.05) * length,
            centre.dy + math.sin(a - 0.05) * length,
          )
          ..lineTo(
            centre.dx + math.cos(a + 0.05) * length,
            centre.dy + math.sin(a + 0.05) * length,
          )
          ..close(),
        paint,
      );
    }
  }

  void _ground(Canvas canvas, Size size, Color color) {
    final top = size.height * _horizon;
    canvas.drawRect(
      Rect.fromLTRB(0, top, size.width, size.height),
      Paint()..color = color,
    );
  }

  /// The path to the horizon, with water on both sides.
  void _path(Canvas canvas, Size size) {
    final w = size.width;
    final top = size.height * _horizon;
    Path wedge(double atTop, double atBottom) => Path()
      ..moveTo(w / 2 - atTop, top)
      ..lineTo(w / 2 + atTop, top)
      ..lineTo(w / 2 + atBottom, size.height)
      ..lineTo(w / 2 - atBottom, size.height)
      ..close();
    canvas.drawPath(wedge(9, w * 0.25), Paint()..color = _water);
    canvas.drawPath(
      wedge(5, w * 0.17),
      Paint()..color = const Color(0xFFF3E6C8),
    );
  }

  static const _water = Color(0xFFA9D3E0);

  void _garden(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final top = h * _horizon;
    _sky(canvas, size, const [
      AppColors.cream,
      Color(0xFFFCEBE3),
      Color(0xFFF6D9D2),
    ]);
    _rays(canvas, size, AppColors.white.withValues(alpha: 0.45));
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.2, top + 8),
        width: w * 0.9,
        height: 50,
      ),
      Paint()..color = const Color(0xFFE3C7C9),
    );
    _ground(canvas, size, const Color(0xFFCBE3B8));
    // The garden door at the end of the path.
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(w / 2 - 9, top - 30, 18, 30),
        topLeft: const Radius.circular(9),
        topRight: const Radius.circular(9),
      ),
      Paint()..color = AppColors.emerald,
    );
    _path(canvas, size);

    // Far trees first, so near ones are drawn over them.
    for (var i = 0; i < 8; i++) {
      final age = ((growth - i * 3) / 14).clamp(0.0, 1.0);
      if (age == 0) continue;
      final pair = i ~/ 2;
      final depth = (pair + 1) / 4;
      final x = w / 2 + (i.isEven ? -1 : 1) * w * (0.11 + 0.36 * depth * depth);
      final base = top + (h - top) * 0.55 * depth * depth + 4;
      final s = (26 + 90 * depth) * age;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x - s * 0.05, base - s, s * 0.1, s),
          const Radius.circular(3),
        ),
        Paint()..color = const Color(0xFF8A6148),
      );
      final crown = Offset(x, base - s);
      final leaves = Paint()..color = const Color(0xFF4FA36F);
      canvas.drawCircle(crown, s * 0.42, leaves);
      canvas.drawCircle(crown.translate(-s * 0.3, s * 0.15), s * 0.26, leaves);
      canvas.drawCircle(
        crown.translate(s * 0.3, s * 0.12),
        s * 0.28,
        Paint()..color = const Color(0xFF3F8F60),
      );
      final blossoms = ((growth - i * 3) / 2).clamp(0.0, 22.0).floor();
      for (var b = 0; b < blossoms; b++) {
        final a = _noise(b, i) * 2 * math.pi;
        final r = math.sqrt(_noise(b, i + 9)) * s * 0.4;
        canvas.drawCircle(
          crown + Offset(math.cos(a) * r, math.sin(a) * r),
          math.max(1.5, s * 0.03),
          Paint()..color = b.isEven ? AppColors.white : const Color(0xFFF4AFC0),
        );
      }
    }

    // Petals on the breeze.
    final petal = Paint()..color = const Color(0xFFF2A9BC);
    for (var i = 0; i < 26; i++) {
      final fall = (_noise(i) + drift.value * (1 + i % 2)) % 1;
      final sway = math.sin((drift.value * 4 + _noise(i, 2)) * 2 * math.pi);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(_noise(i, 1) * w + sway * 12, fall * h),
          width: 5,
          height: 3.5,
        ),
        petal,
      );
    }
  }

  void _lanterns(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final top = h * _horizon;
    _sky(canvas, size, const [
      AppColors.cream,
      Color(0xFFFBF0D2),
      Color(0xFFF3DCA8),
    ]);
    _rays(canvas, size, AppColors.white.withValues(alpha: 0.55));
    _ground(canvas, size, const Color(0xFFD8D6AE));
    // Cypress trees on both sides.
    for (var i = 0; i < 6; i++) {
      final side = i.isEven ? -1 : 1;
      final depth = (i ~/ 2 + 1) / 3;
      final x = w / 2 + side * w * (0.18 + 0.3 * depth);
      final tall = 50 + 80 * depth;
      canvas.drawOval(
        Rect.fromLTWH(x - 9 * depth - 3, top - tall + 14, 18 * depth + 6, tall),
        Paint()..color = const Color(0xFF6F8F6A),
      );
    }
    _path(canvas, size);

    // Lanterns light up from far to near as the count grows.
    final glow = 0.85 + 0.15 * math.sin(drift.value * 8 * math.pi);
    for (var i = 0; i < 8; i++) {
      final lit = ((growth - i * 4) / 4).clamp(0.0, 1.0);
      final depth = (i ~/ 2 + 1) / 4;
      final side = i.isEven ? -1 : 1;
      final x = w / 2 + side * w * (0.07 + 0.34 * depth * depth);
      final base = top + (h - top) * 0.6 * depth * depth + 4;
      final tall = 30 + 110 * depth;
      final post = Paint()
        ..color = const Color(0xFF5F5443)
        ..strokeWidth = 1 + 3 * depth;
      final head = Offset(x - side * tall * 0.14, base - tall);
      canvas.drawLine(Offset(x, base), Offset(x, head.dy), post);
      canvas.drawLine(Offset(x, head.dy), head, post);
      final lamp = Rect.fromCenter(
        center: head.translate(0, tall * 0.13),
        width: tall * 0.13,
        height: tall * 0.2,
      );
      if (lit > 0) {
        canvas.drawCircle(
          lamp.center,
          tall * 0.32,
          Paint()
            ..color = const Color(0xFFFFC94D).withValues(alpha: lit * glow)
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, tall * 0.14),
        );
      }
      final body = RRect.fromRectAndRadius(lamp, Radius.circular(tall * 0.03));
      canvas.drawRRect(
        body,
        Paint()
          ..color = Color.lerp(
            const Color(0xFFEDE7D5),
            const Color(0xFFFFE08A),
            lit,
          )!,
      );
      canvas.drawRRect(
        body,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = AppColors.goldDeep,
      );
    }

    // Small drifting lights.
    for (var i = 0; i < 30; i++) {
      final rise = (_noise(i) - drift.value) % 1;
      canvas.drawCircle(
        Offset(_noise(i, 1) * w, rise * h),
        1 + _noise(i, 2) * 1.6,
        Paint()..color = AppColors.mutedGold.withValues(alpha: 0.6),
      );
    }
  }

  void _hands(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    _sky(canvas, size, const [AppColors.cream, Color(0xFFF1F5E8)]);

    // Two open palms side by side, little fingers touching.
    // Small enough to sit between the Undo and Target buttons.
    final unit = math.min(w, h * 0.55) * 0.6;
    final base = Offset(w / 2, h - 4);
    final cup = base.translate(0, -unit * 0.22);
    canvas.drawCircle(
      cup,
      unit * (0.14 + 0.2 * level),
      Paint()
        ..color = const Color(0xFFFFCF5C).withValues(alpha: 0.15 + 0.6 * level)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, unit * 0.08),
    );
    for (final side in [-1.0, 1.0]) {
      canvas.save();
      canvas.translate(base.dx, base.dy);
      canvas.scale(side * unit / 100, unit / 100);
      _palm(canvas);
      canvas.restore();
    }

    // The drops already collected.
    final light = Paint()..color = const Color(0xFFFFC43D);
    final halo = Paint()
      ..color = const Color(0xFFFFE08A).withValues(alpha: 0.7)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    final held = math.min(growth, 60.0);
    for (var i = 0; i < held.ceil(); i++) {
      final age = (held - i).clamp(0.0, 1.0);
      final side = i.isEven ? -1 : 1;
      final at = cup.translate(
        side * unit * (0.02 + 0.13 * _noise(i, 5)),
        unit * (-0.05 + 0.1 * _noise(i, 6)),
      );
      canvas.drawCircle(at, 4.5 * age, halo);
      canvas.drawCircle(at, 2.2 * age, light);
    }

    // The newest drop falling.
    final t = ripple.value;
    if (t >= 1) return;
    final at = Offset(
      w / 2 + (count.isEven ? -1 : 1) * unit * 0.06,
      h * 0.42 + (cup.dy - h * 0.42) * t * t,
    );
    canvas.drawCircle(at, 10, halo);
    final drop = Path()
      ..moveTo(at.dx, at.dy - 11)
      ..quadraticBezierTo(at.dx + 7, at.dy, at.dx, at.dy + 4)
      ..quadraticBezierTo(at.dx - 7, at.dy, at.dx, at.dy - 11);
    canvas.drawPath(drop, light);
  }

  /// The right palm in a 100-wide space; x = 0 is where the two hands meet
  /// and y = 0 is the bottom edge. The left one is its mirror.
  void _palm(Canvas canvas) {
    final skin = Paint()..color = const Color(0xFFE9C4A0);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..strokeCap = StrokeCap.round
      ..color = const Color(0xFFA97C58);
    final hand = Path()
      ..moveTo(5, 0)
      ..cubicTo(4, -8, 0.5, -12, 0.5, -19)
      // Four fingers, little finger first.
      ..cubicTo(0.5, -28, 1, -33, 4.5, -34)
      ..cubicTo(8, -35, 8.5, -30, 9, -29)
      ..cubicTo(9, -37, 10, -40, 13.5, -40.5)
      ..cubicTo(17, -41, 18, -36, 18, -31)
      ..cubicTo(18.5, -39, 20, -42, 23.5, -42)
      ..cubicTo(27, -42, 27.5, -36, 27, -31)
      ..cubicTo(29, -37, 30.5, -39, 33.5, -38)
      ..cubicTo(37, -37, 36, -29, 34, -23)
      // Thumb, then the wrist.
      ..cubicTo(38, -27, 43, -32, 46, -30)
      ..cubicTo(49, -28, 44, -18, 38, -12)
      ..cubicTo(33, -7, 32, -4, 32, 0)
      ..close();
    canvas.drawPath(hand, skin);
    canvas.drawPath(hand, line);
    canvas.drawPath(
      Path()
        ..moveTo(9, -29)
        ..quadraticBezierTo(9.5, -24, 9, -21)
        ..moveTo(18, -31)
        ..quadraticBezierTo(18, -26, 17.5, -22)
        ..moveTo(27, -31)
        ..quadraticBezierTo(26.5, -26, 25.5, -22)
        ..moveTo(34, -23)
        ..quadraticBezierTo(30, -16, 30, -10)
        ..moveTo(5, -17)
        ..quadraticBezierTo(16, -20, 28, -13),
      line,
    );
  }

  void _night(Canvas canvas, Size size) {
    _sky(canvas, size, [
      const Color(0xFF06101F),
      Color.lerp(const Color(0xFF0B1B30), const Color(0xFF28486A), level)!,
    ]);
    for (var i = 0; i < 70; i++) {
      final twinkle = math.sin((drift.value * 6 + _noise(i, 2)) * 2 * math.pi);
      canvas.drawCircle(
        Offset(_noise(i) * size.width, _noise(i, 1) * size.height * 0.85),
        0.6 + _noise(i, 3),
        Paint()..color = Colors.white.withValues(alpha: 0.35 + 0.25 * twinkle),
      );
    }
    // Hills that the moonlight slowly reveals.
    final w = size.width;
    final top = size.height * 0.84;
    canvas.drawPath(
      Path()
        ..moveTo(0, top)
        ..quadraticBezierTo(w * 0.3, top - 45, w * 0.6, top)
        ..quadraticBezierTo(w * 0.82, top + 24, w, top - 14)
        ..lineTo(w, size.height)
        ..lineTo(0, size.height)
        ..close(),
      Paint()
        ..color = Color.lerp(
          const Color(0xFF0A1622),
          const Color(0xFF2B4652),
          level,
        )!,
    );
  }

  void _madinah(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    const horizon = 0.80;
    final top = h * horizon;
    _sky(canvas, size, const [
      AppColors.cream,
      Color(0xFFFCEBD0),
      Color(0xFFF6D7A8),
    ]);
    canvas.drawRect(
      Rect.fromLTRB(0, top, w, h),
      Paint()..color = const Color(0xFFE8CF9F),
    );
    canvas.drawPath(
      Path()
        ..moveTo(w / 2 - 6, top)
        ..lineTo(w / 2 + 6, top)
        ..lineTo(w / 2 + w * 0.3, h)
        ..lineTo(w / 2 - w * 0.3, h)
        ..close(),
      Paint()..color = const Color(0xFFFAF0D8),
    );

    // Masjid Nabawi: small and far at first, near when the round is done.
    final s = w / 100 * (0.22 + 0.62 * level);
    canvas.save();
    canvas.translate(w / 2, top + 2);
    canvas.scale(s);
    final wall = Paint()..color = const Color(0xFFFFFCF4);
    final trim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.6
      ..color = AppColors.goldDeep;
    for (final x in [-42.0, -28.0, 28.0, 42.0]) {
      final tall = x.abs() > 30 ? 40.0 : 34.0;
      final shaft = Rect.fromLTWH(x - 1.6, -tall, 3.2, tall);
      canvas.drawRect(shaft, wall);
      canvas.drawRect(shaft, trim);
      canvas.drawRect(Rect.fromLTWH(x - 2.6, -tall * 0.68, 5.2, 1.4), wall);
      canvas.drawRect(Rect.fromLTWH(x - 2.6, -tall * 0.68, 5.2, 1.4), trim);
      canvas.drawPath(
        Path()
          ..moveTo(x - 2, -tall)
          ..lineTo(x, -tall - 7)
          ..lineTo(x + 2, -tall)
          ..close(),
        Paint()..color = AppColors.emerald,
      );
    }
    final hall = const Rect.fromLTRB(-34, -14, 34, 0);
    canvas.drawRect(hall, wall);
    canvas.drawRect(hall, trim);
    for (var x = -30.0; x <= 26; x += 7) {
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          Rect.fromLTWH(x, -10, 4, 10),
          topLeft: const Radius.circular(2),
          topRight: const Radius.circular(2),
        ),
        Paint()..color = const Color(0xFFD9B872),
      );
    }
    // The Green Dome.
    final dome = Path()
      ..moveTo(-10, -18)
      ..cubicTo(-13, -30, -3, -31, 0, -36)
      ..cubicTo(3, -31, 13, -30, 10, -18)
      ..close();
    canvas.drawRect(const Rect.fromLTRB(-10, -18, 10, -14), wall);
    canvas.drawRect(const Rect.fromLTRB(-10, -18, 10, -14), trim);
    canvas.drawPath(dome, Paint()..color = const Color(0xFF1F7A55));
    canvas.drawPath(dome, trim);
    canvas.drawLine(const Offset(0, -36), const Offset(0, -41), trim);
    canvas.drawCircle(const Offset(0, -42), 1.2, Paint()..color = trim.color);
    canvas.restore();

    // Date palms come closer and slide past on both sides.
    for (var i = 0; i < 8; i++) {
      final depth = (i ~/ 2 / 4 + level * 0.9) % 1;
      final side = i.isEven ? -1 : 1;
      final base = Offset(
        w / 2 + side * w * (0.08 + 0.55 * depth * depth),
        top + (h - top) * depth * depth + 3,
      );
      _palmTree(canvas, base, 14 + 90 * depth * depth);
    }
  }

  void _palmTree(Canvas canvas, Offset base, double tall) {
    final crown = base.translate(0, -tall);
    canvas.drawLine(
      base,
      crown,
      Paint()
        ..color = const Color(0xFF8A6438)
        ..strokeWidth = tall * 0.07
        ..strokeCap = StrokeCap.round,
    );
    final leaf = Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0xFF3F7D4F)
      ..strokeWidth = tall * 0.055
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 6; i++) {
      final a = -math.pi + i * math.pi / 5;
      final end =
          crown +
          Offset(
            math.cos(a) * tall * 0.38,
            math.sin(a) * tall * 0.2 + tall * 0.08,
          );
      canvas.drawPath(
        Path()
          ..moveTo(crown.dx, crown.dy)
          ..quadraticBezierTo(
            (crown.dx + end.dx) / 2,
            crown.dy - tall * 0.22,
            end.dx,
            end.dy,
          ),
        leaf,
      );
    }
  }

  void _ripples(Canvas canvas, Size size) {
    final t = ripple.value;
    if (t >= 1) return;
    final at = Offset(
      size.width * (0.3 + 0.4 * _noise(count)),
      size.height * (_horizon + 0.14),
    );
    for (final scale in [1.0, 0.6]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: at,
          width: 70 * t * scale,
          height: 20 * t * scale,
        ),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = AppColors.emerald.withValues(alpha: 0.55 * (1 - t)),
      );
    }
  }

  @override
  bool shouldRepaint(ScenePainter old) =>
      old.scene != scene || old.growth != growth || old.level != level;
}
