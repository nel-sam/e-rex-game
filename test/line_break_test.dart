import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tonde_buibui/ui/style.dart';

import 'fixtures.dart';

/// Japanese text breaks where the data puts line breaks. A line too long for
/// its box would also wrap by itself, wherever it runs out of room, which can
/// split a word. The layout is always 390 units wide, so widths are fixed.
void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await (FontLoader(
      'ZenMaruGothic',
    )..addFont(rootBundle.load('assets/fonts/ZenMaruGothic-Bold.ttf'))).load();
  });

  /// The result sheet's text box: 390 less 30 on each side.
  const sheet = 330.0;

  double width(String line, double size) {
    final painter = TextPainter(
      text: TextSpan(text: line, style: bodyStyle(size)),
      textDirection: TextDirection.ltr,
    )..layout();
    return painter.width;
  }

  final cuts = (readJson('assets/data/cuts.json')['cuts'] as List)
      .cast<Map<String, dynamic>>();

  test('every line of every Japanese description fits the result sheet', () {
    for (final cut in cuts) {
      final name = (cut['name'] as Map)['ja'] as String;
      final lines = ((cut['description'] as Map)['ja'] as String).split('\n');
      for (final line in lines) {
        expect(width(line, 16.5), lessThanOrEqualTo(sheet), reason: line);
      }
      // After a wrong answer the first line follows 「<cut>は、」.
      final first = '$nameは、${lines.first}';
      expect(width(first, 16), lessThanOrEqualTo(sheet), reason: first);
    }
  });
}
