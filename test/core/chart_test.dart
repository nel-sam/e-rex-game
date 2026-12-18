import 'package:flutter_test/flutter_test.dart';
import 'package:tonde_buibui/core/chart.dart';

import '../fixtures.dart';

void main() {
  group('hit testing', () {
    // Two points well inside each cut, one of them near an edge.
    const inside = {
      'neck': [Pt(110, 104), Pt(127, 64)],
      'kata_rosu': [Pt(159, 84), Pt(137, 101)],
      'kata': [Pt(150, 146), Pt(120, 215)],
      'rosu': [Pt(227, 74), Pt(190, 86)],
      'hire': [Pt(234, 107), Pt(211, 117)],
      'bara': [Pt(218, 154), Pt(195, 97)],
      'momo': [Pt(281, 164), Pt(290, 215)],
      'soto_momo': [Pt(301, 102), Pt(277, 64)],
    };

    for (final cut in inside.entries) {
      test('finds ${cut.key}', () {
        for (final p in cut.value) {
          expect(chart.cutAt(p), cut.key, reason: '$p');
        }
      });
    }

    test('covers all eight cuts', () {
      expect(chart.cuts.map((c) => c.id).toSet(), inside.keys.toSet());
    });

    test('finds nothing in the white lines between cuts', () {
      const gaps = {
        'neck and kata_rosu': Pt(132, 80),
        'kata_rosu and kata': Pt(158, 106),
        'kata_rosu and rosu': Pt(185, 75),
        'rosu and hire': Pt(230, 92),
        'hire and bara': Pt(230, 122),
        'kata and bara': Pt(183, 140),
        'bara and momo': Pt(258.5, 150),
        'momo and soto_momo': Pt(288, 112),
      };
      for (final gap in gaps.entries) {
        expect(chart.cutAt(gap.value), isNull, reason: gap.key);
      }
    });

    test('finds nothing on the face, the tail or the sky', () {
      for (final p in const [
        Pt(38, 120),
        Pt(360, 80),
        Pt(0, 0),
        Pt(200, 250),
      ]) {
        expect(chart.cutAt(p), isNull, reason: '$p');
      }
    });
  });

  group('placement', () {
    test('matches the mockups at full size', () {
      final p = ChartPlacement.mockup(top: 172);
      final s = p.toScreen(const Pt(100, 100));
      expect(s.x, closeTo(8 + 98.4, 1e-9));
      expect(s.y, closeTo(172 + 98.4, 1e-9));
    });

    test('converts back and forth at every approach size', () {
      for (final scale in [0.7, 1.0, 1.4]) {
        final p = ChartPlacement(
          focus: chart.center,
          at: const Pt(195, 320),
          scale: scale,
        );
        final back = p.toChart(p.toScreen(const Pt(281, 164)));
        expect(back.x, closeTo(281, 1e-9));
        expect(back.y, closeTo(164, 1e-9));
      }
    });
  });

  test('distance to a cut is 0 inside and grows outside', () {
    final rosu = chart['rosu'];
    expect(rosu.distanceTo(rosu.labelAnchor), 0);
    final top = rosu.polygon.reduce((a, b) => a.y < b.y ? a : b);
    expect(rosu.distanceTo(Pt(top.x, top.y - 10)), closeTo(10, 1e-6));
  });
}
