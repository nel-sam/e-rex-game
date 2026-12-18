import 'dart:ui';

import 'package:flame/components.dart';

import '../core/round.dart';
import 'chart_painter.dart';
import 'flight_game.dart';

/// The chart the pig flies towards.
class ChartComponent extends Component with HasGameReference<FlightGame> {
  ChartComponent() : super(priority: 10);

  late final _painter = ChartPainter(
    chart: game.content.chart,
    images: game.content.images,
    shadowColor: game.sky.chartShadow,
  );

  @override
  void render(Canvas canvas) {
    final round = game.round;
    final showResult = round.phase == RoundPhase.result;
    // After missing the chart the same question comes again, so do not give
    // the answer away.
    final showTarget = showResult && round.answer != Answer.offChart;
    _painter.paint(
      canvas,
      round.placement,
      faded: showResult && round.answer == Answer.best,
      highlight: showTarget ? round.target : null,
    );
  }
}
