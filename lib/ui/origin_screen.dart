import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../content.dart';
import '../game/pig_painter.dart';
import '../l10n/app_localizations.dart';
import 'furigana_text.dart';
import 'illustrations.dart';
import 'style.dart';
import 'widgets.dart';

/// Mockup 23: the drawing ブイちゃん comes from, by the owner's daughter, next to
/// the finished character. The mockup is 860 wide; on the phone it is one
/// scrolling column. Never locked.
class OriginScreen extends StatelessWidget {
  const OriginScreen({
    super.key,
    required this.content,
    required this.height,
    required this.insets,
    required this.onBack,
  });

  /// The drawing exactly as supplied. Never redrawn, recoloured or cleaned.
  static const drawing = 'assets/origin/character_sketch.jpg';

  /// Its width over its height, so it shows whole, uncropped.
  static const drawingAspect = 1000 / 1342;

  final GameContent content;
  final double height;
  final EdgeInsets insets;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final top = max(insets.top + 8, height < 760 ? 16.0 : 47.0);
    final features = [
      l10n.originFeature1,
      l10n.originFeature2,
      l10n.originFeature3,
      l10n.originFeature4,
      l10n.originFeature5,
    ];

    return KeyActions(
      actions: {LogicalKeyboardKey.escape: onBack},
      child: ColoredBox(
        color: Palette.offWhite,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(20, top, 20, 0),
              child: Row(
                children: [
                  BackButton(label: l10n.back, onPressed: onBack),
                  const Spacer(),
                  if (content.images.containsKey('erex_mark.webp'))
                    ExcludeSemantics(
                      child: RawImage(
                        image: content.images.fromCache('erex_mark.webp'),
                        width: 66,
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(24, 14, 24, insets.bottom + 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FuriganaText(
                      l10n.originTitle,
                      textAlign: TextAlign.center,
                      style: headingStyle(26).copyWith(height: 1.3),
                    ),
                    const SizedBox(height: 22),
                    const Center(child: _Photo()),
                    const SizedBox(height: 14),
                    FuriganaText(
                      l10n.originCredit,
                      textAlign: TextAlign.center,
                      style: bodyStyle(16),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      height: 250,
                      child: ExcludeSemantics(
                        child: CustomPaint(
                          painter: Illustration(
                            (canvas, size) => drawPig(
                              canvas,
                              content,
                              PigView.front,
                              at: Offset(size.width / 2, size.height / 2 + 8),
                              scale: min(1.0, size.height / 260),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        for (final feature in features)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Palette.paleGreen,
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: FuriganaText(
                              feature,
                              style: bodyStyle(16).copyWith(height: 1.4),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    _Poses(content: content),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The drawing in a white photo frame, tilted slightly as in the mockup.
class _Photo extends StatelessWidget {
  const _Photo();

  static const _width = 250.0;

  @override
  Widget build(BuildContext context) => Semantics(
    label: AppLocalizations.of(context).a11yDrawing,
    image: true,
    child: Transform.rotate(
      angle: -2 * pi / 180,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Palette.white,
          borderRadius: BorderRadius.circular(6),
          boxShadow: const [
            BoxShadow(color: Color(0x261C1719), blurRadius: 10),
          ],
        ),
        child: SizedBox(
          width: _width,
          height: _width / OriginScreen.drawingAspect,
          child: const Image(
            image: AssetImage(OriginScreen.drawing),
            fit: BoxFit.contain,
            filterQuality: FilterQuality.medium,
            excludeFromSemantics: true,
          ),
        ),
      ),
    ),
  );
}

/// Three poses on a strip of sky: front, back, and the oops face.
class _Poses extends StatelessWidget {
  const _Poses({required this.content});

  final GameContent content;

  @override
  Widget build(BuildContext context) => Container(
    height: 128,
    decoration: BoxDecoration(
      color: Palette.stageSkies[0],
      borderRadius: BorderRadius.circular(28),
    ),
    child: ExcludeSemantics(
      child: CustomPaint(
        painter: Illustration((canvas, size) {
          final scale = min(0.36, size.width / 3 / 300);
          for (final (i, view, oops) in const [
            (0, PigView.front, false),
            (1, PigView.back, false),
            (2, PigView.front, true),
          ]) {
            drawPig(
              canvas,
              content,
              view,
              at: Offset(size.width * (i * 2 + 1) / 6, size.height / 2 + 4),
              scale: scale,
              oops: oops,
            );
          }
        }),
      ),
    ),
  );
}
