import 'dart:math';

import 'round.dart';

/// One play of a stage: its questions in random order, and the lives left.
class StageRun {
  StageRun({
    required this.stage,
    required Iterable<String> targets,
    required this.lives,
    Random? random,
  }) : targets = List.unmodifiable(List.of(targets)..shuffle(random)),
       startingLives = lives {
    if (this.targets.isEmpty) throw ArgumentError('A stage needs questions.');
  }

  final int stage;

  /// What each question asks for, in the order they come.
  final List<String> targets;
  final int startingLives;
  int lives;
  int _index = 0;

  int get total => targets.length;

  /// Counting from 1, as on the counter.
  int get number => min(_index + 1, total);
  String get target => targets[min(_index, total - 1)];

  bool get cleared => _index >= total;
  bool get failed => lives <= 0;
  bool get over => cleared || failed;

  /// The best answer moves on. A wrong cut costs a life and asks the same
  /// question again. Missing the chart costs nothing.
  void record(Answer answer) {
    if (over) return;
    switch (answer) {
      case Answer.best:
        _index++;
      case Answer.wrong:
        lives--;
      case Answer.offChart:
        break;
    }
  }
}
