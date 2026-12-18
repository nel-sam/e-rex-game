import 'chart.dart';
import 'looks.dart';

/// Values from assets/data/tuning.json, in design units and seconds.
class Tuning {
  Tuning({
    required this.flight,
    required this.approach,
    required this.rules,
    required this.wind,
    required this.birds,
    required this.looks,
  });

  factory Tuning.fromJson(Map<String, dynamic> json) {
    final rules = RulesTuning.fromJson(json['rules'] as Map<String, dynamic>);
    return Tuning(
      flight: FlightTuning.fromJson(json['flight'] as Map<String, dynamic>),
      approach: ApproachTuning.fromJson(
        json['approach'] as Map<String, dynamic>,
      ),
      rules: rules,
      wind: WindTuning.fromJson(json['wind'] as Map<String, dynamic>),
      birds: BirdTuning.fromJson(json['birds'] as Map<String, dynamic>),
      looks: Looks([
        for (final look in json['looks'] as List)
          Look.fromJson(look as Map<String, dynamic>),
      ], rules),
    );
  }

  final FlightTuning flight;
  final ApproachTuning approach;
  final RulesTuning rules;

  final WindTuning wind;
  final BirdTuning birds;

  /// Wings and the golden pig, in the order of the outfit screen.
  final Looks looks;

  Set<int> get windStages => wind.stages;
  Set<int> get birdStages => birds.stages;
}

/// When an obstacle starts: in which stages, and from which question.
class ObstacleStart {
  ObstacleStart.fromJson(Map<String, dynamic> json)
    : stages = {for (final s in json['stages'] as List) s as int},
      firstQuestion = (json['firstQuestionByStage'] as Map<String, dynamic>)
          .map((k, v) => MapEntry(int.parse(k), v as int));

  final Set<int> stages;

  /// The question number, counting from 1, where it first appears.
  final Map<int, int> firstQuestion;

  /// True from the first question set for [stage] onwards.
  bool activeAt(int stage, int questionNumber) =>
      stages.contains(stage) && questionNumber >= (firstQuestion[stage] ?? 1);
}

class WindTuning extends ObstacleStart {
  WindTuning.fromJson(super.json)
    : driftAcceleration = _d(json, 'driftAcceleration'),
      gustSeconds = _range(json, 'gustSeconds'),
      pauseSeconds = _range(json, 'pauseSeconds'),
      warningSeconds = _d(json, 'warningSeconds'),
      super.fromJson();

  final double driftAcceleration;
  final (double, double) gustSeconds;
  final (double, double) pauseSeconds;
  final double warningSeconds;
}

class BirdTuning extends ObstacleStart {
  BirdTuning.fromJson(super.json)
    : speed = _range(json, 'speed'),
      maxOnScreen = json['maxOnScreen'] as int,
      warningSeconds = _d(json, 'warningSeconds'),
      bumpDropVelocity = _d(json, 'bumpDropVelocity'),
      stunSeconds = _d(json, 'stunSeconds'),
      invulnerableSeconds = _d(json, 'invulnerableSeconds'),
      super.fromJson();

  final (double, double) speed;
  final int maxOnScreen;
  final double warningSeconds;
  final double bumpDropVelocity;
  final double stunSeconds;
  final double invulnerableSeconds;
}

(double, double) _range(Map<String, dynamic> json, String key) {
  final list = json[key] as List;
  return ((list[0] as num).toDouble(), (list[1] as num).toDouble());
}

class RulesTuning {
  RulesTuning.fromJson(Map<String, dynamic> json)
    : livesPerStage = json['livesPerStage'] as int,
      questionsPerStage = (json['questionsPerStage'] as Map<String, dynamic>)
          .map((k, v) => MapEntry(int.parse(k), v is int ? v : null)),
      pointsBest = json['pointsBest'] as int,
      pointsAlsoCorrect = json['pointsAlsoCorrect'] as int,
      pointsPerLevel = json['pointsPerLevel'] as int,
      targetMargin = (json['targetMargin'] as num? ?? 0).toDouble(),
      maxLevel = json['maxLevel'] as int;

  final int livesPerStage;

  /// How many questions each stage asks. Null means every question there is.
  final Map<int, int?> questionsPerStage;
  final int pointsBest;
  final int pointsAlsoCorrect;
  final int pointsPerLevel;
  final int maxLevel;

  /// A landing this close to the target cut (chart units) counts as on it,
  /// so small cuts are fair to hit.
  final double targetMargin;
}

class FlightTuning {
  const FlightTuning({
    required this.gravity,
    required this.flapVelocity,
    required this.maxFallSpeed,
    required this.steerAcceleration,
    required this.maxSteerSpeed,
    required this.steerDamping,
    required this.start,
    required this.reticleOffsetY,
    required this.tapDeadZone,
    required this.tapShiftRatio,
    required this.tapShiftMax,
    required this.tapGlideSeconds,
  });

  FlightTuning.fromJson(Map<String, dynamic> json)
    : this(
        gravity: _d(json, 'gravity'),
        flapVelocity: _d(json, 'flapVelocity'),
        maxFallSpeed: _d(json, 'maxFallSpeed'),
        steerAcceleration: _d(json, 'steerAcceleration'),
        maxSteerSpeed: _d(json, 'maxSteerSpeed'),
        steerDamping: _d(json, 'steerDamping'),
        start: Pt(
          ((json['startPosition'] as List)[0] as num).toDouble(),
          ((json['startPosition'] as List)[1] as num).toDouble(),
        ),
        reticleOffsetY: _d(json, 'reticleOffsetY'),
        tapDeadZone: _d(json, 'tapDeadZone'),
        tapShiftRatio: _d(json, 'tapShiftRatio'),
        tapShiftMax: _d(json, 'tapShiftMax'),
        tapGlideSeconds: _d(json, 'tapGlideSeconds'),
      );

  /// The same values, with the ones a wing perk changes replaced.
  FlightTuning copyWith({
    double? gravity,
    double? flapVelocity,
    double? steerAcceleration,
    double? maxSteerSpeed,
  }) => FlightTuning(
    gravity: gravity ?? this.gravity,
    flapVelocity: flapVelocity ?? this.flapVelocity,
    maxFallSpeed: maxFallSpeed,
    steerAcceleration: steerAcceleration ?? this.steerAcceleration,
    maxSteerSpeed: maxSteerSpeed ?? this.maxSteerSpeed,
    steerDamping: steerDamping,
    start: start,
    reticleOffsetY: reticleOffsetY,
    tapDeadZone: tapDeadZone,
    tapShiftRatio: tapShiftRatio,
    tapShiftMax: tapShiftMax,
    tapGlideSeconds: tapGlideSeconds,
  );

  final double gravity;
  final double flapVelocity;
  final double maxFallSpeed;
  final double steerAcceleration;
  final double maxSteerSpeed;

  /// Share of sideways speed kept per 1/60 second when not steering.
  final double steerDamping;
  final Pt start;
  final double reticleOffsetY;

  /// A tap this close to the pig's middle flaps straight up.
  final double tapDeadZone;

  /// Share of the distance to a tap that the pig drifts towards it.
  final double tapShiftRatio;

  /// The most one tap can shift the pig.
  final double tapShiftMax;

  /// How quickly that drift fades. Larger is slower and smoother.
  final double tapGlideSeconds;
}

class ApproachTuning {
  ApproachTuning.fromJson(Map<String, dynamic> json)
    : secondsByStage = (json['secondsByStage'] as Map<String, dynamic>).map(
        (k, v) => MapEntry(int.parse(k), (v as num).toDouble()),
      ),
      startScale = _d(json, 'chartStartScale'),
      endScale = _d(json, 'chartEndScale'),
      pan = _d(json, 'chartPan'),
      lockOnSeconds = _d(json, 'lockOnWarningSeconds');

  final Map<int, double> secondsByStage;

  /// Chart sizes, where 1 is the full size in the mockups.
  final double startScale;
  final double endScale;

  /// How far the close-up chart moves against the pig, per unit it steers.
  /// The game moves it more when needed to keep every cut in reach.
  final double pan;
  final double lockOnSeconds;
}

double _d(Map<String, dynamic> json, String key) =>
    (json[key] as num).toDouble();
