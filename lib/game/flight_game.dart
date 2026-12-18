import 'dart:ui';

import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';

import '../content.dart';
import '../core/layout.dart';
import '../core/round.dart';
import '../core/steering.dart';
import 'chart_component.dart';
import 'chart_painter.dart';
import 'pig_component.dart';
import 'reticle_component.dart';
import 'sky.dart';

/// Draws one [Round] and feeds it time and input. The rules live in lib/core.
/// The canvas is always 390 units wide; lib/ui/portrait_frame.dart scales it.
class FlightGame extends FlameGame {
  FlightGame({
    required this.content,
    required this.layout,
    required String target,
    this.stage = 1,
    this.sky = SkyTheme.morning,
  }) {
    // The play screen decides when to pause and resume.
    pauseWhenBackgrounded = false;
    startRound(target);
  }

  final GameContent content;
  final int stage;
  final SkyTheme sky;
  final steering = Steering();
  GameLayout layout;
  bool reducedMotion = false;

  late Round round;
  final phase = ValueNotifier(RoundPhase.ready);

  /// Frames in the last full second, for the debug readout.
  final framesPerSecond = ValueNotifier(0);
  int _frames = 0;
  double _second = 0;

  final _pig = PigComponent();
  final _trail = TrailComponent();

  late final chartPainter = ChartPainter(
    chart: content.chart,
    images: content.images,
    shadowColor: sky.chartShadow,
  );

  @override
  Color backgroundColor() => sky.sky;

  @override
  Future<void> onLoad() async {
    await addAll([
      BackClouds(),
      ChartComponent(),
      ReticleComponent(),
      _trail,
      _pig,
      TagComponent(),
      FrontClouds(),
    ]);
  }

  void resizeLayout(GameLayout value) {
    layout = value;
    round.resize(value);
  }

  /// [tapX] is where the screen was touched, or null for a key press.
  void flap({double? tapX}) {
    if (paused) return;
    if (round.phase == RoundPhase.ready || round.phase == RoundPhase.flying) {
      // While another finger is steering, a tap only flaps.
      round.flap(tapX: steering.value == 0 ? tapX : null);
      _pig.flap();
      phase.value = round.phase;
    }
  }

  /// A new flight at the chart, hovering until the first flap.
  void startRound(String target) {
    steering.clear();
    _trail.clear();
    round = Round(
      chart: content.chart,
      tuning: content.tuning,
      layout: layout,
      target: target,
      stage: stage,
    );
    phase.value = round.phase;
  }

  @override
  void update(double dt) {
    round.update(dt, steering.value);
    phase.value = round.phase;
    super.update(dt);

    _frames++;
    _second += dt;
    if (_second >= 1) {
      framesPerSecond.value = (_frames / _second).round();
      _frames = 0;
      _second = 0;
    }
  }
}
