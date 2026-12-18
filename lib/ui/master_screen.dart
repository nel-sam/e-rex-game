import 'dart:math';

import 'furigana_text.dart';

import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../content.dart';
import '../core/layout.dart';
import '../l10n/app_localizations.dart';
import '../platform/links.dart';
import 'leave_game.dart';
import 'rewards.dart';
import 'style.dart';
import 'widgets.dart';

/// Mockup 21: every stage done and every cut found. Shown once, then from
/// the cut guide.
///
/// The game lists no products: the mockup's product photo, name, text and
/// button are left out, and a link goes to E-REX's website instead.
class MasterScreen extends StatelessWidget {
  const MasterScreen({
    super.key,
    required this.content,
    required this.height,
    required this.insets,
    required this.onPlayAgain,
    required this.onBack,
  });

  final GameContent content;
  final double height;
  final EdgeInsets insets;
  final VoidCallback onPlayAgain;

  /// Escape: back to where the screen was opened from.
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final short = height < 760;
    final top = max(insets.top + 8, short ? 20.0 : 40.0);

    return KeyActions(
      actions: {
        LogicalKeyboardKey.enter: onPlayAgain,
        LogicalKeyboardKey.escape: onBack,
      },
      child: SunburstBackground(
        confetti: content.images,
        builder: (context, rays) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: top),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: OutlinedHeading(
                l10n.master,
                color: Palette.white,
                size: short ? 46 : 54,
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) {
                  final disc = min(
                    300.0,
                    min(box.maxWidth - 60, box.maxHeight - 24),
                  );
                  return Center(
                    child: RayCentre(
                      link: rays,
                      child: PopIn(
                        child: WhiteDisc(
                          diameter: disc,
                          child: FloatingPig(content: content, look: 'gold'),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            // The sheet's side and bottom outlines sit just outside the screen.
            Transform.translate(
              offset: const Offset(0, 4),
              child: OverflowBox(
                minWidth: GameLayout.width + 8,
                maxWidth: GameLayout.width + 8,
                fit: OverflowBoxFit.deferToChild,
                child: Container(
                  decoration: const ShapeDecoration(
                    color: Palette.offWhite,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(34),
                      ),
                      side: BorderSide(color: Palette.ink, width: 4),
                    ),
                  ),
                  padding: EdgeInsets.fromLTRB(
                    28,
                    short ? 22 : 30,
                    28,
                    (short ? 14 : 28) + insets.bottom,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: FuriganaText(
                              l10n.masterLine,
                              style: headingStyle(21).copyWith(height: 1.55),
                            ),
                          ),
                          const SizedBox(width: 12),
                          if (content.images.containsKey('erex_logo.webp'))
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Semantics(
                                label: 'E-REX',
                                image: true,
                                child: RawImage(
                                  image: content.images.fromCache(
                                    'erex_logo.webp',
                                  ),
                                  width: 96,
                                ),
                              ),
                            ),
                        ],
                      ),
                      SizedBox(height: short ? 10 : 22),
                      if (LeaveGame.canOpen(context))
                        Center(
                          child: _TextLink(
                            l10n.erexSite,
                            () => LeaveGame.ask(context, Links.erexSite),
                          ),
                        ),
                      Center(child: _TextLink(l10n.playAgain, onPlayAgain)),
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
}

/// Underlined text that works as a button, tall enough to be 44 pixels high
/// on a 360-wide phone, where the layout is scaled down.
class _TextLink extends StatelessWidget {
  const _TextLink(this.text, this.onPressed);

  final String text;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Pressable(
    label: text,
    onPressed: onPressed,
    builder: (pressed) => Container(
      constraints: const BoxConstraints(minHeight: 48, minWidth: 120),
      alignment: Alignment.center,
      child: Opacity(
        opacity: pressed ? 0.6 : 1,
        child: FuriganaText(
          text,
          style: headingStyle(17).copyWith(
            decoration: TextDecoration.underline,
            decorationThickness: 2,
          ),
        ),
      ),
    ),
  );
}
