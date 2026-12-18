import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'style.dart';

/// Shared press, keyboard and screen reader behaviour for all buttons.
class _Pressable extends StatefulWidget {
  const _Pressable({
    required this.label,
    required this.onPressed,
    required this.builder,
  });

  final String label;

  /// Null for a button that is not active yet.
  final VoidCallback? onPressed;
  final Widget Function(bool pressed) builder;

  @override
  State<_Pressable> createState() => _PressableState();
}

class _PressableState extends State<_Pressable> {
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
  });

  static const _shadow = 6.0;

  final String label;

  /// Null shows the button muted, for something that is not active yet.
  final VoidCallback? onPressed;
  final Color color;

  /// Height of the pill without its shadow.
  final double height;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return _Pressable(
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
              child: Text(
                label,
                style: headingStyle(
                  fontSize,
                  color: onPressed == null ? Palette.mutedInk : Palette.ink,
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
    return _Pressable(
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
  const _LinesPainter(this.lines);

  final Path lines;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    lines,
    Paint()
      ..color = Palette.ink
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = 4,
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
  });

  final String text;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Stack(
          children: [
            ExcludeSemantics(
              child: Text(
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
                    ..color = Palette.ink,
                ),
              ),
            ),
            Text(text, maxLines: 1, style: headingStyle(size, color: color)),
          ],
        ),
      ),
    );
  }
}
