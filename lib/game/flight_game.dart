import 'dart:math';
import 'dart:ui';

import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';

import '../content.dart';
import '../core/layout.dart';
import '../core/looks.dart';
import '../core/obstacles.dart';
import '../core/round.dart';
import '../core/stage_run.dart';
import '../platform/sound.dart';
import '../core/steering.dart';
import 'chart_component.dart';
import 'chart_painter.dart';
import 'obstacle_components.dart';
import 'pig_component.dart';
import 'reticle_component.dart';
import 'sky.dart';

enum Hint { wind, birds, bump }

/// Draws one [Round] and feeds it time and input. The rules live in lib/core.
/// The canvas is always 390 units wide; lib/ui/portrait_frame.dart scales it.
class FlightGame extends FlameGame {
  FlightGame({
    required this.content,
    required this.layout,
    required Ask ask,
    required this.look,
    this.stage = 1,
    int questionNumber = 1,
    Set<String>? seenHints,
    this.onHintSeen,
    this.sound,
    Random? random,
  }) : sky = SkyTheme.forStage(stage),
       seenHints = seenHints ?? {},
       _random = random ?? Random() {
    // The play screen decides when to pause and resume.
    pauseWhenBackgrounded = false;
    startRound(ask, questionNumber: questionNumber);
  }

  final GameContent content;
  final int stage;

  /// The look being worn. Its perk applies from the next round.
  Look look;
  final SkyTheme sky;
  final Random _random;

  /// Obstacles whose hint was already shown. [onHintSeen] saves a new one.
  final Set<String> seenHints;
  final VoidCallback? onHintSeen;
  final Sound? sound;

  /// Shown after a bird bump. Set by the play screen in the right language.
  String bumpText = 'ごっつん！';

  /// The hint to show at the bottom of the screen, if any.
  final hint = ValueNotifier<Hint?>(null);

  /// A warning sign is showing for a bird about to fly in, for screen
  /// readers.
  final birdWarning = ValueNotifier(false);
  double _hintLeft = 0;
  int _bumpsHinted = 0;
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

  /// 'ja' or 'en', for the chart's labels. Set by the play screen.
  String get language => _language;
  String _language = 'ja';
  set language(String value) {
    if (value == _language) return;
    _language = value;
    _chartPainter = null;
  }

  ChartPainter? _chartPainter;
  ChartPainter get chartPainter => _chartPainter ??= ChartPainter(
    chart: content.chart,
    images: content.images,
    shadowColor: sky.chartShadow,
    language: _language,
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
      WindComponent(),
      _pig,
      BirdsComponent(),
      TagComponent(),
      BumpComponent(),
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
      if (round.flap(tapX: steering.value == 0 ? tapX : null)) {
        _pig.flap();
        sound?.play(Sfx.flap);
      }
      phase.value = round.phase;
    }
  }

  /// A new flight at the chart, hovering until the first flap. Obstacles
  /// join from the question numbers in tuning.json.
  void startRound(Ask ask, {required int questionNumber}) {
    final tuning = content.tuning;
    steering.clear();
    _trail.clear();
    _bumpsHinted = 0;
    _hide();
    round = Round(
      chart: content.chart,
      tuning: tuning,
      layout: layout,
      target: ask.best,
      alsoCorrect: ask.alsoCorrect,
      stage: stage,
      perk: look.perk,
      wind: tuning.wind.activeAt(stage, questionNumber)
          ? Wind(tuning.wind, _random, strength: look.perk.windDrift)
          : null,
      birds: tuning.birds.activeAt(stage, questionNumber)
          ? Birds(tuning.birds, _random, screenWidth: GameLayout.width)
          : null,
    );
    phase.value = round.phase;
  }

  /// Shows each obstacle's hint the first time it appears, and the bump
  /// hint after every bump.
  void _updateHints(double dt) {
    birdWarning.value =
        round.phase == RoundPhase.flying &&
        (round.birds?.birds.any((bird) => !bird.flying) ?? false);
    if (round.phase != RoundPhase.flying) return _hide();
    if (round.wind?.phase == WindPhase.warning && seenHints.add('wind')) {
      _show(Hint.wind, 4);
      onHintSeen?.call();
    }
    final birds = round.birds?.birds ?? const [];
    if (birds.isNotEmpty && seenHints.add('birds')) {
      _show(Hint.birds, 4);
      onHintSeen?.call();
    }
    if (round.bumps > _bumpsHinted) {
      _bumpsHinted = round.bumps;
      sound?.play(Sfx.bump);
      _show(Hint.bump, 2.5);
    }
    _hintLeft -= dt;
    if (_hintLeft <= 0) _hide();
  }

  void _show(Hint value, double seconds) {
    hint.value = value;
    _hintLeft = seconds;
  }

  void _hide() {
    hint.value = null;
    _hintLeft = 0;
  }

  @override
  void update(double dt) {
    round.update(dt, steering.value);
    phase.value = round.phase;
    _updateHints(dt);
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
