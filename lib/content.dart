import 'dart:convert';

import 'package:flame/cache.dart';
import 'package:flutter/services.dart';

import 'core/chart.dart';
import 'core/cuts.dart';
import 'core/furigana.dart';
import 'core/looks.dart';
import 'core/stage_run.dart';
import 'core/tuning.dart';

/// Data and artwork the game needs.
class GameContent {
  GameContent({
    required this.chart,
    required this.cuts,
    required this.questions,
    required this.tuning,
    required this.levelUpText,
    required this.readings,
    required this.images,
  });

  /// Needed before the first frame. Keep this list short: it delays the start.
  static const startupImages = [
    'cloud_base.webp',
    'cloud_face.webp',
    'cloud_puff_1.webp',
    'cloud_puff_2.webp',
    'baby_wing.webp',
    'baby_front_happy.webp',
    'hills_and_shop.webp',
    'erex_logo.webp',
  ];

  /// Loaded while the title is on screen. Needed to explain and to fly.
  static const flightImages = [
    'cloud_bank_1.webp',
    'cloud_bank_2.webp',
    'reticle.webp',
    'tap_hand.webp',
    'erex_mark.webp',
    'baby_back.webp',
    'baby_front_oops.webp',
    'life_full.webp',
    'life_empty.webp',
    'food_tonkatsu.webp',
    'food_curry.webp',
    'baby_card.webp',
    'steer_arrow_white.webp',
    'steer_arrow_yellow.webp',
    'flap_lines.webp',
    'pilot_card.webp',
    'butterfly_card.webp',
    'origami_card.webp',
  ];

  /// Loaded when a stage starts: its sky and obstacles.
  static const stageImages = {
    2: ['gust.webp', 'leaf.webp', 'steer_arrow_green.webp', 'sun.webp'],
    3: [
      'stars_night.webp',
      'fall_arrow.webp',
      'moon.webp',
      'bird.webp',
      'bird_bumped.webp',
      'warning.webp',
      'star.webp',
    ],
    4: [
      'stars_space.webp',
      'fall_arrow.webp',
      'steer_arrow_green.webp',
      'planet.webp',
      'gust.webp',
      'leaf.webp',
      'bird_helmet.webp',
      'warning.webp',
      'star.webp',
    ],
  };

  /// The parts of a look, put together by PigPainter.
  static List<String> lookImages(String look) => [
    for (final part in ['back', 'wing', 'front_happy', 'front_oops'])
      '${look}_$part.webp',
  ];

  /// Loads a look's parts. The first look is loaded with the flight images.
  Future<void> loadLook(String look) => images.loadAll(lookImages(look));

  /// Every look's parts and card, for the outfit screen.
  Future<void> loadCloset() => images.loadAll([
    for (final look in tuning.looks.all) ...[
      ...lookImages(look.id),
      '${look.id}_card.webp',
    ],
  ]);

  /// Everything the obstacles page (mockup 17) shows.
  Future<void> loadObstacles() => images.loadAll(
    {
      for (final stage in const [2, 3, 4]) ...?stageImages[stage],
      'pilot_card.webp',
      'origami_card.webp',
      'erex_mark.webp',
    }.toList(),
  );

  /// The cut guide's star field.
  Future<void> loadGuide() => images.loadAll(const ['stars_cut_guide.webp']);

  /// Confetti for the master screen: the still arrangement for reduced
  /// motion and the pieces that fall otherwise.
  static const confettiPieces = [
    'confetti_piece_1.webp',
    'confetti_piece_2.webp',
    'confetti_piece_3.webp',
    'confetti_piece_4.webp',
    'confetti_piece_5.webp',
  ];

  /// The confetti, for the master screen and correct answers (mockups 05,
  /// 11 and 21).
  Future<void> loadConfetti() =>
      images.loadAll(['confetti.webp', ...confettiPieces]);

  Future<void> loadMaster() => loadConfetti();

  Future<void> loadStage(int stage) =>
      images.loadAll(stageImages[stage] ?? const []);

  /// The picture for a question's dish, such as food/curry, if supplied.
  String? questionArt(Question question) {
    final art = question.art;
    if (art == null) return null;
    final name = '${art.replaceAll('/', '_')}.webp';
    return images.containsKey(name) ? name : null;
  }

  /// Food pictures for dishes, by the dish's Japanese name.
  static const dishArt = {
    'とんかつ': 'food_tonkatsu.webp',
    'カレー': 'food_curry.webp',
  };

  final CutChart chart;

  /// In the order of cuts.json, which is the order of the cut guide.
  final Map<String, Cut> cuts;
  final List<Question> questions;
  final Tuning tuning;

  /// What the level-up screen says about each look it unlocks, by look id.
  final Map<String, LevelUpText> levelUpText;

  /// The supplied furigana for Japanese text: furigana_ja.json for the
  /// language file, furigana_data_ja.json for the data files.
  final Readings readings;
  final Images images;

  static Future<GameContent> load() async {
    Future<Map<String, dynamic>> json(String name) async =>
        jsonDecode(await rootBundle.loadString('assets/data/$name.json'))
            as Map<String, dynamic>;

    final images = Images();
    final (chart, cuts, questions, tuning, levelUp, ui, data, _) = await (
      json('chart_regions'),
      json('cuts'),
      json('questions'),
      json('tuning'),
      json('level_up_text'),
      json('furigana_ja'),
      json('furigana_data_ja'),
      images.loadAll(startupImages),
    ).wait;
    return GameContent(
      chart: CutChart.fromJson(chart),
      cuts: {
        for (final c in cuts['cuts'] as List)
          (c as Map<String, dynamic>)['id'] as String: Cut.fromJson(c),
      },
      questions: [
        for (final q in questions['questions'] as List)
          Question.fromJson(q as Map<String, dynamic>),
      ],
      tuning: Tuning.fromJson(tuning),
      levelUpText: LevelUpText.parse(levelUp),
      readings: Readings([...annotatedStrings(ui), ...annotatedStrings(data)]),
      images: images,
    );
  }

  /// Every string in a furigana file, leaving out notes such as _notation.
  static Iterable<String> annotatedStrings(Object? json) sync* {
    switch (json) {
      case String text:
        yield text;
      case List<dynamic> list:
        for (final item in list) {
          yield* annotatedStrings(item);
        }
      case Map<String, dynamic> map:
        for (final MapEntry(:key, :value) in map.entries) {
          if (!key.startsWith('_')) yield* annotatedStrings(value);
        }
    }
  }

  /// What a stage asks for: every cut by name in stages 1 and 2, and the
  /// questions listed for the stage in stages 3 and 4. tuning.json can limit
  /// how many.
  List<Ask> asksFor(int stage) {
    final asks = stage <= 2
        ? [for (final id in cuts.keys) Ask.cut(id)]
        : [
            for (final q in questions)
              if (q.stage == stage) Ask.question(q),
          ];
    final limit = tuning.rules.questionsPerStage[stage];
    if (limit == null || limit >= asks.length) return asks;
    return (asks..shuffle()).take(limit).toList();
  }

  /// The first dish of [cut] that has a picture.
  String? dishArtFor(Cut cut) {
    for (final dish in cut.dishes) {
      final art = dishArt[dish.ja];
      if (art != null) return art;
    }
    return null;
  }

  bool get readyToFly => flightImages.every(images.containsKey);

  Future<void> loadFlight() => images.loadAll(flightImages);
}
