import 'dart:math';

import 'furigana_text.dart';

import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../content.dart';
import '../core/layout.dart';
import '../core/looks.dart';
import '../core/progress.dart';
import '../l10n/app_localizations.dart';
import 'rewards.dart';
import 'style.dart';
import 'widgets.dart';

/// Mockup 19: the outfit screen. Tapping an unlocked look puts it on.
class ClosetScreen extends StatelessWidget {
  const ClosetScreen({
    super.key,
    required this.content,
    required this.progress,
    required this.height,
    required this.insets,
    required this.onWear,
    required this.onOrigin,
    required this.onBack,
  });

  static const _lockedCard = Color(0xFFE9E6EE);
  static const _lockedPig = Color(0xFFB8AEC8);

  final GameContent content;
  final Progress progress;
  final double height;
  final EdgeInsets insets;
  final void Function(Look look) onWear;

  /// Opens the page about the drawing ブイちゃん comes from.
  final VoidCallback onOrigin;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final looks = content.tuning.looks;
    final worn = looks.worn(progress);
    final points = progress.points;
    final level = looks.levelFor(points);
    final toNext = looks.answersToNextLevel(points);
    final short = height < 760;
    final top = max(insets.top + 8, short ? 16.0 : 47.0);
    final cardHeight = short ? 124.0 : 147.0;

    return KeyActions(
      actions: {LogicalKeyboardKey.escape: onBack},
      child: ColoredBox(
        color: Palette.stageSkies[0],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(20, top, 22, 0),
              child: Row(
                children: [
                  BackButton(label: l10n.back, onPressed: onBack),
                  const SizedBox(width: 15),
                  Expanded(
                    child: FuriganaText(l10n.closet, style: headingStyle(30)),
                  ),
                  FuriganaText(l10n.level(level), style: headingStyle(26)),
                ],
              ),
            ),
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(60, 6, 60, 6),
                      child: FloatingPig(content: content, look: worn.id),
                    ),
                  ),
                  // To the drawing ブイちゃん comes from (mockup 23).
                  Positioned(
                    right: 16,
                    top: 6,
                    child: SizedBox(
                      width: 128,
                      child: PillButton(
                        label: l10n.originLink,
                        color: Palette.white,
                        height: 44,
                        fontSize: 14,
                        onPressed: onOrigin,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            _LevelBar(progress: looks.levelProgress(points)),
            SizedBox(
              height: short ? 34 : 44,
              child: Center(
                child: FuriganaText(
                  toNext == null
                      ? l10n.level(level)
                      : l10n.toNextLevel(toNext, level + 1),
                  style: bodyStyle(16),
                ),
              ),
            ),
            SizedBox(height: short ? 4 : 14),
            // The sheet's side and bottom outlines sit just outside the screen.
            Transform.translate(
              offset: const Offset(0, 4),
              child: OverflowBox(
                minWidth: GameLayout.width + 8,
                maxWidth: GameLayout.width + 8,
                fit: OverflowBoxFit.deferToChild,
                child: Container(
                  decoration: const ShapeDecoration(
                    color: Palette.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(34),
                      ),
                      side: BorderSide(color: Palette.ink, width: 4),
                    ),
                  ),
                  padding: EdgeInsets.fromLTRB(
                    22,
                    short ? 18 : 26,
                    22,
                    (short ? 10 : 22) + insets.bottom,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var row = 0; row < looks.all.length; row += 3) ...[
                        if (row > 0) const SizedBox(height: 14),
                        Row(
                          children: [
                            for (var i = row; i < row + 3; i++) ...[
                              if (i > row) const SizedBox(width: 14),
                              Expanded(
                                child: i < looks.all.length
                                    ? _card(
                                        context,
                                        looks.all[i],
                                        looks,
                                        worn,
                                        language,
                                        cardHeight,
                                      )
                                    : const SizedBox(),
                              ),
                            ],
                          ],
                        ),
                      ],
                      SizedBox(height: short ? 8 : 18),
                      FuriganaText(
                        '${worn.name.of(language)}${language == 'en' ? ': ' : '：'}'
                        '${worn.perkText.of(language)}',
                        textAlign: TextAlign.center,
                        style: bodyStyle(16),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card(
    BuildContext context,
    Look look,
    Looks looks,
    Look worn,
    String language,
    double height,
  ) {
    final l10n = AppLocalizations.of(context);
    final unlocked = looks.isUnlocked(look, progress);
    final wearing = look.id == worn.id;
    final status = wearing
        ? l10n.wearing
        : unlocked
        ? l10n.owned
        : l10n.unlockAt(look.level);
    final name = look.name.of(language);
    final image = '${look.id}_card.webp';
    return Pressable(
      label: unlocked ? '$name、$status' : '$name、${l10n.a11yLocked}、$status',
      onPressed: unlocked && !wearing ? () => onWear(look) : null,
      builder: (pressed) => AnimatedScale(
        scale: pressed ? 0.95 : 1,
        duration: const Duration(milliseconds: 80),
        child: Container(
          height: height,
          decoration: BoxDecoration(
            color: wearing
                ? Palette.paleGreen
                : unlocked
                ? (look.id == 'gold' ? Palette.paleGold : Palette.white)
                : _lockedCard,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Palette.ink, width: 4),
          ),
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
          child: Column(
            children: [
              Expanded(
                child: content.images.containsKey(image)
                    ? RawImage(
                        image: content.images.fromCache(image),
                        // Locked looks show as a flat silhouette.
                        color: unlocked ? null : _lockedPig,
                        colorBlendMode: BlendMode.srcIn,
                      )
                    : const SizedBox(),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: FuriganaText(
                  name,
                  style: headingStyle(15).copyWith(height: 1.3),
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: FuriganaText(
                  status,
                  style: bodyStyle(13).copyWith(height: 1.4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// How far through the current level the player is.
class _LevelBar extends StatelessWidget {
  const _LevelBar({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) => Semantics(
    label: AppLocalizations.of(context)
        .a11yLevelProgress((progress.clamp(0, 1) * 100).round()),
    excludeSemantics: true,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 45),
      child: Container(
        height: 18,
        decoration: BoxDecoration(
          color: Palette.white,
          borderRadius: BorderRadius.circular(9),
          border: Border.all(color: Palette.ink, width: 3.5),
        ),
        child: Padding(
          padding: const EdgeInsets.all(1.5),
          child: Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: progress.clamp(0, 1),
              heightFactor: 1,
              child: Container(
                decoration: BoxDecoration(
                  color: Palette.green,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
