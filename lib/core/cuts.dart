/// Text that exists in Japanese and English.
class LocalText {
  const LocalText(this.ja, this.en);

  factory LocalText.fromJson(Map<String, dynamic> json) =>
      LocalText(json['ja'] as String, json['en'] as String);

  final String ja;
  final String en;

  String of(String languageCode) => languageCode == 'en' ? en : ja;
}

/// Facts about one cut, from assets/data/cuts.json.
class Cut {
  Cut.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      name = LocalText.fromJson(json['name'] as Map<String, dynamic>),
      romaji = json['romaji'] as String,
      description = LocalText.fromJson(
        json['description'] as Map<String, dynamic>,
      ),
      shortDescription = LocalText.fromJson(
        json['shortDescription'] as Map<String, dynamic>,
      ),
      dishes = [
        for (final d in json['dishes'] as List)
          LocalText.fromJson(d as Map<String, dynamic>),
      ];

  final String id;
  final LocalText name;
  final String romaji;

  /// In English, the Japanese name and its reading, shown under the
  /// English name so the Japanese stays in view.
  String japaneseWithReading() => '${name.ja}  $romaji';
  final LocalText description;

  /// A few words for the cut guide.
  final LocalText shortDescription;
  final List<LocalText> dishes;
}

/// A trait or dish question for stages 3 and 4, from questions.json.
class Question {
  Question.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      stage = json['stage'] as int,
      prompt = LocalText.fromJson(json['prompt'] as Map<String, dynamic>),
      dish = switch (json['dish']) {
        final Map<String, dynamic> dish => LocalText.fromJson(dish),
        _ => null,
      },
      best = json['best'] as String,
      alsoCorrect = [for (final c in json['alsoCorrect'] as List) c as String],
      art = json['art'] as String?;

  final String id;
  final int stage;

  /// May contain line breaks.
  final LocalText prompt;

  /// The dish a stage 4 question asks about, for "perfect for" on the answer
  /// screen. Null in other stages.
  final LocalText? dish;
  final String best;
  final List<String> alsoCorrect;

  /// Artwork of the dish, such as food/curry, or null.
  final String? art;
}
