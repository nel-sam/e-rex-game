import 'dart:math';

import 'furigana_text.dart';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../content.dart';
import '../core/progress.dart';
import '../l10n/app_localizations.dart';
import 'style.dart';
import 'widgets.dart';

/// Mockup 08.
class StageSelectScreen extends StatelessWidget {
  const StageSelectScreen({
    super.key,
    required this.content,
    required this.progress,
    required this.playableStages,
    required this.height,
    required this.insets,
    required this.onBack,
    required this.onPlay,
  });

  final GameContent content;
  final Progress progress;

  /// Stages built so far. Later stages show as locked even when unlocked.
  final int playableStages;
  final double height;
  final EdgeInsets insets;
  final VoidCallback onBack;
  final void Function(int stage) onPlay;

  bool _canPlay(int stage) =>
      stage <= playableStages && progress.isUnlocked(stage);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final top = max(insets.top + 8, height < 760 ? 16.0 : 44.0);
    final current = progress.currentStage;
    // Enter plays the stage marked いまここ, or the last one that can be played.
    final quick = [
      for (var s = Progress.stageCount; s >= 1; s--)
        if (_canPlay(s) && (current == null || s <= current)) s,
    ].firstOrNull;

    return KeyActions(
      actions: {
        LogicalKeyboardKey.escape: onBack,
        if (quick != null) LogicalKeyboardKey.enter: () => onPlay(quick),
      },
      child: ColoredBox(
        color: Palette.offWhite,
        child: Padding(
          padding: EdgeInsets.only(top: top),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    BackButton(label: l10n.back, onPressed: onBack),
                    const SizedBox(width: 15),
                    Expanded(
                      child: FuriganaText(l10n.stages, style: headingStyle(28)),
                    ),
                    ExcludeSemantics(
                      child: RawImage(
                        image: content.images.fromCache('erex_mark.webp'),
                        width: 66,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(20, 4, 20, insets.bottom + 20),
                  child: Column(
                    spacing: 7,
                    children: [
                      for (var stage = 1; stage <= Progress.stageCount; stage++)
                        _StageCard(
                          content: content,
                          stage: stage,
                          cleared: progress.clearedStages.contains(stage),
                          current: stage == current && _canPlay(stage),
                          onPlay: _canPlay(stage) ? () => onPlay(stage) : null,
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StageCard extends StatelessWidget {
  const _StageCard({
    required this.content,
    required this.stage,
    required this.cleared,
    required this.current,
    required this.onPlay,
  });

  /// The decorative ブイちゃん on each card, as in the mockup.
  static const _looks = ['baby', 'pilot', 'butterfly', 'origami'];
  static const _lockedPig = Color(0xFFB8AEC8);

  final GameContent content;
  final int stage;
  final bool cleared;
  final bool current;
  final VoidCallback? onPlay;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final locked = onPlay == null;
    final dark = stage >= 3;
    final text = dark ? Palette.white : Palette.ink;
    final sky = [
      l10n.stage1Sky,
      l10n.stage2Sky,
      l10n.stage3Sky,
      l10n.stage4Sky,
    ];
    final goal = [
      l10n.stage1Goal,
      l10n.stage2Goal,
      l10n.stage3Goal,
      l10n.stage4Goal,
    ][stage - 1];
    final tuning = content.tuning;
    final obstacle = switch ((
      tuning.windStages.contains(stage),
      tuning.birdStages.contains(stage),
    )) {
      (true, true) => l10n.windAndBirds,
      (true, false) => l10n.wind,
      (false, true) => l10n.birds,
      (false, false) => null,
    };
    final status = locked
        ? l10n.a11yLocked
        : cleared
        ? l10n.stageClear
        : current
        ? l10n.youAreHere
        : '';
    final pig = '${_looks[stage - 1]}_card.webp';

    final card = Container(
      height: 155,
      decoration: BoxDecoration(
        color: Palette.stageSkies[stage - 1],
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Palette.ink, width: 4),
      ),
      child: Stack(
        children: [
          if (content.images.containsKey(pig))
            Positioned(
              right: 14,
              bottom: 8,
              child: ExcludeSemantics(
                child: RawImage(
                  image: content.images.fromCache(pig),
                  width: 105,
                  height: 84,
                  color: locked ? _lockedPig : null,
                  colorBlendMode: BlendMode.srcIn,
                ),
              ),
            ),
          Positioned(
            left: 20,
            right: 20,
            top: 14,
            bottom: 14,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    FuriganaText(
                      '${l10n.stageNumber(stage)}　${sky[stage - 1]}',
                      style: bodyStyle(15, color: text).copyWith(height: 1.6),
                    ),
                    if (obstacle != null) ...[
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: Palette.yellow,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: FuriganaText(
                          obstacle,
                          style: bodyStyle(14).copyWith(height: 1.6),
                        ),
                      ),
                    ],
                  ],
                ),
                const Spacer(),
                SizedBox(
                  width: 205,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: FuriganaText(
                      goal,
                      style: headingStyle(22, color: text),
                    ),
                  ),
                ),
                const Spacer(),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 210),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: Palette.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: FuriganaText(
                      _example(language),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: bodyStyle(15),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            right: 16,
            top: 16,
            child: locked
                ? const Badge.locked()
                : cleared
                ? const Badge.cleared()
                : current
                ? Container(
                    height: 38,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Palette.green,
                      borderRadius: BorderRadius.circular(19),
                    ),
                    child: FuriganaText(
                      l10n.youAreHere,
                      style: headingStyle(15),
                    ),
                  )
                : const SizedBox(),
          ),
        ],
      ),
    );

    return Pressable(
      key: ValueKey('stage$stage'),
      label: '${l10n.stageNumber(stage)} ${sky[stage - 1]} $goal $status',
      onPressed: onPlay,
      builder: (pressed) => AnimatedScale(
        scale: pressed ? 0.98 : 1,
        duration: const Duration(milliseconds: 80),
        child: current
            ? DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(35),
                  border: Border.all(color: Palette.green, width: 5),
                ),
                child: card,
              )
            : Padding(padding: const EdgeInsets.all(5), child: card),
      ),
    );
  }

  /// A sample of what the stage asks, from the data: a cut name in stages 1
  /// and 2 (as in the mockup), and the first question in stages 3 and 4.
  String _example(String language) {
    if (stage <= 2) {
      final cut = content.cuts[stage == 1 ? 'rosu' : 'hire'];
      return cut?.name.of(language) ?? '';
    }
    final question = content.questions.where((q) => q.stage == stage);
    if (question.isEmpty) return '';
    return question.first.prompt
        .of(language)
        .replaceAll('\n', language == 'en' ? ' ' : '');
  }
}
