import 'dart:math';

import 'package:flutter/widgets.dart';

import 'package:flame/cache.dart';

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
  const SunburstBackground({super.key, required this.builder, this.confetti});

  /// Builds the screen. Wrap the picture in a [RayCentre] with the anchor.
  final Widget Function(BuildContext context, RayAnchor rays) builder;

  /// Where the confetti artwork is loaded, on the master screen (mockup
  /// 21). Null for none.
  final Images? confetti;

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
    final confetti = widget.confetti;
    return CustomPaint(
      painter: _Sunburst(centre: _centre),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (confetti != null) Confetti(confetti),
          widget.builder(context, _anchor),
        ],
      ),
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

/// The rays of effects/rays_level_up and rays_master: 17 rays, each 11
/// degrees wide, meeting behind the picture.
class _Sunburst extends CustomPainter {
  _Sunburst({required this.centre}) : super(repaint: centre);

  static const _light = Color(0xFF82CC5F);

  /// Where each ray starts and ends, in degrees clockwise from the right.
  static const _rays = [
    (0, 11), (22, 33), (44, 55), (66, 77), (88, 99), (110, 121), //
    (132, 143), (154, 165), (176, 187), (198, 209), (220, 231), //
    (242, 253), (264, 275), (286, 297), (308, 319), (330, 341), (352, 363),
  ];

  final ValueNotifier<Offset?> centre;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = Palette.green);
    final centre =
        this.centre.value ?? Offset(size.width / 2, size.height * 0.4);
    final reach = size.longestSide * 2;
    final light = Paint()..color = _light;
    Offset at(int degrees) =>
        centre + Offset.fromDirection(degrees * pi / 180, reach);
    for (final (from, to) in _rays) {
      final a = at(from);
      final b = at(to);
      canvas.drawPath(
        Path()
          ..moveTo(centre.dx, centre.dy)
          ..lineTo(a.dx, a.dy)
          ..lineTo(b.dx, b.dy)
          ..close(),
        light,
      );
    }
  }

  @override
  bool shouldRepaint(_Sunburst old) => old.centre != centre;
}

/// Confetti over a celebration: pieces drifting down, or with reduced
/// motion the still arrangement. Draws nothing until its art has loaded.
class Confetti extends StatelessWidget {
  const Confetti(this.images, {super.key});

  final Images images;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: MediaQuery.disableAnimationsOf(context)
        ? _StillConfetti(images)
        : _FallingConfetti(images),
  );
}

/// effects/confetti: the still arrangement, for reduced motion. Drawn for a
/// 390 x 844 screen, from the top.
class _StillConfetti extends StatelessWidget {
  const _StillConfetti(this.images);

  final Images images;

  @override
  Widget build(BuildContext context) {
    const name = 'confetti.webp';
    if (!images.containsKey(name)) return const SizedBox();
    return Align(
      alignment: Alignment.topCenter,
      child: RawImage(
        image: images.fromCache(name),
        width: 390,
        height: 844,
        fit: BoxFit.fill,
      ),
    );
  }
}

/// Pieces of effects/confetti_piece_1 to 5 drifting down and turning.
class _FallingConfetti extends StatefulWidget {
  const _FallingConfetti(this.images);

  final Images images;

  @override
  State<_FallingConfetti> createState() => _FallingConfettiState();
}

class _FallingConfettiState extends State<_FallingConfetti>
    with SingleTickerProviderStateMixin {
  static const _count = 16;
  static const _period = Duration(seconds: 60);

  late final _clock = AnimationController(vsync: this, duration: _period)
    ..repeat();
  final _pieces = [
    for (var i = 0; i < _count; i++) _Piece(Random(i * 31 + 7), i % 5),
  ];

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: Illustration((canvas, size) {
      final seconds = _clock.value * _period.inSeconds;
      final paint = Paint()..filterQuality = FilterQuality.medium;
      for (final piece in _pieces) {
        final name = GameContent.confettiPieces[piece.art];
        if (!widget.images.containsKey(name)) continue;
        final image = widget.images.fromCache(name);
        final fall = size.height + 40;
        final y = (piece.start * fall + seconds * piece.speed) % fall - 20;
        final x =
            piece.x * size.width + sin(seconds * piece.sway + piece.start) * 14;
        canvas.save();
        canvas.translate(x, y);
        canvas.rotate(seconds * piece.spin + piece.start * 6);
        // 14 x 9 units, drawn at 3x.
        canvas.drawImageRect(
          image,
          Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
          const Rect.fromLTWH(-7, -4.5, 14, 9),
          paint,
        );
        canvas.restore();
      }
    }, repaint: _clock),
  );
}

class _Piece {
  _Piece(Random random, this.art)
    : x = random.nextDouble(),
      start = random.nextDouble(),
      speed = 45 + random.nextDouble() * 50,
      sway = 0.8 + random.nextDouble() * 1.2,
      spin = (random.nextBool() ? 1 : -1) * (1 + random.nextDouble() * 2);

  final int art;
  final double x;
  final double start;
  final double speed;
  final double sway;
  final double spin;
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
