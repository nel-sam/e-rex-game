import 'dart:math';

import 'package:flutter/widgets.dart';

import '../content.dart';
import '../game/pig_painter.dart';
import 'illustrations.dart';
import 'style.dart';

/// Marks the widget the rays of a [SunburstBackground] meet behind.
class RayAnchor {
  final _key = GlobalKey();
}

/// The green background of the level-up and master screens (mockups 18 and
/// 21), with rays meeting behind the child wrapped in [RayCentre].
class SunburstBackground extends StatefulWidget {
  const SunburstBackground({
    super.key,
    required this.builder,
    this.confetti = false,
  });

  /// Builds the screen. Wrap the picture in a [RayCentre] with the anchor.
  final Widget Function(BuildContext context, RayAnchor rays) builder;
  final bool confetti;

  @override
  State<SunburstBackground> createState() => _SunburstBackgroundState();
}

class _SunburstBackgroundState extends State<SunburstBackground> {
  final _anchor = RayAnchor();

  /// Where the rays meet, once the picture has been laid out.
  final _centre = ValueNotifier<Offset?>(null);

  @override
  void dispose() {
    _centre.dispose();
    super.dispose();
  }

  void _measure(Duration _) {
    if (!mounted) return;
    final self = context.findRenderObject();
    final target = _anchor._key.currentContext?.findRenderObject();
    if (self is! RenderBox || target is! RenderBox || !target.hasSize) return;
    _centre.value = target.localToGlobal(
      target.size.center(Offset.zero),
      ancestor: self,
    );
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback(_measure);
    return CustomPaint(
      painter: _Sunburst(centre: _centre, confetti: widget.confetti),
      child: widget.builder(context, _anchor),
    );
  }
}

/// Marks where the rays of a [SunburstBackground] meet.
class RayCentre extends StatelessWidget {
  const RayCentre({super.key, required this.link, required this.child});

  final RayAnchor link;
  final Widget child;

  @override
  Widget build(BuildContext context) =>
      KeyedSubtree(key: link._key, child: child);
}

class _Sunburst extends CustomPainter {
  _Sunburst({required this.centre, this.confetti = false})
    : super(repaint: centre);

  static const _light = Color(0xFF84CB60);
  static const _rays = 18;

  final ValueNotifier<Offset?> centre;

  /// A few scattered pieces of paper, as in mockup 21.
  final bool confetti;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = Palette.green);
    final centre =
        this.centre.value ?? Offset(size.width / 2, size.height * 0.4);
    final reach = size.longestSide * 2;
    final light = Paint()..color = _light;
    const step = 2 * pi / _rays;
    for (var i = 0; i < _rays; i++) {
      final a = i * step - pi / 2 + step / 4;
      canvas.drawPath(
        Path()
          ..moveTo(centre.dx, centre.dy)
          ..lineTo(centre.dx + cos(a) * reach, centre.dy + sin(a) * reach)
          ..lineTo(
            centre.dx + cos(a + step / 2) * reach,
            centre.dy + sin(a + step / 2) * reach,
          )
          ..close(),
        light,
      );
    }
    if (confetti) _paintConfetti(canvas, centre);
  }

  void _paintConfetti(Canvas canvas, Offset centre) {
    // Placed around the circle, as in the mockup.
    const pieces = [
      (-158.0, -40.0, Palette.yellow, 0.0),
      (-130.0, 37.0, Palette.white, 1.4),
      (-176.0, 117.0, Color(0xFFF0928C), 0.2),
      (118.0, 85.0, Color(0xFF8FD0C4), -0.6),
      (150.0, -50.0, Palette.yellow, 0.7),
    ];
    for (final (dx, dy, color, angle) in pieces) {
      canvas.save();
      canvas.translate(centre.dx + dx, centre.dy + dy);
      canvas.rotate(angle);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-7, -4.5, 14, 9),
          const Radius.circular(2.5),
        ),
        Paint()..color = color,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_Sunburst old) =>
      old.centre != centre || old.confetti != confetti;
}

/// ブイちゃん in [look], floating gently and beating its wings now and then.
/// Fills its box: the character canvas is scaled to fit it.
class FloatingPig extends StatefulWidget {
  const FloatingPig({super.key, required this.content, required this.look});

  final GameContent content;
  final String look;

  @override
  State<FloatingPig> createState() => _FloatingPigState();
}

class _FloatingPigState extends State<FloatingPig>
    with SingleTickerProviderStateMixin {
  late final _float = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _float.reset();
    } else if (!_float.isAnimating) {
      _float.repeat();
    }
  }

  @override
  void dispose() {
    _float.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(painter: Illustration(_paint, repaint: _float)),
  );

  void _paint(Canvas canvas, Size size) {
    final images = widget.content.images;
    if (!images.containsKey('${widget.look}_front_happy.webp')) return;
    final scale = min(
      size.width / PigPainter.canvasSize.width,
      size.height / PigPainter.canvasSize.height,
    );
    final moving = _float.isAnimating;
    final wave = moving ? sin(_float.value * 2 * pi) : 0.0;
    // Two quick beats once per float.
    final beat = moving && _float.value < 0.25
        ? (1 - cos(_float.value * 8 * pi)) * 0.12
        : 0.0;
    drawPig(
      canvas,
      widget.content,
      PigView.front,
      look: widget.look,
      // The body sits a little below the middle of the canvas.
      at: Offset(
        size.width / 2,
        size.height / 2 +
            (PigPainter.origin.dy - PigPainter.canvasSize.height / 2) * scale +
            wave * 5,
      ),
      scale: scale,
      wingAngle: beat,
    );
  }
}

/// [child] on a white disc, as on the level-up and master screens.
class WhiteDisc extends StatelessWidget {
  const WhiteDisc({super.key, required this.diameter, required this.child});

  final double diameter;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: diameter,
    height: diameter,
    decoration: const BoxDecoration(
      color: Palette.white,
      shape: BoxShape.circle,
    ),
    // The pig is wider than tall, so it fills most of the width.
    padding: EdgeInsets.symmetric(
      horizontal: diameter * 0.02,
      vertical: diameter * 0.12,
    ),
    child: child,
  );
}

/// Grows [child] in with a small bounce, once. Still with reduced motion.
class PopIn extends StatefulWidget {
  const PopIn({super.key, required this.child});

  final Widget child;

  @override
  State<PopIn> createState() => _PopInState();
}

class _PopInState extends State<PopIn> with SingleTickerProviderStateMixin {
  late final _grow = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 520),
  );
  late final _scale = CurvedAnimation(
    parent: _grow,
    curve: Curves.elasticOut,
  ).drive(Tween(begin: 0.4, end: 1.0));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _grow.value = 1;
    } else if (_grow.value == 0) {
      _grow.forward();
    }
  }

  @override
  void dispose() {
    _grow.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      ScaleTransition(scale: _scale, child: widget.child);
}
