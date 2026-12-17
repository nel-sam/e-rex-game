import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';

import '../core/round.dart';
import 'flight_game.dart';

/// Shows where the pig will land. During the last seconds an outer ring closes
/// in, so the landing never comes as a surprise.
class ReticleComponent extends Component with HasGameReference<FlightGame> {
  ReticleComponent() : super(priority: 20);

  static const _size = 70.0;
  static const _ringStart = 1.5;

  final _paint = Paint()..filterQuality = FilterQuality.medium;

  @override
  void render(Canvas canvas) {
    final round = game.round;
    if (round.phase != RoundPhase.flying) return;
    final at = round.flight.reticle;
    final lockOn = round.lockOn;
    var size = _size;
    if (lockOn > 0) {
      _ring(
        canvas,
        Offset(at.x, at.y),
        _size * (1 + _ringStart * (1 - lockOn)),
      );
      if (!game.reducedMotion) size *= 1 + 0.06 * sin(lockOn * 8 * pi);
    }
    _ring(canvas, Offset(at.x, at.y), size);
  }

  void _ring(Canvas canvas, Offset center, double size) {
    final image = game.content.images.fromCache('reticle.webp');
    canvas.drawImageRect(
      image,
      Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
      Rect.fromCircle(center: center, radius: size / 2),
      _paint,
    );
  }
}
