import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:tonde_buibui/core/progress.dart';
import 'package:tonde_buibui/core/round.dart';

import '../fixtures.dart';

void main() {
  final rules = tuning.rules;

  test('a new player starts at stage 1 with nothing found', () {
    final progress = Progress();
    expect(progress.isUnlocked(1), isTrue);
    expect(progress.isUnlocked(2), isFalse);
    expect(progress.currentStage, 1);
    expect(progress.foundCuts, isEmpty);
    expect(progress.points, 0);
    expect(progress.knowsHowTo, isFalse);
  });

  test('finishing a stage opens the next one', () {
    final progress = Progress()..clearedStages.add(1);
    expect(progress.isUnlocked(2), isTrue);
    expect(progress.isUnlocked(3), isFalse);
    expect(progress.currentStage, 2);
    progress.clearedStages.addAll([2, 3, 4]);
    expect(progress.currentStage, isNull);
  });

  test('a best answer scores and adds the cut to the guide only once', () {
    final progress = Progress();
    expect(progress.record(Answer.best, 'rosu', rules), isTrue);
    expect(progress.record(Answer.best, 'rosu', rules), isFalse);
    expect(progress.foundCuts, {'rosu'});
    expect(progress.points, 2 * rules.pointsBest);
  });

  test('an also-correct answer scores less and finds nothing', () {
    final progress = Progress();
    expect(progress.record(Answer.alsoCorrect, 'bara', rules), isFalse);
    expect(progress.points, rules.pointsAlsoCorrect);
    expect(rules.pointsAlsoCorrect, lessThan(rules.pointsBest));
    expect(progress.foundCuts, isEmpty);
  });

  test('wrong answers and misses neither score nor find', () {
    final progress = Progress();
    expect(progress.record(Answer.wrong, 'rosu', rules), isFalse);
    expect(progress.record(Answer.offChart, 'rosu', rules), isFalse);
    expect(progress.foundCuts, isEmpty);
    expect(progress.points, 0);
  });

  test('saves and loads every field', () {
    final saved = Progress(
      knowsHowTo: true,
      clearedStages: {1, 2},
      foundCuts: {'rosu', 'hire'},
      points: 14,
      seenHints: {'wind'},
      wearing: 'pilot',
      masterShown: true,
      language: 'en',
      muted: true,
      furigana: false,
    );
    final text = jsonEncode(saved.toJson());
    expect(jsonDecode(text)['version'], Progress.version);
    final loaded = Progress.fromJson(jsonDecode(text));
    expect(loaded.knowsHowTo, isTrue);
    expect(loaded.clearedStages, {1, 2});
    expect(loaded.foundCuts, {'hire', 'rosu'});
    expect(loaded.points, 14);
    expect(loaded.seenHints, {'wind'});
    expect(loaded.wearing, 'pilot');
    expect(loaded.masterShown, isTrue);
    expect(loaded.language, 'en');
    expect(loaded.muted, isTrue);
    expect(loaded.furigana, isFalse);
  });

  test('keeps a phase 1 save as it was, with furigana on', () {
    // Exactly as the phase 1 game (milestone 5) saved it.
    const saved =
        '{"version":1,"knowsHowTo":true,"clearedStages":[1,2,3,4],'
        '"foundCuts":["bara","hire","kata","kata_rosu","momo","neck","rosu",'
        '"soto_momo"],"points":212,"seenHints":["birds","wind"],'
        '"wearing":"gold","masterShown":true,"language":"en","muted":true}';
    final progress = Progress.fromJson(jsonDecode(saved));
    expect(progress.knowsHowTo, isTrue);
    expect(progress.clearedStages, {1, 2, 3, 4});
    expect(progress.foundCuts, hasLength(8));
    expect(progress.points, 212);
    expect(progress.seenHints, {'birds', 'wind'});
    expect(progress.wearing, 'gold');
    expect(progress.masterShown, isTrue);
    expect(progress.language, 'en');
    expect(progress.muted, isTrue);
    expect(progress.furigana, isTrue, reason: 'new setting, on by default');
    // Saved again, it keeps everything and adds the setting.
    final again = progress.toJson();
    final before = jsonDecode(saved) as Map<String, dynamic>;
    for (final key in before.keys) {
      expect(again[key], before[key], reason: key);
    }
    expect(again['furigana'], isTrue);
  });

  test('upgrades a save from before outfits', () {
    // As saved by milestones 2 and 3.
    final progress = Progress.fromJson({
      'version': 1,
      'knowsHowTo': true,
      'clearedStages': [1],
      'foundCuts': ['rosu'],
      'points': 12,
      'seenHints': <String>[],
    });
    expect(progress.points, 12);
    expect(progress.wearing, 'baby');
    expect(progress.masterShown, isFalse);
  });

  test(
    'the master screen is due once every stage is done and every cut found',
    () {
      final progress = Progress(
        clearedStages: {1, 2, 3},
        foundCuts: {'a', 'b'},
      );
      expect(progress.allStagesCleared, isFalse);
      expect(progress.isMaster(2), isFalse);
      progress.clearedStages.add(4);
      expect(progress.allStagesCleared, isTrue);
      expect(progress.isMaster(2), isTrue);
      expect(progress.isMaster(3), isFalse);
    },
  );

  test('damaged or unversioned data gives a fresh start', () {
    for (final json in [
      null,
      'nonsense',
      [1, 2],
      <String, dynamic>{},
      {'points': 40},
      {'version': '1', 'points': 40},
      {'version': 0, 'points': 40},
    ]) {
      final progress = Progress.fromJson(json);
      expect(progress.points, 0, reason: '$json');
      expect(progress.foundCuts, isEmpty);
    }
  });

  test('reads what it can from a damaged version 1 save', () {
    final progress = Progress.fromJson({
      'version': 1,
      'knowsHowTo': 'yes',
      'clearedStages': [1, 'two', null],
      'foundCuts': 'rosu',
      'points': -5,
      'wearing': 7,
      'masterShown': 'yes',
      'language': 'fr',
      'muted': 1,
    });
    expect(progress.language, isNull);
    expect(progress.muted, isFalse);
    expect(progress.wearing, 'baby');
    expect(progress.masterShown, isFalse);
    expect(progress.knowsHowTo, isFalse);
    expect(progress.clearedStages, {1});
    expect(progress.foundCuts, isEmpty);
    expect(progress.points, 0);
  });

  test('keeps the known fields of a save from a newer version', () {
    final progress = Progress.fromJson({
      'version': Progress.version + 1,
      'clearedStages': [1],
      'foundCuts': ['bara'],
      'points': 6,
      'somethingNew': true,
    });
    expect(progress.clearedStages, {1});
    expect(progress.foundCuts, {'bara'});
    expect(progress.points, 6);
  });
}
