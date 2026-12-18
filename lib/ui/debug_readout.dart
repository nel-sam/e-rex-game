import 'package:flutter/widgets.dart';

import '../game/flight_game.dart';
import '../platform/line/line_service.dart';
import 'style.dart';

/// Load time, frame rate and LINE status for testing on real phones.
/// Shown only with ?debug=1 in the address.
class DebugReadout extends StatelessWidget {
  const DebugReadout({super.key, required this.game, required this.line});

  static final enabled = isRequested(Uri.base);

  /// True for ?debug=1, also when LINE wraps it as ?liff.state=%3Fdebug%3D1
  /// on the first load through `https://liff.line.me/<id>?debug=1`.
  static bool isRequested(Uri address) {
    final query = address.queryParameters;
    if (query['debug'] == '1') return true;
    final state = query['liff.state'];
    if (state == null) return false;
    return Uri.tryParse(state)?.queryParameters['debug'] == '1';
  }

  /// When the title first appeared. Set once by main().
  static double? readyMilliseconds;

  final FlightGame game;
  final LineService line;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomLeft,
      child: IgnorePointer(
        child: ColoredBox(
          color: Palette.white,
          child: ListenableBuilder(
            listenable: Listenable.merge([game.framesPerSecond, line.status]),
            builder: (context, _) => Text(
              ' ready ${readyMilliseconds?.round()} ms'
              ' | ${game.framesPerSecond.value} fps'
              ' | ${_lineLabel(line.status.value)} ',
              style: bodyStyle(11),
            ),
          ),
        ),
      ),
    );
  }

  static String _lineLabel(LineStatus status) => switch (status) {
    LineStatus.off => 'LINE off (no LIFF ID)',
    LineStatus.starting => 'LINE starting',
    LineStatus.inLine => 'inside LINE',
    LineStatus.browser => 'normal browser (LIFF ok)',
    LineStatus.failed => 'LIFF failed',
  };
}
