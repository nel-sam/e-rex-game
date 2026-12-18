import 'package:flutter/widgets.dart';

import '../content.dart';
import '../core/progress.dart';
import '../l10n/app_localizations.dart';
import '../platform/line/line_service.dart';
import '../platform/progress_store.dart';
import 'guide_screen.dart';
import 'how_to_screen.dart';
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

enum _Screen { title, stages, howTo, play, stageEnd, guide }

/// Title, stage select, how to play before the first flight, the game, the
/// end of a stage, and the cut guide.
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

  Progress get _progress => widget.store.progress;

  Future<void> _openStages() async {
    // Normally loaded long before the player presses the button.
    if (!widget.content.readyToFly) await widget.content.loadFlight();
    if (!mounted || _screen != _Screen.title) return;
    _show(_Screen.stages);
  }

  Future<void> _playStage(int stage) async {
    // The stage's sky and obstacles: a few small files.
    await widget.content.loadStage(stage);
    if (!mounted || _screen != _Screen.stages) return;
    _stage = stage;
    _show(_progress.knowsHowTo ? _Screen.play : _Screen.howTo);
  }

  void _endStage({required bool cleared}) {
    _cleared = cleared;
    if (cleared) {
      _progress.clearedStages.add(_stage);
      widget.store.save();
    }
    _show(_Screen.stageEnd);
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
        onRetry: () => _show(_Screen.play),
        onStages: () => _show(_Screen.stages),
      ),
      _Screen.guide => GuideScreen(
        content: content,
        progress: _progress,
        height: height,
        insets: insets,
        onBack: () => _show(_Screen.title),
      ),
    };
  }
}
