import 'package:flutter/widgets.dart';

import '../game/flight_game.dart';
import '../platform/line/line_service.dart';
import 'style.dart';

/// Load time, frame rate and LINE status for testing on real phones.
/// Shown only with ?debug=1 in the address.
class DebugReadout extends StatelessWidget {
  const DebugReadout({super.key, required this.game, required this.line});

  static final enabled = Uri.base.queryParameters['debug'] == '1';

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
              ' | LINE ${line.status.value.name} ',
              style: bodyStyle(11),
            ),
          ),
        ),
      ),
    );
  }
}
