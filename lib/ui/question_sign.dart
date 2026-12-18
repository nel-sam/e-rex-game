import 'dart:ui' as ui;

import 'furigana_text.dart';

import 'package:flutter/widgets.dart';

import '../core/cuts.dart';
import '../l10n/app_localizations.dart';
import 'style.dart';

/// The butcher's price tag hanging from the top of the screen. It asks for
/// a cut by name (mockup 04), or asks a question (mockups 09 and 10), which
/// needs the bigger sign and may show the dish.
class QuestionSign extends StatelessWidget {
  const QuestionSign({
    super.key,
    required this.mark,
    required this.ropeLength,
    this.cut,
    this.question,
    this.dish,
    this.ropeColor = Palette.ink,
  }) : assert((cut == null) != (question == null));

  static const width = 222.0;
  static const bigWidth = 240.0;

  final Cut? cut;
  final Question? question;

  /// A picture of the dish the question is about.
  final ui.Image? dish;
  final ui.Image mark;
  final double ropeLength;

  /// White on the night and space skies, as in the mockups.
  final Color ropeColor;

  /// Width of the sign for [question], or for a cut name when null.
  static double widthFor(Question? question) =>
      question == null ? width : bigWidth;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final english = language == 'en';
    final question = this.question;
    final big = question != null;
    final rope = Container(width: 4, height: ropeLength, color: ropeColor);
    final heading = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        RawImage(image: mark, width: 34),
        const SizedBox(width: 9),
        FuriganaText(
          big ? l10n.whichCut : l10n.whereIsCut,
          style: bodyStyle(15).copyWith(height: 1.3),
        ),
      ],
    );

    final Widget body;
    if (question == null) {
      final cut = this.cut!;
      body = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          heading,
          FittedBox(
            fit: BoxFit.scaleDown,
            child: FuriganaText(
              cut.name.of(language),
              style: headingStyle(english ? 30 : 38),
            ),
          ),
          if (english)
            FuriganaText(
              cut.japaneseWithReading(),
              style: bodyStyle(13).copyWith(height: 1.2),
            ),
        ],
      );
    } else {
      final prompt = FuriganaText(
        question.prompt.of(language),
        textAlign: TextAlign.center,
        style: headingStyle(english ? 20 : 24).copyWith(height: 1.3),
      );
      final dish = this.dish;
      body = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          heading,
          const SizedBox(height: 2),
          if (dish == null)
            prompt
          else
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                RawImage(image: dish, width: 64),
                const SizedBox(width: 10),
                prompt,
              ],
            ),
        ],
      );
    }

    return Semantics(
      label: question == null
          ? '${l10n.whereIsCut} ${cut!.name.of(language)}'
          : '${l10n.whichCut} ${question.prompt.of(language).replaceAll('\n', '')}',
      excludeSemantics: true,
      child: SizedBox(
        width: big ? bigWidth : width,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                rope,
                SizedBox(width: big ? 146 : 138),
                rope,
              ],
            ),
            Container(
              height: big ? 125 : 106,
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
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                alignment: Alignment.center,
                child: FittedBox(fit: BoxFit.scaleDown, child: body),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
