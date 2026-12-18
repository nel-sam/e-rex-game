import 'dart:js_interop';

import 'links.dart';

Links createLinks() => _WebLinks();

@JS('window.open')
external JSAny? _windowOpen(String url, String target, String features);

class _WebLinks implements Links {
  @override
  bool get canOpen => true;

  /// A new tab, or LINE's own browser inside LINE.
  @override
  void open(Uri url) => _windowOpen(url.toString(), '_blank', 'noopener');
}
