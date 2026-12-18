import 'dart:math';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:tonde_buibui/ui/style.dart';

/// WCAG relative luminance.
double _luminance(Color c) {
  double channel(double v) =>
      v <= 0.03928 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * channel(c.r) + 0.7152 * channel(c.g) + 0.0722 * channel(c.b);
}

double contrast(Color a, Color b) {
  final (x, y) = (_luminance(a), _luminance(b));
  return (max(x, y) + 0.05) / (min(x, y) + 0.05);
}

void main() {
  // Text colour, background, and whether the text is large (24 units and up,
  // or 19 and up in bold), which only needs 3:1.
  final pairs = <String, (Color, Color, bool)>{
    'ink on white': (Palette.ink, Palette.white, false),
    'ink on off-white sheets': (Palette.ink, Palette.offWhite, false),
    'ink on pale green chips': (Palette.ink, Palette.paleGreen, false),
    'ink on green buttons': (Palette.ink, Palette.green, false),
    'ink on the yellow master button': (Palette.ink, Palette.yellow, false),
    'ink on the morning sky': (Palette.ink, Palette.stageSkies[0], false),
    'ink on the sunset sky': (Palette.ink, Palette.stageSkies[1], false),
    'ink on locked outfit cards': (Palette.ink, const Color(0xFFE9E6EE), false),
    'green text on white': (Palette.greenText, Palette.white, false),
    'green text on pale green': (Palette.greenText, Palette.paleGreen, false),
    'muted text on white': (Palette.mutedInk, Palette.white, false),
    'white on ink buttons': (Palette.white, Palette.ink, false),
    'white on the night sky': (Palette.white, Palette.stageSkies[2], false),
    'white on space': (Palette.white, Palette.stageSkies[3], false),
    'white on the cut guide': (Palette.white, Palette.guideGreen, false),
    'hidden cuts in the guide': (
      const Color(0xFFE6ECE8),
      const Color(0xFF3E5B4A),
      false,
    ),
  };
  pairs.forEach((name, pair) {
    test(name, () {
      final (text, background, large) = pair;
      final ratio = contrast(text, background);
      printOnFailure('$name: ${ratio.toStringAsFixed(2)}');
      expect(ratio, greaterThanOrEqualTo(large ? 3 : 4.5));
    });
  });
}
