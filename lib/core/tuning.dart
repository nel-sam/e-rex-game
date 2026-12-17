import 'chart.dart';

/// Values from assets/data/tuning.json, in design units and seconds.
class Tuning {
  Tuning({required this.flight, required this.approach});

  factory Tuning.fromJson(Map<String, dynamic> json) => Tuning(
    flight: FlightTuning.fromJson(json['flight'] as Map<String, dynamic>),
    approach: ApproachTuning.fromJson(json['approach'] as Map<String, dynamic>),
  );

  final FlightTuning flight;
  final ApproachTuning approach;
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
      reticleOffsetY = _d(json, 'reticleOffsetY');

  final double gravity;
  final double flapVelocity;
  final double maxFallSpeed;
  final double steerAcceleration;
  final double maxSteerSpeed;

  /// Share of sideways speed kept per 1/60 second when not steering.
  final double steerDamping;
  final Pt start;
  final double reticleOffsetY;
}

class ApproachTuning {
  ApproachTuning.fromJson(Map<String, dynamic> json)
    : secondsByStage = (json['secondsByStage'] as Map<String, dynamic>).map(
        (k, v) => MapEntry(int.parse(k), (v as num).toDouble()),
      ),
      startScale = _d(json, 'chartStartScale'),
      lockOnSeconds = _d(json, 'lockOnWarningSeconds');

  final Map<int, double> secondsByStage;
  final double startScale;
  final double lockOnSeconds;
}

double _d(Map<String, dynamic> json, String key) =>
    (json[key] as num).toDouble();
