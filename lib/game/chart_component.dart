import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flutter/painting.dart' show TextPainter, TextSpan, TextStyle;

import '../core/chart.dart';
import '../core/round.dart';
import '../ui/style.dart';
import 'flight_game.dart';

/// The pig-shaped cloud with its cuts.
class ChartComponent extends Component with HasGameReference<FlightGame> {
  ChartComponent() : super(priority: 10);

  /// The solid shadow straight below the cloud.
  static const _shadowOffset = 8.7;
  static const _labelSize = 16.5;
  static const _smallLabelSize = 12.0;
  static const _smallLabels = {'neck', 'hire', 'soto_momo'};

  final _paths = <String, Path>{};
  final _labels = <String, TextPainter>{};
  final _image = Paint()..filterQuality = FilterQuality.medium;
  late final _shadow = Paint()
    ..filterQuality = FilterQuality.medium
    ..colorFilter = ColorFilter.mode(game.sky.chartShadow, BlendMode.srcIn);

  @override
  void onLoad() {
    for (final cut in game.content.chart.cuts) {
      _paths[cut.id] = Path()
        ..addPolygon([for (final p in cut.polygon) Offset(p.x, p.y)], true);
      _labels[cut.id] = TextPainter(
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
      )..layout();
    }
  }

  @override
  void render(Canvas canvas) {
    final round = game.round;
    final chart = game.content.chart;
    final placement = round.placement;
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
    final base = game.content.images.fromCache('cloud_base.webp');
    _draw(canvas, base, area.translate(0, _shadowOffset), _shadow);
    _draw(canvas, base, area, _image);

    final showResult = round.phase == RoundPhase.result;
    final correct = showResult && round.answer == Answer.best;
    for (final cut in chart.cuts) {
      final color = Color(cut.color);
      canvas.drawPath(
        _paths[cut.id]!,
        Paint()..color = correct ? color.withValues(alpha: 0.35) : color,
      );
      if (!correct) _label(canvas, cut);
    }
    // After missing the chart the same question comes again, so do not give
    // the answer away.
    if (showResult && round.answer != Answer.offChart) {
      final target = chart[round.target];
      final path = _paths[target.id]!;
      canvas.drawPath(path, Paint()..color = Palette.green);
      canvas.drawPath(
        path,
        Paint()
          ..color = Palette.ink
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = 4,
      );
      _label(canvas, target);
    }
    _draw(
      canvas,
      game.content.images.fromCache('cloud_face.webp'),
      area,
      _image,
    );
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
