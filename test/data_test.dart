import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'fixtures.dart';

void main() {
  final cuts = (readJson('assets/data/cuts.json')['cuts'] as List)
      .cast<Map<String, dynamic>>();
  final ids = {for (final c in cuts) c['id']};

  test('the chart and the cut facts describe the same eight cuts', () {
    expect(ids, hasLength(8));
    expect({for (final c in chart.cuts) c.id}, ids);
  });

  test('every chart label has an English version made of its English name', () {
    final english = {for (final c in cuts) c['id']: (c['name'] as Map)['en']};
    for (final cut in chart.cuts) {
      final lines = cut.labelLinesEn;
      expect(lines, isNotEmpty, reason: cut.id);
      // Split over lines, sometimes with a hyphen, but the same words.
      final joined = lines!.join(' ').replaceAll('- ', '');
      expect(
        joined.toLowerCase(),
        english[cut.id].toLowerCase(),
        reason: cut.id,
      );
    }
  });

  test('every cut has text in both languages', () {
    for (final cut in cuts) {
      expect(cut['romaji'], isNotEmpty);
      final texts = [
        cut['name'],
        cut['description'],
        cut['shortDescription'],
        ...cut['dishes'] as List,
      ];
      for (final text in texts) {
        for (final language in ['ja', 'en']) {
          expect((text as Map)[language], isNotEmpty, reason: '${cut['id']}');
        }
      }
    }
  });

  test('every question refers to real cuts and has both languages', () {
    final questions = readJson('assets/data/questions.json')['questions'];
    for (final q in (questions as List).cast<Map<String, dynamic>>()) {
      expect(ids, contains(q['best']), reason: '${q['id']}');
      expect(ids, containsAll(q['alsoCorrect'] as List), reason: '${q['id']}');
      expect(q['alsoCorrect'], isNot(contains(q['best'])));
      expect((q['prompt'] as Map)['ja'], isNotEmpty);
      expect((q['prompt'] as Map)['en'], isNotEmpty);
    }
  });

  test('both language files have the same keys', () {
    Set<String> keys(String language) =>
        readJson('lib/l10n/app_$language.arb').keys
            .where((k) => !k.startsWith('@'))
            .toSet();
    expect(keys('en'), keys('ja'));
  });

  test('shipped code and assets never refer to the handoff folders', () {
    final files = [
      File('pubspec.yaml'),
      File('web/index.html'),
      ...Directory('lib').listSync(recursive: true).whereType<File>(),
    ];
    for (final file in files) {
      expect(
        file.readAsStringSync(),
        isNot(contains(RegExp(r'handoff(-phase2)?/'))),
      );
    }
  });
}
