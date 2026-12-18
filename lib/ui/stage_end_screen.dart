import 'dart:math';

import 'furigana_text.dart';

import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../content.dart';
import '../core/layout.dart';
import '../core/progress.dart';
import '../game/pig_painter.dart';
import '../l10n/app_localizations.dart';
import 'illustrations.dart';
import 'style.dart';
import 'widgets.dart';

/// Stage clear, or the gentle "try again" screen when no lives are left.
/// There is no mockup, so it follows the result screens (05 and 07).
class StageEndScreen extends StatefulWidget {
  const StageEndScreen({
    super.key,
    required this.content,
    required this.progress,
    required this.stage,
    required this.cleared,
    required this.height,
    required this.insets,
    required this.onRetry,
    required this.onStages,
  });

  final GameContent content;
  final Progress progress;
  final int stage;
  final bool cleared;
  final double height;
  final EdgeInsets insets;

  /// Plays the same stage again from the first question.
  final VoidCallback onRetry;
  final VoidCallback onStages;

  @override
  State<StageEndScreen> createState() => _StageEndScreenState();
}

class _StageEndScreenState extends State<StageEndScreen>
    with SingleTickerProviderStateMixin {
  late final _float = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _float.reset();
    } else if (!_float.isAnimating) {
      _float.repeat();
    }
  }

  @override
  void dispose() {
    _float.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final StageEndScreen(:content, :stage, :cleared, :insets) = widget;
    final sky = [
      l10n.stage1Sky,
      l10n.stage2Sky,
      l10n.stage3Sky,
      l10n.stage4Sky,
    ][stage - 1];
    final found = content.cuts.keys
        .where(widget.progress.foundCuts.contains)
        .length;
    final (primary, primaryAction, secondary, secondaryAction) = cleared
        ? (l10n.stages, widget.onStages, l10n.playAgain, widget.onRetry)
        : (l10n.retryStage, widget.onRetry, l10n.back, widget.onStages);

    return KeyActions(
      actions: {
        LogicalKeyboardKey.enter: primaryAction,
        LogicalKeyboardKey.escape: widget.onStages,
      },
      child: ColoredBox(
        color: Palette.stageSkies[stage - 1],
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(height: max(insets.top, 40.0) + 20),
            OutlinedHeading(
              cleared ? l10n.stageClear : l10n.stageFailed,
              color: cleared ? Palette.green : Palette.white,
              size: 44,
            ),
            Expanded(
              child: ExcludeSemantics(
                child: CustomPaint(
                  painter: Illustration(_paintPig, repaint: _float),
                ),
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
                    color: Palette.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(34),
                      ),
                      side: BorderSide(color: Palette.ink, width: 4),
                    ),
                  ),
                  padding: EdgeInsets.fromLTRB(34, 26, 34, 22 + insets.bottom),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      FuriganaText(
                        '${l10n.stageNumber(stage)}　$sky',
                        style: headingStyle(22),
                      ),
                      FuriganaText(
                        '${l10n.guideTitle}  ${l10n.foundCount(found, content.cuts.length)}',
                        style: bodyStyle(16, color: Palette.greenText),
                      ),
                      const SizedBox(height: 16),
                      PillButton(label: primary, onPressed: primaryAction),
                      const SizedBox(height: 12),
                      PillButton(
                        label: secondary,
                        color: Palette.white,
                        height: 50,
                        fontSize: 17,
                        onPressed: secondaryAction,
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

  void _paintPig(Canvas canvas, Size size) {
    final wave = sin(_float.value * 2 * pi);
    final scale = min(0.75, size.height / 300);
    drawPig(
      canvas,
      widget.content,
      PigView.front,
      look: widget.content.tuning.looks.worn(widget.progress).id,
      at: Offset(size.width / 2, size.height / 2 + wave * 6),
      scale: scale,
      oops: !widget.cleared,
      darkBackground: widget.stage >= 3,
      tiltDegrees: widget.cleared || !_float.isAnimating ? 0 : -8,
      wingAngle: _float.isAnimating && widget.cleared
          ? (1 - cos(_float.value * 8 * pi)) * 0.12
          : 0,
    );
  }
}
