/// Furigana: readings over kanji, supplied as ｜漢字《かんじ》. Readings are never
/// made up: only the supplied ones are used, and only on the exact text they
/// were written for.
library;

/// A run of text, with the reading to show above it if it has one.
class RubyPart {
  const RubyPart(this.text, [this.reading]);

  final String text;
  final String? reading;

  @override
  bool operator ==(Object other) =>
      other is RubyPart && other.text == text && other.reading == reading;

  @override
  int get hashCode => Object.hash(text, reading);

  @override
  String toString() => reading == null ? text : '｜$text《$reading》';
}

abstract final class Ruby {
  static final _mark = RegExp('｜([^｜《》]+)《([^《》]+)》');

  /// Kanji, which need a reading for children.
  static final kanji = RegExp('[\u3400-\u4DBF\u4E00-\u9FFF々]');

  /// [annotated] without its marks: the text as written.
  static String strip(String annotated) =>
      annotated.replaceAllMapped(_mark, (m) => m[1]!);

  /// Splits [annotated] into plain runs and runs with readings.
  static List<RubyPart> parse(String annotated) {
    final parts = <RubyPart>[];
    var at = 0;
    for (final m in _mark.allMatches(annotated)) {
      if (m.start > at) parts.add(RubyPart(annotated.substring(at, m.start)));
      parts.add(RubyPart(m[1]!, m[2]));
      at = m.end;
    }
    if (at < annotated.length) parts.add(RubyPart(annotated.substring(at)));
    return parts;
  }

  /// Kanji in [annotated] that are not under a reading.
  static bool hasBareKanji(String annotated) =>
      kanji.hasMatch(annotated.replaceAll(_mark, ''));
}

/// The supplied readings, looked up by the plain text they belong to.
class Readings {
  Readings(Iterable<String> annotated) {
    for (final text in annotated) {
      if (!text.contains('《')) continue;
      final plain = Ruby.strip(text);
      if (_placeholder.hasMatch(plain)) {
        _templates.add(_Template(text));
      } else {
        _byText[plain] = text;
        // Two-line text is sometimes shown on one line.
        if (plain.contains('\n')) {
          _byText[plain.replaceAll('\n', '')] = text.replaceAll('\n', '');
        }
      }
    }
    // Longest first, so a whole phrase wins over a shorter one inside it.
    _known = _byText.keys.toList()
      ..sort((a, b) => b.length.compareTo(a.length));
  }

  static final _placeholder = RegExp(r'\{(\w+)\}');

  final _byText = <String, String>{};
  final _templates = <_Template>[];
  late final List<String> _known;

  /// [plain] with its readings marked, or null if it has none.
  ///
  /// Text made in code is matched in three ways: the exact text, a language
  /// file string with {placeholders} filled in, or whole known strings inside
  /// a longer one (such as 「name：perk」).
  String? annotate(String plain) {
    if (!Ruby.kanji.hasMatch(plain)) return null;
    final exact = _byText[plain];
    if (exact != null) return exact;
    for (final template in _templates) {
      final filled = template.fill(plain, (value) => annotate(value) ?? value);
      if (filled != null) return filled;
    }
    return _cover(plain);
  }

  String? _cover(String plain) {
    final buffer = StringBuffer();
    var found = false;
    var at = 0;
    while (at < plain.length) {
      String? match;
      for (final known in _known) {
        if (plain.startsWith(known, at)) {
          match = known;
          break;
        }
      }
      if (match == null) {
        buffer.write(plain[at]);
        at++;
      } else {
        buffer.write(_byText[match]);
        at += match.length;
        found = true;
      }
    }
    return found ? buffer.toString() : null;
  }
}

/// A language file string with placeholders, such as のこり{n}｜回《かい》.
class _Template {
  _Template(this.annotated) {
    final plain = Ruby.strip(annotated);
    final pattern = StringBuffer('^');
    var at = 0;
    for (final m in Readings._placeholder.allMatches(plain)) {
      pattern
        ..write(RegExp.escape(plain.substring(at, m.start)))
        ..write('(.+?)');
      _names.add(m[1]!);
      at = m.end;
    }
    pattern
      ..write(RegExp.escape(plain.substring(at)))
      ..write(r'$');
    _pattern = RegExp(pattern.toString());
  }

  final String annotated;
  final _names = <String>[];
  late final RegExp _pattern;

  String? fill(String plain, String Function(String value) annotate) {
    final m = _pattern.firstMatch(plain);
    if (m == null) return null;
    var result = annotated;
    for (var i = 0; i < _names.length; i++) {
      result = result.replaceFirst('{${_names[i]}}', annotate(m[i + 1]!));
    }
    return result;
  }
}
