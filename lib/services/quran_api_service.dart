import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/surah.dart';
import 'seed_data.dart';
import 'storage_service.dart';

/// Result wrapper returning Quran data along with connectivity/cache metadata.
class QuranFetchResult<T> {
  final T data;
  final bool isFromNetwork;
  final String? warningMessage;

  const QuranFetchResult({
    required this.data,
    required this.isFromNetwork,
    this.warningMessage,
  });
}

/// Integrates with the public AlQuran Cloud REST API with local caching and offline fallback.
class QuranApiService {
  static const String _baseUrl = 'https://api.alquran.cloud/v1';
  static const Duration _timeout = Duration(seconds: 10);

  final http.Client _client;
  final StorageService storage;

  QuranApiService({
    http.Client? client,
    required this.storage,
  }) : _client = client ?? http.Client();

  /// Fetches all 114 Surahs from AlQuran Cloud; falls back to cache or curated Surahs on error.
  Future<QuranFetchResult<List<SurahSummary>>> fetchSurahs() async {
    try {
      final response = await _client
          .get(Uri.parse('$_baseUrl/surah'))
          .timeout(_timeout);

      if (response.statusCode != 200) {
        throw Exception('Server returned HTTP ${response.statusCode}');
      }

      final payload = jsonDecode(response.body) as Map<String, dynamic>;
      final rawList = payload['data'] as List<dynamic>? ?? [];
      if (rawList.isEmpty) {
        throw Exception('Received empty Surah list');
      }

      final surahs = rawList
          .map((item) => SurahSummary.fromApiJson(item as Map<String, dynamic>))
          .toList();
      await storage.cacheSurahList(surahs);
      return QuranFetchResult(data: surahs, isFromNetwork: true);
    } catch (error) {
      final cached = await storage.getCachedSurahList();
      if (cached != null && cached.isNotEmpty) {
        return QuranFetchResult(
          data: cached,
          isFromNetwork: false,
          warningMessage:
              'Offline mode: showing ${cached.length} cached Surahs.',
        );
      }

      return QuranFetchResult(
        data: SeedData.fallbackSurahSummaries(),
        isFromNetwork: false,
        warningMessage:
            'Could not reach Quran API ($error). Showing built-in offline Surahs.',
      );
    }
  }

  /// Fetches Arabic Uthmani script + English Asad translation for [summary.number].
  Future<QuranFetchResult<SurahDetail>> fetchSurahDetail(
    SurahSummary summary,
  ) async {
    try {
      final uri = Uri.parse(
        '$_baseUrl/surah/${summary.number}/editions/quran-uthmani,en.asad',
      );
      final response = await _client.get(uri).timeout(_timeout);

      if (response.statusCode != 200) {
        throw Exception('Server returned HTTP ${response.statusCode}');
      }

      final payload = jsonDecode(response.body) as Map<String, dynamic>;
      final editions = payload['data'] as List<dynamic>? ?? [];
      if (editions.length < 2) {
        throw Exception('Unexpected API response structure');
      }

      final arabicEdition = editions[0] as Map<String, dynamic>;
      final englishEdition = editions[1] as Map<String, dynamic>;

      final arabicAyahs = arabicEdition['ayahs'] as List<dynamic>? ?? [];
      final englishAyahs = englishEdition['ayahs'] as List<dynamic>? ?? [];

      final count = arabicAyahs.length < englishAyahs.length
          ? arabicAyahs.length
          : englishAyahs.length;

      final ayahs = <AyahItem>[];
      for (var i = 0; i < count; i++) {
        final ar = arabicAyahs[i] as Map<String, dynamic>;
        final en = englishAyahs[i] as Map<String, dynamic>;
        ayahs.add(
          AyahItem(
            numberInSurah: (ar['numberInSurah'] as num?)?.toInt() ?? (i + 1),
            arabicText: ar['text'] as String? ?? '',
            englishTranslation: en['text'] as String? ?? '',
          ),
        );
      }

      final detail = SurahDetail(
        summary: summary,
        ayahs: ayahs,
        fromCacheOrOffline: false,
      );
      await storage.cacheSurahDetail(detail);
      return QuranFetchResult(data: detail, isFromNetwork: true);
    } catch (_) {
      final cached = await storage.getCachedSurahDetail(summary.number);
      if (cached != null && cached.ayahs.isNotEmpty) {
        return QuranFetchResult(
          data: cached,
          isFromNetwork: false,
          warningMessage: 'Loaded cached offline copy of ${summary.englishName}.',
        );
      }

      final fallback = SeedData.fallbackSurahDetail(summary);
      return QuranFetchResult(
        data: fallback,
        isFromNetwork: false,
        warningMessage: fallback.ayahs.isEmpty
            ? 'Network unavailable and no offline copy cached for ${summary.englishName}.'
            : 'Offline mode: displaying built-in text for ${summary.englishName}.',
      );
    }
  }
}
