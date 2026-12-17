import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../core/cuts.dart';
import '../l10n/app_localizations.dart';
import 'style.dart';

/// The butcher's price tag hanging from the top of the screen.
/// Fills a 222 x (top + 106) box whose rope section is [ropeLength] tall.
class QuestionSign extends StatelessWidget {
  const QuestionSign({
    super.key,
    required this.cut,
    required this.mark,
    required this.ropeLength,
  });

  static const width = 222.0;

  final Cut cut;
  final ui.Image mark;
  final double ropeLength;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final english = Localizations.localeOf(context).languageCode == 'en';
    final rope = Container(width: 4, height: ropeLength, color: Palette.ink);
    return SizedBox(
      width: width,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [rope, const SizedBox(width: 138), rope],
          ),
          Container(
            height: 106,
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: Palette.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Palette.ink, width: 4),
            ),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(7),
                border: Border.all(color: Palette.green, width: 4),
              ),
              alignment: Alignment.center,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        RawImage(image: mark, width: 34),
                        const SizedBox(width: 9),
                        Text(
                          l10n.whereIsCut,
                          style: bodyStyle(15).copyWith(height: 1.3),
                        ),
                      ],
                    ),
                    Text(cut.name.ja, style: headingStyle(english ? 30 : 38)),
                    if (english)
                      Text(
                        '${cut.romaji} / ${cut.name.en}',
                        style: bodyStyle(13).copyWith(height: 1.2),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
