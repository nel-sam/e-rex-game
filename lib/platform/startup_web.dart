import 'dart:js_interop';

import 'package:flutter_web_plugins/url_strategy.dart';

@JS('performance.now')
external double _performanceNow();

void configurePlatform() {
  // LINE passes its login data in the URL fragment. Flutter must not rewrite
  // the address before LIFF has read it.
  setUrlStrategy(null);
}

double? millisecondsSincePageOpened() => _performanceNow();
