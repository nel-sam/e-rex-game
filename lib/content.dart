import 'dart:convert';

import 'package:flame/cache.dart';
import 'package:flutter/services.dart';

import 'core/chart.dart';
import 'core/cuts.dart';
import 'core/tuning.dart';

/// Data and artwork the game needs.
class GameContent {
  GameContent({
    required this.chart,
    required this.cuts,
    required this.tuning,
    required this.images,
  });

  /// Needed before the first frame. Keep this list short: it delays the start.
  static const startupImages = [
    'cloud_base.webp',
    'cloud_face.webp',
    'cloud_puff_1.webp',
    'cloud_puff_2.webp',
    'baby_wing.webp',
    'baby_front_happy.webp',
    'hills_and_shop.webp',
    'erex_logo.webp',
  ];

  /// Loaded while the title is on screen. Needed to explain and to fly.
  static const flightImages = [
    'cloud_bank_1.webp',
    'cloud_bank_2.webp',
    'reticle.webp',
    'tap_hand.webp',
    'erex_mark.webp',
    'baby_back.webp',
    'baby_front_oops.webp',
  ];

  final CutChart chart;
  final Map<String, Cut> cuts;
  final Tuning tuning;
  final Images images;

  static Future<GameContent> load() async {
    Future<Map<String, dynamic>> json(String name) async =>
        jsonDecode(await rootBundle.loadString('assets/data/$name.json'))
            as Map<String, dynamic>;

    final images = Images();
    final (chart, cuts, tuning, _) = await (
      json('chart_regions'),
      json('cuts'),
      json('tuning'),
      images.loadAll(startupImages),
    ).wait;
    return GameContent(
      chart: CutChart.fromJson(chart),
      cuts: {
        for (final c in cuts['cuts'] as List)
          (c as Map<String, dynamic>)['id'] as String: Cut.fromJson(c),
      },
      tuning: Tuning.fromJson(tuning),
      images: images,
    );
  }

  bool get readyToFly => flightImages.every(images.containsKey);

  Future<void> loadFlight() => images.loadAll(flightImages);
}
