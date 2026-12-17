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

  /// True while the pig sits on the clouds.
  bool resting = false;

  Pt get reticle => Pt(x, y + tuning.reticleOffsetY);

  void flap() {
    vy = tuning.flapVelocity;
    resting = false;
  }

  /// Moves by [dt] seconds. [steer] runs from -1 (left) to 1 (right).
  void advance(double dt, double steer) {
    if (dt <= 0) return;
    final steps = (dt / _maxStep).ceil();
    for (var i = 0; i < steps; i++) {
      _step(dt / steps, steer);
    }
  }

  void _step(double dt, double steer) {
    if (steer == 0) {
      vx *= pow(tuning.steerDamping, dt * 60);
    } else {
      final target = steer * tuning.maxSteerSpeed;
      final change = tuning.steerAcceleration * dt;
      vx += (target - vx).clamp(-change, change);
    }
    final oldVy = vy;
    vy = min(vy + tuning.gravity * dt, tuning.maxFallSpeed);
    x += vx * dt;
    y += (oldVy + vy) / 2 * dt;

    if (x < bounds.minX || x > bounds.maxX) {
      x = x.clamp(bounds.minX, bounds.maxX);
      vx = 0;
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
