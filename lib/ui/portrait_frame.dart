import 'dart:math';

import 'package:flutter/widgets.dart';

import '../core/layout.dart';
import 'style.dart';

/// Shows the game in design units: always 390 wide, as tall as the phone
/// allows. Wide screens get a centred portrait frame on brand green.
class PortraitFrame extends StatelessWidget {
  const PortraitFrame({super.key, required this.builder});

  static const _designHeight = 844.0;

  /// From this width on, a window is treated as a tablet or desktop.
  static const _wideScreen = 600.0;

  /// [height] and [insets] are in design units.
  final Widget Function(BuildContext context, double height, EdgeInsets insets)
  builder;

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.paddingOf(context);
    return ColoredBox(
      color: Palette.green,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final screen = constraints.biggest;
          if (screen.isEmpty) return const SizedBox();
          final shortest = screen.width >= _wideScreen
              ? _designHeight
              : GameLayout.minHeight;
          final frameWidth = min(
            screen.width,
            screen.height * GameLayout.width / shortest,
          );
          final scale = frameWidth / GameLayout.width;
          final height = screen.height / scale;
          return Center(
            child: SizedBox(
              width: frameWidth,
              height: screen.height,
              child: FittedBox(
                fit: BoxFit.fill,
                child: SizedBox(
                  width: GameLayout.width,
                  height: height,
                  child: ClipRect(
                    child: MediaQuery.withNoTextScaling(
                      child: builder(context, height, insets / scale),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
