import 'package:material_ui/material_ui.dart';

import '../domain/tasbih.dart';
import 'scene_painter.dart';

/// Animates a dhikr's scene: things drift all the time, the scene grows
/// smoothly with the count, and each count makes a ripple on the ground.
class SceneBackground extends StatefulWidget {
  const SceneBackground({
    super.key,
    required this.scene,
    required this.count,
    required this.level,
  });

  final TasbihScene scene;
  final int count;
  final double level;

  @override
  State<SceneBackground> createState() => _SceneBackgroundState();
}

class _SceneBackgroundState extends State<SceneBackground>
    with TickerProviderStateMixin {
  late final _drift = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 12),
  );
  late final _ripple = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    value: 1,
  );
  bool _still = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Respect the phone's "remove animations" setting.
    _still = MediaQuery.disableAnimationsOf(context);
    if (_still) {
      _drift.stop();
    } else if (!_drift.isAnimating) {
      _drift.repeat();
    }
  }

  @override
  void didUpdateWidget(SceneBackground old) {
    super.didUpdateWidget(old);
    if (widget.count > old.count && !_still) _ripple.forward(from: 0);
  }

  @override
  void dispose() {
    _drift.dispose();
    _ripple.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: widget.count.toDouble()),
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOut,
        builder: (context, growth, _) => TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: widget.level),
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOut,
          builder: (context, level, _) => CustomPaint(
            size: Size.infinite,
            painter: ScenePainter(
              scene: widget.scene,
              growth: growth,
              count: widget.count,
              level: level,
              drift: _drift,
              ripple: _ripple,
            ),
          ),
        ),
      ),
    );
  }
}
