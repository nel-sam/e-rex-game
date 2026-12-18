import 'dart:ui';

import 'package:flame/components.dart';

import '../core/round.dart';
import 'flight_game.dart';

/// The chart the pig flies towards.
class ChartComponent extends Component with HasGameReference<FlightGame> {
  ChartComponent() : super(priority: 10);

  @override
  void render(Canvas canvas) {
    final round = game.round;
    final painter = game.chartPainter;
    if (round.phase != RoundPhase.result) {
      // Names are shown on the chart in stage 1 only.
      painter.paint(
        canvas,
        round.placement,
        labelled: game.stage == 1 ? null : const {},
      );
      return;
    }
    final questions = game.stage >= 3;
    switch (round.answer!) {
      // Mockup 11: the best cut in green, other accepted cuts pale green.
      case Answer.best || Answer.alsoCorrect when questions:
        painter.paint(
          canvas,
          round.placement,
          labelled: {round.target, ...round.alsoCorrect},
          highlight: round.target,
          accepted: round.alsoCorrect,
        );
      // Mockup 05: a faded chart. TagComponent adds the tag in front of
      // the pig.
      case Answer.best || Answer.alsoCorrect:
        painter.paint(canvas, round.placement, labelled: const {}, faded: true);
      // Mockup 07: where the pig landed, and the tag of the right cut.
      case Answer.wrong:
        painter.paint(
          canvas,
          round.placement,
          labelled: {round.landedCut!},
          tag: round.target,
        );
      // The same question comes again, so do not give the answer away.
      case Answer.offChart:
        painter.paint(
          canvas,
          round.placement,
          labelled: game.stage == 1 ? null : const {},
        );
    }
  }
}

/// The found cut's name tag, in front of the pig standing on it (mockup 05).
class TagComponent extends Component with HasGameReference<FlightGame> {
  TagComponent() : super(priority: 35);

  @override
  void render(Canvas canvas) {
    final round = game.round;
    if (round.phase != RoundPhase.result ||
        round.answer != Answer.best ||
        game.stage >= 3) {
      return;
    }
    game.chartPainter.paintTag(canvas, round.placement, round.target);
  }
}
