import 'dart:math';

import 'cuts.dart';
import 'round.dart';

/// One thing a stage asks for: a cut by name (stages 1 and 2), or a question
/// about a trait or a dish (stages 3 and 4).
class Ask {
  const Ask.cut(this.best) : alsoCorrect = const {}, question = null;

  Ask.question(Question this.question)
    : best = question.best,
      alsoCorrect = question.alsoCorrect.toSet();

  /// The cut for full points.
  final String best;

  /// Cuts accepted for fewer points.
  final Set<String> alsoCorrect;
  final Question? question;
}

/// One play of a stage: its questions in random order, and the lives left.
class StageRun {
  StageRun({
    required this.stage,
    required Iterable<Ask> asks,
    required this.lives,
    Random? random,
  }) : asks = List.unmodifiable(List.of(asks)..shuffle(random)),
       startingLives = lives {
    if (this.asks.isEmpty) throw ArgumentError('A stage needs questions.');
  }

  final int stage;

  /// The questions, in the order they come.
  final List<Ask> asks;
  final int startingLives;
  int lives;
  int _index = 0;

  int get total => asks.length;

  /// Counting from 1, as on the counter.
  int get number => min(_index + 1, total);
  Ask get ask => asks[min(_index, total - 1)];

  bool get cleared => _index >= total;
  bool get failed => lives <= 0;
  bool get over => cleared || failed;

  /// A best or also-correct answer moves on. A wrong cut costs a life and
  /// asks the same question again. Missing the chart costs nothing.
  void record(Answer answer) {
    if (over) return;
    switch (answer) {
      case Answer.best || Answer.alsoCorrect:
        _index++;
      case Answer.wrong:
        lives--;
      case Answer.offChart:
        break;
    }
  }
}
