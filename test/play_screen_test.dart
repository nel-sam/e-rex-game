import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tonde_buibui/content.dart';
import 'package:tonde_buibui/platform/line/line_service.dart';
import 'package:tonde_buibui/ui/app.dart';
import 'package:tonde_buibui/ui/how_to_screen.dart';
import 'package:tonde_buibui/ui/play_screen.dart';
import 'package:tonde_buibui/ui/question_sign.dart';
import 'package:tonde_buibui/ui/title_screen.dart';
import 'package:tonde_buibui/ui/widgets.dart';

void main() {
  late GameContent content;

  Future<void> open(WidgetTester tester, Size size) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      for (final (family, file) in [
        ('MochiyPopOne', 'MochiyPopOne-Regular'),
        ('ZenMaruGothic', 'ZenMaruGothic-Bold'),
      ]) {
        await (FontLoader(
          family,
        )..addFont(rootBundle.load('assets/fonts/$file.ttf'))).load();
      }
      content = await GameContent.load();
      await content.loadFlight();
    });
    await tester.pumpWidget(BuiBuiApp(content: content, line: LineService()));
    await tester.pump();
  }

  /// From the title, through how to play, into the first flight.
  Future<void> startPlaying(WidgetTester tester) async {
    for (final screen in [TitleScreen, HowToScreen]) {
      expect(find.byType(screen), findsOneWidget);
      await tester.tap(find.byType(PillButton).first);
      await tester.pump();
      await tester.pump();
    }
    expect(find.byType(PlayScreen), findsOneWidget);
  }

  Future<void> passTime(WidgetTester tester, double seconds) async {
    for (var i = 0; i < seconds * 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  for (final size in const [
    Size(360, 540),
    Size(360, 640),
    Size(390, 844),
    Size(430, 932),
    Size(1280, 800),
  ]) {
    for (final language in const ['ja', 'en']) {
      testWidgets('plays one flight at $size in $language', (tester) async {
        tester.platformDispatcher.localesTestValue = [Locale(language)];
        addTearDown(tester.platformDispatcher.clearLocalesTestValue);
        await open(tester, size);
        await startPlaying(tester);
        expect(find.byType(QuestionSign), findsOneWidget);
        expect(find.byType(PauseButton), findsNothing);

        await tester.tapAt(size.center(Offset.zero));
        await tester.pump();
        expect(find.byType(PauseButton), findsOneWidget);

        // Never flapping again leaves the pig on the clouds, off the chart.
        await passTime(tester, 13);
        expect(find.byType(QuestionSign), findsNothing);
        await tester.tap(find.byType(PillButton));
        await tester.pump();
        expect(find.byType(QuestionSign), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
      });
    }
  }

  testWidgets('keyboard flaps, pauses and resumes', (tester) async {
    await open(tester, const Size(1280, 800));
    for (var screen = 0; screen < 2; screen++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      await tester.pump();
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump();
    expect(find.byType(PauseButton), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(find.byType(PillButton), findsNWidgets(3));
    await passTime(tester, 20);
    expect(find.byType(PillButton), findsNWidgets(3), reason: 'time must stop');
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(find.byType(PillButton), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('pauses when the app goes to the background', (tester) async {
    await open(tester, const Size(390, 844));
    await startPlaying(tester);
    await tester.tapAt(const Offset(195, 500));
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    expect(find.byType(PillButton), findsNWidgets(3));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('how to play: before the first flight, then from pause', (
    tester,
  ) async {
    await open(tester, const Size(390, 844));
    await startPlaying(tester);
    await tester.tapAt(const Offset(195, 500));
    await tester.pump();
    await tester.tap(find.byType(PauseButton));
    await tester.pump();

    await tester.tap(find.byType(PillButton).at(1));
    await tester.pump();
    expect(find.byType(HowToScreen), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pump();
    expect(find.byType(HowToScreen), findsNothing);

    await tester.tap(find.byType(PillButton).at(2));
    await tester.pump();
    expect(find.byType(TitleScreen), findsOneWidget);
    await tester.tap(find.byType(PillButton).first);
    await tester.pump();
    expect(find.byType(PlayScreen), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });
}
