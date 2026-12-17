import 'package:flutter/foundation.dart';

import 'line_service_mobile.dart'
    if (dart.library.js_interop) 'line_service_web.dart'
    as platform;

/// Everything the game may do with LINE. The game never waits for it.
abstract interface class LineService {
  factory LineService() => platform.createLineService();

  ValueListenable<LineStatus> get status;

  /// Starts in the background. Never throws.
  void start();

  /// Shares [text] in LINE. False if it was not sent. Never throws.
  Future<bool> share(String text);
}

enum LineStatus {
  /// No LIFF ID in this build, or a mobile build.
  off,
  starting,
  inLine,

  /// LIFF works, but the game is running in a normal browser.
  browser,

  /// LIFF was too slow or failed.
  failed,
}
