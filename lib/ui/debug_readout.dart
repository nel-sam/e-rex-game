import 'package:flutter/widgets.dart';

import '../game/flight_game.dart';
import '../platform/line/line_service.dart';
import '../platform/startup.dart';
import 'style.dart';

/// Load time, frame rate and LINE status for testing on real phones.
/// Shown only with ?debug=1 in the address.
class DebugReadout extends StatefulWidget {
  const DebugReadout({super.key, required this.game, required this.line});

  static final enabled = Uri.base.queryParameters['debug'] == '1';

  final FlightGame game;
  final LineService line;

  @override
  State<DebugReadout> createState() => _DebugReadoutState();
}

class _DebugReadoutState extends State<DebugReadout> {
  double? _ready;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => setState(() => _ready = millisecondsSincePageOpened()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomLeft,
      child: IgnorePointer(
        child: ColoredBox(
          color: Palette.white,
          child: ListenableBuilder(
            listenable: Listenable.merge([
              widget.game.framesPerSecond,
              widget.line.status,
            ]),
            builder: (context, _) => Text(
              ' ready ${_ready?.round()} ms'
              ' | ${widget.game.framesPerSecond.value} fps'
              ' | LINE ${widget.line.status.value.name} ',
              style: bodyStyle(11),
            ),
          ),
        ),
      ),
    );
  }
}
