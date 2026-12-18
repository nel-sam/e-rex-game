import 'dart:math';

import 'furigana_text.dart';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../content.dart';
import '../game/pig_component.dart';
import '../game/pig_painter.dart';
import '../game/sky.dart';
import '../l10n/app_localizations.dart';
import 'illustrations.dart';
import 'style.dart';
import 'widgets.dart';

/// Mockup 03. Before the first flight, [onStart] adds a start button.
class HowToScreen extends StatelessWidget {
  const HowToScreen({
    super.key,
    required this.content,
    required this.height,
    required this.insets,
    required this.onBack,
    required this.onObstacles,
    this.onStart,
  });

  final GameContent content;
  final double height;
  final EdgeInsets insets;
  final VoidCallback onBack;

  /// Opens the page about wind and birds (mockup 17).
  final VoidCallback onObstacles;
  final VoidCallback? onStart;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final start = onStart;
    // Short screens give up the space above the heading.
    final top = max(insets.top + 8, height < 760 ? 16.0 : 48.0);
    final bottom = insets.bottom + 16;
    final footer = start == null ? 0.0 : 68.0 + 12;
    // Everything on a card except its picture is 102 units tall.
    final cards = height - top - 50 - 12 - footer - bottom;
    final picture = ((cards - 24) / 3 - 102).clamp(52.0, 124.0);

    return KeyActions(
      actions: {
        LogicalKeyboardKey.escape: onBack,
        LogicalKeyboardKey.enter: ?start,
      },
      child: ColoredBox(
        color: Palette.offWhite,
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, top, 20, bottom),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  BackButton(label: l10n.back, onPressed: onBack),
                  const SizedBox(width: 15),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: FuriganaText(
                        l10n.howToTitle,
                        style: headingStyle(28),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 140,
                    child: PillButton(
                      label: l10n.obstaclesTitle,
                      color: Palette.white,
                      height: 44,
                      fontSize: 14,
                      onPressed: onObstacles,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    spacing: 12,
                    children: [
                      _Card(
                        number: 1,
                        title: l10n.howTo1Title,
                        body: l10n.howTo1Body,
                        pictureHeight: picture,
                        picture: CustomPaint(painter: Illustration(_flap)),
                      ),
                      _Card(
                        number: 2,
                        title: l10n.howTo2Title,
                        body: l10n.howTo2Body,
                        pictureHeight: picture,
                        picture: Stack(
                          alignment: Alignment.center,
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 28,
                              ),
                              child: SteerArrows(
                                content: content,
                                art: SteerArrows.yellow,
                              ),
                            ),
                            SizedBox.expand(
                              child: CustomPaint(painter: Illustration(_steer)),
                            ),
                          ],
                        ),
                      ),
                      _Card(
                        number: 3,
                        title: l10n.howTo3Title,
                        body: l10n.howTo3Body,
                        pictureHeight: picture,
                        picture: CustomPaint(painter: Illustration(_aim)),
                      ),
                    ],
                  ),
                ),
              ),
              if (start != null) ...[
                const SizedBox(height: 12),
                PillButton(label: l10n.start, onPressed: start),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// The pictures are drawn for a 306 x 124 panel and shrink to fit.
  void _fit(Canvas canvas, Size size) {
    final scale = size.height / 124;
    canvas.translate((size.width - 306 * scale) / 2, 0);
    canvas.scale(scale);
  }

  void _flap(Canvas canvas, Size size) {
    _fit(canvas, size);
    const at = Offset(86.5, 66);
    drawPig(canvas, content, PigView.back, at: at, scale: 0.44);
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.scale(0.54);
    paintAirLines(
      canvas,
      Offset.zero,
      content.images.containsKey('flap_lines.webp')
          ? content.images.fromCache('flap_lines.webp')
          : null,
      opacity: 1,
    );
    canvas.restore();
    paintImage(
      canvas: canvas,
      rect: const Rect.fromLTWH(206.5, 31, 58.5, 68),
      image: content.images.fromCache('tap_hand.webp'),
      filterQuality: FilterQuality.medium,
    );
  }

  void _steer(Canvas canvas, Size size) {
    _fit(canvas, size);
    drawPig(
      canvas,
      content,
      PigView.back,
      at: const Offset(156, 67),
      scale: 0.42,
      tiltDegrees: 12,
    );
  }

  void _aim(Canvas canvas, Size size) {
    _fit(canvas, size);
    drawChart(
      canvas,
      content,
      at: const Offset(78, 4),
      scale: 0.443,
      highlight: 'rosu',
    );
    drawPig(
      canvas,
      content,
      PigView.back,
      at: const Offset(181, 88),
      scale: 0.27,
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.number,
    required this.title,
    required this.body,
    required this.picture,
    required this.pictureHeight,
  });

  final int number;
  final String title;
  final String body;
  final Widget picture;
  final double pictureHeight;

  @override
  Widget build(BuildContext context) {
    Widget line(String text, TextStyle style) => FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: FuriganaText(text, maxLines: 1, style: style),
    );
    return Container(
      height: pictureHeight + 102,
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
      decoration: BoxDecoration(
        color: Palette.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Palette.ink, width: 4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Container(
              height: pictureHeight,
              color: SkyTheme.morning.sky,
              child: picture,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 28,
            child: Row(
              children: [
                SizedBox(
                  width: 34,
                  child: FuriganaText(
                    '$number',
                    style: headingStyle(22, color: Palette.greenText),
                  ),
                ),
                Expanded(child: line(title, headingStyle(21))),
              ],
            ),
          ),
          SizedBox(height: 30, child: line(body, bodyStyle(15))),
        ],
      ),
    );
  }
}
