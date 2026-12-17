import 'package:flutter_test/flutter_test.dart';
import 'package:tonde_buibui/core/chart.dart';
import 'package:tonde_buibui/core/flight.dart';
import 'package:tonde_buibui/core/layout.dart';
import 'package:tonde_buibui/core/steering.dart';

import '../fixtures.dart';

Flight newFlight([Pt start = const Pt(195, 500)]) => Flight(
  tuning: tuning.flight,
  bounds: GameLayout(height: 844).flightBounds,
  start: start,
);

void main() {
  test('moves the same at 30, 60 and 120 frames per second', () {
    Flight fly(int fps) {
      final flight = newFlight();
      for (var frame = 0; frame < fps * 2; frame++) {
        if (frame % (fps ~/ 2) == 0) flight.flap();
        final steer = frame < fps ~/ 2 ? 1.0 : (frame < fps ? 0.0 : -0.5);
        flight.advance(1 / fps, steer);
      }
      return flight;
    }

    final reference = fly(120);
    for (final fps in [30, 60]) {
      expect(fly(fps).x, closeTo(reference.x, 0.5), reason: '$fps fps');
      expect(fly(fps).y, closeTo(reference.y, 0.5), reason: '$fps fps');
    }
  });

  test('a flap rises, then the pig falls again', () {
    final flight = newFlight()..flap();
    flight.advance(0.3, 0);
    expect(flight.y, lessThan(500));
    flight.advance(0.7, 0);
    expect(flight.y, greaterThan(500));
  });

  test('falling to the clouds is harmless and a flap leaves them', () {
    final flight = newFlight()..advance(10, 0);
    expect(flight.resting, isTrue);
    expect(flight.y, flight.bounds.maxY);
    flight
      ..flap()
      ..advance(0.1, 0);
    expect(flight.resting, isFalse);
    expect(flight.y, lessThan(flight.bounds.maxY));
  });

  test('stays on screen however hard it is pushed', () {
    final flight = newFlight();
    for (var i = 0; i < 200; i++) {
      flight
        ..flap()
        ..advance(0.05, 1);
    }
    expect(flight.x, flight.bounds.maxX);
    expect(flight.y, greaterThanOrEqualTo(flight.bounds.minY));
  });

  group('steering', () {
    test('a tap does not steer', () {
      final steering = Steering()
        ..down(1, 100)
        ..move(1, 104);
      expect(steering.value, 0);
    });

    test('a slide steers, harder with distance, and stops on release', () {
      final steering = Steering()..down(1, 100);
      steering.move(1, 115);
      final light = steering.value;
      steering.move(1, 200);
      expect(light, inExclusiveRange(0, 1));
      expect(steering.value, 1);
      steering.up(1);
      expect(steering.value, 0);
    });

    test('turns back quickly after a long slide', () {
      final steering = Steering()
        ..down(1, 100)
        ..move(1, 300)
        ..move(1, 250);
      expect(steering.value, lessThan(0));
    });

    test('a second finger can flap without stopping the first', () {
      final steering = Steering()
        ..down(1, 200)
        ..move(1, 100)
        ..down(2, 300)
        ..up(2);
      expect(steering.value, -1);
    });

    test('keys steer and cancel out', () {
      final steering = Steering()..leftKey = true;
      expect(steering.value, -1);
      steering.rightKey = true;
      expect(steering.value, 0);
    });
  });
}
