import 'dart:math';

/// A point in chart, screen or design coordinates, in plain Dart.
typedef Pt = Point<double>;

Pt _pt(List<dynamic> json) =>
    Pt((json[0] as num).toDouble(), (json[1] as num).toDouble());

/// One cut on the cloud chart.
class CutRegion {
  CutRegion({
    required this.id,
    required this.color,
    required this.labelLines,
    required this.labelAnchor,
    required this.polygon,
  });

  factory CutRegion.fromJson(Map<String, dynamic> json) => CutRegion(
    id: json['id'] as String,
    color:
        0xFF000000 |
        int.parse((json['color'] as String).substring(1), radix: 16),
    labelLines: (json['labelLines'] as List).cast<String>(),
    labelAnchor: _pt(json['labelAnchor'] as List),
    polygon: [for (final p in json['polygon'] as List) _pt(p as List)],
  );

  final String id;

  /// ARGB value.
  final int color;
  final List<String> labelLines;
  final Pt labelAnchor;
  final List<Pt> polygon;

  double get top => polygon.map((p) => p.y).reduce(min);

  /// Even-odd ray test in chart coordinates.
  bool contains(Pt p) {
    var inside = false;
    for (var i = 0, j = polygon.length - 1; i < polygon.length; j = i++) {
      final a = polygon[i], b = polygon[j];
      if ((a.y > p.y) != (b.y > p.y) &&
          p.x < (b.x - a.x) * (p.y - a.y) / (b.y - a.y) + a.x) {
        inside = !inside;
      }
    }
    return inside;
  }
}

/// The chart: its image area and the cut polygons, in chart coordinates.
class CutChart {
  CutChart({required this.image, required this.cuts});

  factory CutChart.fromJson(Map<String, dynamic> json) {
    final space = json['coordinateSpace'] as Map<String, dynamic>;
    double n(String key) => (space[key] as num).toDouble();
    return CutChart(
      image: Rectangle(n('x'), n('y'), n('width'), n('height')),
      cuts: [
        for (final c in json['cuts'] as List)
          CutRegion.fromJson(c as Map<String, dynamic>),
      ],
    );
  }

  final Rectangle<double> image;
  final List<CutRegion> cuts;

  Pt get center =>
      Pt(image.left + image.width / 2, image.top + image.height / 2);

  CutRegion operator [](String id) => cuts.firstWhere((c) => c.id == id);

  /// The cut under [p] (chart coordinates), or null between or outside cuts.
  /// Later cuts are drawn on top, so they win.
  String? cutAt(Pt p) {
    for (final cut in cuts.reversed) {
      if (cut.contains(p)) return cut.id;
    }
    return null;
  }
}

/// Where the chart sits on the design-size screen.
///
/// At full size a chart point (x, y) sits at (left + 0.984x, top + 0.984y).
/// While approaching, the chart is scaled around its own centre.
class ChartPlacement {
  const ChartPlacement({
    required this.center,
    required this.top,
    this.left = 8,
    this.approachScale = 1,
  });

  static const fullScale = 0.984;

  /// Centre of the chart in chart coordinates.
  final Pt center;
  final double left;
  final double top;
  final double approachScale;

  double get scale => fullScale * approachScale;

  Pt toScreen(Pt p) => Pt(
    left + fullScale * center.x + scale * (p.x - center.x),
    top + fullScale * center.y + scale * (p.y - center.y),
  );

  Pt toChart(Pt s) => Pt(
    (s.x - left - fullScale * center.x) / scale + center.x,
    (s.y - top - fullScale * center.y) / scale + center.y,
  );
}
