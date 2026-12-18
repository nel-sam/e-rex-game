import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:tonde_buibui/core/cuts.dart';
import 'package:tonde_buibui/core/round.dart';
import 'package:tonde_buibui/core/stage_run.dart';

import '../fixtures.dart';

void main() {
  final ids = [for (final c in chart.cuts) c.id];

  StageRun newRun({int seed = 1}) => StageRun(
    stage: 1,
    asks: [for (final id in ids) Ask.cut(id)],
    lives: tuning.rules.livesPerStage,
    random: Random(seed),
  );

  test('asks for every cut once, in a random order', () {
    final orders = {
      for (var seed = 0; seed < 5; seed++)
        newRun(seed: seed).asks.map((a) => a.best).join(),
    };
    expect(orders.length, greaterThan(1));

    final run = newRun();
    final asked = <String>[];
    while (!run.cleared) {
      asked.add(run.ask.best);
      expect(run.number, asked.length);
      run.record(Answer.best);
    }
    expect(asked, unorderedEquals(ids));
    expect(run.total, 8);
    expect(run.failed, isFalse);
  });

  test('a wrong cut costs a life and asks the same question again', () {
    final run = newRun();
    final first = run.ask.best;
    run.record(Answer.wrong);
    expect(run.lives, 2);
    expect(run.ask.best, first);
    expect(run.number, 1);
  });

  test('missing the chart costs nothing', () {
    final run = newRun();
    final first = run.ask.best;
    run.record(Answer.offChart);
    expect(run.lives, 3);
    expect(run.ask.best, first);
  });

  test('the stage fails at zero lives and then ignores answers', () {
    final run = newRun()
      ..record(Answer.best)
      ..record(Answer.wrong)
      ..record(Answer.wrong)
      ..record(Answer.wrong);
    expect(run.failed, isTrue);
    expect(run.over, isTrue);
    run.record(Answer.best);
    expect(run.number, 2);
    expect(run.lives, 0);
  });

  test('the last life can still be used to finish', () {
    final run = newRun()
      ..record(Answer.wrong)
      ..record(Answer.wrong);
    for (var i = 0; i < 8; i++) {
      run.record(Answer.best);
    }
    expect(run.cleared, isTrue);
    expect(run.failed, isFalse);
    expect(run.number, 8, reason: 'the counter never passes the total');
  });

  test('an also-correct answer moves on without costing a life', () {
    final run = StageRun(
      stage: 4,
      asks: [
        Ask.question(
          Question.fromJson({
            'id': 'curry',
            'stage': 4,
            'prompt': {'ja': 'カレー', 'en': 'Curry'},
            'best': 'kata',
            'alsoCorrect': ['bara'],
          }),
        ),
      ],
      lives: 3,
    );
    expect(run.ask.alsoCorrect, {'bara'});
    run.record(Answer.alsoCorrect);
    expect(run.cleared, isTrue);
    expect(run.lives, 3);
  });
}
