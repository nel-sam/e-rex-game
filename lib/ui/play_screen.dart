import 'dart:async';

import 'package:flame/game.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../content.dart';
import '../core/layout.dart';
import '../core/looks.dart';
import '../core/round.dart';
import '../core/stage_run.dart';
import '../game/flight_game.dart';
import '../l10n/app_localizations.dart';
import '../platform/line/line_service.dart';
import '../platform/progress_store.dart';
import '../platform/sound.dart';
import 'debug_readout.dart';
import 'furigana_text.dart';
import 'how_to_screen.dart';
import 'illustrations.dart';
import 'level_up_screen.dart';
import 'obstacles_screen.dart';
import 'question_sign.dart';
import 'result_sheet.dart';
import 'rewards.dart';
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
    required this.sound,
    required this.stage,
    required this.height,
    required this.insets,
    required this.onQuit,
    required this.onStageEnd,
  });

  final GameContent content;
  final LineService line;
  final ProgressStore store;
  final Sound sound;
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
    asks: widget.content.asksFor(widget.stage),
    lives: widget.content.tuning.rules.livesPerStage,
  );

  /// What the current flight asks. The run moves on as soon as it is answered.
  late Ask _ask = _run.ask;
  late final FlightGame _game = FlightGame(
    content: widget.content,
    layout: _layout,
    ask: _ask,
    look: _looks.worn(widget.store.progress),
    stage: widget.stage,
    questionNumber: _run.number,
    seenHints: widget.store.progress.seenHints,
    sound: widget.sound,
    onHintSeen: widget.store.save,
  );
  late final AppLifecycleListener _lifecycle;
  bool _paused = false;
  bool _howTo = false;

  /// The obstacles page, over the pause menu or how to play. The game stays
  /// paused underneath, exactly as it was.
  bool _obstacles = false;

  Future<void> _openObstacles() async {
    await widget.content.loadObstacles();
    if (mounted && _paused) setState(() => _obstacles = true);
  }

  /// The current landing has been counted.
  bool _answered = false;

  /// The cut of the current answer was just added to the guide.
  bool _newlyFound = false;

  /// Set when the current answer raised the level: shown before going on.
  _LevelUp? _levelUp;
  bool _showingLevelUp = false;

  Looks get _looks => widget.content.tuning.looks;

  bool get _dark => _game.sky.dark;

  GameLayout get _layout => GameLayout(
    height: widget.height,
    topInset: widget.insets.top,
    bigSign: widget.stage >= 3,
  );

  bool _confettiReady = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onInactive: _pause, onHide: _pause);
    _game.phase.addListener(_onPhase);
    widget.sound.music = true;
    // Small, and needed only once an answer is right. Images still loading
    // must not be drawn, so the confetti waits for all of them.
    unawaited(
      widget.content.loadConfetti().then((_) {
        if (mounted) setState(() => _confettiReady = true);
      }),
    );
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
    _game.bumpText = AppLocalizations.of(context).bump;
    _game.language = Localizations.localeOf(context).languageCode;
  }

  @override
  void dispose() {
    _game.phase.removeListener(_onPhase);
    widget.sound.music = false;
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
    widget.sound.play(
      answer == Answer.best || answer == Answer.alsoCorrect
          ? Sfx.correct
          : Sfx.wrong,
    );
    final store = widget.store;
    final progress = store.progress;
    final before = _looks.levelFor(progress.points);
    final unlockedBefore = _looks.unlocked(progress).toSet();
    _newlyFound = progress.record(
      answer,
      _game.round.target,
      widget.content.tuning.rules,
    );
    if (answer == Answer.best || answer == Answer.alsoCorrect) store.save();
    final after = _looks.levelFor(progress.points);
    if (after > before) {
      final unlocked = _looks
          .unlocked(progress)
          .where((look) => !unlockedBefore.contains(look));
      final look = unlocked.isEmpty ? null : unlocked.last;
      _levelUp = _LevelUp(before, after, look);
      // Ready by the time the player has read the result.
      if (look != null) widget.content.loadLook(look.id);
    }
  }

  /// After the result: the level-up screen if the level rose, then on.
  void _next() {
    if (_levelUp != null && !_showingLevelUp) {
      widget.sound.play(Sfx.levelUp);
      setState(() => _showingLevelUp = true);
      return;
    }
    _goOn();
  }

  Future<void> _wear(Look look) async {
    final levelUp = _levelUp;
    await widget.content.loadLook(look.id);
    // Gone already if the button was pressed twice.
    if (!mounted || _levelUp != levelUp || !_showingLevelUp) return;
    widget.store.progress.wearing = look.id;
    widget.store.save();
    _game.look = look;
    _goOn();
  }

  void _goOn() {
    if (_showingLevelUp) {
      setState(() {
        _showingLevelUp = false;
        _levelUp = null;
      });
    }
    if (_run.over) {
      widget.onStageEnd(cleared: _run.cleared);
      return;
    }
    setState(() {
      _answered = false;
      _newlyFound = false;
      _ask = _run.ask;
      _game.startRound(_ask, questionNumber: _run.number);
    });
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    final key = event.logicalKey;
    // Focus stays here, so the level-up screen's keys are handled here.
    if (_showingLevelUp) {
      if (event is KeyDownEvent) {
        final look = _levelUp!.look;
        if (key == LogicalKeyboardKey.enter && look != null) {
          _wear(look);
        } else if (key == LogicalKeyboardKey.enter ||
            key == LogicalKeyboardKey.escape) {
          _goOn();
        }
      }
      return KeyEventResult.handled;
    }
    if (_obstacles || _howTo) {
      if (key == LogicalKeyboardKey.escape && event is KeyDownEvent) {
        setState(() => _obstacles ? _obstacles = false : _howTo = false);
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
    final l10n = AppLocalizations.of(context);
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
            child: Semantics(
              label: l10n.a11yChart,
              child: GameWidget(game: _game, autofocus: false),
            ),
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
          // Read out when a bird's warning sign appears.
          ValueListenableBuilder(
            valueListenable: _game.birdWarning,
            builder: (context, warning, _) => warning
                ? Semantics(
                    container: true,
                    liveRegion: true,
                    label: l10n.a11yWarning,
                  )
                : const SizedBox(),
          ),
          ValueListenableBuilder(
            valueListenable: _game.hint,
            builder: (context, hint, _) =>
                hint == null ? const SizedBox() : _hintPill(context, hint),
          ),
          if (_paused) _pauseLayer(context),
          if (_howTo)
            HowToScreen(
              content: widget.content,
              height: widget.height,
              insets: widget.insets,
              onBack: () => setState(() => _howTo = false),
              onObstacles: _openObstacles,
            ),
          if (_obstacles)
            ObstaclesScreen(
              content: widget.content,
              progress: widget.store.progress,
              height: widget.height,
              insets: widget.insets,
              onBack: () => setState(() => _obstacles = false),
            ),
          if (_showingLevelUp) _levelUpLayer(),
          if (DebugReadout.enabled)
            DebugReadout(game: _game, line: widget.line),
        ],
      ),
    );
  }

  Widget _levelUpLayer() {
    final levelUp = _levelUp!;
    final look = levelUp.look;
    return LevelUpScreen(
      content: widget.content,
      levels: (levelUp.from, levelUp.to),
      look: look ?? _game.look,
      isNew: look != null,
      height: widget.height,
      insets: widget.insets,
      onLater: _goOn,
      onWear: look == null ? _goOn : () => _wear(look),
    );
  }

  List<Widget> _flightLayer(BuildContext context, RoundPhase phase) {
    final l10n = AppLocalizations.of(context);
    final images = widget.content.images;
    final shift = _layout.hudShift;
    final question = _ask.question;
    final art = question == null ? null : widget.content.questionArt(question);
    return [
      Positioned(
        top: 0,
        left: (GameLayout.width - QuestionSign.widthFor(question)) / 2,
        child: IgnorePointer(
          child: QuestionSign(
            cut: question == null ? widget.content.cuts[_ask.best]! : null,
            question: question,
            dish: art == null ? null : images.fromCache(art),
            mark: images.fromCache('erex_mark.webp'),
            ropeLength: 40 + shift,
            ropeColor: _dark ? Palette.white : Palette.ink,
          ),
        ),
      ),
      if (phase == RoundPhase.flying)
        Positioned(
          left: 18,
          top: 48 + shift,
          child: PauseButton(label: l10n.a11yPause, onPressed: _pause),
        ),
      Positioned(
        left: 0,
        width: 86,
        top: 106 + shift,
        child: FuriganaText(
          l10n.foundCount(_run.number, _run.total),
          textAlign: TextAlign.center,
          style: headingStyle(19, color: _dark ? Palette.white : Palette.ink),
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
          direction: Axis.vertical,
          gap: 5,
        ),
      ),
      if (phase == RoundPhase.ready) ...[
        Positioned(
          left: 24,
          right: 24,
          top: _game.round.flight.y - 22,
          child: IgnorePointer(child: SteerArrows(content: widget.content)),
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
                FuriganaText(
                  l10n.tapToFlap,
                  style: headingStyle(
                    20,
                    color: _dark ? Palette.white : Palette.ink,
                  ),
                ),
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
      // Mockups 05 and 11.
      if (_confettiReady &&
          (answer == Answer.best || answer == Answer.alsoCorrect))
        Positioned.fill(child: Confetti(widget.content.images)),
      Positioned(
        top: 34 + _layout.hudShift,
        left: 20,
        right: 20,
        child: Center(
          child: OutlinedHeading(
            switch (answer) {
              Answer.best => widget.stage >= 3 ? l10n.best : l10n.correct,
              Answer.alsoCorrect => l10n.alsoCorrectTitle,
              _ => l10n.close,
            },
            color: switch (answer) {
              Answer.best => Palette.green,
              Answer.alsoCorrect => Palette.yellow,
              _ => Palette.white,
            },
            // Mockup 11: a white outline on the dark skies.
            outline:
                _dark && answer != Answer.wrong && answer != Answer.offChart
                ? Palette.white
                : Palette.ink,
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
          stage: widget.stage,
          ask: _ask,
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

  /// The hint at the bottom of the screen, as in mockups 13 to 15.
  Widget _hintPill(BuildContext context, Hint hint) {
    final l10n = AppLocalizations.of(context);
    return Positioned(
      left: 16,
      right: 16,
      bottom: 46 + widget.insets.bottom,
      child: IgnorePointer(
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: Palette.white,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Palette.ink, width: 4),
            ),
            child: FuriganaText(
              switch (hint) {
                Hint.wind => l10n.windHint,
                Hint.birds => l10n.birdHint,
                Hint.bump => l10n.bumpHint,
              },
              textAlign: TextAlign.center,
              style: bodyStyle(17).copyWith(height: 1.5),
            ),
          ),
        ),
      ),
    );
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
              FuriganaText(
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
                label: l10n.obstaclesTitle,
                color: Palette.white,
                height: 50,
                fontSize: 17,
                onPressed: _openObstacles,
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

/// A rise in level, and the look it unlocked, if any.
class _LevelUp {
  const _LevelUp(this.from, this.to, this.look);

  final int from;
  final int to;
  final Look? look;
}
