import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flame/game.dart';
import 'package:tonde_buibui/content.dart';
import 'package:tonde_buibui/core/progress.dart';
import 'package:tonde_buibui/core/round.dart';
import 'package:tonde_buibui/game/flight_game.dart';
import 'package:tonde_buibui/game/pig_component.dart';
import 'package:tonde_buibui/platform/line/line_service.dart';
import 'package:tonde_buibui/platform/links.dart';
import 'package:tonde_buibui/platform/progress_store.dart';
import 'package:tonde_buibui/platform/sound.dart';
import 'package:tonde_buibui/ui/app.dart';
import 'package:tonde_buibui/ui/closet_screen.dart';
import 'package:tonde_buibui/ui/furigana_text.dart';
import 'package:tonde_buibui/ui/guide_screen.dart';
import 'package:tonde_buibui/ui/how_to_screen.dart';
import 'package:tonde_buibui/ui/level_up_screen.dart';
import 'package:tonde_buibui/ui/master_screen.dart';
import 'package:tonde_buibui/ui/obstacles_screen.dart';
import 'package:tonde_buibui/ui/origin_screen.dart';
import 'package:tonde_buibui/ui/play_screen.dart';
import 'package:tonde_buibui/ui/question_sign.dart';
import 'package:tonde_buibui/ui/result_sheet.dart';
import 'package:tonde_buibui/ui/rewards.dart';
import 'package:tonde_buibui/ui/settings_screen.dart';
import 'package:tonde_buibui/ui/stage_end_screen.dart';
import 'package:tonde_buibui/ui/stage_select_screen.dart';
import 'package:tonde_buibui/ui/title_screen.dart';
import 'package:tonde_buibui/ui/widgets.dart';

import 'fixtures.dart';

void main() {
  late GameContent content;
  late ProgressStore store;

  Future<void> open(
    WidgetTester tester,
    Size size, {
    Progress? progress,
    String language = 'ja',
    Sound Function(ProgressStore store)? sound,
    Links? links,
  }) async {
    tester.platformDispatcher.localesTestValue = [Locale(language)];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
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
    store = ProgressStore.memory(progress);
    if (language != 'ja') store.progress.language = language;
    await tester.pumpWidget(
      BuiBuiApp(
        content: content,
        line: LineService(),
        store: store,
        sound: sound?.call(store),
        links: links ?? RecordingLinks(),
      ),
    );
    await tester.pump();
  }

  Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pump();
    await tester.pump();
  }

  /// Taps the result sheet's button, and "later" if the level rose.
  Future<void> goOn(WidgetTester tester) async {
    await tapAndSettle(
      tester,
      find.descendant(
        of: find.byType(ResultSheet),
        matching: find.byType(PillButton),
      ),
    );
    if (find.byType(LevelUpScreen).evaluate().isNotEmpty) {
      await tapAndSettle(
        tester,
        find
            .descendant(
              of: find.byType(LevelUpScreen),
              matching: find.byType(PillButton),
            )
            .first,
      );
    }
  }

  /// From the title, through the stages and how to play, into stage 1.
  Future<void> startPlaying(WidgetTester tester) async {
    expect(find.byType(TitleScreen), findsOneWidget);
    await tapAndSettle(tester, find.byType(PillButton).first);
    expect(find.byType(StageSelectScreen), findsOneWidget);
    await tapAndSettle(tester, find.byKey(const ValueKey('stage1')));
    expect(find.byType(HowToScreen), findsOneWidget);
    await tapAndSettle(
      tester,
      find
          .descendant(
            of: find.byType(HowToScreen),
            matching: find.byType(PillButton),
          )
          .last,
    );
    expect(find.byType(PlayScreen), findsOneWidget);
  }

  FlightGame game(WidgetTester tester) => tester
      .widget<GameWidget<FlightGame>>(find.byType(GameWidget<FlightGame>))
      .game!;

  /// Flies straight at [cut] (or the target) by holding the pig in place,
  /// until the result sheet shows.
  Future<void> landOn(WidgetTester tester, {String? cut}) async {
    await tester.tapAt(const Offset(195, 500));
    await tester.pump();
    final flight = game(tester);
    for (var i = 0; i < 400; i++) {
      final round = flight.round;
      if (round.phase != RoundPhase.flying) break;
      final aim = round.placement.toScreen(
        content.chart[cut ?? round.target].labelAnchor,
      );
      round.flight
        ..x = aim.x
        ..y = aim.y - content.tuning.flight.reticleOffsetY
        ..vx = 0
        ..vy = 0;
      await tester.pump(const Duration(milliseconds: 50));
    }
    for (
      var i = 0;
      i < 20 && find.byType(ResultSheet).evaluate().isEmpty;
      i++
    ) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.byType(ResultSheet), findsOneWidget);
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
        await open(tester, size, language: language);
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
    for (var screen = 0; screen < 3; screen++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      await tester.pump();
    }
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump();
    expect(find.byType(PauseButton), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(find.byType(PillButton), findsNWidgets(4));
    await passTime(tester, 20);
    expect(find.byType(PillButton), findsNWidgets(4), reason: 'time must stop');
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
    expect(find.byType(PillButton), findsNWidgets(4));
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

    await tester.tap(find.byType(PillButton).at(3));
    await tester.pump();
    expect(find.byType(StageSelectScreen), findsOneWidget);
    expect(store.progress.knowsHowTo, isTrue);
    await tapAndSettle(tester, find.byKey(const ValueKey('stage1')));
    expect(find.byType(PlayScreen), findsOneWidget, reason: 'no how to now');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('clears stage 1, saving the cuts found and the next stage', (
    tester,
  ) async {
    await open(tester, const Size(390, 844));
    await startPlaying(tester);
    final asked = <String>{};
    for (var question = 1; question <= 8; question++) {
      expect(findText('$question/8'), findsOneWidget);
      asked.add(game(tester).round.target);
      await landOn(tester);
      expect(game(tester).round.answer, Answer.best);
      expect(findText('ずかんに登録したよ'), findsOneWidget);
      await tapAndSettle(tester, find.byType(PillButton));
      // 5 best answers reach level 2, which unlocks no wings.
      final levelUp = find.byType(LevelUpScreen);
      expect(levelUp, question == 5 ? findsOneWidget : findsNothing);
      if (question == 5) {
        expect(find.textContaining('Lv.2', findRichText: true), findsOneWidget);
        expect(findText('つけてとぶ'), findsNothing);
        await tapAndSettle(tester, findText('つぎへ'));
        expect(levelUp, findsNothing);
      }
    }
    expect(asked, hasLength(8), reason: 'every cut once');
    expect(find.byType(StageEndScreen), findsOneWidget);
    expect(
      tester.widget<StageEndScreen>(find.byType(StageEndScreen)).cleared,
      isTrue,
    );
    final progress = store.progress;
    expect(progress.clearedStages, {1});
    expect(progress.foundCuts, hasLength(8));
    expect(progress.points, 8 * content.tuning.rules.pointsBest);

    // Back on the stage select, stage 1 is done.
    await tapAndSettle(tester, find.byType(PillButton).first);
    expect(find.byType(StageSelectScreen), findsOneWidget);
    expect(find.byType(Badge), findsNWidgets(3), reason: '1 done, 3-4 locked');
    expect(findText('いまここ'), findsOneWidget, reason: 'stage 2 is next');
    await tester.pumpWidget(const SizedBox());
  });

  for (final stage in [2, 3, 4]) {
    testWidgets('plays stage $stage to the end', (tester) async {
      await open(
        tester,
        const Size(390, 844),
        progress: Progress(
          knowsHowTo: true,
          clearedStages: {for (var s = 1; s < stage; s++) s},
        ),
      );
      await tapAndSettle(tester, find.byType(PillButton).first);
      await tester.runAsync(() => content.loadStage(stage));
      await tapAndSettle(tester, find.byKey(ValueKey('stage$stage')));
      await tester.pump();
      expect(find.byType(PlayScreen), findsOneWidget);
      final total = stage <= 2
          ? 8
          : content.questions.where((q) => q.stage == stage).length;
      expect(findText('1/$total'), findsOneWidget);
      for (var question = 1; question <= total; question++) {
        await landOn(tester);
        expect(game(tester).round.answer, Answer.best);
        // Mockup 11: the dish above the cut's name.
        final dish = tester
            .widget<ResultSheet>(find.byType(ResultSheet))
            .ask
            .question
            ?.dish;
        if (stage == 4) {
          expect(findText('${dish!.ja}にぴったり'), findsOneWidget);
        }
        await goOn(tester);
      }
      expect(
        tester.widget<StageEndScreen>(find.byType(StageEndScreen)).cleared,
        isTrue,
      );
      expect(store.progress.clearedStages, contains(stage));
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('an also-correct cut moves on with fewer points', (tester) async {
    await open(
      tester,
      const Size(390, 844),
      progress: Progress(knowsHowTo: true, clearedStages: {1, 2, 3}),
    );
    await tapAndSettle(tester, find.byType(PillButton).first);
    await tester.runAsync(() => content.loadStage(4));
    await tapAndSettle(tester, find.byKey(const ValueKey('stage4')));
    await tester.pump();
    // Answer until a question with other accepted cuts comes up.
    while (game(tester).round.alsoCorrect.isEmpty) {
      await landOn(tester);
      await goOn(tester);
    }
    final points = store.progress.points;
    final other = game(tester).round.alsoCorrect.first;
    await landOn(tester, cut: other);
    expect(game(tester).round.answer, Answer.alsoCorrect);
    expect(findText('それもあり！'), findsWidgets);
    expect(
      store.progress.points - points,
      content.tuning.rules.pointsAlsoCorrect,
    );
    expect(store.progress.foundCuts, isNot(contains(other)));
    final sheet = tester.widget<ResultSheet>(find.byType(ResultSheet));
    expect(sheet.lives, 3);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('three wrong cuts fail the stage and keep what was found', (
    tester,
  ) async {
    await open(
      tester,
      const Size(390, 844),
      progress: Progress(knowsHowTo: true),
    );
    await tapAndSettle(tester, find.byType(PillButton).first);
    await tapAndSettle(tester, find.byKey(const ValueKey('stage1')));

    await landOn(tester);
    final found = game(tester).round.target;
    await tapAndSettle(tester, find.byType(PillButton));

    final target = game(tester).round.target;
    final wrong = content.cuts.keys.firstWhere((c) => c != target);
    for (var lives = 2; lives >= 0; lives--) {
      await landOn(tester, cut: wrong);
      expect(game(tester).round.answer, Answer.wrong);
      expect(game(tester).round.target, target, reason: 'same question');
      final sheet = tester.widget<ResultSheet>(find.byType(ResultSheet));
      expect(sheet.lives, lives);
      // Mockup 07: the right cut, then its description.
      final cut = content.cuts[target]!;
      expect(findText('${cut.name.ja}は、${cut.description.ja}'), findsOneWidget);
      expect(findText('2/8'), findsNothing, reason: 'counter hidden');
      await tapAndSettle(tester, find.byType(PillButton));
    }
    expect(find.byType(StageEndScreen), findsOneWidget);
    expect(
      tester.widget<StageEndScreen>(find.byType(StageEndScreen)).cleared,
      isFalse,
    );
    expect(store.progress.foundCuts, {found});
    expect(store.progress.clearedStages, isEmpty);

    // Trying again starts from the first question with all lives.
    await tapAndSettle(tester, find.byType(PillButton).first);
    expect(find.byType(PlayScreen), findsOneWidget);
    expect(findText('1/8'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the cut guide shows found cuts and hides the rest', (
    tester,
  ) async {
    await open(
      tester,
      const Size(390, 844),
      progress: Progress(foundCuts: {'rosu', 'bara'}),
    );
    await tester.runAsync(() => content.loadGuide());
    await tapAndSettle(tester, findText('ずかん'));
    expect(find.byType(GuideScreen), findsOneWidget);
    expect(findText('2/8'), findsOneWidget);
    expect(findText('ロース'), findsOneWidget);
    expect(findText('ばら'), findsOneWidget);
    expect(findText('？？？'), findsNWidgets(6));
    await tapAndSettle(tester, find.byType(BackButton));
    expect(find.byType(TitleScreen), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('new wings at level 3 can be put on at once, perk and all', (
    tester,
  ) async {
    await open(
      tester,
      const Size(390, 844),
      // One best answer short of level 3.
      progress: Progress(knowsHowTo: true, points: 18),
    );
    await tester.runAsync(() => content.loadLook('fluffy'));
    await tapAndSettle(tester, find.byType(PillButton).first);
    await tapAndSettle(tester, find.byKey(const ValueKey('stage1')));
    final flight = game(tester);
    expect(flight.look.id, 'baby');
    final gravity = flight.round.flight.tuning.gravity;
    await landOn(tester);
    await tapAndSettle(tester, find.byType(PillButton));
    expect(find.byType(LevelUpScreen), findsOneWidget);
    expect(find.textContaining('Lv.3', findRichText: true), findsOneWidget);
    // The message from level_up_text.json, not the outfit screen's text.
    expect(findText('もこもこ わた羽'), findsOneWidget);
    expect(findText('ゆっくり落ちるから、ねらいやすい。'), findsOneWidget);
    await tapAndSettle(tester, findText('つけてとぶ'));
    await tester.pump();
    expect(find.byType(LevelUpScreen), findsNothing);
    expect(store.progress.wearing, 'fluffy');
    expect(flight.look.id, 'fluffy');
    expect(findText('2/8'), findsOneWidget);
    // The next flight falls more slowly.
    expect(flight.round.flight.tuning.gravity, closeTo(gravity * 0.85, 1e-9));
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('outfits: unlocked looks can be worn, locked ones cannot', (
    tester,
  ) async {
    // Level 5: baby, fluffy and pilot are unlocked. 6 points into the level.
    await open(tester, const Size(390, 844), progress: Progress(points: 46));
    await tester.runAsync(() => content.loadCloset());
    await tapAndSettle(tester, findText('きせかえ'));
    await tester.pump();
    expect(find.byType(ClosetScreen), findsOneWidget);
    expect(findText('Lv.5'), findsOneWidget);
    expect(findText('あと2つ正解で Lv.6'), findsOneWidget);
    expect(findText('つけてるよ'), findsOneWidget);
    expect(findText('もってるよ'), findsNWidgets(2));
    expect(findText('Lv.8でゲット'), findsOneWidget);
    expect(findText('Lv.20でゲット'), findsOneWidget);
    expect(findText('ちび羽：さいしょの すがた'), findsOneWidget);

    await tapAndSettle(tester, findText('ひこうき羽'));
    expect(store.progress.wearing, 'pilot');
    expect(findText('ひこうき羽：左右にすばやく曲がれる'), findsOneWidget);
    await tapAndSettle(tester, findText('ちょう羽'));
    expect(store.progress.wearing, 'pilot', reason: 'still locked');

    await tapAndSettle(tester, find.byType(BackButton));
    expect(find.byType(TitleScreen), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('finishing everything unlocks the golden pig, then the master '
      'screen once, which the guide opens again', (tester) async {
    await open(
      tester,
      const Size(390, 844),
      progress: Progress(
        knowsHowTo: true,
        clearedStages: {1, 2, 3},
        foundCuts: {
          'neck',
          'kata_rosu',
          'kata',
          'rosu',
          'hire',
          'bara',
          'momo',
          'soto_momo',
        },
      ),
    );
    await tester.runAsync(() async {
      await content.loadStage(4);
      await content.loadLook('gold');
      await content.loadMaster();
      await content.loadGuide();
    });
    await tapAndSettle(tester, find.byType(PillButton).first);
    await tapAndSettle(tester, find.byKey(const ValueKey('stage4')));
    await tester.pump();
    final total = content.questions.where((q) => q.stage == 4).length;
    for (var question = 1; question <= total; question++) {
      await landOn(tester);
      await goOn(tester);
    }
    expect(find.byType(StageEndScreen), findsOneWidget);
    await tapAndSettle(tester, find.byType(PillButton).first);
    await tester.pump();

    // The golden pig, unlocked by the stages and not by level.
    expect(find.byType(LevelUpScreen), findsOneWidget);
    expect(findText('きんのぶた'), findsOneWidget);
    expect(findText('部位マスターの あかしだよ。'), findsOneWidget);
    await tapAndSettle(tester, findText('つけてとぶ'));
    await tester.pump();
    expect(store.progress.wearing, 'gold');

    expect(find.byType(MasterScreen), findsOneWidget);
    expect(store.progress.masterShown, isTrue);
    expect(findText('E-REXの商品を見る'), findsNothing, reason: 'no products');
    await tapAndSettle(tester, findText('もう一度あそぶ'));
    expect(find.byType(StageSelectScreen), findsOneWidget);

    // The guide opens it again.
    await tapAndSettle(tester, find.byType(BackButton));
    await tapAndSettle(tester, findText('ずかん'));
    expect(findText('ぜんぶ集めて、部位マスターになろう'), findsNothing);
    await tapAndSettle(tester, findText('部位マスター！'));
    await tester.pump();
    expect(find.byType(MasterScreen), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(find.byType(GuideScreen), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('settings change the language and sound, and are saved', (
    tester,
  ) async {
    await open(tester, const Size(390, 844));
    await tapAndSettle(tester, find.byType(SettingsButton));
    expect(find.byType(SettingsScreen), findsOneWidget);
    await tapAndSettle(tester, findText('English'));
    expect(store.progress.language, 'en');
    expect(findText('Settings'), findsOneWidget, reason: 'now in English');
    await tapAndSettle(tester, findText('Off'));
    expect(store.progress.muted, isTrue);
    await tapAndSettle(tester, findText('Credits'));
    expect(find.textContaining('Mochiy Pop One'), findsOneWidget);
    await tapAndSettle(tester, find.byType(BackButton));
    await tapAndSettle(tester, find.byType(BackButton));
    expect(find.byType(TitleScreen), findsOneWidget);
    expect(findText('Outfits'), findsOneWidget);
    await tapAndSettle(tester, find.byType(SettingsButton));
    await tapAndSettle(tester, findText('日本語'));
    expect(store.progress.language, 'ja');
    expect(findText('せってい'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  for (final size in const [
    Size(360, 640),
    Size(390, 844),
    Size(430, 932),
    Size(1280, 800),
  ]) {
    testWidgets('the origin page opens from the outfits and scrolls at '
        '${size.width.toInt()} x ${size.height.toInt()}', (tester) async {
      final semantics = tester.ensureSemantics();
      // A new player: the page is never locked.
      await open(tester, size);
      await tester.runAsync(() => content.loadCloset());
      await tapAndSettle(tester, findText('きせかえ'));
      await tapAndSettle(tester, findText('ブイちゃんの原画'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byType(OriginScreen), findsOneWidget);
      expect(findText('ブイちゃんは、この絵から'), findsOneWidget);
      // The credit always goes with the drawing.
      expect(findText('原画：オーナーのお嬢さま'), findsOneWidget);
      expect(find.bySemanticsLabel('オーナーのお嬢さまが描いたブイちゃんの原画'), findsOneWidget);
      final image = tester.widget<Image>(find.byType(Image));
      expect((image.image as AssetImage).assetName, OriginScreen.drawing);
      expect(image.fit, BoxFit.contain, reason: 'never cropped');
      // Everything down to the last feature can be scrolled into view.
      await tester.ensureVisible(findText('ギザギザの ひづめ'));
      await tester.pump();
      expect(tester.takeException(), isNull);
      await tapAndSettle(tester, find.byType(BackButton));
      expect(find.byType(ClosetScreen), findsOneWidget);
      semantics.dispose();
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('credits are short; the origin page and licences are one step '
      'further', (tester) async {
    // Widget tests have no bundled licence file, so add one.
    LicenseRegistry.addLicense(
      () => Stream.value(
        const LicenseEntryWithLineBreaks([
          'flame',
        ], 'Permission is hereby granted, free of charge'),
      ),
    );
    await open(tester, const Size(390, 844));
    await tapAndSettle(tester, find.byType(SettingsButton));
    await tapAndSettle(tester, findText('クレジット'));
    expect(findText('原画：オーナーのお嬢さま'), findsOneWidget);
    expect(find.textContaining('Mochiy Pop One'), findsOneWidget);
    // No licence text on the credits.
    expect(find.textContaining('Permission is hereby granted'), findsNothing);
    await tapAndSettle(tester, findText('ブイちゃんの原画'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(OriginScreen), findsOneWidget);
    // Back to the credits, not the settings.
    await tapAndSettle(tester, find.byType(BackButton));
    expect(findText('原画：オーナーのお嬢さま'), findsOneWidget);
    await tapAndSettle(tester, findText('ライセンス'));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pump();
    final flame = find.textContaining('flame');
    expect(flame, findsWidgets);
    expect(find.textContaining('Permission is hereby granted'), findsNothing);
    await tapAndSettle(tester, flame.first);
    expect(find.textContaining('Permission is hereby granted'), findsWidgets);
    await tapAndSettle(tester, find.byType(BackButton));
    await tapAndSettle(tester, find.byType(BackButton));
    expect(findText('せってい'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('pausing, then the obstacles page and back, leaves the game '
      'exactly as it was', (tester) async {
    await open(
      tester,
      const Size(390, 844),
      progress: Progress(knowsHowTo: true, clearedStages: {1, 2}),
    );
    await tester.runAsync(() async {
      await content.loadStage(3);
      await content.loadObstacles();
    });
    await tapAndSettle(tester, find.byType(PillButton).first);
    await tapAndSettle(tester, find.byKey(const ValueKey('stage3')));
    await tester.pump();
    // Second question, so birds are about. Fly for a while.
    await landOn(tester);
    await goOn(tester);
    await tester.tapAt(const Offset(195, 500));
    for (var i = 0; i < 30; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    final flight = game(tester);
    String state() {
      final r = flight.round;
      final f = r.flight;
      return [
        r.phase,
        r.target,
        r.progress,
        f.x,
        f.y,
        f.vx,
        f.vy,
        r.sinceBump,
        r.stunned,
        [for (final b in r.birds?.birds ?? const []) '${b.x},${b.y}'],
        r.wind?.phase,
        flight.paused,
      ].join('|');
    }

    await tapAndSettle(tester, find.byType(PauseButton));
    final before = state();
    expect(flight.paused, isTrue);
    await tapAndSettle(tester, findText('空の おじゃまもの'));
    expect(find.byType(ObstaclesScreen), findsOneWidget);
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(state(), before, reason: 'nothing moves behind the page');
    await tapAndSettle(tester, find.byType(BackButton));
    expect(find.byType(ObstaclesScreen), findsNothing);
    expect(findText('ひとやすみ'), findsOneWidget, reason: 'still paused');
    // Through how to play as well, closing the page with escape.
    await tapAndSettle(tester, findText('あそびかた'));
    await tapAndSettle(tester, findText('空の おじゃまもの').last);
    expect(find.byType(ObstaclesScreen), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(find.byType(ObstaclesScreen), findsNothing);
    expect(find.byType(HowToScreen), findsOneWidget);
    await tapAndSettle(tester, find.byType(BackButton));
    expect(state(), before);
    await tapAndSettle(tester, findText('つづける'));
    expect(flight.paused, isFalse);
    expect(state(), isNot(before), reason: 'flying again');
    await tester.pumpWidget(const SizedBox());
  });

  for (final (points, unlocked) in [(0, false), (220, true)]) {
    testWidgets('the obstacles page shows helpful outfits '
        '${unlocked ? 'when unlocked' : 'as silhouettes while locked'}', (
      tester,
    ) async {
      await open(
        tester,
        const Size(390, 844),
        progress: Progress(points: points),
      );
      await tester.runAsync(() => content.loadObstacles());
      await tapAndSettle(tester, find.byType(PillButton).first);
      await tapAndSettle(tester, find.byKey(const ValueKey('stage1')));
      expect(find.byType(HowToScreen), findsOneWidget);
      await tapAndSettle(tester, findText('空の おじゃまもの'));
      await tester.pump();
      expect(find.byType(ObstaclesScreen), findsOneWidget);
      final helpers = ObstaclesScreen.helpers(content.tuning.looks);
      expect(helpers.map((h) => (h.$1.id, h.$2)), [
        ('pilot', false),
        ('origami', true),
      ]);
      for (final (look, _) in helpers) {
        final card = find.byWidgetPredicate(
          (w) =>
              w is RawImage &&
              w.image!.isCloneOf(
                content.images.fromCache('${look.id}_card.webp'),
              ),
        );
        await tester.ensureVisible(card);
        final image = tester.widget<RawImage>(card);
        expect(
          image.color,
          unlocked ? isNull : isNotNull,
          reason: '${look.id}: a flat silhouette while locked',
        );
      }
      await tapAndSettle(tester, find.byType(BackButton));
      expect(find.byType(HowToScreen), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    });
  }

  for (final size in const [
    Size(360, 640),
    Size(390, 844),
    Size(430, 932),
    Size(1280, 800),
  ]) {
    testWidgets('the obstacles page scrolls at '
        '${size.width.toInt()} x ${size.height.toInt()}', (tester) async {
      await open(tester, size);
      await tester.runAsync(() => content.loadObstacles());
      await tapAndSettle(tester, find.byType(PillButton).first);
      await tapAndSettle(tester, find.byKey(const ValueKey('stage1')));
      await tapAndSettle(tester, findText('空の おじゃまもの'));
      await tester.pump();
      for (final text in [
        '風',
        'ふくと、横に ながされる。\nはんたいに うごいて もどろう。',
        '鳥（シマエナガ）',
        'なし',
        '風と鳥',
        '風に ながされにくい',
      ]) {
        await tester.ensureVisible(findText(text).last);
        await tester.pump();
      }
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('outfits stay hidden on the outfit screen until unlocked', (
    tester,
  ) async {
    await open(tester, const Size(390, 844), progress: Progress(points: 46));
    await tester.runAsync(() => content.loadCloset());
    await tapAndSettle(tester, findText('きせかえ'));
    for (final look in content.tuning.looks.all) {
      final image = tester.widget<RawImage>(
        find.byWidgetPredicate(
          (w) =>
              w is RawImage &&
              w.image!.isCloneOf(
                content.images.fromCache('${look.id}_card.webp'),
              ),
        ),
      );
      expect(
        image.color,
        content.tuning.looks.isUnlocked(look, store.progress)
            ? isNull
            : isNotNull,
        reason: look.id,
      );
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('the furigana switch shows only in Japanese, and is saved', (
    tester,
  ) async {
    await open(tester, const Size(390, 844));
    // On by default: the tagline's kanji have readings.
    bool readingsShown() => find
        .descendant(
          of: find.byType(FuriganaText),
          matching: find.byType(CustomPaint),
        )
        .evaluate()
        .isNotEmpty;
    expect(readingsShown(), isTrue);
    await tapAndSettle(tester, find.byType(SettingsButton));
    expect(findText('ふりがな'), findsOneWidget);
    // The furigana card's オフ, the second one after the sound card's.
    await tapAndSettle(tester, findText('オフ').last);
    expect(store.progress.furigana, isFalse);
    expect(store.progress.muted, isFalse, reason: 'sound untouched');
    expect(readingsShown(), isFalse);
    await tapAndSettle(tester, findText('オン').last);
    expect(store.progress.furigana, isTrue);
    expect(readingsShown(), isTrue);
    // Not offered in English, and never shown there.
    await tapAndSettle(tester, findText('English'));
    expect(findText('Furigana'), findsNothing);
    expect(readingsShown(), isFalse);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('in English, cut names are English with the Japanese below', (
    tester,
  ) async {
    await open(tester, const Size(360, 640), language: 'en');
    await startPlaying(tester);
    final cut = content.cuts[game(tester).round.target]!;
    expect(game(tester).chartPainter.language, 'en');
    expect(findText(cut.name.en), findsOneWidget);
    expect(findText(cut.japaneseWithReading()), findsOneWidget);
    await landOn(tester);
    expect(findText(cut.name.en), findsOneWidget);
    expect(findText(cut.japaneseWithReading()), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('flaps and answers make their sounds, with music in flight', (
    tester,
  ) async {
    final player = RecordingPlayer();
    await open(
      tester,
      const Size(390, 844),
      sound: (store) => Sound(store, player),
    );
    await startPlaying(tester);
    expect(player.heard, ['music on']);
    await landOn(tester);
    expect(player.heard, containsAllInOrder([Sfx.flap, Sfx.correct]));
    await tester.pumpWidget(const SizedBox());
    expect(player.heard.last, 'music off');
  });

  for (final language in ['ja', 'en']) {
    testWidgets('screen readers hear the a11y labels, in $language', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final ja = language == 'ja';
      await open(
        tester,
        const Size(390, 844),
        // Level 5, 60% of the way to level 6. Stages 3 and 4 are locked.
        progress: Progress(knowsHowTo: true, points: 46, clearedStages: {1}),
        language: language,
      );
      await tester.runAsync(() async {
        await content.loadCloset();
        await content.loadStage(2);
      });
      Finder label(String text) =>
          find.bySemanticsLabel(RegExp(RegExp.escape(text)));
      // Past the fade-in, which hides a screen from screen readers.
      Future<void> go(Finder finder) async {
        await tapAndSettle(tester, finder);
        await tester.pump(const Duration(milliseconds: 300));
      }

      await go(findText(ja ? 'きせかえ' : 'Outfits'));
      expect(
        label(ja ? 'つぎのレベルまで60パーセント' : '60 percent to the next level'),
        findsOneWidget,
      );
      // butterfly, origami and gold are locked.
      expect(label(ja ? 'まだ つかえない' : 'Locked'), findsNWidgets(3));
      await go(find.byType(BackButton));

      await go(find.byType(PillButton).first);
      expect(label(ja ? 'まだ つかえない' : 'Locked'), findsNWidgets(2));
      await go(find.byKey(const ValueKey('stage2')));
      await tester.pump();
      expect(label(ja ? '一時停止' : 'Pause'), findsNothing, reason: 'ready');
      expect(find.byType(PlayScreen), findsOneWidget);
      await tester.tapAt(const Offset(195, 500));
      await tester.pump();
      await tester.pump();
      expect(label(ja ? '一時停止' : 'Pause'), findsOneWidget);
      expect(label(ja ? 'のこり3回' : '3 lives left'), findsOneWidget);
      expect(
        label(ja ? 'ぶたの形をした部位図の雲' : 'Pig-shaped cloud showing the cuts'),
        findsOneWidget,
      );
      semantics.dispose();
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('the bird warning is read out', (tester) async {
    final semantics = tester.ensureSemantics();
    await open(
      tester,
      const Size(390, 844),
      progress: Progress(knowsHowTo: true, clearedStages: {1, 2}),
    );
    await tester.runAsync(() => content.loadStage(3));
    await tapAndSettle(tester, find.byType(PillButton).first);
    await tapAndSettle(tester, find.byKey(const ValueKey('stage3')));
    await tester.pump();
    // Birds come from the second question.
    await landOn(tester);
    await goOn(tester);
    await tester.tapAt(const Offset(195, 500));
    await tester.pump();
    final flight = game(tester);
    final warning = find.bySemanticsLabel('ちゅうい');
    var heard = false;
    for (var i = 0; i < 300 && !heard; i++) {
      // Hold the pig still, high above the chart.
      flight.round.flight
        ..x = 195
        ..y = 300
        ..vx = 0
        ..vy = 0;
      await tester.pump(const Duration(milliseconds: 50));
      heard = warning.evaluate().isNotEmpty;
    }
    expect(heard, isTrue);
    semantics.dispose();
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('every button is at least 44 x 44 and named, at 360 x 640', (
    tester,
  ) async {
    await open(
      tester,
      const Size(360, 640),
      progress: Progress(knowsHowTo: true, points: 18, masterShown: true),
    );
    await tester.runAsync(() async {
      await content.loadCloset();
      await content.loadLook('gold');
      await content.loadMaster();
      await content.loadGuide();
    });
    final seen = <String>{};
    void check(String screen) {
      final buttons = find.byType(Pressable);
      expect(buttons, findsWidgets, reason: screen);
      for (final element in buttons.evaluate()) {
        final pressable = element.widget as Pressable;
        final rect = tester.getRect(find.byWidget(pressable));
        final name = '$screen: ${pressable.label}';
        expect(pressable.label.trim(), isNotEmpty, reason: name);
        expect(rect.width, greaterThanOrEqualTo(44), reason: name);
        expect(rect.height, greaterThanOrEqualTo(44), reason: name);
        seen.add(screen);
      }
    }

    check('title');
    await tapAndSettle(tester, find.byType(SettingsButton));
    check('settings');
    await tapAndSettle(tester, find.byType(BackButton));
    await tapAndSettle(tester, findText('きせかえ'));
    check('outfits');
    await tapAndSettle(tester, find.byType(BackButton));
    await tapAndSettle(tester, findText('ずかん'));
    check('guide');
    await tester.ensureVisible(findText('部位マスター！'));
    await tester.pump();
    await tapAndSettle(tester, findText('部位マスター！'));
    check('master');
    await tapAndSettle(tester, findText('もう一度あそぶ'));
    check('stages');
    await tapAndSettle(tester, find.byKey(const ValueKey('stage1')));
    await tester.tapAt(const Offset(180, 400));
    await tester.pump();
    check('flight');
    await landOn(tester);
    check('result');
    await tapAndSettle(tester, find.byType(PillButton));
    check('level up');
    expect(seen, hasLength(9));
    await tester.pumpWidget(const SizedBox());
  });

  for (final canOpen in [true, false]) {
    testWidgets('the master screen links to e-rex.jp after asking '
        '${canOpen ? '' : '(hidden where pages cannot open)'}', (tester) async {
      final links = RecordingLinks(canOpen: canOpen);
      await open(
        tester,
        const Size(390, 844),
        progress: Progress(
          masterShown: true,
          foundCuts: {
            'neck',
            'kata_rosu',
            'kata',
            'rosu',
            'hire',
            'bara',
            'momo',
            'soto_momo',
          },
        ),
        links: links,
      );
      await tester.runAsync(() async {
        await content.loadGuide();
        await content.loadMaster();
        await content.loadLook('gold');
      });
      await tapAndSettle(tester, findText('ずかん'));
      await tester.ensureVisible(findText('部位マスター！'));
      await tapAndSettle(tester, findText('部位マスター！'));
      expect(find.byType(MasterScreen), findsOneWidget);
      final link = findText('E-REXのサイトへ');
      if (!canOpen) {
        expect(link, findsNothing);
        await tester.pumpWidget(const SizedBox());
        return;
      }
      // Asks first. Cancelling opens nothing.
      await tapAndSettle(tester, link);
      expect(findText('ゲームの そとへ でるよ'), findsOneWidget);
      expect(findText('e-rex.jp'), findsOneWidget);
      await tapAndSettle(tester, findText('やめる'));
      expect(findText('ゲームの そとへ でるよ'), findsNothing);
      expect(links.opened, isEmpty);
      // Escape cancels too.
      await tapAndSettle(tester, link);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(findText('ゲームの そとへ でるよ'), findsNothing);
      expect(find.byType(MasterScreen), findsOneWidget, reason: 'stays');
      expect(links.opened, isEmpty);
      await tapAndSettle(tester, link);
      await tapAndSettle(tester, findText('ひらく'));
      expect(links.opened, [Uri.parse('https://e-rex.jp/')]);
      expect(findText('ゲームの そとへ でるよ'), findsNothing);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('the trail is dots 7 units wide, 19 units apart', (tester) async {
    await open(
      tester,
      const Size(390, 844),
      progress: Progress(knowsHowTo: true),
    );
    await tapAndSettle(tester, find.byType(PillButton).first);
    await tapAndSettle(tester, find.byKey(const ValueKey('stage1')));
    await tester.tapAt(const Offset(195, 500));
    await tester.pump();
    final flight = game(tester);
    for (var i = 0; i < 20; i++) {
      // Climbing and drifting sideways.
      flight.round.flight
        ..x = 150 + i * 6
        ..y = 600 - i * 9
        ..vx = 0
        ..vy = 0;
      await tester.pump(const Duration(milliseconds: 50));
    }
    final trail = flight.children.whereType<TrailComponent>().single;
    expect(TrailComponent.diameter, 7);
    final dots = trail.dots;
    expect(dots.length, greaterThan(5));
    for (var i = 1; i < dots.length; i++) {
      expect((dots[i] - dots[i - 1]).distance, closeTo(19, 0.01));
    }
    await tester.pumpWidget(const SizedBox());
  });

  for (final still in [true, false]) {
    testWidgets('the master screen\'s confetti is '
        '${still ? 'still with reduced motion' : 'falling'}', (tester) async {
      if (still) {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(disableAnimations: true);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
      }
      await open(
        tester,
        const Size(390, 844),
        progress: Progress(
          masterShown: true,
          foundCuts: {
            'neck',
            'kata_rosu',
            'kata',
            'rosu',
            'hire',
            'bara',
            'momo',
            'soto_momo',
          },
        ),
      );
      await tester.runAsync(() async {
        await content.loadGuide();
        await content.loadMaster();
        await content.loadLook('gold');
      });
      await tapAndSettle(tester, findText('ずかん'));
      await tester.ensureVisible(findText('部位マスター！'));
      await tapAndSettle(tester, findText('部位マスター！'));
      expect(find.byType(MasterScreen), findsOneWidget);
      final confetti = find.byWidgetPredicate(
        (w) =>
            w is RawImage &&
            w.image != null &&
            w.image!.isCloneOf(content.images.fromCache('confetti.webp')),
      );
      expect(confetti, still ? findsOneWidget : findsNothing);
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('confetti falls over right answers only', (tester) async {
    await open(
      tester,
      const Size(390, 844),
      progress: Progress(knowsHowTo: true),
    );
    await tester.runAsync(() => content.loadConfetti());
    await tapAndSettle(tester, find.byType(PillButton).first);
    await tapAndSettle(tester, find.byKey(const ValueKey('stage1')));
    expect(find.byType(Confetti), findsNothing, reason: 'not in flight');
    await landOn(tester);
    expect(find.byType(Confetti), findsOneWidget);
    await goOn(tester);
    expect(find.byType(Confetti), findsNothing);
    final target = game(tester).round.target;
    await landOn(
      tester,
      cut: content.cuts.keys.firstWhere(
        (c) => c != target && !game(tester).round.alsoCorrect.contains(c),
      ),
    );
    expect(find.byType(Confetti), findsNothing, reason: 'a miss');
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('with reduced motion, screens appear without fading', (
    tester,
  ) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await open(tester, const Size(390, 844));
    await tapAndSettle(tester, find.byType(SettingsButton));
    final fades = tester.widgetList<FadeTransition>(
      find.ancestor(
        of: find.byType(SettingsScreen),
        matching: find.byType(FadeTransition),
      ),
    );
    expect(fades, isNotEmpty);
    for (final fade in fades) {
      expect(fade.opacity.value, 1);
    }
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets('screens fade in otherwise', (tester) async {
    await open(tester, const Size(390, 844));
    await tester.tap(find.byType(SettingsButton));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    final fade = tester.widget<FadeTransition>(
      find
          .ancestor(
            of: find.byType(SettingsScreen),
            matching: find.byType(FadeTransition),
          )
          .first,
    );
    expect(fade.opacity.value, inExclusiveRange(0, 1));
    await tester.pumpWidget(const SizedBox());
  });
}
