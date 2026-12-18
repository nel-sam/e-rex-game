import 'dart:ui';

import 'dart:math';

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
    this.language = 'ja',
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

  /// Labels are in English when 'en'.
  final String language;
  final Paint _shadow;
  final _image = Paint()..filterQuality = FilterQuality.medium;

  late final _paths = {
    for (final cut in chart.cuts)
      cut.id: Path()
        ..addPolygon([for (final p in cut.polygon) Offset(p.x, p.y)], true),
  };
  late final _labels = {
    for (final cut in chart.cuts) cut.id: _layoutLabel(cut),
  };

  /// English words are longer, so English labels shrink to fit their cut.
  TextPainter _layoutLabel(CutRegion cut) {
    final base = _smallLabels.contains(cut.id) ? _smallLabelSize : _labelSize;
    TextPainter layout(double size) => TextPainter(
      text: TextSpan(
        text: cut.labelFor(language).join('\n'),
        style: TextStyle(
          fontFamily: Fonts.heading,
          fontSize: size,
          height: 1.16,
          color: Palette.ink,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();
    final text = layout(base);
    if (language != 'en') return text;
    final xs = cut.polygon.map((p) => p.x);
    final room = (xs.reduce(max) - xs.reduce(min)) * 0.86;
    if (text.width <= room) return text;
    return layout(max(_minLabelSize, base * room / text.width));
  }

  static const _minLabelSize = 9.0;

  /// Colour of cuts the player has not found yet, in the cut guide.
  static const unknownColor = Color(0xFFE4E0E6);

  /// [labelled] names the cuts whose names are shown; null shows them all.
  /// [faded] softens every cut. [highlight] fills one cut in solid green.
  /// [tag] puts a green name tag on one cut, as on the result screens.
  /// [known] colours only those cuts and greys out the rest.
  /// [accepted] shows other accepted cuts in pale green, as in mockup 11.
  void paint(
    Canvas canvas,
    ChartPlacement placement, {
    Set<String>? labelled,
    bool faded = false,
    String? highlight,
    String? tag,
    Set<String>? known,
    Set<String> accepted = const {},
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
      final isKnown = known == null || known.contains(cut.id);
      final color = isKnown ? Color(cut.color) : unknownColor;
      canvas.drawPath(
        _paths[cut.id]!,
        Paint()..color = faded ? color.withValues(alpha: 0.35) : color,
      );
      final named = labelled == null || labelled.contains(cut.id);
      if (named && isKnown && cut.id != tag) _label(canvas, cut);
    }
    for (final id in accepted) {
      final path = _paths[id]!;
      canvas.drawPath(path, Paint()..color = Palette.paleGreen);
      canvas.drawPath(path, _acceptedOutline);
      final named = labelled == null || labelled.contains(id);
      if (named && id != tag) _label(canvas, chart[id]);
    }
    if (highlight != null) {
      final path = _paths[highlight]!;
      canvas.drawPath(path, Paint()..color = Palette.green);
      canvas.drawPath(path, _outline);
      final named = labelled == null || labelled.contains(highlight);
      if (named && highlight != tag) _label(canvas, chart[highlight]);
    }
    _draw(canvas, images.fromCache('cloud_face.webp'), area, _image);
    canvas.restore();
    if (tag != null) paintTag(canvas, placement, tag);
  }

  /// The green name tag on one cut. Drawn separately when something, like
  /// the pig standing on it, must go between the chart and the tag.
  void paintTag(Canvas canvas, ChartPlacement placement, String id) {
    final corner = placement.toScreen(const Pt(0, 0));
    canvas.save();
    canvas.translate(corner.x, corner.y);
    canvas.scale(placement.scale);
    _tag(canvas, chart[id]);
    canvas.restore();
  }

  /// The name tag around a cut's label, in chart coordinates.
  Rect tagRect(String id) {
    final cut = chart[id];
    final text = _labels[id]!;
    return Rect.fromCenter(
      center: Offset(cut.labelAnchor.x, cut.labelAnchor.y),
      width: text.width + 24,
      height: text.height + 12,
    );
  }

  void _tag(Canvas canvas, CutRegion cut) {
    final box = RRect.fromRectAndRadius(
      tagRect(cut.id),
      const Radius.circular(9),
    );
    canvas.drawRRect(
      box.shift(const Offset(0, 4)),
      Paint()..color = Palette.ink,
    );
    canvas.drawRRect(box, Paint()..color = Palette.green);
    canvas.drawRRect(box, _outline);
    _label(canvas, cut);
  }

  static final _acceptedOutline = Paint()
    ..color = Palette.green
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = 4;

  static final _outline = Paint()
    ..color = Palette.ink
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = 4;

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
