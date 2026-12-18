import 'dart:math';

import 'furigana_text.dart';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../content.dart';
import '../core/layout.dart';
import '../game/pig_painter.dart';
import '../game/sky.dart';
import '../l10n/app_localizations.dart';
import 'illustrations.dart';
import 'style.dart';
import 'widgets.dart';

/// Mockup 02.
class TitleScreen extends StatefulWidget {
  const TitleScreen({
    super.key,
    required this.content,
    required this.height,
    required this.insets,
    required this.onStart,
    required this.onGuide,
    required this.onCloset,
    required this.onSettings,
  });

  final GameContent content;
  final double height;
  final EdgeInsets insets;
  final VoidCallback onStart;
  final VoidCallback onGuide;
  final VoidCallback onCloset;
  final VoidCallback onSettings;

  @override
  State<TitleScreen> createState() => _TitleScreenState();
}

class _TitleScreenState extends State<TitleScreen>
    with SingleTickerProviderStateMixin {
  /// The least height that fits everything without overlaps. Shorter screens
  /// show the same layout a little smaller.
  static const _contentHeight = 820.0;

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
    final notch = max(0.0, widget.insets.top - 8);
    final contentHeight = max(widget.height, _contentHeight + notch);
    return KeyActions(
      actions: {
        LogicalKeyboardKey.enter: widget.onStart,
        LogicalKeyboardKey.space: widget.onStart,
      },
      child: ColoredBox(
        color: SkyTheme.morning.sky,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(painter: Illustration(_paintPuffs)),
            Positioned(left: 0, right: 0, bottom: 0, child: _hills()),
            FittedBox(
              alignment: Alignment.bottomCenter,
              child: SizedBox(
                width: GameLayout.width,
                height: contentHeight,
                child: _content(context, notch, contentHeight),
              ),
            ),
            Positioned(
              right: 25,
              bottom: max(widget.insets.bottom + 8, 24.0),
              child: _menu(AppLocalizations.of(context)),
            ),
            // Outside the scaled layout, so it stays full size on short phones.
            Positioned(
              right: 20,
              top: max(widget.insets.top, 0.0) + 22,
              child: SettingsButton(
                label: AppLocalizations.of(context).settings,
                onPressed: widget.onSettings,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Outfits and the cut guide. Outside the scaled layout, so the buttons stay
  /// at least 44 units tall on short phones.
  Widget _menu(AppLocalizations l10n) => Row(
    children: [
      for (final (label, width, action) in [
        (l10n.closet, 92.0, widget.onCloset),
        (l10n.guide, 81.0, widget.onGuide),
      ])
        Padding(
          padding: const EdgeInsets.only(left: 12),
          child: SizedBox(
            width: width,
            child: PillButton(
              label: label,
              color: Palette.white,
              height: 50,
              fontSize: 15,
              onPressed: action,
            ),
          ),
        ),
    ],
  );

  Widget _content(BuildContext context, double notch, double height) {
    final l10n = AppLocalizations.of(context);
    final images = widget.content.images;
    // 「とんで！」 above 「ブイブイ」, split after the first exclamation mark.
    final split = l10n.appTitle.indexOf(RegExp('[！!]')) + 1;
    final extra = max(0.0, height - notch - 844) / 2;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: 127,
          top: -4,
          child: Container(
            width: 136,
            height: 106 + notch,
            alignment: Alignment.bottomCenter,
            padding: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Palette.offWhite,
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(24),
              ),
              border: Border.all(color: Palette.ink, width: 4),
            ),
            child: RawImage(
              image: images.fromCache('erex_logo.webp'),
              width: 104,
            ),
          ),
        ),
        Positioned(
          left: 10,
          right: 10,
          top: 163 + notch,
          child: Center(
            child: OutlinedHeading(
              l10n.appTitle.substring(split).trim(),
              color: Palette.green,
              size: 76,
            ),
          ),
        ),
        Positioned(
          left: 10,
          right: 18,
          top: 110 + notch,
          child: Center(
            child: OutlinedHeading(
              l10n.appTitle.substring(0, split),
              color: Palette.white,
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: 275 + notch,
          child: FuriganaText(
            l10n.tagline,
            textAlign: TextAlign.center,
            style: bodyStyle(18).copyWith(height: 1.3),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: 300 + notch + extra,
          height: 300,
          child: CustomPaint(
            painter: Illustration(_paintPigAndChart, repaint: _float),
          ),
        ),
        Positioned(
          left: 112,
          width: 250,
          bottom: 196,
          child: PillButton(
            label: l10n.start,
            height: 68,
            fontSize: 25,
            onPressed: widget.onStart,
          ),
        ),
      ],
    );
  }

  /// The hills with the shop, and the logo on the shop's blank sign.
  Widget _hills() => SizedBox(
    height: 220,
    child: Stack(
      children: [
        RawImage(
          image: widget.content.images.fromCache('hills_and_shop.webp'),
          width: GameLayout.width,
          height: 220,
        ),
        Positioned(
          left: 54,
          top: 22,
          child: RawImage(
            image: widget.content.images.fromCache('erex_logo.webp'),
            width: 48,
          ),
        ),
      ],
    ),
  );

  void _paintPuffs(Canvas canvas, Size size) {
    final paint = Paint()
      ..filterQuality = FilterQuality.medium
      ..colorFilter = ColorFilter.mode(
        SkyTheme.morning.backClouds!,
        BlendMode.srcIn,
      );
    for (final (name, at) in const [
      ('cloud_puff_1.webp', Offset(-55, 18)),
      ('cloud_puff_2.webp', Offset(317, 183)),
    ]) {
      final image = widget.content.images.fromCache(name);
      canvas.drawImageRect(
        image,
        Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
        at & const Size(136, 62),
        paint,
      );
    }
  }

  void _paintPigAndChart(Canvas canvas, Size size) {
    final wave = sin(_float.value * 2 * pi);
    drawChart(canvas, widget.content, at: const Offset(142.6, 2), scale: 0.58);
    final dot = Paint()..color = Palette.white;
    for (final at in const [
      Offset(61, 224),
      Offset(51, 241),
      Offset(44, 260),
      Offset(40, 279),
    ]) {
      canvas.drawOval(Rect.fromCenter(center: at, width: 7, height: 8), dot);
    }
    drawPig(
      canvas,
      widget.content,
      PigView.front,
      at: Offset(124, 178 + wave * 4),
      scale: 0.733,
      tiltDegrees: -10,
      wingAngle: _float.isAnimating
          ? (1 - cos(_float.value * 8 * pi)) * 0.1
          : 0,
    );
  }
}
