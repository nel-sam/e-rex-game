import 'package:flame/game.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../content.dart';
import '../core/layout.dart';
import '../core/round.dart';
import '../game/flight_game.dart';
import '../l10n/app_localizations.dart';
import '../platform/line/line_service.dart';
import 'debug_readout.dart';
import 'question_sign.dart';
import 'result_sheet.dart';
import 'style.dart';
import 'widgets.dart';

/// The flight, with the sign, buttons and result sheet on top of it.
class PlayScreen extends StatefulWidget {
  const PlayScreen({
    super.key,
    required this.content,
    required this.line,
    required this.height,
    required this.insets,
  });

  final GameContent content;
  final LineService line;

  /// In design units.
  final double height;
  final EdgeInsets insets;

  @override
  State<PlayScreen> createState() => _PlayScreenState();
}

class _PlayScreenState extends State<PlayScreen> {
  late final FlightGame _game = FlightGame(
    content: widget.content,
    layout: _layout,
  );
  late final AppLifecycleListener _lifecycle;
  bool _paused = false;

  GameLayout get _layout =>
      GameLayout(height: widget.height, topInset: widget.insets.top);

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onInactive: _pause, onHide: _pause);
  }

  @override
  void didUpdateWidget(PlayScreen old) {
    super.didUpdateWidget(old);
    if (old.height != widget.height || old.insets != widget.insets) {
      _game.resizeLayout(_layout);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _game.reducedMotion = MediaQuery.disableAnimationsOf(context);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _pause() {
    // Only a flight in progress needs the pause screen.
    if (_paused || _game.phase.value != RoundPhase.flying) return;
    _game.steering.clear();
    _game.pauseEngine();
    setState(() => _paused = true);
  }

  void _resume() {
    _game.resumeEngine();
    setState(() => _paused = false);
  }

  void _next() => setState(_game.nextRound);

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    final key = event.logicalKey;
    final held = event is! KeyUpEvent;
    if (key == LogicalKeyboardKey.arrowLeft || key == LogicalKeyboardKey.keyA) {
      _game.steering.leftKey = held && !_paused;
    } else if (key == LogicalKeyboardKey.arrowRight ||
        key == LogicalKeyboardKey.keyD) {
      _game.steering.rightKey = held && !_paused;
    } else if (key == LogicalKeyboardKey.space ||
        key == LogicalKeyboardKey.arrowUp) {
      if (event is KeyDownEvent && !_paused) _game.flap();
    } else if (key == LogicalKeyboardKey.escape) {
      if (event is KeyDownEvent) _paused ? _resume() : _pause();
    } else if (key == LogicalKeyboardKey.enter) {
      // Not Space, so a player who is still flapping does not skip the answer.
      if (event is KeyDownEvent) {
        if (_paused) {
          _resume();
        } else if (_game.phase.value == RoundPhase.result) {
          _next();
        }
      }
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      autofocus: true,
      onKeyEvent: _onKey,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Listener(
            behavior: HitTestBehavior.opaque,
            onPointerDown: (event) {
              if (_paused) return;
              _game.steering.down(event.pointer, event.localPosition.dx);
              _game.flap();
            },
            onPointerMove: (event) =>
                _game.steering.move(event.pointer, event.localPosition.dx),
            onPointerUp: (event) => _game.steering.up(event.pointer),
            onPointerCancel: (event) => _game.steering.up(event.pointer),
            // Flame's own focus would swallow every key press.
            child: GameWidget(game: _game, autofocus: false),
          ),
          ValueListenableBuilder(
            valueListenable: _game.phase,
            builder: (context, phase, _) => Stack(
              fit: StackFit.expand,
              children: phase == RoundPhase.result
                  ? _resultLayer(context)
                  : _flightLayer(context, phase),
            ),
          ),
          if (_paused) _pauseLayer(context),
          if (DebugReadout.enabled)
            DebugReadout(game: _game, line: widget.line),
        ],
      ),
    );
  }

  List<Widget> _flightLayer(BuildContext context, RoundPhase phase) {
    final l10n = AppLocalizations.of(context);
    final images = widget.content.images;
    final shift = _layout.hudShift;
    return [
      Positioned(
        top: 0,
        left: (GameLayout.width - QuestionSign.width) / 2,
        child: IgnorePointer(
          child: QuestionSign(
            cut: widget.content.cuts[_game.round.target]!,
            mark: images.fromCache('erex_mark.webp'),
            ropeLength: 40 + shift,
          ),
        ),
      ),
      if (phase == RoundPhase.flying)
        Positioned(
          left: 18,
          top: 48 + shift,
          child: PauseButton(label: l10n.paused, onPressed: _pause),
        ),
      if (phase == RoundPhase.ready) ...[
        Positioned(
          left: 24,
          right: 24,
          top: _game.round.flight.y - 22,
          child: const IgnorePointer(child: SteerArrows()),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 30 + widget.insets.bottom,
          child: IgnorePointer(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                RawImage(image: images.fromCache('tap_hand.webp'), height: 56),
                const SizedBox(width: 12),
                Text(l10n.tapToFlap, style: headingStyle(20)),
              ],
            ),
          ),
        ),
      ],
    ];
  }

  List<Widget> _resultLayer(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final round = _game.round;
    final answer = round.answer!;
    return [
      Positioned(
        top: 34 + _layout.hudShift,
        left: 20,
        right: 20,
        child: Center(
          child: OutlinedHeading(
            answer == Answer.best ? l10n.correct : l10n.close,
            color: answer == Answer.best ? Palette.green : Palette.white,
          ),
        ),
      ),
      Positioned(
        // The sheet's side outlines sit just outside the screen.
        left: -4,
        right: -4,
        bottom: -4,
        child: ResultSheet(
          answer: answer,
          target: widget.content.cuts[round.target]!,
          landed: widget.content.cuts[round.landedCut],
          bottomInset: widget.insets.bottom,
          onNext: _next,
        ),
      ),
    ];
  }

  Widget _pauseLayer(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ColoredBox(
      color: Palette.ink.withValues(alpha: 0.5),
      child: Center(
        child: Container(
          width: 300,
          padding: const EdgeInsets.fromLTRB(24, 26, 24, 24),
          decoration: BoxDecoration(
            color: Palette.white,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: Palette.ink, width: 4),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.paused,
                textAlign: TextAlign.center,
                style: headingStyle(28),
              ),
              const SizedBox(height: 22),
              PillButton(label: l10n.resume, onPressed: _resume),
            ],
          ),
        ),
      ),
    );
  }
}

/// The white left and right arrows from the first gameplay mockup.
class SteerArrows extends StatelessWidget {
  const SteerArrows({super.key});

  @override
  Widget build(BuildContext context) => const CustomPaint(
    size: Size(double.infinity, 44),
    painter: _SteerArrowsPainter(),
  );
}

class _SteerArrowsPainter extends CustomPainter {
  const _SteerArrowsPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final arrow = Path()
      ..moveTo(49, 22)
      ..lineTo(8, 22)
      ..moveTo(25, 6)
      ..lineTo(8, 22)
      ..lineTo(25, 38);
    Paint stroke(Color color, double width) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = width;
    for (final mirrored in const [false, true]) {
      canvas.save();
      if (mirrored) {
        canvas.translate(size.width, 0);
        canvas.scale(-1, 1);
      }
      canvas.drawPath(arrow, stroke(Palette.ink, 14));
      canvas.drawPath(arrow, stroke(Palette.white, 7));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_SteerArrowsPainter oldDelegate) => false;
}
