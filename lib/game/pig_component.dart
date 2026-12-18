import 'dart:math';
import 'dart:ui';

import 'package:flame/components.dart';

import '../core/chart.dart';
import '../core/round.dart';
import 'flight_game.dart';
import 'pig_painter.dart';

/// ブイちゃん, seen from behind while flying and from the front after landing.
class PigComponent extends Component with HasGameReference<FlightGame> {
  PigComponent() : super(priority: 30);

  static const _flyingScale = 220 / 300;
  static const _arrivedScale = 0.3;
  static const _happyScale = 0.6;
  static const _oopsScale = 0.66;

  /// On shorter screens the result sheet covers the space below the chart.
  static const _oopsMinHeight = 760.0;
  static const _maxTilt = 10 * pi / 180;

  final _beat = WingBeat();
  double _time = 0;
  double _tilt = 0;

  void flap() => _beat.start();

  @override
  void update(double dt) {
    _time += dt;
    _beat.update(dt);
    final flight = game.round.flight;
    final target = game.reducedMotion
        ? 0.0
        : flight.sidewaysSpeed / flight.tuning.maxSteerSpeed * _maxTilt;
    _tilt += (target - _tilt) * (1 - exp(-12 * dt));
  }

  @override
  void render(Canvas canvas) {
    final round = game.round;
    switch (round.phase) {
      case RoundPhase.ready || RoundPhase.flying:
        _fly(canvas, round);
      case RoundPhase.landing:
        _land(canvas, round);
      case RoundPhase.result:
        _showResult(canvas, round);
    }
  }

  void _fly(Canvas canvas, Round round) {
    final birds = round.birds;
    // Blinking while safe after a bump.
    if (birds != null &&
        birds.safe > 0 &&
        !game.reducedMotion &&
        (_time * 10).floor().isEven) {
      return;
    }
    if (round.stunned) {
      // Knocked round to face the player, as in mockup 15.
      _paint(
        canvas,
        '${game.look.id}_front_oops.webp',
        PigView.front,
        at: Offset(round.flight.x, round.flight.y),
        scale: _flyingScale * 0.85,
        tilt: game.reducedMotion ? 0 : -0.35,
        wingAngle: 0.3,
      );
      return;
    }
    final floating = round.phase == RoundPhase.ready || round.flight.resting;
    final bob = floating && !game.reducedMotion ? sin(_time * 3) * 5 : 0.0;
    _paint(
      canvas,
      '${game.look.id}_back.webp',
      PigView.back,
      at: Offset(round.flight.x, round.flight.y + bob),
      scale: _flyingScale,
      tilt: _tilt,
    );
    if (_beat.active) {
      final images = game.content.images;
      paintAirLines(
        canvas,
        Offset(round.flight.x, round.flight.y),
        images.containsKey('flap_lines.webp')
            ? images.fromCache('flap_lines.webp')
            : null,
        opacity: _beat.amount,
      );
    }
  }

  void _land(Canvas canvas, Round round) {
    final t = round.landingProgress * round.landingProgress;
    final from = round.flight;
    final to = round.placement.toScreen(round.landingPoint!);
    _paint(
      canvas,
      '${game.look.id}_back.webp',
      PigView.back,
      at: Offset(lerpDouble(from.x, to.x, t)!, lerpDouble(from.y, to.y, t)!),
      scale: lerpDouble(_flyingScale, _arrivedScale, t)!,
      tilt: _tilt * (1 - t),
    );
  }

  void _showResult(Canvas canvas, Round round) {
    final bob = game.reducedMotion ? 0.0 : sin(_time * 3) * 3;
    final answer = round.answer!;
    if (game.stage >= 3 &&
        (answer == Answer.best || answer == Answer.alsoCorrect)) {
      // Above the chart, as in mockup 11.
      final area = game.content.chart.cutArea;
      final top = round.placement.toScreen(
        Pt(area.left + area.width / 2, area.top),
      );
      _paint(
        canvas,
        '${game.look.id}_front_happy.webp',
        PigView.front,
        at: Offset(top.x, top.y + 6 - PigPainter.feet * _happyScale),
        scale: _happyScale,
        tilt: 0,
        wingAngle: bob * 0.05,
      );
    } else if (answer == Answer.best) {
      // Standing on the found cut's name tag, as in mockup 05.
      final tag = game.chartPainter.tagRect(round.target);
      final top = round.placement.toScreen(Pt(tag.center.dx, tag.top));
      _paint(
        canvas,
        '${game.look.id}_front_happy.webp',
        PigView.front,
        at: Offset(top.x, top.y + 6 - PigPainter.feet * _happyScale),
        scale: _happyScale,
        tilt: 0,
        wingAngle: bob * 0.05,
      );
    } else if (game.layout.height >= _oopsMinHeight) {
      _paint(
        canvas,
        '${game.look.id}_front_oops.webp',
        PigView.front,
        at: Offset(198, game.layout.chartTop + 300 + bob),
        scale: _oopsScale,
        tilt: game.reducedMotion ? 0 : -_maxTilt,
      );
    }
  }

  void _paint(
    Canvas canvas,
    String image,
    PigView view, {
    required Offset at,
    required double scale,
    required double tilt,
    double? wingAngle,
  }) {
    final images = game.content.images;
    // Result artwork loads during the first flight; skip it if still missing.
    if (!images.containsKey(image)) return;
    final stretch = game.reducedMotion ? 0.0 : _beat.amount * 0.06;
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.rotate(tilt);
    canvas.scale(scale * (1 - stretch), scale * (1 + stretch));
    canvas.translate(-PigPainter.origin.dx, -PigPainter.origin.dy);
    PigPainter(
      body: images.fromCache(image),
      wing: images.fromCache('${game.look.id}_wing.webp'),
      view: view,
    ).paint(
      canvas,
      wingAngle: wingAngle ?? _beat.angle,
      halo: PigPainter.haloFor(game.look.id, darkBackground: game.stage >= 3),
    );
    canvas.restore();
  }
}

/// The short white curves the mockups show under beating wings, from
/// effects/flap_lines. Nothing is drawn until the image is loaded.
void paintAirLines(
  Canvas canvas,
  Offset pig,
  Image? lines, {
  required double opacity,
}) {
  if (lines == null) return;
  // The drawing is 208 x 44, centred under the pig's body.
  canvas.drawImageRect(
    lines,
    Offset.zero & Size(lines.width.toDouble(), lines.height.toDouble()),
    Rect.fromLTWH(pig.dx - 104, pig.dy + 50, 208, 44),
    Paint()
      ..filterQuality = FilterQuality.medium
      ..color = Color.fromRGBO(0, 0, 0, opacity),
  );
}

/// The dotted line showing where the pig came from: round dots 7 units
/// wide, 19 units apart.
class TrailComponent extends Component with HasGameReference<FlightGame> {
  TrailComponent() : super(priority: 25);

  static const spacing = 19.0;
  static const diameter = 7.0;
  static const _driftSpeed = 130.0;

  final _dots = <Offset>[];

  /// Where the dots are now, oldest first.
  List<Offset> get dots => List.unmodifiable(_dots);
  final _paint = Paint()..color = const Color(0xFFFFFFFF);

  void clear() => _dots.clear();

  @override
  void update(double dt) {
    final round = game.round;
    if (round.phase != RoundPhase.flying) {
      if (round.phase == RoundPhase.result) _dots.clear();
      return;
    }
    for (var i = 0; i < _dots.length; i++) {
      _dots[i] = _dots[i].translate(0, _driftSpeed * dt);
    }
    _dots.removeWhere((dot) => dot.dy > game.layout.height);
    final tail = Offset(round.flight.x, round.flight.y + 84);
    if (_dots.isEmpty) {
      _dots.add(tail);
      return;
    }
    // Lay dots along the way from the last one, each a step further.
    var last = _dots.last;
    var gap = tail - last;
    while (gap.distance >= spacing) {
      last += gap / gap.distance * spacing;
      _dots.add(last);
      gap = tail - last;
    }
  }

  @override
  void render(Canvas canvas) {
    for (final dot in _dots) {
      canvas.drawCircle(dot, diameter / 2, _paint);
    }
  }
}
