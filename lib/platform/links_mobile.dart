import 'dart:async';

import 'package:url_launcher/url_launcher.dart';

import 'links.dart';

/// iOS and Android: pages open in the phone's own browser, outside the app.
Links createLinks() => _BrowserLinks();

class _BrowserLinks implements Links {
  @override
  bool get canOpen => true;

  @override
  void open(Uri url) => unawaited(
    // Nothing to tell the player if no browser opens; the card has closed.
    launchUrl(
      url,
      mode: LaunchMode.externalApplication,
    ).then((_) {}, onError: (_) {}),
  );
}
