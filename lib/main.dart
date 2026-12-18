import 'package:flutter/widgets.dart';

import 'content.dart';
import 'platform/line/line_service.dart';
import 'platform/progress_store.dart';
import 'platform/startup.dart';
import 'ui/app.dart';
import 'ui/debug_readout.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  configurePlatform();
  final (content, store) = await (
    GameContent.load(),
    ProgressStore.open(),
  ).wait;
  final line = LineService();
  runApp(BuiBuiApp(content: content, line: line, store: store));

  // The title is on screen first. LINE and later artwork follow.
  await WidgetsBinding.instance.endOfFrame;
  DebugReadout.readyMilliseconds = millisecondsSincePageOpened();
  line.start();
  await content.loadFlight();
}
