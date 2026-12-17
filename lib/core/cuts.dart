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
      );

  final String id;
  final LocalText name;
  final String romaji;
  final LocalText description;
}
