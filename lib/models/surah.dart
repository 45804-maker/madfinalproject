/// Metadata summary for a Quran Surah retrieved from the AlQuran Cloud API.
class SurahSummary {
  final int number;
  final String arabicName;
  final String englishName;
  final String englishTranslation;
  final int numberOfAyahs;
  final String revelationType;

  const SurahSummary({
    required this.number,
    required this.arabicName,
    required this.englishName,
    required this.englishTranslation,
    required this.numberOfAyahs,
    required this.revelationType,
  });

  factory SurahSummary.fromApiJson(Map<String, dynamic> json) {
    return SurahSummary(
      number: (json['number'] as num).toInt(),
      arabicName: json['name'] as String? ?? '',
      englishName: json['englishName'] as String? ?? '',
      englishTranslation: json['englishNameTranslation'] as String? ?? '',
      numberOfAyahs: (json['numberOfAyahs'] as num?)?.toInt() ?? 0,
      revelationType: json['revelationType'] as String? ?? 'Meccan',
    );
  }

  Map<String, dynamic> toJson() => {
        'number': number,
        'name': arabicName,
        'englishName': englishName,
        'englishNameTranslation': englishTranslation,
        'numberOfAyahs': numberOfAyahs,
        'revelationType': revelationType,
      };
}

/// A single Ayah containing Arabic Uthmani script and English translation.
class AyahItem {
  final int numberInSurah;
  final String arabicText;
  final String englishTranslation;

  const AyahItem({
    required this.numberInSurah,
    required this.arabicText,
    required this.englishTranslation,
  });

  Map<String, dynamic> toJson() => {
        'numberInSurah': numberInSurah,
        'arabicText': arabicText,
        'englishTranslation': englishTranslation,
      };

  factory AyahItem.fromJson(Map<String, dynamic> json) {
    return AyahItem(
      numberInSurah: (json['numberInSurah'] as num?)?.toInt() ?? 1,
      arabicText: json['arabicText'] as String? ?? '',
      englishTranslation: json['englishTranslation'] as String? ?? '',
    );
  }
}

/// Full Surah content with source metadata indicating live API vs cached/offline.
class SurahDetail {
  final SurahSummary summary;
  final List<AyahItem> ayahs;
  final bool fromCacheOrOffline;

  const SurahDetail({
    required this.summary,
    required this.ayahs,
    this.fromCacheOrOffline = false,
  });

  Map<String, dynamic> toJson() => {
        'summary': summary.toJson(),
        'ayahs': ayahs.map((a) => a.toJson()).toList(),
      };

  factory SurahDetail.fromJson(
    Map<String, dynamic> json, {
    bool fromCacheOrOffline = true,
  }) {
    return SurahDetail(
      summary: SurahSummary.fromApiJson(
        json['summary'] as Map<String, dynamic>,
      ),
      ayahs: (json['ayahs'] as List<dynamic>? ?? [])
          .map((e) => AyahItem.fromJson(e as Map<String, dynamic>))
          .toList(),
      fromCacheOrOffline: fromCacheOrOffline,
    );
  }
}
