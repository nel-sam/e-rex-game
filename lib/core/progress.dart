import 'round.dart';
import 'tuning.dart';

/// Everything the game remembers between visits. Saved on the device only.
class Progress {
  Progress({
    this.knowsHowTo = false,
    Set<int>? clearedStages,
    Set<String>? foundCuts,
    this.points = 0,
    Set<String>? seenHints,
    this.wearing = 'baby',
    this.masterShown = false,
    this.language,
    this.muted = false,
    this.furigana = true,
  }) : clearedStages = clearedStages ?? {},
       foundCuts = foundCuts ?? {},
       seenHints = seenHints ?? {};

  /// Reads saved progress. Damaged or unknown data gives a fresh start, and
  /// fields from other versions are read where they still make sense.
  factory Progress.fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return Progress();
    final saved = json['version'];
    if (saved is! int || saved < 1) return Progress();
    // Version 1 is the first format. Upgrades from older versions go here.
    return Progress(
      knowsHowTo: json['knowsHowTo'] == true,
      clearedStages: {...?_list(json['clearedStages'])?.whereType<int>()},
      foundCuts: {...?_list(json['foundCuts'])?.whereType<String>()},
      points: switch (json['points']) {
        final int p when p >= 0 => p,
        _ => 0,
      },
      seenHints: {...?_list(json['seenHints'])?.whereType<String>()},
      // Added in milestone 4 without a new version: older saves lack them.
      wearing: switch (json['wearing']) {
        final String id => id,
        _ => 'baby',
      },
      masterShown: json['masterShown'] == true,
      language: switch (json['language']) {
        final String code when languages.contains(code) => code,
        _ => null,
      },
      muted: json['muted'] == true,
      // Added in phase 2 without a new version: older saves lack it, and get
      // the default, on.
      furigana: json['furigana'] != false,
    );
  }

  /// Raise this when the saved format changes, and upgrade in fromJson.
  static const version = 1;
  static const stageCount = 4;

  /// Languages the game can be set to. Japanese is the default.
  static const languages = ['ja', 'en'];

  bool knowsHowTo;
  final Set<int> clearedStages;

  /// Cuts the player has given as the best answer at least once.
  final Set<String> foundCuts;
  int points;

  /// Obstacles whose hint has been shown once: 'wind', 'birds'.
  final Set<String> seenHints;

  /// The look being worn, by its id in tuning.json. Only its perk applies.
  String wearing;

  /// The 部位マスター screen has been shown once.
  bool masterShown;

  /// Chosen in settings: 'ja' or 'en'. Null means the default, Japanese.
  String? language;

  /// Sound is switched off in settings.
  bool muted;

  /// Readings over kanji in Japanese, switched in settings. On by default.
  bool furigana;

  Map<String, dynamic> toJson() => {
    'version': version,
    'knowsHowTo': knowsHowTo,
    'clearedStages': clearedStages.toList()..sort(),
    'foundCuts': foundCuts.toList()..sort(),
    'points': points,
    'seenHints': seenHints.toList()..sort(),
    'wearing': wearing,
    'masterShown': masterShown,
    'language': ?language,
    'muted': muted,
    'furigana': furigana,
  };

  /// Stage 1 is always open. Each later stage opens when the one before it
  /// is finished.
  bool isUnlocked(int stage) => stage == 1 || clearedStages.contains(stage - 1);

  bool get allStagesCleared =>
      clearedStages.containsAll({for (var s = 1; s <= stageCount; s++) s});

  /// Every stage is finished and every cut found, so the 部位マスター screen
  /// is due if it has not been shown.
  bool isMaster(int cutCount) =>
      allStagesCleared && foundCuts.length >= cutCount;

  /// The first stage that is open but not finished, or null when all are.
  int? get currentStage {
    for (var stage = 1; stage <= stageCount; stage++) {
      if (!clearedStages.contains(stage)) return stage;
    }
    return null;
  }

  /// Adds the points for [answer] and returns true if [cut] is a new find.
  bool record(Answer answer, String cut, RulesTuning rules) {
    switch (answer) {
      case Answer.best:
        points += rules.pointsBest;
        return foundCuts.add(cut);
      case Answer.alsoCorrect:
        points += rules.pointsAlsoCorrect;
        return false;
      case Answer.wrong || Answer.offChart:
        return false;
    }
  }

  static List<dynamic>? _list(Object? value) => value is List ? value : null;
}
