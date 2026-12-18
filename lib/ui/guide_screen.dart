import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../content.dart';
import '../core/chart.dart';
import '../core/cuts.dart';
import '../core/progress.dart';
import '../game/chart_painter.dart';
import '../l10n/app_localizations.dart';
import 'illustrations.dart';
import 'style.dart';
import 'widgets.dart';

/// Mockup 20: the cuts found so far. Cuts not found yet show as unknownCut.
class GuideScreen extends StatelessWidget {
  const GuideScreen({
    super.key,
    required this.content,
    required this.progress,
    required this.height,
    required this.insets,
    required this.onBack,
    this.onMaster,
  });

  /// Chart point (0, 0) on the screen and the chart's size, from the mockup.
  static const _chartAt = Offset(18.7, 123.7);

  /// Where the picture box starts on the screen in the mockup.
  static const _box = Offset(20, 97);
  static const _chartScale = 0.928;
  static const _shadow = Color(0xFF162C20);
  static const _star = Color(0xFFF3E6A0);

  /// Stars on the night sky, from the mockup.
  static const _stars = [
    Offset(375, 121),
    Offset(205, 131),
    Offset(35, 141),
    Offset(221, 151),
    Offset(92, 182),
    Offset(19, 252),
    Offset(36, 274),
    Offset(359, 232),
    Offset(75, 294),
    Offset(326, 324),
    Offset(343, 345),
    Offset(172, 356),
    Offset(213, 375),
    Offset(42, 385),
    Offset(382, 365),
  ];

  final GameContent content;
  final Progress progress;
  final double height;
  final EdgeInsets insets;
  final VoidCallback onBack;

  /// Opens the 部位マスター screen again. Null until it has been shown.
  final VoidCallback? onMaster;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final cuts = content.cuts.values.toList();
    final found = {
      for (final c in cuts)
        if (progress.foundCuts.contains(c.id)) c.id,
    };
    final top = max(insets.top + 8, height < 760 ? 16.0 : 47.0);

    return KeyActions(
      actions: {
        LogicalKeyboardKey.escape: onBack,
        LogicalKeyboardKey.enter: onBack,
      },
      child: ColoredBox(
        color: Palette.guideGreen,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20, top, 20, insets.bottom + 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  BackButton(label: l10n.back, onPressed: onBack),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Text(
                      l10n.guideTitle,
                      style: headingStyle(30, color: Palette.white),
                    ),
                  ),
                  Text(
                    l10n.foundCount(found.length, cuts.length),
                    style: headingStyle(26, color: Palette.white),
                  ),
                ],
              ),
              SizedBox(
                height: 313,
                child: Semantics(
                  label: l10n.a11yChart,
                  excludeSemantics: true,
                  child: CustomPaint(
                    painter: Illustration((canvas, size) {
                      _paintStars(canvas);
                      _paintChart(canvas, found, language);
                    }),
                  ),
                ),
              ),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                mainAxisSpacing: 16,
                crossAxisSpacing: 15,
                childAspectRatio: 167.5 / 74,
                children: [
                  for (final cut in cuts)
                    _CutCard(
                      cut: cut,
                      color: Color(content.chart[cut.id].color),
                      found: found.contains(cut.id),
                    ),
                ],
              ),
              const SizedBox(height: 22),
              if (onMaster case final onMaster?)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40),
                  child: PillButton(
                    label: l10n.master,
                    color: Palette.yellow,
                    height: 54,
                    fontSize: 19,
                    onPressed: onMaster,
                  ),
                )
              else
                Text(
                  l10n.collectAll,
                  textAlign: TextAlign.center,
                  style: bodyStyle(16, color: Palette.white),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _paintStars(Canvas canvas) {
    final paint = Paint()..color = _star;
    for (final star in _stars) {
      canvas.drawCircle(star - _box, 3, paint);
    }
  }

  void _paintChart(Canvas canvas, Set<String> found, String language) {
    ChartPainter(
      chart: content.chart,
      images: content.images,
      shadowColor: _shadow,
      language: language,
    ).paint(
      canvas,
      ChartPlacement(
        focus: const Pt(0, 0),
        at: Pt(_chartAt.dx - _box.dx, _chartAt.dy - _box.dy),
        scale: _chartScale,
      ),
      labelled: found,
      known: found,
    );
  }
}

class _CutCard extends StatelessWidget {
  const _CutCard({required this.cut, required this.color, required this.found});

  static const _hiddenFill = Color(0xFF3E5B4A);
  static const _hiddenBar = Color(0xFF6F8C7A);
  static const _hiddenText = Color(0xFFE6ECE8);

  final Cut cut;
  final Color color;
  final bool found;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final language = Localizations.localeOf(context).languageCode;
    final english = language == 'en';
    final name = found ? cut.name.of(language) : l10n.unknownCut;
    final note = found ? cut.shortDescription.of(language) : l10n.notFound;
    return Semantics(
      label: found
          ? '$name${english ? ', ${cut.japaneseWithReading()}' : ''}, $note'
          : note,
      excludeSemantics: true,
      child: Container(
        decoration: BoxDecoration(
          color: found ? Palette.white : _hiddenFill,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Palette.ink, width: 4),
        ),
        padding: const EdgeInsets.fromLTRB(9, 10, 10, 10),
        child: Row(
          children: [
            Container(
              width: 15,
              decoration: BoxDecoration(
                color: found ? color : _hiddenBar,
                borderRadius: BorderRadius.circular(7.5),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      name,
                      style: headingStyle(
                        17,
                        color: found ? Palette.ink : _hiddenText,
                      ).copyWith(height: 1.2),
                    ),
                  ),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      note,
                      style: bodyStyle(
                        13,
                        color: found ? Palette.ink : _hiddenText,
                      ).copyWith(height: 1.4),
                    ),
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
