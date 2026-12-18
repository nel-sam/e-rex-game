import 'dart:math';

import 'package:flutter/widgets.dart';

import '../content.dart';
import '../core/chart.dart';
import '../game/chart_painter.dart';
import '../game/pig_painter.dart';
import '../game/sky.dart';

/// Draws in design units for the still pictures on the menu screens.
class Illustration extends CustomPainter {
  const Illustration(this.draw, {super.repaint});

  final void Function(Canvas canvas, Size size) draw;

  @override
  void paint(Canvas canvas, Size size) => draw(canvas, size);

  @override
  bool shouldRepaint(Illustration oldDelegate) => true;
}

/// Draws ブイちゃん in [look] with the middle of the body at [at]. The
/// look's images must be loaded.
void drawPig(
  Canvas canvas,
  GameContent content,
  PigView view, {
  required Offset at,
  required double scale,
  double tiltDegrees = 0,
  double wingAngle = 0,
  bool oops = false,
  String look = 'baby',
  bool darkBackground = false,
}) {
  final body = view == PigView.back
      ? '${look}_back.webp'
      : oops
      ? '${look}_front_oops.webp'
      : '${look}_front_happy.webp';
  canvas.save();
  canvas.translate(at.dx, at.dy);
  canvas.rotate(tiltDegrees * pi / 180);
  canvas.scale(scale);
  canvas.translate(-PigPainter.origin.dx, -PigPainter.origin.dy);
  PigPainter(
    body: content.images.fromCache(body),
    wing: content.images.fromCache('${look}_wing.webp'),
    view: view,
  ).paint(
    canvas,
    wingAngle: wingAngle,
    halo: PigPainter.haloFor(look, darkBackground: darkBackground),
  );
  canvas.restore();
}

/// Draws the chart without names. [at] is where chart point (0, 0) goes.
void drawChart(
  Canvas canvas,
  GameContent content, {
  required Offset at,
  required double scale,
  String? highlight,
}) =>
    ChartPainter(
      chart: content.chart,
      images: content.images,
      shadowColor: SkyTheme.morning.chartShadow,
    ).paint(
      canvas,
      ChartPlacement(focus: const Pt(0, 0), at: Pt(at.dx, at.dy), scale: scale),
      labelled: const {},
      highlight: highlight,
    );

/// Outlined arrows pointing out to the left and right edges.
class SteerArrows extends StatelessWidget {
  const SteerArrows({
    super.key,
    required this.content,
    this.art = 'steer_arrow_white.webp',
  });

  /// The yellow arrows on the how-to-play page.
  static const yellow = 'steer_arrow_yellow.webp';

  final GameContent content;

  /// The arrow pointing right. The left one is its mirror image.
  final String art;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size(double.infinity, 44),
    painter: Illustration(_paint),
  );

  void _paint(Canvas canvas, Size size) {
    if (!content.images.containsKey(art)) return;
    final image = content.images.fromCache(art);
    final source =
        Offset.zero & Size(image.width.toDouble(), image.height.toDouble());
    final paint = Paint()..filterQuality = FilterQuality.medium;
    // The drawing is 60 x 60, its arrow running from x 8 to 50.
    final y = size.height / 2 - 30;
    canvas.drawImageRect(
      image,
      source,
      Rect.fromLTWH(size.width - 58, y, 60, 60),
      paint,
    );
    canvas.save();
    canvas.translate(size.width, 0);
    canvas.scale(-1, 1);
    canvas.drawImageRect(
      image,
      source,
      Rect.fromLTWH(size.width - 58, y, 60, 60),
      paint,
    );
    canvas.restore();
  }
}
