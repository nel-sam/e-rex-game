import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tonde_buibui/core/flight.dart';
import 'package:tonde_buibui/core/looks.dart';
import 'package:tonde_buibui/core/obstacles.dart';
import 'package:tonde_buibui/core/progress.dart';
import 'package:tonde_buibui/core/round.dart';

import '../fixtures.dart';

void main() {
  final looks = tuning.looks;
  final rules = tuning.rules;
  Look look(String id) => looks.all.firstWhere((l) => l.id == id);

  group('levels', () {
    test('start at 1 and rise every pointsPerLevel points', () {
      expect(looks.levelFor(0), 1);
      expect(looks.levelFor(rules.pointsPerLevel - 1), 1);
      expect(looks.levelFor(rules.pointsPerLevel), 2);
      expect(looks.levelFor(rules.pointsPerLevel * 4 + 3), 5);
    });

    test('stop at maxLevel', () {
      final top = rules.pointsPerLevel * (rules.maxLevel - 1);
      expect(looks.levelFor(top), rules.maxLevel);
      expect(looks.levelFor(top * 10), rules.maxLevel);
      expect(looks.answersToNextLevel(top), isNull);
      expect(looks.levelProgress(top), 1);
    });

    test('count the best answers still needed for the next level', () {
      expect(looks.answersToNextLevel(0), 5);
      expect(looks.answersToNextLevel(6), 2);
      // An odd number of points left still needs a whole answer.
      expect(looks.answersToNextLevel(7), 2);
      expect(looks.answersToNextLevel(9), 1);
      expect(looks.levelProgress(6), closeTo(0.6, 1e-9));
    });
  });

  group('looks', () {
    test('come from tuning.json in order, the first at level 1', () {
      expect(looks.all.map((l) => l.id), [
        'baby',
        'fluffy',
        'pilot',
        'butterfly',
        'origami',
        'gold',
      ]);
      expect(looks.first.level, 1);
      expect(looks.first.perk.gravity, 1);
      for (final l in looks.all) {
        expect(l.name.ja, isNotEmpty);
        expect(l.name.en, isNotEmpty);
        expect(l.perkText.ja, isNotEmpty);
        expect(l.perkText.en, isNotEmpty);
      }
    });

    test('unlock at their level', () {
      int pointsFor(int level) => (level - 1) * rules.pointsPerLevel;
      for (final l in looks.all) {
        final below = Progress(points: pointsFor(l.level) - 1);
        final at = Progress(points: pointsFor(l.level));
        expect(looks.isUnlocked(l, below), l.level == 1, reason: l.id);
        expect(looks.isUnlocked(l, at), isTrue, reason: l.id);
      }
    });

    test('the golden pig also unlocks when all four stages are done', () {
      final gold = look('gold');
      final progress = Progress(clearedStages: {1, 2, 3});
      expect(looks.isUnlocked(gold, progress), isFalse);
      progress.clearedStages.add(4);
      expect(looks.isUnlocked(gold, progress), isTrue);
      // Finishing every stage unlocks nothing else.
      expect(looks.unlocked(progress).map((l) => l.id), ['baby', 'gold']);
    });

    test('the worn look falls back to the first when not unlocked', () {
      expect(looks.worn(Progress(wearing: 'pilot')).id, 'baby');
      expect(looks.worn(Progress(wearing: 'nonsense')).id, 'baby');
      final progress = Progress(wearing: 'pilot', points: 40);
      expect(looks.worn(progress).id, 'pilot');
    });
  });

  group('perks', () {
    test('multiply the flight values from tuning.json', () {
      final base = tuning.flight;
      final fluffy = look('fluffy').perk.apply(base);
      expect(fluffy.gravity, closeTo(base.gravity * 0.85, 1e-9));
      expect(fluffy.flapVelocity, base.flapVelocity);
      final pilot = look('pilot').perk.apply(base);
      expect(pilot.steerAcceleration, base.steerAcceleration * 1.25);
      expect(pilot.maxSteerSpeed, base.maxSteerSpeed * 1.2);
      expect(pilot.gravity, base.gravity);
      final butterfly = look('butterfly').perk.apply(base);
      expect(butterfly.flapVelocity, base.flapVelocity * 1.15);
      expect(look('origami').perk.windDrift, 0.5);
      for (final id in ['baby', 'gold']) {
        final same = look(id).perk.apply(base);
        expect(same.gravity, base.gravity);
        expect(same.flapVelocity, base.flapVelocity);
        expect(same.steerAcceleration, base.steerAcceleration);
        expect(same.maxSteerSpeed, base.maxSteerSpeed);
        expect(look(id).perk.windDrift, 1);
      }
    });

    Round round(Look look) => Round(
      chart: chart,
      tuning: tuning,
      layout: layouts.values.first,
      target: 'rosu',
      perk: look.perk,
    );

    double heightAfterFlap(Look look) {
      final r = round(look)..flap();
      final startY = r.flight.y;
      var highest = startY;
      for (var i = 0; i < 60; i++) {
        r.flight.advance(1 / 60, 0);
        highest = min(highest, r.flight.y);
      }
      return startY - highest;
    }

    test('only the worn look changes how the pig flies', () {
      final plain = heightAfterFlap(look('baby'));
      expect(heightAfterFlap(look('fluffy')), greaterThan(plain));
      expect(heightAfterFlap(look('butterfly')), greaterThan(plain));
      expect(heightAfterFlap(look('pilot')), closeTo(plain, 1e-6));
    });

    test('aeroplane wings turn faster', () {
      double sideways(Look look) {
        final flight = round(look).flight;
        flight.advance(0.3, 1);
        return flight.vx;
      }

      expect(sideways(look('pilot')), greaterThan(sideways(look('baby'))));
    });

    test('origami wings halve the push of the wind', () {
      Flight pushed(Look look) {
        final wind = Wind(
          tuning.wind,
          Random(4),
          strength: look.perk.windDrift,
        );
        final flight = round(look).flight;
        // Long enough for a gust to be announced and blow.
        for (var i = 0; i < 600; i++) {
          wind.update(1 / 60);
          flight.advance(1 / 60, 0, push: wind.push);
          flight.vy = 0;
        }
        return flight;
      }

      final start = round(look('baby')).flight.x;
      final plain = (pushed(look('baby')).x - start).abs();
      final origami = (pushed(look('origami')).x - start).abs();
      expect(plain, greaterThan(0));
      expect(origami, lessThan(plain * 0.75));
    });
  });
}
