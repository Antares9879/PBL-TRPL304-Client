import 'package:flutter/material.dart';
import '../../models/domba_model.dart';
import '../../models/perkawinan_model.dart';
import '../../services/domba_service.dart';
import '../../services/perkawinan_service.dart';
import '../../theme/app_theme.dart';
import 'catat_perkawinan_screen.dart';
import 'lapor_kelahiran_screen.dart';

class RiwayatPerkawinanScreen extends StatefulWidget {
  const RiwayatPerkawinanScreen({super.key});

  @override
  State<RiwayatPerkawinanScreen> createState() =>
      _RiwayatPerkawinanScreenState();
}

class _RiwayatPerkawinanScreenState extends State<RiwayatPerkawinanScreen> {
  final PerkawinanService _perkawinanService = PerkawinanService();
  final DombaService _dombaService = DombaService();
  final TextEditingController _searchCtrl = TextEditingController();

  final List<PerkawinanModel> _items = [];
  final Map<int, DombaModel> _dombaMap = {};

  String _selectedFilter = 'semua'; // 'semua', 'belum', 'sudah'
  String _searchQuery = '';
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _isOffline = false;
  String? _errorMessage;
  String? _nextCursor;
  bool _hasMore = false;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    await Future.wait([
      _loadDombaLookup(),
      _loadPerkawinan(reset: true),
    ]);
  }

  Future<void> _loadDombaLookup() async {
    final res = await _dombaService.getDaftarDomba(limit: 100);
    if (!mounted) return;
    if (res['success'] == true && res['data'] is List<DombaModel>) {
      setState(() {
        for (final d in res['data'] as List<DombaModel>) {
          _dombaMap[d.id] = d;
        }
      });
    }
  }

  Future<void> _loadPerkawinan({bool reset = false}) async {
    if (reset) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
        _nextCursor = null;
        _hasMore = false;
        _items.clear();
      });
    } else {
      if (_isLoadingMore || !_hasMore || _nextCursor == null) return;
      setState(() => _isLoadingMore = true);
    }

    bool? sudahMelahirkan;
    if (_selectedFilter == 'belum') {
      sudahMelahirkan = false;
    } else if (_selectedFilter == 'sudah') {
      sudahMelahirkan = true;
    }

    final res = await _perkawinanService.getRiwayatPerkawinan(
      cursor: reset ? null : _nextCursor,
      limit: 20,
      sudahMelahirkan: sudahMelahirkan,
    );

    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _isLoadingMore = false;
      if (res['success'] == true) {
        final fetched = res['data'] as List<PerkawinanModel>? ?? [];
        if (reset) {
          _items
            ..clear()
            ..addAll(fetched);
        } else {
          _items.addAll(fetched);
        }
        final meta = res['meta'];
        _nextCursor = meta is Map ? meta['next_cursor']?.toString() : null;
        _hasMore = meta is Map && meta['has_more'] == true;
        _isOffline = res['is_offline'] == true;
        _errorMessage = null;
      } else {
        _errorMessage =
            res['message']?.toString() ?? 'Gagal memuat data perkawinan';
      }
    });
  }

  String _resolveTag(PerkawinanModel p, {required bool isSire}) {
    if (isSire) {
      if (p.sireTagId != null && p.sireTagId!.isNotEmpty) return p.sireTagId!;
      final d = _dombaMap[p.sireId];
      return d?.tagId ?? 'ID #${p.sireId}';
    } else {
      if (p.damTagId != null && p.damTagId!.isNotEmpty) return p.damTagId!;
      final d = _dombaMap[p.damId];
      return d?.tagId ?? 'ID #${p.damId}';
    }
  }

  String _resolveNama(PerkawinanModel p, {required bool isSire}) {
    if (isSire) {
      if (p.sireNama != null && p.sireNama!.isNotEmpty) return p.sireNama!;
      final d = _dombaMap[p.sireId];
      return d?.nama ?? 'Pejantan #${p.sireId}';
    } else {
      if (p.damNama != null && p.damNama!.isNotEmpty) return p.damNama!;
      final d = _dombaMap[p.damId];
      return d?.nama ?? 'Induk #${p.damId}';
    }
  }

  List<PerkawinanModel> get _filteredItems {
    if (_searchQuery.isEmpty) return _items;
    final q = _searchQuery.toLowerCase();
    return _items.where((p) {
      final sireTag = _resolveTag(p, isSire: true).toLowerCase();
      final sireName = _resolveNama(p, isSire: true).toLowerCase();
      final damTag = _resolveTag(p, isSire: false).toLowerCase();
      final damName = _resolveNama(p, isSire: false).toLowerCase();
      final blok = (p.blokKandang ?? '').toLowerCase();
      final idStr = '#${p.id}';
      return sireTag.contains(q) ||
          sireName.contains(q) ||
          damTag.contains(q) ||
          damName.contains(q) ||
          blok.contains(q) ||
          idStr.contains(q) ||
          p.tanggalKawin.toLowerCase().contains(q);
    }).toList();
  }

  Future<void> _openCatatPerkawinan() async {
    final created = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const CatatPerkawinanScreen()),
    );
    if (created == true) {
      _loadInitialData();
    }
  }

  Future<void> _openLaporKelahiran(PerkawinanModel item) async {
    final reported = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => LaporKelahiranScreen(
          perkawinan: item,
          initialSire: _dombaMap[item.sireId],
          initialDam: _dombaMap[item.damId],
        ),
      ),
    );
    if (reported == true) {
      _loadInitialData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final visible = _filteredItems;
    final belumCount = _items.where((p) => !p.sudahMelahirkan).length;
    final sudahCount = _items.where((p) => p.sudahMelahirkan).length;

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppTheme.backgroundLight,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'SIKLUS REPRODUKSI',
              style: TextStyle(
                color: AppTheme.primaryDark,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Riwayat Perkawinan',
              style: TextStyle(
                color: AppTheme.textDark,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Segarkan data',
            icon: const Icon(Icons.refresh, color: AppTheme.textDark),
            onPressed: _loadInitialData,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 6.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                RichText(
                  text: TextSpan(
                    style: const TextStyle(color: AppTheme.textGrey, fontSize: 12),
                    children: [
                      const TextSpan(text: 'Total '),
                      TextSpan(
                        text: '${_items.length}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textDark,
                        ),
                      ),
                      const TextSpan(text: ' catatan dimuat'),
                    ],
                  ),
                ),
                if (_isOffline)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF3CD),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text(
                      'Mode Cache Offline',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF856404),
                      ),
                    ),
                  ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (val) => setState(() => _searchQuery = val.trim()),
              decoration: InputDecoration(
                hintText: 'Cari tag pejantan/induk atau blok kandang...',
                prefixIcon: const Icon(Icons.search, color: AppTheme.textGrey),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close, color: AppTheme.textGrey),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 14),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Row(
              children: [
                _buildFilterChip('Semua', 'semua', '${_items.length}'),
                const SizedBox(width: 8),
                _buildFilterChip(
                  'Belum Melahirkan',
                  'belum',
                  _selectedFilter == 'sudah' ? '-' : '$belumCount',
                ),
                const SizedBox(width: 8),
                _buildFilterChip(
                  'Sudah Melahirkan',
                  'sudah',
                  _selectedFilter == 'belum' ? '-' : '$sudahCount',
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          Expanded(
            child: RefreshIndicator(
              onRefresh: _loadInitialData,
              color: AppTheme.primaryDark,
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8F1E8),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.verified_user_outlined,
                          color: AppTheme.primaryDark,
                          size: 20,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Silsilah Otomatis dari Kelahiran',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12.5,
                                ),
                              ),
                              SizedBox(height: 3),
                              Text(
                                'Anak lahir hidup otomatis tercatat sebagai domba berstatus pending untuk diverifikasi Admin.',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppTheme.textGrey,
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  if (_isLoading && _items.isEmpty) ...[
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 48),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: AppTheme.primaryDark,
                        ),
                      ),
                    ),
                  ] else if (_errorMessage != null && _items.isEmpty) ...[
                    _buildErrorCard(),
                  ] else if (visible.isEmpty) ...[
                    _buildEmptyCard(),
                  ] else ...[
                    ...visible.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: _buildPerkawinanCard(item),
                      ),
                    ),
                    if (_hasMore)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: TextButton.icon(
                          style: TextButton.styleFrom(
                            backgroundColor: const Color(0xFFE8F1E8),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: _isLoadingMore
                              ? null
                              : () => _loadPerkawinan(reset: false),
                          icon: _isLoadingMore
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(
                                  Icons.keyboard_arrow_down,
                                  color: AppTheme.textDark,
                                ),
                          label: Text(
                            _isLoadingMore
                                ? 'Memuat...'
                                : 'Muat Perkawinan Berikutnya',
                            style: const TextStyle(
                              color: AppTheme.textDark,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.primaryDark,
        foregroundColor: Colors.white,
        onPressed: _openCatatPerkawinan,
        icon: const Icon(Icons.add),
        label: const Text(
          'Catat Kawin',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildFilterChip(String label, String key, String count) {
    final isSelected = _selectedFilter == key;
    return GestureDetector(
      onTap: () {
        if (_selectedFilter != key) {
          setState(() => _selectedFilter = key);
          _loadPerkawinan(reset: true);
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryDark : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppTheme.primaryDark : Colors.grey.shade300,
          ),
        ),
        child: Row(
          children: [
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : AppTheme.textDark,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            if (count != '-') ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isSelected
                      ? Colors.white.withValues(alpha: 0.2)
                      : AppTheme.tagGrey,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  count,
                  style: TextStyle(
                    fontSize: 10,
                    color: isSelected ? Colors.white : AppTheme.textDark,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildPerkawinanCard(PerkawinanModel item) {
    final sireTag = _resolveTag(item, isSire: true);
    final sireNama = _resolveNama(item, isSire: true);
    final damTag = _resolveTag(item, isSire: false);
    final damNama = _resolveNama(item, isSire: false);
    final sudahMelahirkan = item.sudahMelahirkan;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: sudahMelahirkan
              ? const Color(0xFFE5EBE5)
              : const Color(0xFFFFD6D6),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: sudahMelahirkan
                      ? AppTheme.tagGreen
                      : const Color(0xFFFFEAEA),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      sudahMelahirkan
                          ? Icons.check_circle_outline
                          : Icons.hourglass_bottom,
                      size: 12,
                      color: sudahMelahirkan
                          ? AppTheme.primaryDark
                          : Colors.red.shade800,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      sudahMelahirkan
                          ? 'Sudah Melahirkan'
                          : 'Belum Lapor Kelahiran',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: sudahMelahirkan
                            ? AppTheme.primaryDark
                            : Colors.red.shade800,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '#PRK-${item.id}',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textGrey,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _buildParentBox(
                  label: 'PEJANTAN (SIRE)',
                  tag: sireTag,
                  nama: sireNama,
                  icon: Icons.male,
                  isMale: true,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildParentBox(
                  label: 'INDUK (DAM)',
                  tag: damTag,
                  nama: damNama,
                  icon: Icons.female,
                  isMale: false,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.calendar_today_outlined,
                    size: 13,
                    color: AppTheme.textGrey,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    'Kawin: ${item.tanggalKawin}',
                    style: const TextStyle(fontSize: 11.5, color: AppTheme.textDark),
                  ),
                ],
              ),
              if (item.blokKandang != null && item.blokKandang!.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppTheme.backgroundLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    item.blokKandang!,
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textDark,
                    ),
                  ),
                ),
            ],
          ),
          if (sudahMelahirkan) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF6FAF6),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Lahir: ${item.tanggalKelahiran ?? "-"}',
                    style: const TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryDark,
                    ),
                  ),
                  if (item.kondisiInduk != null)
                    Text(
                      'Kondisi induk: ${item.kondisiInduk}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.textGrey,
                      ),
                    ),
                ],
              ),
            ),
          ] else ...[
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryDark,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () => _openLaporKelahiran(item),
                icon: const Icon(Icons.child_friendly_outlined, size: 18),
                label: const Text(
                  'Laporkan Kelahiran',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildParentBox({
    required String label,
    required String tag,
    required String nama,
    required IconData icon,
    required bool isMale,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppTheme.backgroundLight,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                size: 13,
                color: isMale ? AppTheme.primaryDark : Colors.red.shade800,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 8.5,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textGrey,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            tag,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13.5,
              color: AppTheme.textDark,
            ),
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            nama,
            style: const TextStyle(fontSize: 10.5, color: AppTheme.textGrey),
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4F4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Column(
        children: [
          Icon(Icons.error_outline, size: 38, color: Colors.red.shade700),
          const SizedBox(height: 10),
          Text(
            _errorMessage ?? 'Gagal memuat data perkawinan',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.red.shade900,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () => _loadPerkawinan(reset: true),
            icon: const Icon(Icons.refresh, size: 16),
            label: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyCard() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5EBE5)),
      ),
      child: Column(
        children: [
          Icon(Icons.event_note_outlined, size: 46, color: Colors.grey.shade400),
          const SizedBox(height: 10),
          const Text(
            'Belum Ada Catatan Perkawinan',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: AppTheme.textDark,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Gunakan tombol Catat Kawin untuk mendeklarasikan perkawinan baru.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11.5, color: AppTheme.textGrey),
          ),
        ],
      ),
    );
  }
}
