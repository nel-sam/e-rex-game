import 'package:flutter/widgets.dart';

import '../content.dart';
import '../l10n/app_localizations.dart';
import '../platform/line/line_service.dart';
import 'how_to_screen.dart';
import 'play_screen.dart';
import 'portrait_frame.dart';
import 'style.dart';
import 'title_screen.dart';

class BuiBuiApp extends StatelessWidget {
  const BuiBuiApp({super.key, required this.content, required this.line});

  final GameContent content;
  final LineService line;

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
          height: height,
          insets: insets,
        ),
      ),
    );
  }
}

enum _Screen { title, howTo, play }

/// Title, then how to play before the first flight, then the game.
class _Screens extends StatefulWidget {
  const _Screens({
    required this.content,
    required this.line,
    required this.height,
    required this.insets,
  });

  final GameContent content;
  final LineService line;
  final double height;
  final EdgeInsets insets;

  @override
  State<_Screens> createState() => _ScreensState();
}

class _ScreensState extends State<_Screens> {
  _Screen _screen = _Screen.title;

  /// Forgotten when the game closes, until saving arrives in milestone 2.
  bool _knowsHowTo = false;

  Future<void> _start() async {
    // Normally loaded long before the player presses the button.
    if (!widget.content.readyToFly) await widget.content.loadFlight();
    if (!mounted || _screen != _Screen.title) return;
    _show(_knowsHowTo ? _Screen.play : _Screen.howTo);
  }

  void _show(_Screen screen) => setState(() {
    _screen = screen;
    if (screen == _Screen.play) _knowsHowTo = true;
  });

  @override
  Widget build(BuildContext context) {
    final _Screens(:content, :line, :height, :insets) = widget;
    return switch (_screen) {
      _Screen.title => TitleScreen(
        content: content,
        height: height,
        insets: insets,
        onStart: _start,
      ),
      _Screen.howTo => HowToScreen(
        content: content,
        height: height,
        insets: insets,
        onBack: () => _show(_Screen.title),
        onStart: () => _show(_Screen.play),
      ),
      _Screen.play => PlayScreen(
        content: content,
        line: line,
        height: height,
        insets: insets,
        onQuit: () => _show(_Screen.title),
      ),
    };
  }
}
