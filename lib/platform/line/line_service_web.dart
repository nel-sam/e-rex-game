import 'dart:js_interop';

import 'package:flutter/foundation.dart';

import 'line_service.dart';

/// Set per environment with --dart-define=LIFF_ID=...
const _liffId = String.fromEnvironment('LIFF_ID');

LineService createLineService() => _WebLineService();

/// Functions exported by tools/liff/src/liff_bridge.ts.
extension type _Bridge(JSObject _) implements JSObject {
  external JSPromise<JSAny?> start(String liffId);
  external bool isInLine();
  external JSPromise<JSBoolean> share(String text);
}

class _WebLineService implements LineService {
  static const _timeout = Duration(seconds: 10);

  final _status = ValueNotifier(LineStatus.off);
  _Bridge? _bridge;

  @override
  ValueListenable<LineStatus> get status => _status;

  @override
  void start() {
    if (_liffId.isEmpty || _status.value != LineStatus.off) return;
    _status.value = LineStatus.starting;
    _start()
        .timeout(_timeout)
        .then(
          (inLine) =>
              _status.value = inLine ? LineStatus.inLine : LineStatus.browser,
          onError: (Object error) {
            debugPrint('LIFF unavailable: $error');
            _status.value = LineStatus.failed;
          },
        );
  }

  Future<bool> _start() async {
    final url = Uri.base.resolve('/liff_bridge.js').toString();
    final bridge = _Bridge(await importModule(url.toJS).toDart);
    await bridge.start(_liffId).toDart;
    _bridge = bridge;
    return bridge.isInLine();
  }

  @override
  Future<bool> share(String text) async {
    final bridge = _bridge;
    if (bridge == null) return false;
    try {
      return (await bridge.share(text).toDart).toDart;
    } catch (error) {
      debugPrint('LINE share failed: $error');
      return false;
    }
  }
}
