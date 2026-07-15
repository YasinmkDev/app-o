class Language {
  String? languageId;
  String? languageName;
  String? languageCode; // e.g., 'en', 'es', 'he', 'ar', 'pt', 'de'

  Language({
    this.languageId,
    this.languageName,
    this.languageCode,
  });

  factory Language.fromMapEntry(MapEntry<String, dynamic> entry) {
    // The API returns a map like: {guid: "language name"}
    // This factory processes a single map entry
    final languageId = entry.key;
    final languageName = entry.value?.toString() ?? '';

    // Map language names to language codes
    String? languageCode;
    final nameLower = languageName.toLowerCase();
    if (nameLower.contains('english') || nameLower.contains('en')) {
      languageCode = 'en';
    } else if (nameLower.contains('spanish') || nameLower.contains('es')) {
      languageCode = 'es';
    } else if (nameLower.contains('hebrew') || nameLower.contains('he')) {
      languageCode = 'he';
    } else if (nameLower.contains('arabic') || nameLower.contains('ar')) {
      languageCode = 'ar';
    } else if (nameLower.contains('portuguese') || nameLower.contains('pt')) {
      languageCode = 'pt';
    } else if (nameLower.contains('german') || nameLower.contains('de')) {
      languageCode = 'de';
    } else {
      // Default to English if unknown
      languageCode = 'en';
    }

    return Language(
      languageId: languageId,
      languageName: languageName,
      languageCode: languageCode,
    );
  }

  factory Language.fromMap(Map<String, dynamic> map) {
    // Legacy support - if map has languageId and languageName keys
    if (map.containsKey('languageId') || map.containsKey('language_name')) {
      final languageId = map['languageId'] ?? map['language_id'] ?? '';
      final languageName = map['languageName'] ?? map['language_name'] ?? '';

      String? languageCode;
      final nameLower = languageName.toString().toLowerCase();
      if (nameLower.contains('english') || nameLower.contains('en')) {
        languageCode = 'en';
      } else if (nameLower.contains('spanish') || nameLower.contains('es')) {
        languageCode = 'es';
      } else if (nameLower.contains('hebrew') || nameLower.contains('he')) {
        languageCode = 'he';
      } else if (nameLower.contains('arabic') || nameLower.contains('ar')) {
        languageCode = 'ar';
      } else if (nameLower.contains('portuguese') || nameLower.contains('pt')) {
        languageCode = 'pt';
      } else if (nameLower.contains('german') || nameLower.contains('de')) {
        languageCode = 'de';
      } else {
        languageCode = 'en';
      }

      return Language(
        languageId: languageId.toString(),
        languageName: languageName.toString(),
        languageCode: languageCode,
      );
    }

    // If map is empty or doesn't have expected keys, return empty language
    return Language();
  }

  Map<String, dynamic> toMap() {
    return {
      'languageId': languageId,
      'languageName': languageName,
      'languageCode': languageCode,
    };
  }
}
