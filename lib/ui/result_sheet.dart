import 'package:flutter/widgets.dart';

import '../content.dart';
import '../core/cuts.dart';
import '../core/round.dart';
import '../l10n/app_localizations.dart';
import 'style.dart';
import 'widgets.dart';

/// What the player sees after landing: mockup 05 for the best answer and
/// mockup 07 for a wrong cut. Product links stay hidden until real ones exist.
class ResultSheet extends StatelessWidget {
  const ResultSheet({
    super.key,
    required this.content,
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
            Answer.wrong => _wrong(l10n, language, english),
            Answer.offChart => [
              Text(l10n.missedChart, style: headingStyle(22)),
            ],
          },
          const SizedBox(height: 20),
          PillButton(
            label: stageOver
                ? l10n.next
                : answer == Answer.best
                ? l10n.nextCut
                : l10n.flyAgain,
            onPressed: onNext,
          ),
        ],
      ),
    );
  }

  List<Widget> _best(AppLocalizations l10n, String language, bool english) {
    final art = content.dishArtFor(target);
    return [
      Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (newlyFound)
                  Text(
                    l10n.addedToGuide,
                    style: bodyStyle(16, color: Palette.greenText),
                  ),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(target.name.ja, style: headingStyle(40)),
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
        Text('${target.romaji} / ${target.name.en}', style: bodyStyle(15)),
      const SizedBox(height: 8),
      Text(target.description.of(language), style: bodyStyle(16.5)),
      const SizedBox(height: 10),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 2),
            child: Text(l10n.recommended, style: bodyStyle(15)),
          ),
          for (final dish in target.dishes)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
              decoration: BoxDecoration(
                color: Palette.paleGreen,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Text(dish.of(language), style: bodyStyle(16)),
            ),
        ],
      ),
    ];
  }

  List<Widget> _wrong(AppLocalizations l10n, String language, bool english) {
    final description = target.description.of(language);
    return [
      Text(l10n.thatWas(landed!.name.ja), style: headingStyle(24)),
      const SizedBox(height: 8),
      if (english) ...[
        Text(
          '${target.name.ja}  ${target.romaji} / ${target.name.en}',
          style: bodyStyle(16, color: Palette.greenText),
        ),
        Text(description, style: bodyStyle(16)),
      ] else
        Text(l10n.aboutCut(target.name.ja, description), style: bodyStyle(16)),
      const SizedBox(height: 8),
      Row(
        children: [
          Text(l10n.remaining, style: bodyStyle(15)),
          const SizedBox(width: 12),
          Lives(
            left: lives,
            total: startingLives,
            full: content.images.fromCache('life_full.webp'),
            empty: content.images.fromCache('life_empty.webp'),
            label: l10n.remaining,
          ),
        ],
      ),
    ];
  }
}
