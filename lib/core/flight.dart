import 'dart:math';

import 'chart.dart';
import 'tuning.dart';

class FlightBounds {
  const FlightBounds({
    required this.minX,
    required this.maxX,
    required this.minY,
    required this.maxY,
  });

  final double minX, maxX, minY, maxY;
}

/// Movement of the pig. Independent of frame rate and of Flame.
class Flight {
  Flight({required this.tuning, required this.bounds, required Pt start})
    : x = start.x,
      y = start.y;

  /// Frames are split into steps no longer than this.
  static const _maxStep = 1 / 120;

  final FlightTuning tuning;
  FlightBounds bounds;
  double x, y;
  double vx = 0, vy = 0;

  /// Sideways drift from the last tap, on top of [vx].
  double _glide = 0;

  /// True while the pig sits on the clouds.
  bool resting = false;

  double get sidewaysSpeed => vx + _glide;

  Pt get reticle => Pt(x, y + tuning.reticleOffsetY);

  /// Flaps. A tap at [tapX] also makes this hop drift a little towards it.
  void flap({double? tapX}) {
    vy = tuning.flapVelocity;
    resting = false;
    if (tapX == null) return;
    final distance = tapX - x;
    final shift = distance.abs() <= tuning.tapDeadZone
        ? 0.0
        : (distance * tuning.tapShiftRatio).clamp(
            -tuning.tapShiftMax,
            tuning.tapShiftMax,
          );
    // Fading at this rate, the drift adds up to exactly [shift].
    _glide = shift / tuning.tapGlideSeconds;
  }

  /// Moves by [dt] seconds. [steer] runs from -1 (left) to 1 (right).
  /// [push] is a sideways acceleration from wind.
  void advance(double dt, double steer, {double push = 0}) {
    if (dt <= 0) return;
    final steps = (dt / _maxStep).ceil();
    for (var i = 0; i < steps; i++) {
      _step(dt / steps, steer, push);
    }
  }

  /// Knocked downwards, as by a bird. Any tap drift stops.
  void drop(double speed) {
    vy = speed;
    _glide = 0;
    resting = false;
  }

  void _step(double dt, double steer, double push) {
    if (steer == 0) {
      vx *= pow(tuning.steerDamping, dt * 60);
    } else {
      // Steering takes over from the drift without a jump in speed.
      vx += _glide;
      _glide = 0;
      final target = steer * tuning.maxSteerSpeed;
      final change = tuning.steerAcceleration * dt;
      vx += (target - vx).clamp(-change, change);
    }
    vx += push * dt;
    final oldVy = vy;
    vy = min(vy + tuning.gravity * dt, tuning.maxFallSpeed);
    final fade = exp(-dt / tuning.tapGlideSeconds);
    x += vx * dt + _glide * tuning.tapGlideSeconds * (1 - fade);
    _glide *= fade;
    y += (oldVy + vy) / 2 * dt;

    if (x < bounds.minX || x > bounds.maxX) {
      x = x.clamp(bounds.minX, bounds.maxX);
      vx = 0;
      _glide = 0;
    }
    if (y < bounds.minY) {
      y = bounds.minY;
      vy = max(vy, 0);
    }
    resting = y >= bounds.maxY;
    if (resting) {
      y = bounds.maxY;
      vy = 0;
    }
  }
}
