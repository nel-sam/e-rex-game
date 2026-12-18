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
    this.labelLinesEn,
    required this.labelAnchor,
    required this.polygon,
  });

  factory CutRegion.fromJson(Map<String, dynamic> json) => CutRegion(
    id: json['id'] as String,
    color:
        0xFF000000 |
        int.parse((json['color'] as String).substring(1), radix: 16),
    labelLines: (json['labelLines'] as List).cast<String>(),
    labelLinesEn: (json['labelLinesEn'] as List?)?.cast<String>(),
    labelAnchor: _pt(json['labelAnchor'] as List),
    polygon: [for (final p in json['polygon'] as List) _pt(p as List)],
  );

  final String id;

  /// ARGB value.
  final int color;
  final List<String> labelLines;

  /// The label in English mode. Not in the supplied data: added for this app.
  final List<String>? labelLinesEn;

  List<String> labelFor(String language) =>
      language == 'en' ? labelLinesEn ?? labelLines : labelLines;
  final Pt labelAnchor;
  final List<Pt> polygon;

  double get top => polygon.map((p) => p.y).reduce(min);

  /// How far [p] is from this cut, in chart units: 0 inside it.
  double distanceTo(Pt p) {
    if (contains(p)) return 0;
    var best = double.infinity;
    for (var i = 0, j = polygon.length - 1; i < polygon.length; j = i++) {
      final a = polygon[j], b = polygon[i];
      final ab = b - a;
      final length = ab.x * ab.x + ab.y * ab.y;
      final t = length == 0
          ? 0.0
          : (((p.x - a.x) * ab.x + (p.y - a.y) * ab.y) / length).clamp(
              0.0,
              1.0,
            );
      best = min(best, p.distanceTo(Pt(a.x + ab.x * t, a.y + ab.y * t)));
    }
    return best;
  }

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

  /// The area covered by the cuts, without the cloud around them.
  late final Rectangle<double> cutArea = () {
    final points = cuts.expand((c) => c.polygon);
    final xs = points.map((p) => p.x), ys = points.map((p) => p.y);
    return Rectangle.fromPoints(
      Pt(xs.reduce(min), ys.reduce(min)),
      Pt(xs.reduce(max), ys.reduce(max)),
    );
  }();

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

/// Where the chart sits on the design-size screen: [focus] (chart coordinates)
/// is drawn at [at] (screen coordinates), at [scale].
class ChartPlacement {
  const ChartPlacement({
    required this.focus,
    required this.at,
    required this.scale,
  });

  /// The full size in the mockups: (x, y) sits at (8 + 0.984x, top + 0.984y).
  ChartPlacement.mockup({required double top})
    : this(focus: const Pt(0, 0), at: Pt(8, top), scale: mockupScale);

  static const mockupScale = 0.984;

  final Pt focus;
  final Pt at;
  final double scale;

  Pt toScreen(Pt p) =>
      Pt(at.x + scale * (p.x - focus.x), at.y + scale * (p.y - focus.y));

  Pt toChart(Pt s) =>
      Pt((s.x - at.x) / scale + focus.x, (s.y - at.y) / scale + focus.y);

  /// Moves smoothly from this placement (0) to [other] (1).
  ChartPlacement towards(ChartPlacement other, double t) {
    double mix(double a, double b) => a + (b - a) * t;
    final from = toScreen(other.focus);
    return ChartPlacement(
      focus: other.focus,
      at: Pt(mix(from.x, other.at.x), mix(from.y, other.at.y)),
      scale: mix(scale, other.scale),
    );
  }

  ChartPlacement shifted(double dx) =>
      ChartPlacement(focus: focus, at: Pt(at.x + dx, at.y), scale: scale);
}
