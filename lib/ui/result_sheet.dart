import 'package:flutter/widgets.dart';

import '../core/cuts.dart';
import '../core/round.dart';
import '../l10n/app_localizations.dart';
import 'style.dart';
import 'widgets.dart';

/// What the player sees after landing. Milestone 1 shows the answer only;
/// lives, dishes and the cut guide come with the complete loop.
class ResultSheet extends StatelessWidget {
  const ResultSheet({
    super.key,
    required this.answer,
    required this.target,
    required this.landed,
    required this.bottomInset,
    required this.onNext,
  });

  final Answer answer;
  final Cut target;
  final Cut? landed;
  final double bottomInset;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final english = language == 'en';
    final best = answer == Answer.best;
    String withMeaning(Cut cut) => english
        ? '${cut.name.ja}  ${cut.romaji} / ${cut.name.en}'
        : cut.name.ja;

    return Container(
      decoration: const ShapeDecoration(
        color: Palette.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(34)),
          side: BorderSide(color: Palette.ink, width: 4),
        ),
      ),
      padding: EdgeInsets.fromLTRB(26, 30, 26, 24 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          switch (answer) {
            Answer.best => Text(target.name.ja, style: headingStyle(34)),
            Answer.wrong => Text(
              l10n.thatWas(landed!.name.ja),
              style: headingStyle(24),
            ),
            Answer.offChart => Text(l10n.missedChart, style: headingStyle(22)),
          },
          const SizedBox(height: 6),
          if (best && english)
            Text('${target.romaji} / ${target.name.en}', style: bodyStyle(15)),
          if (answer == Answer.wrong)
            Text(
              withMeaning(target),
              style: bodyStyle(16, color: Palette.greenText),
            ),
          if (answer != Answer.offChart)
            Text(target.description.of(language), style: bodyStyle(17)),
          const SizedBox(height: 18),
          PillButton(
            label: best ? l10n.nextCut : l10n.flyAgain,
            onPressed: onNext,
          ),
        ],
      ),
    );
  }
}
