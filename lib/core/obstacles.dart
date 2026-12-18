import 'dart:math';

import 'chart.dart';
import 'tuning.dart';

enum WindPhase { calm, warning, blowing }

/// Gusts that push the pig sideways. Each gust is announced for a moment
/// before it pushes, so the player can steer against it.
class Wind {
  Wind(this.tuning, this._random, {this.strength = 1}) {
    _timeLeft = _pick(tuning.pauseSeconds);
  }

  final WindTuning tuning;
  final Random _random;

  /// 1 normally; a wing perk can lower it.
  final double strength;

  WindPhase phase = WindPhase.calm;

  /// 1 blows to the right, -1 to the left.
  double direction = 1;
  double _timeLeft = 0;
  double _length = 1;

  /// How far through the current phase, from 0 to 1.
  double get progress => (1 - _timeLeft / _length).clamp(0, 1);

  /// Sideways acceleration on the pig, in units per second squared.
  double get push => phase == WindPhase.blowing
      ? direction * tuning.driftAcceleration * strength
      : 0;

  void update(double dt) {
    _timeLeft -= dt;
    while (_timeLeft <= 0) {
      switch (phase) {
        case WindPhase.calm:
          phase = WindPhase.warning;
          direction = _random.nextBool() ? 1 : -1;
          _start(tuning.warningSeconds);
        case WindPhase.warning:
          phase = WindPhase.blowing;
          _start(_pick(tuning.gustSeconds));
        case WindPhase.blowing:
          phase = WindPhase.calm;
          _start(_pick(tuning.pauseSeconds));
      }
    }
  }

  void _start(double seconds) {
    _timeLeft += seconds;
    _length = seconds;
  }

  double _pick((double, double) range) =>
      range.$1 + _random.nextDouble() * (range.$2 - range.$1);
}

/// One bird. It waits off screen while its warning shows, then flies across.
class Bird {
  Bird({
    required this.x,
    required this.y,
    required this.vx,
    required this.warning,
  });

  double x;
  final double y;

  /// Negative flies left.
  final double vx;

  /// Seconds of warning left before it moves.
  double warning;
  bool bumped = false;

  bool get flying => warning <= 0;
}

/// Birds crossing the sky. Touching one drops and stuns the pig a little,
/// then keeps it safe for a moment. A bump never costs a life.
class Birds {
  Birds(this.tuning, this._random, {required this.screenWidth}) {
    _untilNext = 0.6 + _random.nextDouble();
  }

  /// A bird and the pig touch when their centres are this close.
  static const touchDistance = 60.0;

  /// How far outside the screen a bird waits.
  static const offScreen = 50.0;

  final BirdTuning tuning;
  final Random _random;
  final double screenWidth;
  final birds = <Bird>[];
  double _untilNext = 0;

  /// Seconds left of the stun, then of the safe period after it.
  double stunned = 0;
  double safe = 0;

  bool get canBeHit => stunned <= 0 && safe <= 0;

  /// Moves the birds. [pig] is the pig's body centre. New birds only come
  /// while [spawning], and fly at about the pig's height, between [minY] and
  /// [maxY]. Returns true when the pig was just bumped.
  bool update(
    double dt, {
    required Pt pig,
    required double minY,
    required double maxY,
    required bool spawning,
  }) {
    if (stunned > 0) {
      stunned -= dt;
      if (stunned <= 0) safe = tuning.invulnerableSeconds;
    } else if (safe > 0) {
      safe -= dt;
    }

    for (final bird in birds) {
      if (!bird.flying) {
        bird.warning -= dt;
      } else {
        bird.x += bird.vx * dt;
      }
    }
    birds.removeWhere(
      (b) =>
          b.flying &&
          (b.x < -offScreen * 2 || b.x > screenWidth + offScreen * 2),
    );

    _untilNext -= dt;
    if (spawning && _untilNext <= 0 && birds.length < tuning.maxOnScreen) {
      final fromLeft = _random.nextBool();
      final speed =
          tuning.speed.$1 +
          _random.nextDouble() * (tuning.speed.$2 - tuning.speed.$1);
      final y = (pig.y + (_random.nextDouble() * 2 - 1) * 70).clamp(minY, maxY);
      birds.add(
        Bird(
          x: fromLeft ? -offScreen : screenWidth + offScreen,
          y: y,
          vx: fromLeft ? speed : -speed,
          warning: tuning.warningSeconds,
        ),
      );
      _untilNext = 1.2 + _random.nextDouble() * 1.6;
    }

    if (!canBeHit) return false;
    for (final bird in birds) {
      if (!bird.flying || bird.bumped) continue;
      final dx = bird.x - pig.x;
      final dy = bird.y - pig.y;
      if (dx * dx + dy * dy < touchDistance * touchDistance) {
        bird.bumped = true;
        stunned = tuning.stunSeconds;
        return true;
      }
    }
    return false;
  }
}
