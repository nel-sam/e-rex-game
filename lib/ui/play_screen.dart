import 'package:flame/game.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../content.dart';
import '../core/layout.dart';
import '../core/round.dart';
import '../core/stage_run.dart';
import '../game/flight_game.dart';
import '../l10n/app_localizations.dart';
import '../platform/line/line_service.dart';
import '../platform/progress_store.dart';
import 'debug_readout.dart';
import 'how_to_screen.dart';
import 'illustrations.dart';
import 'question_sign.dart';
import 'result_sheet.dart';
import 'style.dart';
import 'widgets.dart';

/// One play of a stage: the flight, with the sign, lives and result sheet on
/// top of it.
class PlayScreen extends StatefulWidget {
  const PlayScreen({
    super.key,
    required this.content,
    required this.line,
    required this.store,
    required this.stage,
    required this.height,
    required this.insets,
    required this.onQuit,
    required this.onStageEnd,
  });

  final GameContent content;
  final LineService line;
  final ProgressStore store;
  final int stage;

  /// In design units.
  final double height;
  final EdgeInsets insets;
  final VoidCallback onQuit;

  /// The stage was cleared, or failed when [cleared] is false.
  final void Function({required bool cleared}) onStageEnd;

  @override
  State<PlayScreen> createState() => _PlayScreenState();
}

class _PlayScreenState extends State<PlayScreen> {
  late final _run = StageRun(
    stage: widget.stage,
    targets: widget.content.targetsFor(widget.stage),
    lives: widget.content.tuning.rules.livesPerStage,
  );
  late final FlightGame _game = FlightGame(
    content: widget.content,
    layout: _layout,
    target: _run.target,
    stage: widget.stage,
  );
  late final AppLifecycleListener _lifecycle;
  bool _paused = false;
  bool _howTo = false;

  /// The current landing has been counted.
  bool _answered = false;

  /// The cut of the current answer was just added to the guide.
  bool _newlyFound = false;

  GameLayout get _layout =>
      GameLayout(height: widget.height, topInset: widget.insets.top);

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onInactive: _pause, onHide: _pause);
    _game.phase.addListener(_onPhase);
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
    _game.phase.removeListener(_onPhase);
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

  /// Counts each landing once, as soon as its result shows.
  void _onPhase() {
    if (_game.phase.value != RoundPhase.result || _answered) return;
    _answered = true;
    final answer = _game.round.answer!;
    _run.record(answer);
    final store = widget.store;
    _newlyFound = store.progress.record(
      answer,
      _game.round.target,
      widget.content.tuning.rules,
    );
    if (answer == Answer.best) store.save();
  }

  void _next() {
    if (_run.over) {
      widget.onStageEnd(cleared: _run.cleared);
      return;
    }
    setState(() {
      _answered = false;
      _newlyFound = false;
      _game.startRound(_run.target);
    });
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    final key = event.logicalKey;
    if (_howTo) {
      if (key == LogicalKeyboardKey.escape && event is KeyDownEvent) {
        setState(() => _howTo = false);
      }
      return KeyEventResult.handled;
    }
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
              _game.flap(tapX: event.localPosition.dx);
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
          if (_howTo)
            HowToScreen(
              content: widget.content,
              height: widget.height,
              insets: widget.insets,
              onBack: () => setState(() => _howTo = false),
            ),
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
      Positioned(
        left: 0,
        width: 86,
        top: 106 + shift,
        child: Text(
          l10n.foundCount(_run.number, _run.total),
          textAlign: TextAlign.center,
          style: headingStyle(19),
        ),
      ),
      Positioned(
        right: 25,
        top: 46 + shift,
        child: Lives(
          left: _run.lives,
          total: _run.startingLives,
          full: images.fromCache('life_full.webp'),
          empty: images.fromCache('life_empty.webp'),
          label: l10n.remaining,
          direction: Axis.vertical,
          gap: 5,
        ),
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
          content: widget.content,
          answer: answer,
          target: widget.content.cuts[round.target]!,
          landed: widget.content.cuts[round.landedCut],
          newlyFound: _newlyFound,
          lives: _run.lives,
          startingLives: _run.startingLives,
          stageOver: _run.over,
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
              const SizedBox(height: 12),
              PillButton(
                label: l10n.howToTitle,
                color: Palette.white,
                height: 50,
                fontSize: 17,
                onPressed: () => setState(() => _howTo = true),
              ),
              const SizedBox(height: 12),
              PillButton(
                label: l10n.quitStage,
                color: Palette.white,
                height: 50,
                fontSize: 17,
                onPressed: widget.onQuit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
