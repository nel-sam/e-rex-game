import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tonde_buibui/core/furigana.dart';
import 'package:tonde_buibui/ui/furigana_text.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await (FontLoader('ZenMaruGothic')..addFont(
          rootBundle.load('assets/fonts/ZenMaruGothic-Bold.ttf'),
        ))
        .load();
  });

  const style = TextStyle(fontFamily: 'ZenMaruGothic', fontSize: 20);

  Future<void> show(WidgetTester tester, String text, Readings? readings) =>
      tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: Furigana(
              readings: readings,
              child: FuriganaText(text, style: style),
            ),
          ),
        ),
      );

  testWidgets('a long reading never moves the kanji apart', (tester) async {
    await show(tester, '部位はどこ', null);
    final plain = tester.getSize(find.byType(FuriganaText)).width;
    await show(
      tester,
      '部位はどこ',
      Readings(['｜部位《ぶいぶいぶいぶいぶい》はどこ']),
    );
    final word = find.text('部位');
    expect(word, findsOneWidget, reason: 'the annotated word stays whole');
    // The line is as wide as without readings: the reading overhangs.
    expect(tester.getSize(find.byType(FuriganaText)).width, plain);
  });

  testWidgets('readings add room above, and none when off', (tester) async {
    await show(tester, '部位', null);
    final plain = tester.getSize(find.byType(FuriganaText)).height;
    await show(tester, '部位', Readings(['｜部位《ぶい》']));
    final withReading = tester.getSize(find.byType(FuriganaText)).height;
    expect(withReading, greaterThanOrEqualTo(plain + style.fontSize! / 2 - 4));
    await show(tester, '部位', null);
    expect(tester.getSize(find.byType(FuriganaText)).height, plain);
  });

  testWidgets('screen readers hear the plain text once', (tester) async {
    final semantics = tester.ensureSemantics();
    await show(tester, '部位はどこ', Readings(['｜部位《ぶい》はどこ']));
    expect(find.bySemanticsLabel('部位はどこ'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('ぶい')), findsNothing);
    semantics.dispose();
  });

  test('readings are at least 9 units, over 8 pixels on a 360 phone', () {
    expect(FuriganaText.minReadingSize * 360 / 390, greaterThan(8));
  });
}
