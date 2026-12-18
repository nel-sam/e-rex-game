import 'package:flutter_test/flutter_test.dart';
import 'package:tonde_buibui/content.dart';
import 'package:tonde_buibui/core/furigana.dart';

import '../fixtures.dart';

void main() {
  final ui = readJson('assets/data/furigana_ja.json');
  final data = readJson('assets/data/furigana_data_ja.json');
  final arb = readJson('lib/l10n/app_ja.arb');
  final readings = Readings([
    ...GameContent.annotatedStrings(ui),
    ...GameContent.annotatedStrings(data),
  ]);

  group('marks', () {
    test('split text into plain runs and readings', () {
      expect(Ruby.parse('いちばん｜脂《あぶら》が｜多《おお》い'), const [
        RubyPart('いちばん'),
        RubyPart('脂', 'あぶら'),
        RubyPart('が'),
        RubyPart('多', 'おお'),
        RubyPart('い'),
      ]);
      expect(Ruby.strip('｜部位図《ぶいず》の｜雲《くも》'), '部位図の雲');
      expect(Ruby.hasBareKanji('｜部位《ぶい》'), isFalse);
      expect(Ruby.hasBareKanji('｜部位《ぶい》の雲'), isTrue);
    });
  });

  group('the language file', () {
    test('removing the marks gives exactly the text the app shows', () {
      for (final MapEntry(:key, :value) in ui.entries) {
        if (key.startsWith('_')) continue;
        expect(arb[key], isA<String>(), reason: '$key is not in app_ja.arb');
        expect(Ruby.strip(value as String), arb[key], reason: key);
      }
    });

    test('every string with kanji has a reading for every kanji', () {
      for (final MapEntry(:key, :value) in arb.entries) {
        if (key.startsWith('@') || value is! String) continue;
        if (!Ruby.kanji.hasMatch(value)) continue;
        final annotated = ui[key] as String?;
        expect(annotated, isNotNull, reason: '$key has no reading');
        expect(Ruby.hasBareKanji(annotated!), isFalse, reason: key);
      }
    });
  });

  group('the data files', () {
    final cuts = {
      for (final c in readJson('assets/data/cuts.json')['cuts'] as List)
        c['id'] as String: c as Map<String, dynamic>,
    };
    final questions = {
      for (final q
          in readJson('assets/data/questions.json')['questions'] as List)
        q['id'] as String: q as Map<String, dynamic>,
    };
    final looks = {
      for (final l in readJson('assets/data/tuning.json')['looks'] as List)
        l['id'] as String: l as Map<String, dynamic>,
    };
    final levelUps = {
      for (final l
          in readJson('assets/data/level_up_text.json')['looks'] as List)
        l['id'] as String: l as Map<String, dynamic>,
    };

    /// Every Japanese text in [item], by field: fields of {ja, en}, and
    /// lists of them.
    Map<String, Object> japanese(Map<String, dynamic> item) => {
      for (final MapEntry(:key, :value) in item.entries)
        if (value case {'ja': final String ja})
          key: ja
        else if (value case final List<dynamic> list
            when list.isNotEmpty &&
                list.every((v) => v is Map && v['ja'] != null))
          key: [for (final v in list) (v as Map)['ja'] as String],
    };

    void check(
      String group,
      Map<String, Map<String, dynamic>> items, [
      Map<String, Map<String, dynamic>>? more,
    ]) {
      final supplied = data[group] as Map<String, dynamic>;
      for (final MapEntry(key: id, value: item) in items.entries) {
        final fields = {...japanese(item), ...japanese(more?[id] ?? {})};
        final marked = (supplied[id] as Map<String, dynamic>?) ?? {};
        for (final MapEntry(key: field, value: text) in fields.entries) {
          final texts = text is List<String> ? text : [text as String];
          final annotated = switch (marked[field]) {
            final List<dynamic> list => list.cast<String>(),
            final String one => [one],
            _ => null,
          };
          final name = '$group.$id.$field';
          if (texts.every((t) => !Ruby.kanji.hasMatch(t))) {
            if (annotated != null) {
              expect(annotated.map(Ruby.strip), texts, reason: name);
            }
            continue;
          }
          expect(annotated, isNotNull, reason: '$name has no reading');
          expect(annotated!.map(Ruby.strip), texts, reason: name);
          for (final a in annotated) {
            expect(Ruby.hasBareKanji(a), isFalse, reason: name);
          }
        }
      }
    }

    test(
      'cuts: marks removed give the text, and every kanji has a reading',
      () {
        check('cuts', cuts);
      },
    );

    test('questions: the same', () => check('questions', questions));

    test('outfits and level-up messages: the same', () {
      check('looks', looks, levelUps);
    });
  });

  group('looking up readings', () {
    test('by the exact text', () {
      expect(readings.annotate('部位ずかん'), '｜部位《ぶい》ずかん');
      expect(readings.annotate('ずかん'), isNull, reason: 'no kanji');
      expect(readings.annotate('知らない漢字'), isNull, reason: 'never guessed');
    });

    test('with placeholders filled in', () {
      expect(readings.annotate('のこり3回'), 'のこり3｜回《かい》');
      expect(readings.annotate('あと2つ正解で Lv.6'), 'あと2つ｜正解《せいかい》で Lv.6');
      // The filled-in value gets its own readings.
      expect(readings.annotate('角煮にぴったり'), '｜角煮《かくに》にぴったり');
    });

    test('made of whole known strings', () {
      expect(
        readings.annotate('ひこうき羽：左右にすばやく曲がれる'),
        'ひこうき｜羽《はね》：｜左右《さゆう》にすばやく｜曲《ま》がれる',
      );
      // A two-line question shown on one line.
      expect(readings.annotate('いちばん脂が多い部位は？'), 'いちばん｜脂《あぶら》が｜多《おお》い｜部位《ぶい》は？');
    });
  });
}
