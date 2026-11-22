import 'package:flutter/material.dart';
import '../../models/surah.dart';
import '../../services/app_state.dart';
import '../../services/quran_api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/empty_state.dart';
import 'surah_detail_screen.dart';

/// Live AlQuran Cloud API Explorer with search, revelation filter, and offline fallback.
class QuranExplorerScreen extends StatefulWidget {
  final AppState appState;
  final QuranApiService quranApi;

  const QuranExplorerScreen({
    super.key,
    required this.appState,
    required this.quranApi,
  });

  @override
  State<QuranExplorerScreen> createState() => _QuranExplorerScreenState();
}

class _QuranExplorerScreenState extends State<QuranExplorerScreen> {
  final _searchController = TextEditingController();
  List<SurahSummary> _surahs = [];
  bool _loading = true;
  bool _isFromNetwork = false;
  String? _statusMessage;
  String _revelationFilter = 'All';

  @override
  void initState() {
    super.initState();
    _loadSurahs();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadSurahs() async {
    setState(() {
      _loading = true;
      _statusMessage = null;
    });

    final result = await widget.quranApi.fetchSurahs();
    if (!mounted) return;

    setState(() {
      _surahs = result.data;
      _isFromNetwork = result.isFromNetwork;
      _statusMessage = result.warningMessage;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim().toLowerCase();
    final filtered = _surahs.where((s) {
      final matchesRev = _revelationFilter == 'All' ||
          s.revelationType.toLowerCase() == _revelationFilter.toLowerCase();
      final matchesSearch = query.isEmpty ||
          s.englishName.toLowerCase().contains(query) ||
          s.englishTranslation.toLowerCase().contains(query) ||
          s.arabicName.contains(query) ||
          s.number.toString() == query;
      return matchesRev && matchesSearch;
    }).toList();

    return RefreshIndicator(
      onRefresh: _loadSurahs,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                const Icon(Icons.menu_book_rounded, color: Colors.white, size: 36),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Al-Quran Explorer',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        _loading
                            ? 'Connecting to AlQuran Cloud...'
                            : '${_surahs.length} Surahs • ${_isFromNetwork ? "Live API" : "Offline / Cached"}',
                        style: const TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Refresh from API',
                  onPressed: _loading ? null : _loadSurahs,
                  icon: const Icon(Icons.refresh, color: Colors.white),
                ),
              ],
            ),
          ),
          if (_statusMessage != null) ...[
            const SizedBox(height: 10),
            Card(
              color: AppColors.warningAmber.withAlpha(25),
              margin: EdgeInsets.zero,
              child: ListTile(
                dense: true,
                leading: const Icon(
                  Icons.cloud_off,
                  color: AppColors.warningAmber,
                ),
                title: Text(
                  _statusMessage!,
                  style: const TextStyle(fontSize: 13),
                ),
                trailing: TextButton(
                  onPressed: _loadSurahs,
                  child: const Text('Retry'),
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              hintText: 'Search Surah by name, meaning, or number...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () => setState(() => _searchController.clear()),
                    ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (final filter in const ['All', 'Meccan', 'Medinan'])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(filter),
                    selected: _revelationFilter == filter,
                    onSelected: (_) =>
                        setState(() => _revelationFilter = filter),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          if (_loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (filtered.isEmpty)
            EmptyStateView(
              icon: Icons.search_off,
              title: 'No Matching Surahs',
              subtitle: 'No Surah matches "$_searchController".',
              actionLabel: 'Show All Surahs',
              onAction: () {
                setState(() {
                  _searchController.clear();
                  _revelationFilter = 'All';
                });
              },
            )
          else
            for (final surah in filtered)
              Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primaryGreen.withAlpha(25),
                    child: Text(
                      '${surah.number}',
                      style: const TextStyle(
                        color: AppColors.primaryGreen,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(
                    surah.englishName,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${surah.englishTranslation} • ${surah.numberOfAyahs} Ayahs • ${surah.revelationType}',
                  ),
                  trailing: Text(
                    surah.arabicName,
                    textDirection: TextDirection.rtl,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryGreen,
                    ),
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SurahDetailScreen(
                        appState: widget.appState,
                        quranApi: widget.quranApi,
                        summary: surah,
                      ),
                    ),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
