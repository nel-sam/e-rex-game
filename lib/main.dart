import 'package:flutter/widgets.dart';

import 'content.dart';
import 'platform/line/line_service.dart';
import 'platform/startup.dart';
import 'ui/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  configurePlatform();
  final content = await GameContent.load();
  final line = LineService();
  runApp(BuiBuiApp(content: content, line: line));

  // The game is on screen first. LINE and later artwork follow.
  await WidgetsBinding.instance.endOfFrame;
  line.start();
  await content.loadLater();
}
