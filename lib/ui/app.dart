import 'package:flutter/widgets.dart';

import '../content.dart';
import '../core/looks.dart';
import '../core/progress.dart';
import '../l10n/app_localizations.dart';
import '../platform/line/line_service.dart';
import '../platform/progress_store.dart';
import 'closet_screen.dart';
import 'guide_screen.dart';
import 'how_to_screen.dart';
import 'level_up_screen.dart';
import 'master_screen.dart';
import 'play_screen.dart';
import 'portrait_frame.dart';
import 'stage_end_screen.dart';
import 'stage_select_screen.dart';
import 'style.dart';
import 'title_screen.dart';

class BuiBuiApp extends StatelessWidget {
  const BuiBuiApp({
    super.key,
    required this.content,
    required this.line,
    required this.store,
  });

  final GameContent content;
  final LineService line;
  final ProgressStore store;

  /// ?lang=ja or ?lang=en on the web. Otherwise the device language is used.
  static Locale? get _requestedLocale =>
      switch (Uri.base.queryParameters['lang']) {
        'ja' => const Locale('ja'),
        'en' => const Locale('en'),
        _ => null,
      };

  @override
  Widget build(BuildContext context) {
    return WidgetsApp(
      color: Palette.green,
      debugShowCheckedModeBanner: false,
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      locale: _requestedLocale,
      localizationsDelegates: const [AppLocalizations.delegate],
      supportedLocales: AppLocalizations.supportedLocales,
      textStyle: bodyStyle(16),
      builder: (context, _) => PortraitFrame(
        builder: (context, height, insets) => _Screens(
          content: content,
          line: line,
          store: store,
          height: height,
          insets: insets,
        ),
      ),
    );
  }
}

enum _Screen {
  title,
  stages,
  howTo,
  play,
  stageEnd,

  /// A look unlocked by finishing every stage: the golden pig.
  unlocked,
  master,
  guide,
  closet,
}

/// Title, stage select, how to play before the first flight, the game, the
/// end of a stage and what it unlocked, the cut guide and the outfits.
class _Screens extends StatefulWidget {
  const _Screens({
    required this.content,
    required this.line,
    required this.store,
    required this.height,
    required this.insets,
  });

  final GameContent content;
  final LineService line;
  final ProgressStore store;
  final double height;
  final EdgeInsets insets;

  @override
  State<_Screens> createState() => _ScreensState();
}

class _ScreensState extends State<_Screens> {
  /// Stages built so far.
  static const _playableStages = 4;

  _Screen _screen = _Screen.title;
  int _stage = 1;
  bool _cleared = false;

  /// A new key starts a fresh play screen, also when retrying a stage.
  int _play = 0;

  /// Unlocked by the stage just finished, shown after the stage end.
  Look? _newLook;

  /// Where to go once the stage end and what follows it are done.
  _Screen _afterStageEnd = _Screen.stages;

  /// Where Escape leaves the master screen to.
  _Screen _masterBack = _Screen.stages;

  Progress get _progress => widget.store.progress;
  Looks get _looks => widget.content.tuning.looks;

  Future<void> _openStages() async {
    // Normally loaded long before the player presses the button.
    if (!widget.content.readyToFly) await widget.content.loadFlight();
    if (!mounted || _screen != _Screen.title) return;
    _show(_Screen.stages);
  }

  Future<void> _playStage(int stage) async {
    // The stage's sky and obstacles: a few small files.
    await (
      widget.content.loadStage(stage),
      widget.content.loadLook(_looks.worn(_progress).id),
    ).wait;
    if (!mounted || _screen != _Screen.stages) return;
    _stage = stage;
    _show(_progress.knowsHowTo ? _Screen.play : _Screen.howTo);
  }

  void _endStage({required bool cleared}) {
    _cleared = cleared;
    _newLook = null;
    if (cleared) {
      final before = _looks.unlocked(_progress).toSet();
      _progress.clearedStages.add(_stage);
      widget.store.save();
      final unlocked = _looks
          .unlocked(_progress)
          .where((look) => !before.contains(look));
      if (unlocked.isNotEmpty) {
        _newLook = unlocked.last;
        widget.content.loadLook(_newLook!.id);
      }
    }
    _show(_Screen.stageEnd);
  }

  /// After the stage end: a newly unlocked look, then the master screen
  /// the first time it is due, then [next].
  Future<void> _leaveStageEnd(_Screen next) async {
    _afterStageEnd = next;
    final look = _newLook;
    if (look != null) {
      await widget.content.loadLook(look.id);
      if (mounted) _show(_Screen.unlocked);
      return;
    }
    if (!_progress.masterShown &&
        _progress.isMaster(widget.content.cuts.length)) {
      _progress.masterShown = true;
      widget.store.save();
      await _openMaster(back: next);
      return;
    }
    _show(next);
  }

  void _leaveUnlocked({required bool wear}) {
    if (wear) _wear(_newLook!);
    _newLook = null;
    _leaveStageEnd(_afterStageEnd);
  }

  Future<void> _openMaster({required _Screen back}) async {
    await widget.content.loadLook('gold');
    if (!mounted) return;
    _masterBack = back;
    _show(_Screen.master);
  }

  Future<void> _openCloset() async {
    await widget.content.loadCloset();
    if (mounted && _screen == _Screen.title) _show(_Screen.closet);
  }

  void _wear(Look look) {
    _progress.wearing = look.id;
    widget.store.save();
    setState(() {});
  }

  void _show(_Screen screen) => setState(() {
    _screen = screen;
    if (screen == _Screen.play) {
      _play++;
      if (!_progress.knowsHowTo) {
        _progress.knowsHowTo = true;
        widget.store.save();
      }
    }
  });

  @override
  Widget build(BuildContext context) {
    final _Screens(:content, :line, :store, :height, :insets) = widget;
    return switch (_screen) {
      _Screen.title => TitleScreen(
        content: content,
        height: height,
        insets: insets,
        onStart: _openStages,
        onGuide: () => _show(_Screen.guide),
        onCloset: _openCloset,
      ),
      _Screen.stages => StageSelectScreen(
        content: content,
        progress: _progress,
        playableStages: _playableStages,
        height: height,
        insets: insets,
        onBack: () => _show(_Screen.title),
        onPlay: _playStage,
      ),
      _Screen.howTo => HowToScreen(
        content: content,
        height: height,
        insets: insets,
        onBack: () => _show(_Screen.stages),
        onStart: () => _show(_Screen.play),
      ),
      _Screen.play => PlayScreen(
        key: ValueKey(_play),
        content: content,
        line: line,
        store: store,
        stage: _stage,
        height: height,
        insets: insets,
        onQuit: () => _show(_Screen.stages),
        onStageEnd: _endStage,
      ),
      _Screen.stageEnd => StageEndScreen(
        content: content,
        progress: _progress,
        stage: _stage,
        cleared: _cleared,
        height: height,
        insets: insets,
        onRetry: () => _leaveStageEnd(_Screen.play),
        onStages: () => _leaveStageEnd(_Screen.stages),
      ),
      _Screen.unlocked => LevelUpScreen(
        content: content,
        levels: null,
        look: _newLook!,
        isNew: true,
        height: height,
        insets: insets,
        onLater: () => _leaveUnlocked(wear: false),
        onWear: () => _leaveUnlocked(wear: true),
      ),
      _Screen.master => MasterScreen(
        content: content,
        height: height,
        insets: insets,
        onPlayAgain: () => _show(_Screen.stages),
        onBack: () => _show(_masterBack),
      ),
      _Screen.guide => GuideScreen(
        content: content,
        progress: _progress,
        height: height,
        insets: insets,
        onBack: () => _show(_Screen.title),
        onMaster: _progress.masterShown
            ? () => _openMaster(back: _Screen.guide)
            : null,
      ),
      _Screen.closet => ClosetScreen(
        content: content,
        progress: _progress,
        height: height,
        insets: insets,
        onWear: _wear,
        onBack: () => _show(_Screen.title),
      ),
    };
  }
}
