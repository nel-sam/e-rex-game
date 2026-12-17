import 'dart:math';

import 'chart.dart';
import 'flight.dart';
import 'layout.dart';
import 'tuning.dart';

enum RoundPhase {
  /// Hovering until the first flap.
  ready,
  flying,

  /// The answer is fixed; the pig flies into the chart.
  landing,
  result,
}

enum Answer { best, wrong, offChart }

/// One flight at the chart for one question. Plain Dart, no Flame or widgets.
class Round {
  Round({
    required this.chart,
    required this.tuning,
    required this.layout,
    required this.target,
    this.stage = 1,
  }) : flight = Flight(
         tuning: tuning.flight,
         bounds: layout.flightBounds,
         start: layout.startPosition(tuning.flight.start),
       );

  static const landingSeconds = 0.55;

  final CutChart chart;
  final Tuning tuning;
  final Flight flight;
  final String target;
  final int stage;
  GameLayout layout;

  RoundPhase phase = RoundPhase.ready;
  double _elapsed = 0;
  double _landingElapsed = 0;

  /// The cut that was hit, or null when the pig missed every cut.
  String? landedCut;
  Pt? landingPoint;

  double get duration => tuning.approach.secondsByStage[stage]!;
  double get progress => min(_elapsed / duration, 1);
  double get landingProgress => min(_landingElapsed / landingSeconds, 1);

  /// 0 until the last seconds of the approach, then rises to 1 at landing.
  double get lockOn {
    final warning = tuning.approach.lockOnSeconds;
    return ((_elapsed - (duration - warning)) / warning).clamp(0, 1);
  }

  ChartPlacement get placement {
    final start = tuning.approach.startScale;
    return ChartPlacement(
      center: chart.center,
      top: layout.chartTop,
      approachScale: start + (1 - start) * progress,
    );
  }

  Answer? get answer {
    if (phase != RoundPhase.landing && phase != RoundPhase.result) return null;
    if (landedCut == null) return Answer.offChart;
    return landedCut == target ? Answer.best : Answer.wrong;
  }

  void resize(GameLayout value) {
    layout = value;
    flight.bounds = value.flightBounds;
    if (phase == RoundPhase.ready) {
      final start = value.startPosition(tuning.flight.start);
      flight.x = start.x;
      flight.y = start.y;
    }
  }

  void flap() {
    if (phase == RoundPhase.ready) phase = RoundPhase.flying;
    if (phase == RoundPhase.flying) flight.flap();
  }

  void update(double dt, double steer) {
    switch (phase) {
      case RoundPhase.flying:
        // Never fly past the end of the approach, however long the frame was.
        final step = min(dt, duration - _elapsed);
        flight.advance(step, steer);
        _elapsed += step;
        if (_elapsed >= duration - 1e-9) _land();
      case RoundPhase.landing:
        _landingElapsed += dt;
        if (_landingElapsed >= landingSeconds) phase = RoundPhase.result;
      case RoundPhase.ready || RoundPhase.result:
        break;
    }
  }

  /// Only this moment counts: cuts passed during the approach are ignored.
  void _land() {
    _elapsed = duration;
    landingPoint = flight.reticle;
    landedCut = chart.cutAt(placement.toChart(flight.reticle));
    phase = RoundPhase.landing;
  }
}

/// Asks for every cut once in random order, then starts again.
class CutDeck {
  CutDeck(Iterable<String> ids, {Random? random})
    : _ids = List.of(ids),
      _random = random ?? Random();

  final List<String> _ids;
  final Random _random;
  final _left = <String>[];

  String next() {
    if (_left.isEmpty) _left.addAll(List.of(_ids)..shuffle(_random));
    return _left.removeLast();
  }
}
