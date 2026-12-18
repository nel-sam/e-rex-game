import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tonde_buibui/core/chart.dart';
import 'package:tonde_buibui/core/layout.dart';
import 'package:tonde_buibui/core/tuning.dart';
import 'package:tonde_buibui/platform/links.dart';
import 'package:tonde_buibui/platform/sound.dart';
import 'package:tonde_buibui/ui/furigana_text.dart';

Map<String, dynamic> readJson(String path) =>
    jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

final chart = CutChart.fromJson(readJson('assets/data/chart_regions.json'));
final tuning = Tuning.fromJson(readJson('assets/data/tuning.json'));

/// Layouts for the phones named in the brief, plus the hardest cases.
final layouts = {
  '390 x 844': GameLayout(height: 844),
  '360 x 640': GameLayout(height: 640 * 390 / 360),
  '430 x 932 with a 59-unit notch': GameLayout(
    height: 932 * 390 / 430,
    topInset: 59 * 390 / 430,
  ),
  'shortest supported (360 x 540, inside LINE)': GameLayout(height: 585),
  'shortest, with the question sign': GameLayout(height: 585, bigSign: true),
  '430 x 932 with a notch and the question sign': GameLayout(
    height: 932 * 390 / 430,
    topInset: 59 * 390 / 430,
    bigSign: true,
  ),
};

/// Writes down what would have been heard.
class RecordingPlayer implements SoundPlayer {
  final heard = <Object>[];

  @override
  void play(Sfx sfx) => heard.add(sfx);

  @override
  void startMusic() => heard.add('music on');

  @override
  void stopMusic() => heard.add('music off');
}

/// Records the pages the game would open.
class RecordingLinks implements Links {
  RecordingLinks({this.canOpen = true});

  @override
  final bool canOpen;
  final opened = <Uri>[];

  @override
  void open(Uri url) => opened.add(url);
}

/// Like find.text, for text shown with or without furigana: finds each
/// [FuriganaText] showing [text], and plain [Text] outside one.
Finder findText(String text) => find.byElementPredicate(
  (element) => switch (element.widget) {
    FuriganaText(:final data) => data == text,
    Text(:final data) =>
      data == text &&
          element.findAncestorWidgetOfExactType<FuriganaText>() == null,
    _ => false,
  },
  description: 'text "$text"',
);
