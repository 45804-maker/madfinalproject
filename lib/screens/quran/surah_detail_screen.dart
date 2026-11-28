import 'package:flutter/material.dart';
import '../../models/surah.dart';
import '../../services/app_state.dart';
import '../../services/quran_api_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/ui_helpers.dart';
import '../../widgets/empty_state.dart';

/// Displays Arabic Uthmani verses and English translation for a selected Surah.
class SurahDetailScreen extends StatefulWidget {
  final AppState appState;
  final QuranApiService quranApi;
  final SurahSummary summary;

  const SurahDetailScreen({
    super.key,
    required this.appState,
    required this.quranApi,
    required this.summary,
  });

  @override
  State<SurahDetailScreen> createState() => _SurahDetailScreenState();
}

class _SurahDetailScreenState extends State<SurahDetailScreen> {
  SurahDetail? _detail;
  bool _loading = true;
  String? _bannerMessage;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    setState(() {
      _loading = true;
      _bannerMessage = null;
    });
    final res = await widget.quranApi.fetchSurahDetail(widget.summary);
    if (!mounted) return;
    setState(() {
      _detail = res.data;
      _bannerMessage = res.warningMessage;
      _loading = false;
    });
  }

  Future<void> _bookmarkAyah(AyahItem ayah) async {
    await widget.appState.addStudyNote(
      title: '${widget.summary.englishName} (${widget.summary.number}:${ayah.numberInSurah})',
      reference: widget.summary.arabicName,
      content: '${ayah.arabicText}\n\n${ayah.englishTranslation}',
    );
    if (!mounted) return;
    showAppMessage(
      context,
      'Bookmarked Ayah ${ayah.numberInSurah} to Study Notes!',
    );
  }

  @override
  Widget build(BuildContext context) {
    final summary = widget.summary;
    final arabicSize = widget.appState.arabicFontSize;

    return Scaffold(
      appBar: buildAppBar(
        context,
        '${summary.number}. ${summary.englishName}',
        actions: [
          IconButton(
            tooltip: 'Refresh Surah',
            onPressed: _loading ? null : _loadDetail,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _detail == null || _detail!.ayahs.isEmpty
              ? EmptyStateView(
                  icon: Icons.cloud_off,
                  title: 'Surah Not Cached Offline',
                  subtitle: _bannerMessage ??
                      'Connect to the internet to download this Surah for offline reading.',
                  actionLabel: 'Retry Download',
                  onAction: _loadDetail,
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: AppColors.primaryGradient,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        children: [
                          Text(
                            summary.arabicName,
                            textDirection: TextDirection.rtl,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${summary.englishTranslation} • ${summary.revelationType} • ${summary.numberOfAyahs} Ayahs',
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                    if (_bannerMessage != null) ...[
                      const SizedBox(height: 10),
                      Card(
                        color: AppColors.warningAmber.withAlpha(24),
                        margin: EdgeInsets.zero,
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.offline_pin,
                                color: AppColors.warningAmber,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _bannerMessage!,
                                  style: const TextStyle(fontSize: 13),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),
                    for (final ayah in _detail!.ayahs)
                      Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  CircleAvatar(
                                    radius: 15,
                                    backgroundColor:
                                        AppColors.primaryGreen.withAlpha(28),
                                    child: Text(
                                      '${ayah.numberInSurah}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.primaryGreen,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Save Ayah to Study Notes',
                                    icon: const Icon(
                                      Icons.bookmark_add_outlined,
                                      color: AppColors.gold,
                                    ),
                                    onPressed: () => _bookmarkAyah(ayah),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                ayah.arabicText,
                                textDirection: TextDirection.rtl,
                                style: TextStyle(
                                  fontSize: arabicSize,
                                  height: 1.85,
                                ),
                              ),
                              const Divider(height: 22),
                              Text(
                                ayah.englishTranslation,
                                style: const TextStyle(
                                  fontSize: 15,
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
    );
  }
}
