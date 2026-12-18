import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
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
  LicenseRegistry.addLicense(fontLicenses);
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

/// The fonts' licences, shipped as the SIL Open Font License asks. Read by
/// the credits in settings, with the licences of the packages.
Stream<LicenseEntry> fontLicenses() async* {
  for (final (name, file) in [
    ('Mochiy Pop One', 'MochiyPopOne-OFL.txt'),
    ('Zen Maru Gothic', 'ZenMaruGothic-OFL.txt'),
  ]) {
    yield LicenseEntryWithLineBreaks([
      name,
    ], await rootBundle.loadString('assets/licenses/$file'));
  }
}
