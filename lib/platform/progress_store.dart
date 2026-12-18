import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/progress.dart';

/// Keeps [Progress] on the device: shared preferences on phones, local
/// storage on the web. If storage is unavailable, as in some private browser
/// windows, the game still runs and forgets progress when it closes.
class ProgressStore extends ChangeNotifier {
  ProgressStore.memory([Progress? progress])
    : progress = progress ?? Progress(),
      _prefs = null;

  ProgressStore._(this.progress, this._prefs);

  static const _key = 'progress';

  final Progress progress;
  final SharedPreferencesWithCache? _prefs;

  static Future<ProgressStore> open() async {
    try {
      final prefs = await SharedPreferencesWithCache.create(
        cacheOptions: const SharedPreferencesWithCacheOptions(
          allowList: {_key},
        ),
      );
      final text = prefs.getString(_key);
      return ProgressStore._(
        Progress.fromJson(text == null ? null : _decode(text)),
        prefs,
      );
    } catch (error) {
      debugPrint('Progress will not be saved: $error');
      return ProgressStore.memory();
    }
  }

  static Object? _decode(String text) {
    try {
      return jsonDecode(text);
    } on FormatException {
      return null;
    }
  }

  /// Call after changing [progress].
  void save() {
    notifyListeners();
    _prefs
        ?.setString(_key, jsonEncode(progress.toJson()))
        .catchError(
          (Object error) => debugPrint('Progress was not saved: $error'),
        );
  }
}
