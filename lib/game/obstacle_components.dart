import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter/painting.dart' show TextPainter, TextSpan, TextStyle;

import '../core/obstacles.dart';
import '../core/round.dart';
import '../ui/style.dart';
import 'flight_game.dart';

void _image(
  Canvas canvas,
  Image image,
  Offset center,
  double width, {
  bool mirrored = false,
  double angle = 0,
  Paint? paint,
}) {
  final height = width * image.height / image.width;
  canvas.save();
  canvas.translate(center.dx, center.dy);
  if (angle != 0) canvas.rotate(angle);
  if (mirrored) canvas.scale(-1, 1);
  canvas.drawImageRect(
    image,
    Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
    Rect.fromCenter(center: Offset.zero, width: width, height: height),
    paint ?? (Paint()..filterQuality = FilterQuality.medium),
  );
  canvas.restore();
}

/// An outlined arrow pointing left, or right when [right].
void paintArrow(
  Canvas canvas,
  Offset tip, {
  required Color color,
  bool right = false,
  bool down = false,
}) {
  final arrow = Path()
    ..moveTo(41, 0)
    ..lineTo(0, 0)
    ..moveTo(17, -16)
    ..lineTo(0, 0)
    ..lineTo(17, 16);
  canvas.save();
  canvas.translate(tip.dx, tip.dy);
  if (down) canvas.rotate(-pi / 2);
  if (right) canvas.scale(-1, 1);
  Paint stroke(Color color, double width) => Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = width;
  canvas.drawPath(arrow, stroke(Palette.ink, 14));
  canvas.drawPath(arrow, stroke(color, 7));
  canvas.restore();
}

/// Gust lines and leaves while the wind is announced and blowing, and an
/// arrow showing which way to steer (mockup 13).
class WindComponent extends Component with HasGameReference<FlightGame> {
  WindComponent() : super(priority: 22);

  static const _lavender = Color(0xFFA9A2E6);

  double _time = 0;
  double _alpha = 0;
  double _direction = 1;

  @override
  void update(double dt) {
    final wind = game.round.wind;
    final flying = game.round.phase == RoundPhase.flying;
    final target = switch (wind?.phase) {
      WindPhase.warning => 0.6 + 0.4 * wind!.progress,
      WindPhase.blowing => 1.0,
      _ => 0.0,
    };
    _alpha += ((flying ? target : 0) - _alpha) * min(1, dt * 8);
    if (wind != null && wind.phase != WindPhase.calm) {
      _direction = wind.direction;
    }
    if (!game.reducedMotion) _time += dt;
  }

  @override
  void render(Canvas canvas) {
    if (_alpha < 0.02) return;
    final images = game.content.images;
    final flight = game.round.flight;
    final right = _direction > 0;
    final alpha = _alpha.clamp(0.0, 1.0);
    final tint = game.stage == 4 ? _lavender : Palette.white;
    final gustPaint = Paint()
      ..filterQuality = FilterQuality.medium
      ..colorFilter = ColorFilter.mode(
        tint.withValues(alpha: alpha),
        BlendMode.srcIn,
      );

    // Two gusts sliding with the wind, above and below the pig.
    final gust = images.fromCache('gust.webp');
    for (final (i, dy) in const [-70.0, 40.0].indexed) {
      final travel = (_time * 150 + i * 260) % 560 - 110;
      final x = right ? travel : 390 - travel;
      _image(
        canvas,
        gust,
        Offset(x, flight.y + dy),
        200,
        mirrored: !right,
        paint: gustPaint,
      );
    }

    final leafPaint = Paint()
      ..filterQuality = FilterQuality.medium
      ..color = Color.fromRGBO(0, 0, 0, alpha);
    final leaf = images.fromCache('leaf.webp');
    for (final (i, dy) in const [-150.0, -40.0, 70.0, 130.0].indexed) {
      final travel = (_time * 230 + i * 130) % 520 - 65;
      final x = right ? travel : 390 - travel;
      _image(
        canvas,
        leaf,
        Offset(x, flight.y + dy + sin(_time * 3 + i) * 10),
        30,
        angle: _time * 2.5 + i,
        paint: leafPaint,
      );
    }

    // Steer against the wind.
    if (alpha > 0.5) {
      paintArrow(
        canvas,
        Offset(right ? 28 : 362, flight.y),
        color: Palette.green,
        right: !right,
      );
    }
  }
}

/// Warning signs at the screen edge, then the birds themselves (mockup 14).
/// In space they wear helmets.
class BirdsComponent extends Component with HasGameReference<FlightGame> {
  // In front of the near clouds, so low warnings stay visible.
  BirdsComponent() : super(priority: 42);

  static const _width = 82.0;
  double _time = 0;

  @override
  void update(double dt) {
    if (!game.reducedMotion) _time += dt;
  }

  @override
  void render(Canvas canvas) {
    final birds = game.round.birds;
    if (birds == null || game.round.phase != RoundPhase.flying) return;
    final images = game.content.images;
    final dot = Paint()..color = Palette.yellow;
    for (final bird in birds.birds) {
      final fromLeft = bird.vx > 0;
      if (!bird.flying) {
        // The sign, and dots pointing along the bird's path.
        final edge = fromLeft ? 30.0 : 360.0;
        _image(
          canvas,
          images.fromCache('warning.webp'),
          Offset(edge, bird.y),
          50,
        );
        final pulse = 0.5 + 0.5 * sin(_time * 10);
        for (var i = 1; i <= 4; i++) {
          canvas.drawCircle(
            Offset(edge + (fromLeft ? 1 : -1) * (24 + i * 18), bird.y + 2),
            4,
            dot..color = Palette.yellow.withValues(alpha: 0.4 + 0.6 * pulse),
          );
        }
        continue;
      }
      // A short dotted trail behind it.
      for (var i = 1; i <= 3; i++) {
        canvas.drawCircle(
          Offset(bird.x - (fromLeft ? 1 : -1) * (36 + i * 18), bird.y + 4),
          4,
          dot..color = Palette.yellow,
        );
      }
      final art = game.stage == 4
          ? 'bird_helmet.webp'
          : bird.bumped
          ? 'bird_bumped.webp'
          : 'bird.webp';
      _image(
        canvas,
        images.fromCache(art),
        Offset(bird.x, bird.y),
        _width,
        // The artwork faces left.
        mirrored: fromLeft,
        angle: bird.bumped ? sin(_time * 14) * 0.25 : 0,
      );
    }
  }
}

/// ごっつん！, stars round the pig and an arrow down, after a bump
/// (mockup 15).
class BumpComponent extends Component with HasGameReference<FlightGame> {
  BumpComponent() : super(priority: 45);

  static const _showSeconds = 1.3;

  TextPainter? _fill;
  TextPainter? _outline;
  String? _text;

  @override
  void render(Canvas canvas) {
    final round = game.round;
    final since = round.sinceBump;
    if (since == null || since > _showSeconds) return;
    if (round.phase != RoundPhase.flying) return;
    final flight = round.flight;
    final images = game.content.images;
    final still = game.reducedMotion;

    // Stars circling the pig.
    final star = images.fromCache('star.webp');
    for (var i = 0; i < 4; i++) {
      final angle = i * pi / 2 + (still ? 0.4 : since * 3);
      _image(
        canvas,
        star,
        Offset(flight.x + cos(angle) * 95, flight.y + sin(angle) * 70),
        30,
      );
    }
    if (round.stunned) {
      paintArrow(
        canvas,
        Offset(flight.x, flight.y + 150),
        color: Palette.white,
        down: true,
      );
    }

    _prepare(game.bumpText);
    final fill = _fill!;
    final pop = still ? 1.0 : min(1.0, 0.6 + since * 4);
    final center = Offset(195, game.layout.chartTop + 150);
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-0.12);
    canvas.scale(pop);
    final at = Offset(-fill.width / 2, -fill.height / 2);
    _outline!.paint(canvas, at);
    fill.paint(canvas, at);
    canvas.restore();
  }

  void _prepare(String text) {
    if (_text == text) return;
    _text = text;
    TextPainter make(TextStyle style) => TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    _fill = make(headingStyle(58, color: Palette.yellow));
    _outline = make(
      TextStyle(
        fontFamily: Fonts.heading,
        fontSize: 58,
        height: 1.25,
        foreground: Paint()
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.miter
          ..strokeWidth = 14
          ..color = Palette.ink,
      ),
    );
  }
}
