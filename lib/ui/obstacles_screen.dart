import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../content.dart';
import '../core/looks.dart';
import '../core/progress.dart';
import '../game/pig_painter.dart';
import '../l10n/app_localizations.dart';
import 'furigana_text.dart';
import 'illustrations.dart';
import 'style.dart';
import 'widgets.dart';

/// Mockup 17: wind and birds, the stages they come in, and the outfits that
/// help. The mockup is 860 wide; on the phone it is one scrolling column.
/// Opened from how to play and the pause menu. Needs
/// [GameContent.loadObstacles].
class ObstaclesScreen extends StatelessWidget {
  const ObstaclesScreen({
    super.key,
    required this.content,
    required this.progress,
    required this.height,
    required this.insets,
    required this.onBack,
  });

  static const _lockedPig = Color(0xFFB8AEC8);

  final GameContent content;
  final Progress progress;
  final double height;
  final EdgeInsets insets;
  final VoidCallback onBack;

  /// The outfits that help, from their perks in tuning.json: quicker turns
  /// help against birds, less wind push against wind.
  static List<(Look, bool helpsWind)> helpers(Looks looks) => [
    for (final look in looks.all)
      if (look.perk.steerAcceleration > 1 || look.perk.maxSteerSpeed > 1)
        (look, false),
    for (final look in looks.all)
      if (look.perk.windDrift < 1) (look, true),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final top = max(insets.top + 8, height < 760 ? 16.0 : 47.0);
    final tuning = content.tuning;
    final looks = tuning.looks;

    return KeyActions(
      actions: {LogicalKeyboardKey.escape: onBack},
      child: ColoredBox(
        color: Palette.offWhite,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(20, top, 20, 0),
              child: Row(
                children: [
                  BackButton(label: l10n.back, onPressed: onBack),
                  const SizedBox(width: 15),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: FuriganaText(
                        l10n.obstaclesTitle,
                        style: headingStyle(26),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  if (content.images.containsKey('erex_mark.webp'))
                    ExcludeSemantics(
                      child: RawImage(
                        image: content.images.fromCache('erex_mark.webp'),
                        width: 56,
                      ),
                    ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(20, 16, 20, insets.bottom + 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _ObstacleCard(
                      sky: Palette.stageSkies[1],
                      picture: _paintWind,
                      title: l10n.wind,
                      body: l10n.windBody,
                    ),
                    const SizedBox(height: 16),
                    _ObstacleCard(
                      sky: Palette.stageSkies[2],
                      picture: _paintBirds,
                      title: l10n.birdName,
                      body: l10n.birdBody,
                    ),
                    const SizedBox(height: 16),
                    for (final row in const [
                      [1, 2],
                      [3, 4],
                    ]) ...[
                      Row(
                        children: [
                          for (final stage in row) ...[
                            if (stage.isEven) const SizedBox(width: 12),
                            Expanded(child: _stage(l10n, stage)),
                          ],
                        ],
                      ),
                      const SizedBox(height: 12),
                    ],
                    const SizedBox(height: 4),
                    for (final (look, helpsWind) in helpers(looks)) ...[
                      _Helper(
                        content: content,
                        look: look,
                        unlocked: looks.isUnlocked(look, progress),
                        name: look.name.of(language),
                        helps: helpsWind ? l10n.helpsWind : l10n.helpsBirds,
                      ),
                      const SizedBox(height: 14),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stage(AppLocalizations l10n, int stage) {
    final tuning = content.tuning;
    final wind = tuning.windStages.contains(stage);
    final birds = tuning.birdStages.contains(stage);
    final dark = stage >= 3;
    final text = dark ? Palette.white : Palette.ink;
    final sky = [
      l10n.stage1Sky,
      l10n.stage2Sky,
      l10n.stage3Sky,
      l10n.stage4Sky,
    ];
    final name = switch ((wind, birds)) {
      (true, true) => l10n.windAndBirds,
      (true, false) => l10n.wind,
      (false, true) => l10n.birds,
      (false, false) => l10n.noObstacles,
    };
    return Container(
      height: 136,
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
      decoration: BoxDecoration(
        color: Palette.stageSkies[stage - 1],
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: FuriganaText(
              '${l10n.stageNumber(stage)}　${sky[stage - 1]}',
              style: bodyStyle(14, color: text),
            ),
          ),
          SizedBox(
            height: 36,
            width: double.infinity,
            child: ExcludeSemantics(
              child: CustomPaint(
                painter: Illustration(
                  (canvas, size) =>
                      _paintIcons(canvas, size, stage, wind, birds),
                ),
              ),
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: FuriganaText(name, style: headingStyle(20, color: text)),
          ),
        ],
      ),
    );
  }

  ui.Image? _image(String name) =>
      content.images.containsKey(name) ? content.images.fromCache(name) : null;

  /// Draws [name] [width] wide, centred on [at].
  void _draw(
    Canvas canvas,
    String name,
    Offset at,
    double width, {
    bool mirrored = false,
    double angle = 0,
    Color? tint,
  }) {
    final image = _image(name);
    if (image == null) return;
    final height = width * image.height / image.width;
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.rotate(angle);
    if (mirrored) canvas.scale(-1, 1);
    canvas.drawImageRect(
      image,
      Offset.zero & Size(image.width.toDouble(), image.height.toDouble()),
      Rect.fromCenter(center: Offset.zero, width: width, height: height),
      Paint()
        ..filterQuality = FilterQuality.medium
        ..colorFilter = tint == null
            ? null
            : ColorFilter.mode(tint, BlendMode.srcIn),
    );
    canvas.restore();
  }

  void _paintIcons(Canvas canvas, Size size, int stage, bool wind, bool birds) {
    final middle = size.center(Offset.zero);
    final both = wind && birds;
    if (wind) {
      _draw(
        canvas,
        'gust.webp',
        middle + Offset(both ? -24 : 0, 0),
        70,
        tint: stage == 4 ? const Color(0xFFA9A2E6) : Palette.white,
      );
    }
    if (birds) {
      _draw(
        canvas,
        stage == 4 ? 'bird_helmet.webp' : 'bird.webp',
        middle + Offset(both ? 30 : 0, 0),
        40,
      );
    }
  }

  /// The pig carried sideways by gusts, as in mockup 17.
  void _paintWind(Canvas canvas, Size size) {
    for (final (x, y) in const [(0.32, 0.36), (0.78, 0.6)]) {
      _draw(
        canvas,
        'gust.webp',
        Offset(size.width * x, size.height * y),
        170,
        tint: Palette.white,
      );
    }
    _draw(canvas, 'leaf.webp', Offset(size.width * 0.86, 22), 24, angle: 0.6);
    _draw(
      canvas,
      'leaf.webp',
      Offset(size.width * 0.14, size.height - 22),
      22,
      angle: -0.4,
    );
    drawPig(
      canvas,
      content,
      PigView.front,
      at: Offset(size.width * 0.56, size.height * 0.5),
      scale: min(0.5, size.height / 300),
      tiltDegrees: -10,
      wingAngle: 0.2,
    );
  }

  /// A warning sign, the dots of a bird's path, and the bird.
  void _paintBirds(Canvas canvas, Size size) {
    final y = size.height * 0.5;
    _draw(canvas, 'warning.webp', Offset(38, y), 46);
    final dot = Paint()..color = Palette.yellow;
    for (var i = 0; i < 4; i++) {
      canvas.drawCircle(Offset(84 + i * 19.0, y + 2), 3.5, dot);
    }
    _draw(canvas, 'bird.webp', Offset(size.width - 76, y), 110);
  }
}

/// Wind or birds: a picture, the name and what to do.
class _ObstacleCard extends StatelessWidget {
  const _ObstacleCard({
    required this.sky,
    required this.picture,
    required this.title,
    required this.body,
  });

  final Color sky;
  final void Function(Canvas canvas, Size size) picture;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
    decoration: BoxDecoration(
      color: Palette.white,
      borderRadius: BorderRadius.circular(28),
      border: Border.all(color: Palette.ink, width: 4),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Container(
            height: 150,
            color: sky,
            child: ExcludeSemantics(
              child: CustomPaint(painter: Illustration(picture)),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: FuriganaText(
            title,
            style: headingStyle(24).copyWith(height: 1.3),
          ),
        ),
        const SizedBox(height: 4),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6),
          child: FuriganaText(body, style: bodyStyle(16).copyWith(height: 1.6)),
        ),
      ],
    ),
  );
}

/// An outfit that helps, or its silhouette while it is locked.
class _Helper extends StatelessWidget {
  const _Helper({
    required this.content,
    required this.look,
    required this.unlocked,
    required this.name,
    required this.helps,
  });

  final GameContent content;
  final Look look;
  final bool unlocked;
  final String name;
  final String helps;

  @override
  Widget build(BuildContext context) {
    final card = '${look.id}_card.webp';
    final l10n = AppLocalizations.of(context);
    return Semantics(
      label: unlocked ? '$name、$helps' : '$name、${l10n.a11yLocked}、$helps',
      excludeSemantics: true,
      child: Container(
        height: 120,
        padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
        decoration: BoxDecoration(
          color: Palette.paleGreen,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 120,
              child: content.images.containsKey(card)
                  ? RawImage(
                      image: content.images.fromCache(card),
                      // Locked: the flat silhouette, as on the outfit screen.
                      color: unlocked ? null : ObstaclesScreen._lockedPig,
                      colorBlendMode: BlendMode.srcIn,
                    )
                  : null,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: FuriganaText(
                      name,
                      style: headingStyle(20).copyWith(height: 1.35),
                    ),
                  ),
                  FuriganaText(
                    helps,
                    style: bodyStyle(16).copyWith(height: 1.5),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
