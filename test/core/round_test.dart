import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tonde_buibui/core/chart.dart';
import 'package:tonde_buibui/core/layout.dart';
import 'package:tonde_buibui/core/round.dart';
import 'package:tonde_buibui/core/steering.dart';

import '../fixtures.dart';

Round newRound(String target, {GameLayout? layout}) => Round(
  chart: chart,
  tuning: tuning,
  layout: layout ?? GameLayout(height: 844),
  target: target,
);

/// Holds the reticle over [point] (chart coordinates) until the pig lands.
void landOn(Round round, Pt point) {
  round.flap();
  while (round.phase == RoundPhase.flying) {
    final s = round.placement.toScreen(point);
    // The chart is at full size when it counts.
    round.flight
      ..x = s.x
      ..y = s.y - tuning.flight.reticleOffsetY
      ..vx = 0
      ..vy = 0;
    round.update(1 / 240, 0);
  }
}

void main() {
  test('waits for the first flap', () {
    final round = newRound('rosu')..update(60, 0);
    expect(round.phase, RoundPhase.ready);
    round.flap();
    expect(round.phase, RoundPhase.flying);
  });

  test('the right cut is the best answer, another cut is wrong', () {
    for (final cut in chart.cuts) {
      final right = newRound(cut.id);
      landOn(right, cut.labelAnchor);
      expect(right.landedCut, cut.id);
      expect(right.answer, Answer.best);

      final wrong = newRound(cut.id == 'bara' ? 'rosu' : 'bara');
      landOn(wrong, cut.labelAnchor);
      expect(wrong.answer, Answer.wrong);
    }
  });

  test('landing on no cut is off the chart', () {
    final round = newRound('rosu');
    landOn(round, const Pt(200, 200));
    expect(round.landedCut, isNull);
    expect(round.answer, Answer.offChart);
  });

  test('cuts passed on the way do not count', () {
    final round = newRound('rosu')..flap();
    while (round.progress < 0.9) {
      // Sweeping over ばら, well below the target.
      round.flight
        ..x = 222
        ..y = 323 + 112
        ..vy = 0;
      round.update(1 / 60, 0);
      expect(round.answer, isNull);
      expect(round.landedCut, isNull);
    }
    landOn(round, chart['rosu'].labelAnchor);
    expect(round.answer, Answer.best);
  });

  test('the chart grows from its start size to full size', () {
    final round = newRound('rosu');
    expect(round.placement.approachScale, closeTo(0.72, 1e-9));
    landOn(round, chart['rosu'].labelAnchor);
    expect(round.placement.approachScale, 1);
  });

  test('lock-on runs only during the last two seconds', () {
    final round = newRound('rosu')..flap();
    round.update(9.9, 0);
    expect(round.lockOn, 0);
    round.update(1.1, 0);
    expect(round.lockOn, closeTo(0.5, 0.01));
  });

  test('a very long frame cannot skip the landing', () {
    final round = newRound('rosu')
      ..flap()
      ..update(1000, 0);
    expect(round.phase, RoundPhase.landing);
    round.update(1, 0);
    expect(round.phase, RoundPhase.result);
  });

  group('every point of every cut can be reached', () {
    layouts.forEach((name, layout) {
      test(name, () {
        final bounds = layout.flightBounds;
        final placement = ChartPlacement(
          center: chart.center,
          top: layout.chartTop,
        );
        for (final cut in chart.cuts) {
          for (final corner in cut.polygon) {
            final s = placement.toScreen(corner);
            final y = s.y - tuning.flight.reticleOffsetY;
            expect(s.x, inInclusiveRange(bounds.minX, bounds.maxX));
            expect(y, inInclusiveRange(bounds.minY, bounds.maxY));
          }
        }
      });
    });
  });

  group('one thumb can land on every cut', () {
    layouts.forEach((name, layout) {
      test(name, () {
        for (final cut in chart.cuts) {
          var hits = 0;
          const tries = 20;
          for (var seed = 0; seed < tries; seed++) {
            final round = newRound(cut.id, layout: layout);
            _flyWithOneThumb(round, cut.labelAnchor, Random(seed));
            if (round.answer == Answer.best) hits++;
          }
          printOnFailure('$name ${cut.id}: $hits of $tries');
          // Small cuts are meant to be harder, but never out of reach.
          expect(hits, greaterThanOrEqualTo(tries / 3), reason: cut.id);
        }
      });
    });
  });

  test('the deck asks for every cut once before repeating', () {
    final ids = chart.cuts.map((c) => c.id).toList();
    final deck = CutDeck(ids, random: Random(1));
    for (var lap = 0; lap < 2; lap++) {
      expect({for (var i = 0; i < 8; i++) deck.next()}, ids.toSet());
    }
  });
}

/// A rough player: one thumb that must lift to flap, so it cannot steer for a
/// moment around each tap. It decides ten times a second, with some noise.
/// This checks that the controls make every cut possible, not that they are fun.
void _flyWithOneThumb(Round round, Pt aim, Random random) {
  const frame = 1 / 60;
  final steering = Steering();
  final target = ChartPlacement(
    center: round.chart.center,
    top: round.layout.chartTop,
  ).toScreen(aim);
  var liftedFor = 0.0;
  var untilDecision = 0.0;
  var thumb = 200.0;

  round.flap();
  steering.down(1, thumb);
  while (round.phase == RoundPhase.flying) {
    untilDecision -= frame;
    if (liftedFor > 0) {
      liftedFor -= frame;
      if (liftedFor <= 0) {
        steering.down(1, thumb = 200);
        round.flap();
      }
    } else if (untilDecision <= 0) {
      untilDecision = 0.1;
      final flight = round.flight;
      final left = round.duration * (1 - round.progress);
      // One flap lifts the pig about 60 units, more than most cuts are tall,
      // so for the last second the player times the flaps to finish on it.
      final bool wantsFlap;
      if (left > 1) {
        wantsFlap =
            flight.vy > 0 &&
            flight.reticle.y + flight.vy * 0.08 >
                target.y + 35 + random.nextDouble() * 10;
      } else {
        final ahead = Pt(flight.reticle.y, flight.vy);
        wantsFlap =
            left > 0.1 &&
            _bestMiss(_flapped(_fall(ahead, 0.1)), target.y, left - 0.1) <
                _bestMiss(_fall(ahead, 0.1), target.y, left - 0.1);
      }
      if (wantsFlap) {
        steering.up(1);
        liftedFor = 0.08;
      } else {
        final ahead = flight.x + flight.vx * 0.1;
        final error = target.x - ahead + (random.nextDouble() - 0.5) * 16;
        final wanted = (error * 1.2).clamp(-36.0, 36.0);
        steering
          ..up(1)
          ..down(1, 200)
          ..move(1, thumb = 200 + wanted);
      }
    }
    round.update(frame, steering.value);
  }
}

// A height and a vertical speed, stored as a point.
Pt _flapped(Pt state) => Pt(state.x, tuning.flight.flapVelocity);

Pt _fall(Pt state, double time) {
  final speed = min(
    state.y + tuning.flight.gravity * time,
    tuning.flight.maxFallSpeed,
  );
  return Pt(state.x + (state.y + speed) / 2 * time, speed);
}

/// The closest to [aimY] that any choice of flaps can finish. A flap comes
/// 0.1 seconds after the decision, because the thumb must lift first.
double _bestMiss(Pt state, double aimY, double left) {
  if (left <= 0.1) return (_fall(state, max(left, 0)).x - aimY).abs();
  return min(
    _bestMiss(_fall(state, 0.1), aimY, left - 0.1),
    _bestMiss(_flapped(_fall(state, 0.1)), aimY, left - 0.1),
  );
}
