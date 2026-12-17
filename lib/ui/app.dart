import 'package:flutter/widgets.dart';

import '../content.dart';
import '../l10n/app_localizations.dart';
import '../platform/line/line_service.dart';
import 'play_screen.dart';
import 'portrait_frame.dart';
import 'style.dart';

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
        builder: (context, height, insets) => PlayScreen(
          content: content,
          line: line,
          height: height,
          insets: insets,
        ),
      ),
    );
  }
}
