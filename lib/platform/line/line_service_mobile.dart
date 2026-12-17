import 'package:flutter/foundation.dart';

import 'line_service.dart';

LineService createLineService() => _MobileLineService();

/// iOS and Android use the phone's share menu instead of LIFF.
class _MobileLineService implements LineService {
  @override
  final ValueListenable<LineStatus> status = ValueNotifier(LineStatus.off);

  @override
  void start() {}

  @override
  Future<bool> share(String text) async => false;
}
