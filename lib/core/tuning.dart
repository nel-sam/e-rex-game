import 'chart.dart';

/// Values from assets/data/tuning.json, in design units and seconds.
class Tuning {
  Tuning({
    required this.flight,
    required this.approach,
    required this.rules,
    required this.windStages,
    required this.birdStages,
  });

  factory Tuning.fromJson(Map<String, dynamic> json) => Tuning(
    flight: FlightTuning.fromJson(json['flight'] as Map<String, dynamic>),
    approach: ApproachTuning.fromJson(json['approach'] as Map<String, dynamic>),
    rules: RulesTuning.fromJson(json['rules'] as Map<String, dynamic>),
    windStages: _stages(json['wind']),
    birdStages: _stages(json['birds']),
  );

  final FlightTuning flight;
  final ApproachTuning approach;
  final RulesTuning rules;

  /// Stages where wind blows and where birds fly.
  final Set<int> windStages;
  final Set<int> birdStages;

  static Set<int> _stages(dynamic json) => {
    for (final s in (json as Map<String, dynamic>)['stages'] as List) s as int,
  };
}

class RulesTuning {
  RulesTuning.fromJson(Map<String, dynamic> json)
    : livesPerStage = json['livesPerStage'] as int,
      questionsPerStage = (json['questionsPerStage'] as Map<String, dynamic>)
          .map((k, v) => MapEntry(int.parse(k), v is int ? v : null)),
      pointsBest = json['pointsBest'] as int,
      pointsAlsoCorrect = json['pointsAlsoCorrect'] as int,
      pointsPerLevel = json['pointsPerLevel'] as int,
      maxLevel = json['maxLevel'] as int;

  final int livesPerStage;

  /// How many questions each stage asks. Null means every question there is.
  final Map<int, int?> questionsPerStage;
  final int pointsBest;
  final int pointsAlsoCorrect;
  final int pointsPerLevel;
  final int maxLevel;
}

class FlightTuning {
  FlightTuning.fromJson(Map<String, dynamic> json)
    : gravity = _d(json, 'gravity'),
      flapVelocity = _d(json, 'flapVelocity'),
      maxFallSpeed = _d(json, 'maxFallSpeed'),
      steerAcceleration = _d(json, 'steerAcceleration'),
      maxSteerSpeed = _d(json, 'maxSteerSpeed'),
      steerDamping = _d(json, 'steerDamping'),
      start = Pt(
        ((json['startPosition'] as List)[0] as num).toDouble(),
        ((json['startPosition'] as List)[1] as num).toDouble(),
      ),
      reticleOffsetY = _d(json, 'reticleOffsetY'),
      tapDeadZone = _d(json, 'tapDeadZone'),
      tapShiftRatio = _d(json, 'tapShiftRatio'),
      tapShiftMax = _d(json, 'tapShiftMax'),
      tapGlideSeconds = _d(json, 'tapGlideSeconds');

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
  final double pan;
  final double lockOnSeconds;
}

double _d(Map<String, dynamic> json, String key) =>
    (json[key] as num).toDouble();
