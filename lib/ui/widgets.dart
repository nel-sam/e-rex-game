import 'dart:math';
import 'dart:ui' as ui;

import 'furigana_text.dart';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../l10n/app_localizations.dart';
import 'style.dart';

/// Shared press, keyboard and screen reader behaviour for all buttons.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.label,
    required this.onPressed,
    required this.builder,
    this.toggled,
  });

  final String label;

  /// For a switch: whether it is on, for screen readers.
  final bool? toggled;

  /// Null for a button that is not active yet.
  final VoidCallback? onPressed;
  final Widget Function(bool pressed) builder;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _pressed = false;

  void _setPressed(bool value) => setState(() => _pressed = value);

  @override
  Widget build(BuildContext context) {
    if (widget.onPressed == null) {
      return Semantics(
        button: true,
        enabled: false,
        label: widget.label,
        excludeSemantics: true,
        child: widget.builder(false),
      );
    }
    return Semantics(
      button: true,
      label: widget.label,
      toggled: widget.toggled,
      excludeSemantics: true,
      onTap: widget.onPressed,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (_) => _setPressed(true),
          onTapUp: (_) => _setPressed(false),
          onTapCancel: () => _setPressed(false),
          onTap: widget.onPressed,
          child: widget.builder(_pressed),
        ),
      ),
    );
  }
}

/// A pill button, green by default. Its solid shadow compresses when pressed.
class PillButton extends StatelessWidget {
  const PillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.color = Palette.green,
    this.height = 62,
    this.fontSize = 22,
    this.textColor = Palette.ink,
  });

  static const _shadow = 6.0;

  final String label;

  /// Null shows the button muted, for something that is not active yet.
  final VoidCallback? onPressed;
  final Color color;

  /// Height of the pill without its shadow.
  final double height;
  final double fontSize;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      label: label,
      onPressed: onPressed,
      builder: (pressed) => Padding(
        padding: EdgeInsets.only(
          top: pressed ? _shadow : 0,
          bottom: pressed ? 0 : _shadow,
        ),
        child: Container(
          height: height,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(height / 2),
            border: Border.all(color: Palette.ink, width: 4),
            boxShadow: pressed
                ? null
                : const [
                    BoxShadow(color: Palette.ink, offset: Offset(0, _shadow)),
                  ],
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: FuriganaText(
                label,
                style: headingStyle(
                  fontSize,
                  color: onPressed == null ? Palette.mutedInk : textColor,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class PauseButton extends StatelessWidget {
  const PauseButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => _RoundButton(
    label: label,
    onPressed: onPressed,
    lines: Path()
      ..moveTo(17, 14.5)
      ..lineTo(17, 27.5)
      ..moveTo(25, 14.5)
      ..lineTo(25, 27.5),
  );
}

class BackButton extends StatelessWidget {
  const BackButton({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => _RoundButton(
    label: label,
    onPressed: onPressed,
    lines: Path()
      ..moveTo(24, 14)
      ..lineTo(17, 21)
      ..lineTo(24, 28),
  );
}

/// A gear, for settings.
class SettingsButton extends StatelessWidget {
  const SettingsButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    // Eight square teeth around a ring, with a hole in the middle.
    const teeth = 8, outer = 13.0, inner = 9.5;
    final lines = Path();
    for (var i = 0; i < teeth * 4; i++) {
      final a = (i - 1.5) * pi / (teeth * 2);
      final r = (i % 4 < 2) ? outer : inner;
      final x = 21 + cos(a) * r, y = 21 + sin(a) * r;
      i == 0 ? lines.moveTo(x, y) : lines.lineTo(x, y);
    }
    lines
      ..close()
      ..addOval(Rect.fromCircle(center: const Offset(21, 21), radius: 4));
    return _RoundButton(label: label, onPressed: onPressed, lines: lines);
  }
}

/// A white circle with a simple line drawing on a 42 x 42 area.
class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.label,
    required this.onPressed,
    required this.lines,
  });

  final String label;
  final VoidCallback onPressed;
  final Path lines;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      label: label,
      onPressed: onPressed,
      builder: (pressed) => Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: pressed ? Palette.offWhite : Palette.white,
          border: Border.all(color: Palette.ink, width: 4),
        ),
        child: CustomPaint(painter: _LinesPainter(lines)),
      ),
    );
  }
}

class _LinesPainter extends CustomPainter {
  const _LinesPainter(this.lines, {this.width = 4});

  final Path lines;
  final double width;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    lines,
    Paint()
      ..color = Palette.ink
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = width,
  );

  @override
  bool shouldRepaint(_LinesPainter oldDelegate) => false;
}

/// Runs an action when its key is pressed, for desktop browsers.
class KeyActions extends StatelessWidget {
  const KeyActions({super.key, required this.actions, required this.child});

  final Map<LogicalKeyboardKey, VoidCallback> actions;
  final Widget child;

  @override
  Widget build(BuildContext context) => Focus(
    autofocus: true,
    onKeyEvent: (node, event) {
      final action = actions[event.logicalKey];
      if (action == null || event is! KeyDownEvent) {
        return KeyEventResult.ignored;
      }
      action();
      return KeyEventResult.handled;
    },
    child: child,
  );
}

/// Big heading with a thick outline, as on the result screens.
class OutlinedHeading extends StatelessWidget {
  const OutlinedHeading(
    this.text, {
    super.key,
    required this.color,
    this.size = 50,
    this.outline = Palette.ink,
  });

  final String text;
  final Color color;
  final double size;

  /// White on the dark skies, as in mockup 11.
  final Color outline;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Stack(
          children: [
            ExcludeSemantics(
              child: FuriganaText(
                text,
                maxLines: 1,
                style: TextStyle(
                  fontFamily: Fonts.heading,
                  fontSize: size,
                  height: 1.25,
                  foreground: Paint()
                    ..style = PaintingStyle.stroke
                    ..strokeJoin = StrokeJoin.miter
                    ..strokeWidth = 14
                    ..color = outline,
                ),
              ),
            ),
            FuriganaText(
              text,
              maxLines: 1,
              style: headingStyle(size, color: color),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lives as pig noses: full for each life left, empty for each one lost.
class Lives extends StatelessWidget {
  const Lives({
    super.key,
    required this.left,
    required this.total,
    required this.full,
    required this.empty,
    this.direction = Axis.horizontal,
    this.gap = 10,
  });

  final int left;
  final int total;
  final ui.Image full;
  final ui.Image empty;

  final Axis direction;
  final double gap;

  @override
  Widget build(BuildContext context) => Semantics(
    label: AppLocalizations.of(context).a11yLivesLeft(left),
    excludeSemantics: true,
    child: Flex(
      direction: direction,
      mainAxisSize: MainAxisSize.min,
      spacing: gap,
      children: [
        for (var i = 0; i < total; i++)
          RawImage(image: i < left ? full : empty, width: 27, height: 22),
      ],
    ),
  );
}

/// A small circle with a symbol, for the corner of a stage card.
class Badge extends StatelessWidget {
  const Badge.cleared({super.key}) : _cleared = true;
  const Badge.locked({super.key}) : _cleared = false;

  final bool _cleared;

  @override
  Widget build(BuildContext context) => Container(
    width: 40,
    height: 40,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: _cleared ? Palette.green : Palette.white,
    ),
    child: CustomPaint(
      painter: _cleared
          ? _LinesPainter(
              Path()
                ..moveTo(12, 21)
                ..lineTo(18, 27)
                ..lineTo(29, 14),
              width: 5,
            )
          : const _LockPainter(),
    ),
  );
}

class _LockPainter extends CustomPainter {
  const _LockPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final ink = Paint()..color = Palette.ink;
    canvas.drawPath(
      Path()
        ..moveTo(15, 19)
        ..lineTo(15, 15)
        ..arcToPoint(const Offset(25, 15), radius: const Radius.circular(5))
        ..lineTo(25, 19),
      Paint()
        ..color = Palette.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3.5,
    );
    canvas.drawRRect(
      RRect.fromLTRBR(11.5, 18, 28.5, 30, const Radius.circular(3)),
      ink,
    );
  }

  @override
  bool shouldRepaint(_LockPainter oldDelegate) => false;
}
