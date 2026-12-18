import 'dart:math';
import 'dart:ui';

enum PigView {
  front(rightPivot: Offset(220, 156), leftPivot: Offset(80, 156)),
  back(rightPivot: Offset(180, 156), leftPivot: Offset(120, 156));

  const PigView({required this.rightPivot, required this.leftPivot});

  /// Where the wings join the body, on the character canvas.
  final Offset rightPivot;
  final Offset leftPivot;
}

/// Puts the body and the two wings together on the 300 x 240 character canvas.
class PigPainter {
  const PigPainter({
    required this.body,
    required this.wing,
    required this.view,
  });

  static const canvasSize = Size(300, 240);

  /// The middle of the character, used as its position in the game.
  static const origin = Offset(150, 132);

  /// Feet, measured down from [origin].
  static const feet = 94.0;

  /// A light outline for a look whose dark clothes would vanish against a
  /// dark sky: the golden pig's black T-shirt and wings at night and in
  /// space.
  static Color? haloFor(String look, {required bool darkBackground}) =>
      darkBackground && look == 'gold' ? const Color(0xF2FFFFFF) : null;

  static const _wingSize = Size(110, 150);
  static const _wingPivot = Offset(24, 94);
  static final _paint = Paint()..filterQuality = FilterQuality.medium;

  final Image body;
  final Image wing;
  final PigView view;

  /// Paints on the character canvas. Positive [wingAngle] (radians) swings
  /// both wings down; 0 is the rest pose. A [halo] colour draws an outline
  /// of that colour around the whole character.
  void paint(Canvas canvas, {double wingAngle = 0, Color? halo}) {
    if (halo != null) {
      canvas.saveLayer(
        null,
        Paint()
          ..imageFilter = ImageFilter.dilate(radiusX: 5, radiusY: 5)
          ..colorFilter = ColorFilter.mode(halo, BlendMode.srcIn),
      );
      _layers(canvas, wingAngle);
      canvas.restore();
    }
    _layers(canvas, wingAngle);
  }

  void _layers(Canvas canvas, double wingAngle) {
    if (view == PigView.back) _image(canvas, body, Offset.zero & canvasSize);
    _wing(canvas, view.rightPivot, wingAngle, mirrored: false);
    _wing(canvas, view.leftPivot, wingAngle, mirrored: true);
    if (view == PigView.front) _image(canvas, body, Offset.zero & canvasSize);
  }

  void _wing(
    Canvas canvas,
    Offset pivot,
    double angle, {
    required bool mirrored,
  }) {
    canvas.save();
    canvas.translate(pivot.dx, pivot.dy);
    if (mirrored) canvas.scale(-1, 1);
    canvas.rotate(angle);
    _image(canvas, wing, -_wingPivot & _wingSize);
    canvas.restore();
  }

  void _image(Canvas canvas, Image image, Rect target) {
    canvas.drawImageRect(
      image,
      Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
      target,
      _paint,
    );
  }
}

/// One wing beat: a quick push down, then a slower return to rest.
class WingBeat {
  static const _down = 0.10;
  static const _up = 0.26;
  static const _swing = 58 * pi / 180;

  double _time = _down + _up;

  bool get active => _time < _down + _up;

  /// 0 at rest, 1 with the wings fully down.
  double get amount {
    if (!active) return 0;
    if (_time < _down) return sin(_time / _down * pi / 2);
    return (1 + cos((_time - _down) / _up * pi)) / 2;
  }

  double get angle => amount * _swing;

  void start() => _time = 0;
  void update(double dt) => _time += dt;
}
