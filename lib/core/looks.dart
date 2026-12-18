import 'cuts.dart';
import 'progress.dart';
import 'tuning.dart';

/// Small changes to how the pig flies. Each value multiplies the one in
/// tuning.json, so 1 leaves it as it is.
class Perk {
  const Perk({
    this.gravity = 1,
    this.flapVelocity = 1,
    this.steerAcceleration = 1,
    this.maxSteerSpeed = 1,
    this.windDrift = 1,
  });

  Perk.fromJson(Map<String, dynamic> json)
    : gravity = _factor(json, 'gravity'),
      flapVelocity = _factor(json, 'flapVelocity'),
      steerAcceleration = _factor(json, 'steerAcceleration'),
      maxSteerSpeed = _factor(json, 'maxSteerSpeed'),
      windDrift = _factor(json, 'windDrift');

  static const none = Perk();

  final double gravity;
  final double flapVelocity;
  final double steerAcceleration;
  final double maxSteerSpeed;

  /// How strongly wind pushes the pig.
  final double windDrift;

  /// [flight] with this perk applied.
  FlightTuning apply(FlightTuning flight) => flight.copyWith(
    gravity: flight.gravity * gravity,
    flapVelocity: flight.flapVelocity * flapVelocity,
    steerAcceleration: flight.steerAcceleration * steerAcceleration,
    maxSteerSpeed: flight.maxSteerSpeed * maxSteerSpeed,
  );

  static double _factor(Map<String, dynamic> json, String key) =>
      (json[key] as num?)?.toDouble() ?? 1;
}

/// One set of wings (or the golden pig), from the looks in tuning.json.
class Look {
  Look.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      name = LocalText.fromJson(json['name'] as Map<String, dynamic>),
      level = json['level'] as int,
      perk = Perk.fromJson(json['perk'] as Map<String, dynamic>),
      perkText = LocalText.fromJson(json['perkText'] as Map<String, dynamic>),
      unlockedByAllStages = json.containsKey('alsoUnlockedBy');

  final String id;
  final LocalText name;

  /// The level that unlocks it.
  final int level;
  final Perk perk;
  final LocalText perkText;

  /// Also unlocked by finishing every stage: the golden pig.
  final bool unlockedByAllStages;
}

/// What the level-up screen says about a look when it unlocks, from
/// assets/data/level_up_text.json.
class LevelUpText {
  LevelUpText.fromJson(Map<String, dynamic> json)
    : name = LocalText.fromJson(json['levelUpName'] as Map<String, dynamic>),
      text = LocalText.fromJson(json['levelUpText'] as Map<String, dynamic>);

  final LocalText name;
  final LocalText text;

  /// By look id.
  static Map<String, LevelUpText> parse(Map<String, dynamic> json) => {
    for (final look in json['looks'] as List)
      (look as Map<String, dynamic>)['id'] as String: LevelUpText.fromJson(
        look,
      ),
  };
}

/// Levels from points, and which looks they unlock.
class Looks {
  Looks(this.all, this.rules);

  /// In the order of tuning.json, which is the order of the outfit screen.
  final List<Look> all;
  final RulesTuning rules;

  Look get first => all.first;

  Look byId(String id) =>
      all.firstWhere((look) => look.id == id, orElse: () => first);

  int levelFor(int points) =>
      (1 + points ~/ rules.pointsPerLevel).clamp(1, rules.maxLevel);

  /// Correct answers still needed for the next level, or null at the top.
  int? answersToNextLevel(int points) {
    if (levelFor(points) >= rules.maxLevel) return null;
    final left = rules.pointsPerLevel - points % rules.pointsPerLevel;
    return (left / rules.pointsBest).ceil();
  }

  /// How far through the current level, from 0 to 1.
  double levelProgress(int points) => levelFor(points) >= rules.maxLevel
      ? 1
      : points % rules.pointsPerLevel / rules.pointsPerLevel;

  bool isUnlocked(Look look, Progress progress) =>
      look.level <= levelFor(progress.points) ||
      (look.unlockedByAllStages && progress.allStagesCleared);

  List<Look> unlocked(Progress progress) => [
    for (final look in all)
      if (isUnlocked(look, progress)) look,
  ];

  /// The look being worn. A look that is no longer unlocked, or unknown,
  /// falls back to the first.
  Look worn(Progress progress) {
    final look = byId(progress.wearing);
    return isUnlocked(look, progress) ? look : first;
  }
}
