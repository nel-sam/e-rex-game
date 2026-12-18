import 'dart:math';

import 'package:flutter/widgets.dart';

import '../content.dart';
import '../core/chart.dart';
import '../game/chart_painter.dart';
import '../game/pig_painter.dart';
import '../game/sky.dart';
import 'style.dart';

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
  const SteerArrows({super.key, this.color = Palette.white});

  final Color color;

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size(double.infinity, 44),
    painter: Illustration(_paint),
  );

  void _paint(Canvas canvas, Size size) {
    final arrow = Path()
      ..moveTo(49, 22)
      ..lineTo(8, 22)
      ..moveTo(25, 6)
      ..lineTo(8, 22)
      ..lineTo(25, 38);
    Paint stroke(Color color, double width) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = width;
    for (final mirrored in const [false, true]) {
      canvas.save();
      if (mirrored) {
        canvas.translate(size.width, 0);
        canvas.scale(-1, 1);
      }
      canvas.drawPath(arrow, stroke(Palette.ink, 14));
      canvas.drawPath(arrow, stroke(color, 7));
      canvas.restore();
    }
  }
}
