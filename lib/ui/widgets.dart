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
  final VoidCallback onPressed;
  final Widget Function(bool pressed) builder;

  @override
  State<_Pressable> createState() => _PressableState();
}

class _PressableState extends State<_Pressable> {
  bool _pressed = false;

  void _setPressed(bool value) => setState(() => _pressed = value);

  @override
  Widget build(BuildContext context) {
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

/// The main green button. Its solid shadow compresses when pressed.
class PillButton extends StatelessWidget {
  const PillButton({super.key, required this.label, required this.onPressed});

  static const _shadow = 6.0;

  final String label;
  final VoidCallback onPressed;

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
          height: 62,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Palette.green,
            borderRadius: BorderRadius.circular(31),
            border: Border.all(color: Palette.ink, width: 4),
            boxShadow: pressed
                ? null
                : const [
                    BoxShadow(color: Palette.ink, offset: Offset(0, _shadow)),
                  ],
          ),
          child: Text(label, style: headingStyle(22)),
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
  Widget build(BuildContext context) {
    Widget bar() => Container(
      width: 4,
      height: 17,
      decoration: BoxDecoration(
        color: Palette.ink,
        borderRadius: BorderRadius.circular(2),
      ),
    );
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
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [bar(), const SizedBox(width: 4), bar()],
        ),
      ),
    );
  }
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
                    ..strokeJoin = StrokeJoin.round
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
