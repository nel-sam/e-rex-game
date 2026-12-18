import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tonde_buibui/core/chart.dart';
import 'package:tonde_buibui/core/layout.dart';
import 'package:tonde_buibui/core/obstacles.dart';
import 'package:tonde_buibui/core/round.dart';
import 'package:tonde_buibui/core/steering.dart';
import 'package:tonde_buibui/core/tuning.dart';

import '../fixtures.dart';

Round newRound(String target, {GameLayout? layout, Tuning? tuned}) => Round(
  chart: chart,
  tuning: tuned ?? tuning,
  layout: layout ?? GameLayout(height: 844),
  target: target,
);

/// Holds the reticle over [point] (chart coordinates) until the pig lands.
void landOn(Round round, Pt point) {
  round.flap();
  while (round.phase == RoundPhase.flying) {
    // The chart pans with the pig, so close in on the point step by step.
    for (var i = 0; i < 12; i++) {
      round.flight.x = round.placement.toScreen(point).x;
    }
    round.flight
      ..y = round.placement.toScreen(point).y - tuning.flight.reticleOffsetY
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

  test('the chart grows past the mockup size, then holds still to aim', () {
    final round = newRound('rosu');
    const full = ChartPlacement.mockupScale;
    expect(round.placement.scale, closeTo(0.72 * full, 1e-9));
    round
      ..flap()
      ..update(10, 0);
    final largest = tuning.approach.endScale * full;
    expect(round.placement.scale, closeTo(largest, 1e-9));
    round.update(1, 0);
    expect(round.placement.scale, closeTo(largest, 1e-9));
    round
      ..update(1, 0)
      ..update(1, 0);
    expect(round.phase, RoundPhase.result);
    expect(round.placement.scale, full);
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

  /// tuning.json with the largest chart size replaced.
  Tuning withEndScale(double scale) {
    final json = readJson('assets/data/tuning.json');
    (json['approach'] as Map<String, dynamic>)['chartEndScale'] = scale;
    return Tuning.fromJson(json);
  }

  // The chart pans further against the pig when it is too wide, so any size
  // in tuning.json keeps every cut in reach.
  for (final endScale in [tuning.approach.endScale, 3.0]) {
    group('every point of every cut can be reached at size $endScale', () {
      final tuned = withEndScale(endScale);
      layouts.forEach((name, layout) {
        test(name, () {
          final bounds = layout.flightBounds;
          final round = newRound('rosu', layout: layout, tuned: tuned)
            ..flap()
            ..update(11, 0);
          expect(
            round.placement.scale,
            greaterThan(1.1 * ChartPlacement.mockupScale),
          );
          Pt reach(double x, double y) {
            round.flight
              ..x = x
              ..y = y;
            return round.placement.toChart(round.flight.reticle);
          }

          final first = reach(bounds.minX, bounds.minY);
          final last = reach(bounds.maxX, bounds.maxY);
          final cuts = chart.cutArea;
          expect(first.x, lessThanOrEqualTo(cuts.left));
          expect(first.y, lessThanOrEqualTo(cuts.top));
          expect(last.x, greaterThanOrEqualTo(cuts.right));
          expect(last.y, greaterThanOrEqualTo(cuts.bottom));
        });
      });
    });
  }

  test('a small chart keeps the tuned pan', () {
    final round = newRound('rosu', tuned: withEndScale(1))
      ..flap()
      ..update(11, 0);
    final middle = round.placement.toScreen(chart.center).x;
    round.flight.x -= 40;
    final moved = round.placement.toScreen(chart.center).x;
    expect(moved - middle, closeTo(40 * tuning.approach.pan, 1e-9));
  });

  group('landing close to the target counts as on it', () {
    final margin = tuning.rules.targetMargin;
    // ヒレ: just outside its left edge, in ばら or between cuts.
    final hire = chart['hire'];
    final left = hire.polygon.reduce((a, b) => a.x < b.x ? a : b);

    test('within the margin', () {
      final near = Pt(left.x - margin * 0.6, left.y);
      expect(chart.cutAt(near), isNot('hire'));
      expect(hire.distanceTo(near), lessThanOrEqualTo(margin));
      final round = newRound('hire');
      landOn(round, near);
      expect(round.answer, Answer.best);
      expect(round.landedCut, 'hire');
    });

    test('but not further away', () {
      final far = Pt(left.x - margin * 2, left.y);
      final round = newRound('hire');
      landOn(round, far);
      expect(round.answer, isNot(Answer.best));
      expect(round.landedCut, chart.cutAt(far));
    });

    test('and only for the target', () {
      final near = Pt(left.x - margin * 0.6, left.y);
      final round = newRound('rosu');
      landOn(round, near);
      expect(round.landedCut, chart.cutAt(near));
    });
  });

  test('one thumb sliding can still land on every cut in the wind', () {
    for (final cut in chart.cuts) {
      var hits = 0;
      const tries = 20;
      for (var seed = 0; seed < tries; seed++) {
        final round = Round(
          chart: chart,
          tuning: tuning,
          layout: GameLayout(height: 640 * 390 / 360),
          target: cut.id,
          stage: 2,
          wind: Wind(tuning.wind, Random(seed + 100)),
        );
        _flyWithOneThumb(round, cut.labelAnchor, Random(seed), slides: true);
        if (round.answer == Answer.best) hits++;
      }
      printOnFailure('wind ${cut.id}: $hits of $tries');
      expect(hits, greaterThanOrEqualTo(tries / 2), reason: cut.id);
    }
  });

  for (final slides in [true, false]) {
    final how = slides ? 'sliding' : 'only tapping';
    group('one thumb can land on every cut by $how', () {
      layouts.forEach((name, layout) {
        test(name, () {
          for (final cut in chart.cuts) {
            var hits = 0;
            const tries = 20;
            for (var seed = 0; seed < tries; seed++) {
              final round = newRound(cut.id, layout: layout);
              _flyWithOneThumb(
                round,
                cut.labelAnchor,
                Random(seed),
                slides: slides,
              );
              if (round.answer == Answer.best) hits++;
            }
            printOnFailure('$name ${cut.id}: $hits of $tries');
            // Small cuts are meant to be harder, but never out of reach.
            expect(hits, greaterThanOrEqualTo(tries / 2), reason: cut.id);
          }
        });
      });
    });
  }
}

/// A rough player: one thumb that must lift to flap, so it cannot steer for a
/// moment around each tap. It decides ten times a second, with some noise.
/// This checks that the controls make every cut possible, not that they are fun.
void _flyWithOneThumb(
  Round round,
  Pt aim,
  Random random, {
  required bool slides,
}) {
  const frame = 1 / 60;
  final steering = Steering();
  var liftedFor = 0.0;
  var untilDecision = 0.0;
  var thumb = 200.0;

  round.flap();
  steering.down(1, thumb);
  while (round.phase == RoundPhase.flying) {
    final target = round.placement.toScreen(aim);
    untilDecision -= frame;
    if (liftedFor > 0) {
      liftedFor -= frame;
      if (liftedFor <= 0) {
        steering.down(1, thumb = 200);
        final error =
            target.x - round.flight.x + (random.nextDouble() - 0.5) * 16;
        round.flap(
          tapX: slides
              ? null
              : round.flight.x + error / tuning.flight.tapShiftRatio,
        );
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
      } else if (slides) {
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
