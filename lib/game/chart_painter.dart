import 'dart:ui';

import 'package:flame/cache.dart';
import 'package:flutter/painting.dart' show TextPainter, TextSpan, TextStyle;

import '../core/chart.dart';
import '../ui/style.dart';

/// Draws the pig-shaped cloud and its cuts. Used in flight and on the menus.
class ChartPainter {
  ChartPainter({
    required this.chart,
    required this.images,
    required Color shadowColor,
  }) : _shadow = Paint()
         ..filterQuality = FilterQuality.medium
         ..colorFilter = ColorFilter.mode(shadowColor, BlendMode.srcIn);

  /// The solid shadow straight below the cloud.
  static const _shadowOffset = 8.7;
  static const _labelSize = 16.5;
  static const _smallLabelSize = 12.0;
  static const _smallLabels = {'neck', 'hire', 'soto_momo'};

  final CutChart chart;
  final Images images;
  final Paint _shadow;
  final _image = Paint()..filterQuality = FilterQuality.medium;

  late final _paths = {
    for (final cut in chart.cuts)
      cut.id: Path()
        ..addPolygon([for (final p in cut.polygon) Offset(p.x, p.y)], true),
  };
  late final _labels = {
    for (final cut in chart.cuts)
      cut.id: TextPainter(
        text: TextSpan(
          text: cut.labelLines.join('\n'),
          style: TextStyle(
            fontFamily: Fonts.heading,
            fontSize: _smallLabels.contains(cut.id)
                ? _smallLabelSize
                : _labelSize,
            height: 1.16,
            color: Palette.ink,
          ),
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout(),
  };

  /// [highlight] is a cut to show in solid green. [faded] softens the others.
  void paint(
    Canvas canvas,
    ChartPlacement placement, {
    bool labels = true,
    bool faded = false,
    String? highlight,
  }) {
    final corner = placement.toScreen(const Pt(0, 0));
    final area = Rect.fromLTWH(
      chart.image.left,
      chart.image.top,
      chart.image.width,
      chart.image.height,
    );
    canvas.save();
    canvas.translate(corner.x, corner.y);
    canvas.scale(placement.scale);
    final base = images.fromCache('cloud_base.webp');
    _draw(canvas, base, area.translate(0, _shadowOffset), _shadow);
    _draw(canvas, base, area, _image);

    for (final cut in chart.cuts) {
      final color = Color(cut.color);
      canvas.drawPath(
        _paths[cut.id]!,
        Paint()..color = faded ? color.withValues(alpha: 0.35) : color,
      );
      if (labels && !faded) _label(canvas, cut);
    }
    if (highlight != null) {
      final path = _paths[highlight]!;
      canvas.drawPath(path, Paint()..color = Palette.green);
      canvas.drawPath(
        path,
        Paint()
          ..color = Palette.ink
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = 4,
      );
      if (labels) _label(canvas, chart[highlight]);
    }
    _draw(canvas, images.fromCache('cloud_face.webp'), area, _image);
    canvas.restore();
  }

  void _label(Canvas canvas, CutRegion cut) {
    final text = _labels[cut.id]!;
    text.paint(
      canvas,
      Offset(
        cut.labelAnchor.x - text.width / 2,
        cut.labelAnchor.y - text.height / 2,
      ),
    );
  }

  void _draw(Canvas canvas, Image image, Rect target, Paint paint) {
    canvas.drawImageRect(
      image,
      Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
      target,
      paint,
    );
  }
}
