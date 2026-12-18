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

  /// Where the reticle was at landing, in chart coordinates.
  Pt? landingPoint;

  double get duration => tuning.approach.secondsByStage[stage]!;
  double get progress => min(_elapsed / duration, 1);
  double get landingProgress => min(_landingElapsed / landingSeconds, 1);

  /// 0 until the last seconds of the approach, then rises to 1 at landing.
  double get lockOn {
    final warning = tuning.approach.lockOnSeconds;
    return ((_elapsed - (duration - warning)) / warning).clamp(0, 1);
  }

  /// The chart grows until the lock-on starts, then holds still for aiming.
  double get growth =>
      min(_elapsed / (duration - tuning.approach.lockOnSeconds), 1);

  ChartPlacement get placement {
    final mockup = ChartPlacement.mockup(top: layout.chartTop);
    final far = ChartPlacement(
      focus: chart.center,
      at: mockup.toScreen(chart.center),
      scale: ChartPlacement.mockupScale * tuning.approach.startScale,
    );
    // Moving against the pig keeps the outer cuts of the large chart in reach.
    final pan = (GameLayout.width / 2 - flight.x) * tuning.approach.pan;
    final approached = far.towards(_closeUp, growth).shifted(pan * growth);
    return switch (phase) {
      RoundPhase.ready || RoundPhase.flying => approached,
      // Back to the size in the mockups, so the result shows the whole cloud.
      RoundPhase.landing => approached.towards(mockup, landingProgress),
      RoundPhase.result => mockup,
    };
  }

  /// The chart at its largest: centred on the cuts and as big as the tuning
  /// asks, but never too tall for the reticle to reach every cut.
  ChartPlacement get _closeUp {
    const margin = 5.0;
    final bounds = flight.bounds;
    final offset = tuning.flight.reticleOffsetY;
    final top = bounds.minY + offset + margin;
    final bottom = bounds.maxY + offset - margin;
    final area = chart.cutArea;
    final scale = min(
      ChartPlacement.mockupScale * tuning.approach.endScale,
      (bottom - top) / area.height,
    );
    return ChartPlacement(
      focus: Pt(area.left + area.width / 2, area.top),
      at: Pt(GameLayout.width / 2, top),
      scale: scale,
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

  void flap({double? tapX}) {
    if (phase == RoundPhase.ready) phase = RoundPhase.flying;
    if (phase == RoundPhase.flying) flight.flap(tapX: tapX);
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
    landingPoint = placement.toChart(flight.reticle);
    landedCut = chart.cutAt(landingPoint!);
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
