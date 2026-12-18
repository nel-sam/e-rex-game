import 'dart:math';

import 'chart.dart';
import 'flight.dart';
import 'layout.dart';
import 'looks.dart';
import 'obstacles.dart';
import 'tuning.dart';

enum RoundPhase {
  /// Hovering until the first flap.
  ready,
  flying,

  /// The answer is fixed; the pig flies into the chart.
  landing,
  result,
}

enum Answer {
  best,

  /// Accepted too, for fewer points. Only some questions have these.
  alsoCorrect,
  wrong,
  offChart,
}

/// One flight at the chart for one question. Plain Dart, no Flame or widgets.
class Round {
  Round({
    required this.chart,
    required this.tuning,
    required this.layout,
    required this.target,
    this.alsoCorrect = const {},
    this.stage = 1,
    this.wind,
    this.birds,
    Perk perk = Perk.none,
  }) : flight = Flight(
         tuning: perk.apply(tuning.flight),
         bounds: layout.flightBounds,
         start: layout.startPosition(tuning.flight.start),
       );

  static const landingSeconds = 0.55;

  final CutChart chart;
  final Tuning tuning;
  final Flight flight;

  /// The best answer.
  final String target;
  final Set<String> alsoCorrect;
  final int stage;
  final Wind? wind;
  final Birds? birds;
  GameLayout layout;

  /// Seconds since the last bird bump, or null if there was none.
  double? sinceBump;

  /// Bird bumps so far in this round.
  int bumps = 0;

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
    final closeUp = _closeUp;
    final pan = (GameLayout.width / 2 - flight.x) * _panFor(closeUp.scale);
    final approached = far.towards(closeUp, growth).shifted(pan * growth);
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

  /// How far the close-up chart moves against the pig, per unit the pig
  /// moves: the tuned value, or more if the chart is too wide for the pig
  /// to reach both outer cuts.
  double _panFor(double scale) {
    const margin = 4.0;
    final bounds = flight.bounds;
    final area = chart.cutArea;
    final half = area.width / 2 + margin;
    final centre = GameLayout.width / 2;
    final reach = min(centre - bounds.minX, bounds.maxX - centre);
    return max(tuning.approach.pan, half * scale / reach - 1);
  }

  Answer? get answer {
    if (phase != RoundPhase.landing && phase != RoundPhase.result) return null;
    if (landedCut == null) return Answer.offChart;
    if (landedCut == target) return Answer.best;
    if (alsoCorrect.contains(landedCut)) return Answer.alsoCorrect;
    return Answer.wrong;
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

  /// A bird bump stuns the pig briefly: no flapping or steering.
  bool get stunned => (birds?.stunned ?? 0) > 0;

  /// Flaps, unless stunned. Returns true if the pig flapped.
  bool flap({double? tapX}) {
    if (phase == RoundPhase.ready) phase = RoundPhase.flying;
    if (phase != RoundPhase.flying || stunned) return false;
    flight.flap(tapX: tapX);
    return true;
  }

  void update(double dt, double steer) {
    switch (phase) {
      case RoundPhase.flying:
        // Never fly past the end of the approach, however long the frame was.
        final step = min(dt, duration - _elapsed);
        _updateObstacles(step);
        flight.advance(step, stunned ? 0 : steer, push: wind?.push ?? 0);
        _elapsed += step;
        if (_elapsed >= duration - 1e-9) _land();
      case RoundPhase.landing:
        _landingElapsed += dt;
        if (_landingElapsed >= landingSeconds) phase = RoundPhase.result;
      case RoundPhase.ready || RoundPhase.result:
        break;
    }
  }

  void _updateObstacles(double dt) {
    wind?.update(dt);
    if (sinceBump != null) sinceBump = sinceBump! + dt;
    final birds = this.birds;
    if (birds == null) return;
    final tuning = birds.tuning;
    // No new birds near the end, so the landing stays the player's own.
    final lastSpawn =
        duration - this.tuning.approach.lockOnSeconds - tuning.warningSeconds;
    final bounds = flight.bounds;
    final bumped = birds.update(
      dt,
      pig: Pt(flight.x, flight.y),
      minY: bounds.minY,
      maxY: bounds.maxY - 20,
      spawning: _elapsed < lastSpawn,
    );
    if (bumped) {
      flight.drop(tuning.bumpDropVelocity);
      sinceBump = 0;
      bumps++;
    }
  }

  /// Only this moment counts: cuts passed during the approach are ignored.
  void _land() {
    _elapsed = duration;
    final point = landingPoint = placement.toChart(flight.reticle);
    landedCut = chart.cutAt(point);
    // Close enough to the target counts as on it.
    if (landedCut != target &&
        chart[target].distanceTo(point) <= tuning.rules.targetMargin) {
      landedCut = target;
    }
    phase = RoundPhase.landing;
  }
}
