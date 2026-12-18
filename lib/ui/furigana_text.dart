import 'dart:math';

import 'package:flutter/widgets.dart';

import '../core/furigana.dart';

/// Turns furigana on for the text below it: the readings to use, or null
/// when furigana is off (in English, or switched off in settings).
class Furigana extends InheritedWidget {
  const Furigana({super.key, required this.readings, required super.child});

  final Readings? readings;

  static Readings? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Furigana>()?.readings;

  @override
  bool updateShouldNotify(Furigana old) => old.readings != readings;
}

/// [Text] that shows the supplied readings over its kanji when [Furigana] is
/// on. Without readings it is a plain [Text].
///
/// Each reading is centred over its kanji at half the text size (never under
/// 9 units, which is over 8 pixels on the smallest phone). A long reading
/// may reach over the kana beside it, but never moves the kanji apart, and
/// each annotated word stays together on one line. Screen readers get the
/// plain text once.
class FuriganaText extends StatelessWidget {
  const FuriganaText(
    this.data, {
    super.key,
    this.style,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
  });

  final String data;
  final TextStyle? style;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool? softWrap;

  /// Smallest reading size, in design units.
  static const minReadingSize = 9.0;

  @override
  Widget build(BuildContext context) {
    final annotated = Furigana.of(context)?.annotate(data);
    if (annotated == null) {
      return Text(
        data,
        style: style,
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: overflow,
        softWrap: softWrap,
      );
    }
    final base = DefaultTextStyle.of(context).style.merge(style);
    final size = base.fontSize ?? 14;
    final reading = base.copyWith(
      fontSize: max(size / 2, minReadingSize),
      height: 1,
      letterSpacing: 0,
      decoration: TextDecoration.none,
    );
    return Semantics(
      label: data,
      child: ExcludeSemantics(
        child: Text.rich(
          TextSpan(
            children: [
              for (final part in Ruby.parse(annotated))
                if (part.reading case final text?)
                  WidgetSpan(
                    alignment: PlaceholderAlignment.baseline,
                    baseline: TextBaseline.alphabetic,
                    child: _Annotated(
                      text: part.text,
                      reading: text,
                      style: base,
                      readingStyle: reading,
                    ),
                  )
                else
                  TextSpan(text: part.text),
            ],
          ),
          style: style,
          textAlign: textAlign,
          maxLines: maxLines,
          overflow: overflow,
          softWrap: softWrap,
        ),
      ),
    );
  }
}

/// One annotated word: its kanji, with the reading above. Only the kanji
/// take up width, so a longer reading overhangs both sides, and the word's
/// baseline is the kanji's, so it sits on the line with the text around it.
class _Annotated extends StatelessWidget {
  const _Annotated({
    required this.text,
    required this.reading,
    required this.style,
    required this.readingStyle,
  });

  final String text;
  final String reading;
  final TextStyle style;
  final TextStyle readingStyle;

  @override
  Widget build(BuildContext context) {
    final readingHeight = readingStyle.fontSize!;
    // The line's own spacing already leaves some room above the kanji.
    final size = style.fontSize ?? 14;
    final leading = max(0.0, ((style.height ?? 1.2) - 1.1) * size / 2);
    final room = max(0.0, readingHeight + 1 - leading);
    return Padding(
      padding: EdgeInsets.only(top: room),
      child: CustomPaint(
        foregroundPainter: _ReadingPainter(
          reading: reading,
          style: readingStyle,
          scaler: MediaQuery.textScalerOf(context),
          above: room,
        ),
        child: Text(text, style: style, softWrap: false, maxLines: 1),
      ),
    );
  }
}

/// Paints the reading centred in the room above the kanji.
class _ReadingPainter extends CustomPainter {
  _ReadingPainter({
    required this.reading,
    required this.style,
    required this.scaler,
    required this.above,
  });

  final String reading;
  final TextStyle style;
  final TextScaler scaler;
  final double above;

  @override
  void paint(Canvas canvas, Size size) {
    final painter = TextPainter(
      text: TextSpan(text: reading, style: style),
      textDirection: TextDirection.ltr,
      textScaler: scaler,
      maxLines: 1,
    )..layout();
    painter.paint(canvas, Offset((size.width - painter.width) / 2, -above));
    painter.dispose();
  }

  @override
  bool shouldRepaint(_ReadingPainter old) =>
      old.reading != reading ||
      old.style != style ||
      old.scaler != scaler ||
      old.above != above;
}
