import 'dart:math';

import 'furigana_text.dart';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../content.dart';
import '../core/looks.dart';
import '../l10n/app_localizations.dart';
import 'rewards.dart';
import 'style.dart';
import 'widgets.dart';

/// Mockup 18. Shown when the level rises, and when finishing every stage
/// unlocks the golden pig.
class LevelUpScreen extends StatelessWidget {
  const LevelUpScreen({
    super.key,
    required this.content,
    required this.levels,
    required this.look,
    required this.isNew,
    required this.height,
    required this.insets,
    required this.onLater,
    required this.onWear,
  });

  final GameContent content;

  /// The level before and after, or null when nothing but the look changed.
  final (int, int)? levels;

  /// The look just unlocked when [isNew], otherwise the one being worn.
  final Look look;
  final bool isNew;
  final double height;
  final EdgeInsets insets;

  /// Goes on without changing the look. The only button when nothing new
  /// was unlocked.
  final VoidCallback onLater;

  /// Puts on the new look and goes on.
  final VoidCallback onWear;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final levels = this.levels;
    final short = height < 760;
    final top = max(insets.top + 8, short ? 24.0 : 52.0);
    final heading = OutlinedHeading(
      levels == null ? l10n.newWings : l10n.levelUp,
      color: Palette.white,
      size: short ? 46 : 54,
    );

    return KeyActions(
      actions: {
        LogicalKeyboardKey.enter: isNew ? onWear : onLater,
        LogicalKeyboardKey.escape: onLater,
      },
      child: SunburstBackground(
        builder: (context, rays) => Padding(
          padding: EdgeInsets.fromLTRB(22, top, 22, insets.bottom + 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              heading,
              if (levels != null) _LevelChange(from: levels.$1, to: levels.$2),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) {
                    final disc = min(
                      275.0,
                      min(box.maxWidth, box.maxHeight - 16),
                    );
                    return Center(
                      child: RayCentre(
                        link: rays,
                        child: PopIn(
                          child: WhiteDisc(
                            diameter: disc,
                            child: FloatingPig(content: content, look: look.id),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              if (isNew) ...[
                _LookCard(
                  look: look,
                  text: content.levelUpText[look.id],
                  language: language,
                  title: levels == null ? null : l10n.newWings,
                ),
                SizedBox(height: short ? 14 : 24),
              ],
              Row(
                children: [
                  if (isNew) ...[
                    SizedBox(
                      width: 124,
                      child: PillButton(
                        label: l10n.later,
                        color: Palette.white,
                        fontSize: 19,
                        onPressed: onLater,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: PillButton(
                        label: l10n.wearAndFly,
                        color: Palette.ink,
                        textColor: Palette.white,
                        fontSize: 20,
                        onPressed: onWear,
                      ),
                    ),
                  ] else
                    Expanded(
                      child: PillButton(
                        label: l10n.next,
                        color: Palette.white,
                        onPressed: onLater,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Lv.2 → Lv.3", the new level larger.
class _LevelChange extends StatelessWidget {
  const _LevelChange({required this.from, required this.to});

  final int from;
  final int to;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      label: '${l10n.level(from)} → ${l10n.level(to)}',
      child: ExcludeSemantics(
        child: SizedBox(
          height: 56,
          child: Center(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: l10n.level(from), style: headingStyle(24)),
                  const WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 14),
                      child: CustomPaint(size: Size(22, 16), painter: _Arrow()),
                    ),
                  ),
                  TextSpan(text: l10n.level(to), style: headingStyle(38)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Arrow extends CustomPainter {
  const _Arrow();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Palette.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final y = size.height / 2;
    canvas.drawPath(
      Path()
        ..moveTo(2, y)
        ..lineTo(size.width - 3, y)
        ..moveTo(size.width - 10, y - 7)
        ..lineTo(size.width - 3, y)
        ..lineTo(size.width - 10, y + 7),
      paint,
    );
  }

  @override
  bool shouldRepaint(_Arrow old) => false;
}

/// The white card naming the new look and what it does.
class _LookCard extends StatelessWidget {
  const _LookCard({
    required this.look,
    required this.text,
    required this.language,
    this.title,
  });

  final Look look;

  /// From level_up_text.json. Without it, the look's name and perk are shown.
  final LevelUpText? text;
  final String language;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    final name = (text?.name ?? look.name).of(language);
    final body = (text?.text ?? look.perkText).of(language);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      decoration: BoxDecoration(
        color: Palette.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: Palette.ink, width: 4),
      ),
      child: Column(
        children: [
          if (title != null)
            FuriganaText(
              title,
              textAlign: TextAlign.center,
              style: bodyStyle(16, color: Palette.greenText),
            ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: FuriganaText(name, style: headingStyle(29)),
          ),
          const SizedBox(height: 4),
          FuriganaText(
            body,
            textAlign: TextAlign.center,
            style: bodyStyle(16).copyWith(height: 1.4),
          ),
        ],
      ),
    );
  }
}
