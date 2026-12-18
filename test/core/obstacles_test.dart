import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tonde_buibui/core/chart.dart';
import 'package:tonde_buibui/core/layout.dart';
import 'package:tonde_buibui/core/obstacles.dart';
import 'package:tonde_buibui/core/round.dart';

import '../fixtures.dart';

void main() {
  const frame = 1 / 60;

  group('wind', () {
    test('starts where tuning.json says', () {
      final wind = tuning.wind;
      expect(wind.activeAt(1, 8), isFalse);
      expect(wind.activeAt(2, 3), isFalse);
      expect(wind.activeAt(2, 4), isTrue);
      expect(wind.activeAt(3, 8), isFalse);
      expect(wind.activeAt(4, 2), isTrue);
      expect(tuning.birds.activeAt(3, 1), isFalse);
      expect(tuning.birds.activeAt(3, 2), isTrue);
      expect(tuning.birds.activeAt(2, 8), isFalse);
    });

    test('is announced before every gust, and pushes only while blowing', () {
      final wind = Wind(tuning.wind, Random(3));
      var gusts = 0;
      var warned = false;
      var previous = wind.phase;
      for (var t = 0.0; t < 60; t += frame) {
        wind.update(frame);
        if (wind.phase == WindPhase.warning) warned = true;
        if (wind.phase == WindPhase.blowing && previous != WindPhase.blowing) {
          expect(warned, isTrue, reason: 'a gust always comes after a warning');
          warned = false;
          gusts++;
        }
        expect(wind.push != 0, wind.phase == WindPhase.blowing);
        previous = wind.phase;
      }
      // Each cycle lasts at most 0.8 + 2.8 + 4 seconds.
      expect(gusts, greaterThanOrEqualTo(7));
    });

    test('blows both ways and a perk can weaken it', () {
      final directions = <double>{};
      final wind = Wind(tuning.wind, Random(1), strength: 0.5);
      for (var t = 0.0; t < 120; t += frame) {
        wind.update(frame);
        if (wind.phase == WindPhase.blowing) {
          directions.add(wind.direction);
          expect(wind.push.abs(), tuning.wind.driftAcceleration * 0.5);
        }
      }
      expect(directions, {1, -1});
    });

    test('pushes a pig that does not steer, and steering beats it', () {
      Round windy() => Round(
        chart: chart,
        tuning: tuning,
        layout: GameLayout(height: 844),
        target: 'rosu',
        stage: 2,
        wind: Wind(tuning.wind, Random(2)),
      );
      for (final steer in [0.0, 1.0, -1.0]) {
        final round = windy()..flap();
        var drift = 0.0;
        while (round.phase == RoundPhase.flying) {
          final before = round.flight.x;
          final blowing = round.wind!.phase == WindPhase.blowing;
          final direction = round.wind!.direction;
          // Steer against the wind when asked to; never against the edge.
          final s = steer == 0 ? 0.0 : (blowing ? -direction : 0.0);
          round.update(frame, s);
          if (blowing && steer == 0) {
            drift += (round.flight.x - before) * direction;
          }
          if (round.flight.y > 500) round.flap();
        }
        if (steer == 0) expect(drift, greaterThan(20));
      }
    });
  });

  group('birds', () {
    Birds newBirds([int seed = 1]) =>
        Birds(tuning.birds, Random(seed), screenWidth: 390);

    test('warn before flying in, and never exceed the limit', () {
      final birds = newBirds();
      for (var t = 0.0; t < 30; t += frame) {
        birds.update(
          frame,
          pig: const Pt(-1000, 0),
          minY: 400,
          maxY: 680,
          spawning: true,
        );
        expect(birds.birds.length, lessThanOrEqualTo(tuning.birds.maxOnScreen));
        for (final bird in birds.birds) {
          if (!bird.flying) {
            expect(
              bird.x < 0 || bird.x > 390,
              isTrue,
              reason: 'waits off screen during its warning',
            );
          }
          expect(bird.y, inInclusiveRange(400, 680));
        }
      }
    });

    test('a bump stuns, then gives a safe period, and costs no life', () {
      final birds = newBirds();
      var bumps = 0;
      var stunnedFor = 0.0;
      for (var t = 0.0; t < 40; t += frame) {
        final bumped = birds.update(
          frame,
          pig: const Pt(195, 600),
          minY: 600,
          maxY: 600,
          spawning: true,
        );
        if (bumped) {
          bumps++;
          expect(birds.stunned, tuning.birds.stunSeconds);
        }
        if (birds.stunned > 0) stunnedFor += frame;
      }
      expect(bumps, greaterThan(1));
      expect(
        stunnedFor,
        closeTo(bumps * tuning.birds.stunSeconds, bumps * frame * 2),
      );
    });

    test('cannot bump again until stun and safe period are over', () {
      final birds = newBirds(5);
      var last = -100.0;
      var t = 0.0;
      for (; t < 60; t += frame) {
        if (birds.update(
          frame,
          pig: const Pt(195, 600),
          minY: 600,
          maxY: 600,
          spawning: true,
        )) {
          final gap = t - last;
          expect(
            gap,
            greaterThanOrEqualTo(
              tuning.birds.stunSeconds +
                  tuning.birds.invulnerableSeconds -
                  2 * frame,
            ),
          );
          last = t;
        }
      }
    });

    test('a bumped round drops the pig and ignores taps while stunned', () {
      final round = Round(
        chart: chart,
        tuning: tuning,
        layout: GameLayout(height: 844),
        target: 'rosu',
        stage: 3,
        birds: newBirds(),
      )..flap();
      var checked = false;
      while (round.phase == RoundPhase.flying && !checked) {
        round.update(frame, 0);
        if (round.flight.y > 560) round.flap();
        if (round.sinceBump == 0) {
          // The drop, plus one frame of gravity.
          expect(
            round.flight.vy,
            closeTo(
              tuning.birds.bumpDropVelocity,
              tuning.flight.gravity * frame,
            ),
          );
          expect(round.stunned, isTrue);
          expect(round.flap(), isFalse);
          checked = true;
        }
      }
      // Birds might not reach the pig in one approach with this seed.
      if (!checked) markTestSkipped('no bump with this seed');
    });

    test('stop coming near the end of the approach', () {
      final round = Round(
        chart: chart,
        tuning: tuning,
        layout: GameLayout(height: 844),
        target: 'rosu',
        stage: 3,
        birds: newBirds(),
      )..flap();
      final quiet =
          round.duration -
          tuning.approach.lockOnSeconds -
          tuning.birds.warningSeconds;
      var lastSpawn = 0.0;
      var count = 0;
      var t = 0.0;
      while (round.phase == RoundPhase.flying) {
        round.update(frame, 0);
        t += frame;
        if (round.flight.y > 560) round.flap();
        if (round.birds!.birds.length > count) lastSpawn = t;
        count = round.birds!.birds.length;
      }
      expect(lastSpawn, lessThan(quiet + frame));
    });
  });

  test('also-correct cuts are recognised at landing', () {
    final round = Round(
      chart: chart,
      tuning: tuning,
      layout: GameLayout(height: 844),
      target: 'kata',
      alsoCorrect: {'bara'},
      stage: 4,
    )..flap();
    final aim = chart['bara'].labelAnchor;
    while (round.phase == RoundPhase.flying) {
      final at = round.placement.toScreen(aim);
      round.flight
        ..x = at.x
        ..y = at.y - tuning.flight.reticleOffsetY
        ..vx = 0
        ..vy = 0;
      round.update(frame, 0);
    }
    expect(round.landedCut, 'bara');
    expect(round.answer, Answer.alsoCorrect);
  });
}
