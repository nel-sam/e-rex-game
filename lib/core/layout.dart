import 'dart:math';

import 'chart.dart';
import 'flight.dart';

/// Positions on the design-size screen. The width is always 390 units; the
/// height follows the phone, so nothing is ever stretched.
class GameLayout {
  GameLayout({
    required double height,
    double topInset = 0,
    this.bigSign = false,
  }) : height = max(height, minHeight),
       // The mockups leave 40 units above the sign. Only larger insets move it.
       hudShift = max(0, topInset - 40);

  static const width = 390.0;

  /// Below this the lowest cut could no longer be reached above the clouds.
  static const minHeight = 585.0;

  final double height;
  final double hudShift;

  /// The taller sign for trait and dish questions moves the chart down.
  final bool bigSign;

  double get chartTop => (bigSign ? 186 : 172) + hudShift;

  /// Lowest position of the pig, where it bobs on the clouds. It leaves room
  /// for the reticle to reach the lowest cut on short screens.
  double get floorY => max(height - 144, chartTop + 340);

  /// Top edge of the front clouds, which cover the pig's feet at the floor.
  double get frontCloudY => max(height - 114, floorY + 30);

  /// The side margins keep the pig on screen while the reticle still reaches
  /// the outermost points of every cut.
  FlightBounds get flightBounds => FlightBounds(
    minX: 64,
    maxX: width - 64,
    minY: chartTop + 145,
    maxY: floorY,
  );

  Pt startPosition(Pt tuned) => Pt(tuned.x, min(tuned.y, height - 204));
}
