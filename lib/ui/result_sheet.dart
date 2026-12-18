import 'furigana_text.dart';

import 'package:flutter/widgets.dart';

import '../content.dart';
import '../core/cuts.dart';
import '../core/round.dart';
import '../core/stage_run.dart';
import '../l10n/app_localizations.dart';
import 'style.dart';
import 'widgets.dart';

/// What the player sees after landing: mockup 05 or 11 for the best answer,
/// mockup 07 for a wrong cut, and a similar sheet for an also-correct cut.
/// The game lists no products, so the mockups' product buttons are left out.
class ResultSheet extends StatelessWidget {
  const ResultSheet({
    super.key,
    required this.content,
    required this.stage,
    required this.ask,
    required this.answer,
    required this.target,
    required this.landed,
    required this.newlyFound,
    required this.lives,
    required this.startingLives,
    required this.stageOver,
    required this.bottomInset,
    required this.onNext,
  });

  final GameContent content;
  final int stage;
  final Ask ask;
  final Answer answer;
  final Cut target;
  final Cut? landed;

  /// The cut was just added to the guide.
  final bool newlyFound;
  final int lives;
  final int startingLives;

  /// The button leads to stage clear or stage failed.
  final bool stageOver;
  final double bottomInset;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final english = language == 'en';

    return Container(
      decoration: const ShapeDecoration(
        color: Palette.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(34)),
          side: BorderSide(color: Palette.ink, width: 4),
        ),
      ),
      padding: EdgeInsets.fromLTRB(30, 28, 30, 22 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ...switch (answer) {
            Answer.best => _best(l10n, language, english),
            Answer.alsoCorrect => _alsoCorrect(l10n, language, english),
            Answer.wrong => _wrong(l10n, language, english),
            Answer.offChart => [
              FuriganaText(l10n.missedChart, style: headingStyle(22)),
            ],
          },
          const SizedBox(height: 20),
          PillButton(
            label: stageOver
                ? l10n.next
                : answer == Answer.best || answer == Answer.alsoCorrect
                ? (stage >= 3 ? l10n.nextQuestion : l10n.nextCut)
                : l10n.flyAgain,
            onPressed: onNext,
          ),
        ],
      ),
    );
  }

  List<Widget> _best(AppLocalizations l10n, String language, bool english) {
    final question = ask.question;
    final art =
        (question == null ? null : content.questionArt(question)) ??
        content.dishArtFor(target);
    // Mockup 11: in the dish stage, the dish and the other cuts that also
    // work.
    final others = stage == 4 ? ask.alsoCorrect : const <String>{};
    final dish = stage == 4 ? question?.dish : null;
    return [
      Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (newlyFound)
                  FuriganaText(
                    l10n.addedToGuide,
                    style: bodyStyle(16, color: Palette.greenText),
                  ),
                if (dish != null)
                  FuriganaText(
                    l10n.perfectFor(dish.of(language)),
                    style: bodyStyle(15, color: Palette.greenText),
                  ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: FuriganaText(
                    target.name.of(language),
                    style: headingStyle(40),
                  ),
                ),
              ],
            ),
          ),
          if (art != null && content.images.containsKey(art))
            ExcludeSemantics(
              child: RawImage(image: content.images.fromCache(art), width: 126),
            ),
        ],
      ),
      if (english)
        FuriganaText(target.japaneseWithReading(), style: bodyStyle(15)),
      const SizedBox(height: 8),
      FuriganaText(target.description.of(language), style: bodyStyle(16.5)),
      const SizedBox(height: 10),
      if (others.isEmpty)
        _chips(l10n.recommended, [
          for (final dish in target.dishes) dish.of(language),
        ])
      else ...[
        FuriganaText(l10n.alsoTasty, style: bodyStyle(15)),
        const SizedBox(height: 6),
        _chips(null, [
          for (final id in others) content.cuts[id]!.name.of(language),
        ]),
      ],
    ];
  }

  /// An also-correct cut: say so, and name the best one.
  List<Widget> _alsoCorrect(
    AppLocalizations l10n,
    String language,
    bool english,
  ) {
    final others = stage == 4 ? ask.alsoCorrect : const <String>{};
    return [
      FuriganaText(
        landed!.name.of(language),
        style: bodyStyle(16, color: Palette.greenText),
      ),
      FuriganaText(
        l10n.bestIs(target.name.of(language)),
        style: headingStyle(26),
      ),
      if (english)
        FuriganaText(target.japaneseWithReading(), style: bodyStyle(15)),
      const SizedBox(height: 8),
      FuriganaText(target.description.of(language), style: bodyStyle(16)),
      if (others.isNotEmpty) ...[
        const SizedBox(height: 10),
        FuriganaText(l10n.alsoTasty, style: bodyStyle(15)),
        const SizedBox(height: 6),
        _chips(null, [
          for (final id in others) content.cuts[id]!.name.of(language),
        ]),
      ],
    ];
  }

  Widget _chips(String? label, List<String> chips) => Wrap(
    spacing: 8,
    runSpacing: 8,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      if (label != null)
        Padding(
          padding: const EdgeInsets.only(right: 2),
          child: FuriganaText(label, style: bodyStyle(15)),
        ),
      for (final chip in chips)
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
          decoration: BoxDecoration(
            color: Palette.paleGreen,
            borderRadius: BorderRadius.circular(16),
          ),
          child: FuriganaText(chip, style: bodyStyle(16)),
        ),
    ],
  );

  /// Mockup 07: where the pig landed, then the right cut and its description.
  List<Widget> _wrong(AppLocalizations l10n, String language, bool english) {
    final about =
        l10n.cutIntro(target.name.of(language)) +
        target.description.of(language);
    return [
      FuriganaText(
        l10n.thatWas(landed!.name.of(language)),
        style: headingStyle(24),
      ),
      const SizedBox(height: 8),
      if (english)
        FuriganaText(
          target.japaneseWithReading(),
          style: bodyStyle(16, color: Palette.greenText),
        ),
      FuriganaText(about, style: bodyStyle(16)),
      const SizedBox(height: 8),
      Row(
        children: [
          FuriganaText(l10n.remaining, style: bodyStyle(15)),
          const SizedBox(width: 12),
          Lives(
            left: lives,
            total: startingLives,
            full: content.images.fromCache('life_full.webp'),
            empty: content.images.fromCache('life_empty.webp'),
          ),
        ],
      ),
    ];
  }
}
