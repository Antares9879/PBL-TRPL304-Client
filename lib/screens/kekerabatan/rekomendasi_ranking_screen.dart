import 'dart:async';
import 'package:flutter/material.dart';

import '../../models/domba_model.dart';
import '../../services/domba_service.dart';
import '../../services/kekerabatan_service.dart';
import '../../theme/app_theme.dart';
import 'cek_manual_screen.dart';

class RekomendasiRankingScreen extends StatefulWidget {
  final DombaModel? initialDomba;
  final String initialMode; // 'kekerabatan' (Mode 2) atau 'gabungan' (Mode 3)

  const RekomendasiRankingScreen({
    super.key,
    this.initialDomba,
    this.initialMode = 'kekerabatan',
  });

  @override
  State<RekomendasiRankingScreen> createState() => _RekomendasiRankingScreenState();
}

class _RekomendasiRankingScreenState extends State<RekomendasiRankingScreen> {
  final KekerabatanService _kekerabatanService = KekerabatanService();
  final DombaService _dombaService = DombaService();

  DombaModel? _selectedBaseDomba;
  late String _currentMode; // 'kekerabatan' or 'gabungan'
  String _currentProfil = 'seimbang'; // 'konservatif', 'seimbang', 'fokus_mutu'

  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _errorMessage;

  List<Map<String, dynamic>> _candidates = [];
  Map<String, dynamic>? _meta;
  String? _nextCursor;
  bool _hasMore = false;

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedRiskFilter = 'semua'; // 'semua', 'aman', 'waspada', 'berisiko'

  @override
  void initState() {
    super.initState();
    _currentMode = widget.initialMode;
    _selectedBaseDomba = widget.initialDomba;

    if (_selectedBaseDomba != null) {
      _loadRecommendations(reset: true);
    } else {
      _findInitialBaseDomba();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _findInitialBaseDomba() async {
    setState(() => _isLoading = true);
    try {
      final res = await _dombaService.getDaftarDomba(
        statusVerifikasi: 'terverifikasi',
        limit: 1,
      );
      if (res['success'] == true && res['data'] is List<DombaModel> && (res['data'] as List<DombaModel>).isNotEmpty) {
        if (!mounted) return;
        setState(() {
          _selectedBaseDomba = (res['data'] as List<DombaModel>).first;
        });
        _loadRecommendations(reset: true);
      } else {
        if (!mounted) return;
        setState(() {
          _isLoading = false;
          _errorMessage = 'Belum ada data domba terverifikasi untuk dijadikan basis analisis.';
        });
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'Gagal memuat domba awal.';
      });
    }
  }

  Future<void> _loadRecommendations({bool reset = false}) async {
    if (_selectedBaseDomba == null) return;

    if (reset) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
        _candidates.clear();
        _nextCursor = null;
        _hasMore = false;
        _meta = null;
      });
    } else {
      if (_isLoadingMore || !_hasMore || _nextCursor == null) return;
      setState(() => _isLoadingMore = true);
    }

    final res = await _kekerabatanService.recommendKekerabatan(
      _selectedBaseDomba!.id,
      mode: _currentMode,
      profil: _currentMode == 'gabungan' ? _currentProfil : null,
      cursor: reset ? null : _nextCursor,
      limit: 20,
    );

    if (!mounted) return;

    setState(() {
      _isLoading = false;
      _isLoadingMore = false;

      if (res['success'] == true) {
        final List<dynamic> rawList = res['data'] ?? [];
        final newItems = rawList.map((e) => Map<String, dynamic>.from(e as Map)).toList();

        if (reset) {
          _candidates = newItems;
        } else {
          _candidates.addAll(newItems);
        }

        _meta = res['meta'] is Map<String, dynamic> ? res['meta'] as Map<String, dynamic> : null;
        _nextCursor = _meta?['next_cursor']?.toString();
        _hasMore = _meta?['has_more'] == true;
        _errorMessage = null;
      } else {
        _errorMessage = res['message'] ?? 'Gagal mengambil rekomendasi ranking.';
      }
    });
  }

  Future<void> _pickBaseDomba() async {
    final selected = await showModalBottomSheet<DombaModel>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _SheepPickerModal(
        currentSelectedId: _selectedBaseDomba?.id,
        dombaService: _dombaService,
      ),
    );

    if (selected != null && selected.id != _selectedBaseDomba?.id) {
      setState(() {
        _selectedBaseDomba = selected;
      });
      _loadRecommendations(reset: true);
    }
  }

  void _onModeChanged(String newMode) {
    if (_currentMode == newMode) return;
    setState(() {
      _currentMode = newMode;
    });
    _loadRecommendations(reset: true);
  }

  void _onProfilChanged(String newProfil) {
    if (_currentProfil == newProfil) return;
    setState(() {
      _currentProfil = newProfil;
    });
    _loadRecommendations(reset: true);
  }

  String _formatAge(String? birthDateStr) {
    if (birthDateStr == null || birthDateStr.isEmpty) return 'Umur -';
    try {
      final birthDate = DateTime.parse(birthDateStr);
      final now = DateTime.now();
      int months = (now.year - birthDate.year) * 12 + now.month - birthDate.month;
      if (now.day < birthDate.day) months--;
      if (months < 0) return 'Baru lahir';
      final years = months ~/ 12;
      final remMonths = months % 12;
      if (years > 0) {
        return '$years th $remMonths bln';
      }
      return '$remMonths bln';
    } catch (_) {
      return 'Umur -';
    }
  }

  Color _getRiskColor(String label) {
    switch (label.toLowerCase()) {
      case 'aman':
        return Colors.green.shade700;
      case 'waspada':
        return Colors.orange.shade800;
      case 'berisiko':
        return Colors.red.shade700;
      default:
        return AppTheme.textDark;
    }
  }

  String _getRelationshipTitle(double f) {
    if (f <= 0.0) return 'Bebas Inbreeding';
    if (f <= 0.0078125) return 'Sepupu Tingkat 2';
    if (f <= 0.03125) return 'Sepupu Jauh (Aman)';
    if (f <= 0.0625) return 'Sepupu 1 Kali / Paman';
    return 'Keturunan Segaris / Dekat';
  }

  String _getRelationshipDesc(double f) {
    if (f <= 0.0) return 'Tanpa garis kekerabatan dekat terdeteksi.';
    if (f <= 0.0078125) return 'Hubungan genetik sangat minimal (F ≤ 0.78%).';
    if (f <= 0.03125) return 'Masih dalam batas aman perkawinan (F < 3.125%).';
    if (f <= 0.0625) return 'Batas kritis, tingkatkan kehati-hatian (F ≤ 6.25%).';
    return 'Risiko tinggi depresi inbreeding (F > 6.25%).';
  }

  void _navigateToCekManual(Map<String, dynamic> candidate) {
    if (_selectedBaseDomba == null) return;

    final candidateId = candidate['domba_id'] ?? candidate['id'] ?? 0;
    final candidateTag = candidate['tag_id']?.toString() ?? 'D-$candidateId';
    final candidateNama = candidate['nama']?.toString();
    final candidateRas = candidate['ras']?.toString() ?? 'Lokal';

    final isBaseFemale = _selectedBaseDomba!.jenisKelamin.toLowerCase() == 'betina';

    final candidateDomba = DombaModel(
      id: candidateId,
      tagId: candidateTag,
      nama: candidateNama ?? candidateTag,
      jenisKelamin: isBaseFemale ? 'jantan' : 'betina',
      status: candidate['status']?.toString() ?? 'breeding_stock',
      statusVerifikasi: 'terverifikasi',
      isFoundationStock: false,
      ras: candidateRas,
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CekManualScreen(
          initialSire: isBaseFemale ? candidateDomba : _selectedBaseDomba,
          initialDam: isBaseFemale ? _selectedBaseDomba : candidateDomba,
        ),
      ),
    );
  }

  List<Map<String, dynamic>> _getFilteredCandidates() {
    return _candidates.where((c) {
      // Filter search
      if (_searchQuery.isNotEmpty) {
        final tagId = (c['tag_id'] ?? '').toString().toLowerCase();
        final name = (c['nama'] ?? '').toString().toLowerCase();
        final query = _searchQuery.toLowerCase();
        if (!tagId.contains(query) && !name.contains(query)) {
          return false;
        }
      }

      // Filter risk
      if (_selectedRiskFilter != 'semua') {
        final label = (c['label_risiko'] ?? '').toString().toLowerCase();
        if (label != _selectedRiskFilter) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filteredCandidates = _getFilteredCandidates();

    final countAman = _candidates.where((c) => (c['label_risiko'] ?? '').toString().toLowerCase() == 'aman').length;
    final countWaspada = _candidates.where((c) => (c['label_risiko'] ?? '').toString().toLowerCase() == 'waspada').length;
    final countBerisiko = _candidates.where((c) => (c['label_risiko'] ?? '').toString().toLowerCase() == 'berisiko').length;

    final isModeGabungan = _currentMode == 'gabungan';

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppTheme.backgroundLight,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'RAHAYU AGRO FARM',
              style: TextStyle(color: AppTheme.primaryDark, fontSize: 10, fontWeight: FontWeight.bold),
            ),
            Text(
              isModeGabungan ? 'Rekomendasi Gabungan' : 'Rekomendasi Ranking',
              style: const TextStyle(color: AppTheme.textDark, fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          CircleAvatar(
            backgroundColor: AppTheme.primaryDark,
            radius: 14,
            child: const Icon(Icons.person, color: Colors.white, size: 18),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => _loadRecommendations(reset: true),
        color: AppTheme.primaryDark,
        child: ListView(
          padding: const EdgeInsets.all(20.0),
          children: [
            // Mode Badges & Algorithm
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppTheme.tagGreen,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isModeGabungan ? Icons.balance : Icons.format_list_numbered,
                        size: 12,
                        color: AppTheme.primaryDark,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isModeGabungan ? 'MODE 3 - GABUNGAN (MUTU + F)' : 'MODE 2 - REKOMENDASI RANKING',
                        style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppTheme.primaryDark),
                      ),
                    ],
                  ),
                ),
                Row(
                  children: [
                    const Icon(Icons.science_outlined, size: 12, color: AppTheme.textGrey),
                    const SizedBox(width: 4),
                    Text(
                      isModeGabungan ? 'Pembobotan Genetik' : 'Algoritma Wright',
                      style: const TextStyle(fontSize: 10, color: AppTheme.textGrey),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Mode Selector Tabs
            _buildModeSelectorTabs(),
            const SizedBox(height: 14),

            // Profil Selector (If Mode 3)
            if (isModeGabungan) ...[
              _buildProfilSelectorChips(),
              const SizedBox(height: 16),
            ],

            // Target Domba Card
            _buildTargetCard(),
            const SizedBox(height: 20),

            // Search Bar
            TextField(
              controller: _searchController,
              onChanged: (val) {
                setState(() => _searchQuery = val.trim());
              },
              decoration: InputDecoration(
                hintText: _selectedBaseDomba != null
                    ? (_selectedBaseDomba!.jenisKelamin == 'betina'
                        ? 'Cari eartag / nama pejantan...'
                        : 'Cari eartag / nama induk...')
                    : 'Cari kandidat...',
                prefixIcon: const Icon(Icons.search, color: AppTheme.textGrey),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
            const SizedBox(height: 12),

            // Quick Filter Chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip('Semua', '${_candidates.length}', _selectedRiskFilter == 'semua', onTap: () {
                    setState(() => _selectedRiskFilter = 'semua');
                  }),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    'Aman (F < 3.125%)',
                    '$countAman',
                    _selectedRiskFilter == 'aman',
                    color: Colors.green.shade700,
                    onTap: () {
                      setState(() => _selectedRiskFilter = 'aman');
                    },
                  ),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    'Waspada (3.13–6.25%)',
                    '$countWaspada',
                    _selectedRiskFilter == 'waspada',
                    color: Colors.orange.shade800,
                    onTap: () {
                      setState(() => _selectedRiskFilter = 'waspada');
                    },
                  ),
                  const SizedBox(width: 8),
                  _buildFilterChip(
                    'Berisiko (> 6.25%)',
                    '$countBerisiko',
                    _selectedRiskFilter == 'berisiko',
                    color: Colors.red.shade700,
                    onTap: () {
                      setState(() => _selectedRiskFilter = 'berisiko');
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Info bar (Sorting & Source)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.sort, size: 14, color: AppTheme.textGrey),
                    const SizedBox(width: 4),
                    Text(
                      isModeGabungan ? 'Urutan: Indeks Gabungan Tertinggi' : 'Urutan: F Terendah → Tertinggi',
                      style: const TextStyle(fontSize: 10, color: AppTheme.textGrey, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                Text(
                  _meta?['sumber'] == 'cache' ? 'Sumber: Cache Matriks' : 'Sumber: Hitung Langsung',
                  style: const TextStyle(fontSize: 10, color: AppTheme.textGrey),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Main Content: Loading, Error, Empty, or Candidates List
            if (_isLoading && _candidates.isEmpty) ...[
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(
                  child: Column(
                    children: [
                      CircularProgressIndicator(color: AppTheme.primaryDark),
                      SizedBox(height: 12),
                      Text('Menghitung rekomendasi pasangan...', style: TextStyle(color: AppTheme.textGrey, fontSize: 13)),
                    ],
                  ),
                ),
              ),
            ] else if (_errorMessage != null && _candidates.isEmpty) ...[
              _buildErrorCard(),
            ] else if (filteredCandidates.isEmpty) ...[
              _buildEmptyCard(),
            ] else ...[
              // Candidate Cards
              ...filteredCandidates.asMap().entries.map((entry) {
                final index = entry.key;
                final candidate = entry.value;
                return _buildCandidateCard(index + 1, candidate);
              }),

              // Pagination Load More / Summary
              _buildPaginationSection(),
            ],

            const SizedBox(height: 24),

            // Mandatory Batasan Metodologi Section
            _buildBatasanSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildModeSelectorTabs() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5EBE5)),
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => _onModeChanged('kekerabatan'),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: _currentMode == 'kekerabatan' ? AppTheme.primaryDark : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Text(
                  'Mode 2: Kekerabatan (Wright)',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: _currentMode == 'kekerabatan' ? Colors.white : AppTheme.textDark,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => _onModeChanged('gabungan'),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: _currentMode == 'gabungan' ? AppTheme.primaryDark : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Text(
                  'Mode 3: Indeks Gabungan',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: _currentMode == 'gabungan' ? Colors.white : AppTheme.textDark,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfilSelectorChips() {
    final profils = [
      {'id': 'seimbang', 'label': 'Seimbang', 'desc': 'F 50% • Mutu 50%'},
      {'id': 'konservatif', 'label': 'Konservatif', 'desc': 'F 70% • Mutu 30%'},
      {'id': 'fokus_mutu', 'label': 'Fokus Mutu', 'desc': 'F 30% • Mutu 70%'},
    ];

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5EBE5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.tune, size: 14, color: AppTheme.primaryDark),
              SizedBox(width: 6),
              Text(
                'Pilih Profil Pembobotan Mode 3:',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.textDark),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: profils.map((p) {
              final isSelected = _currentProfil == p['id'];
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () => _onProfilChanged(p['id']!),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                      decoration: BoxDecoration(
                        color: isSelected ? const Color(0xFF1E3A2B) : const Color(0xFFF6FAF6),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isSelected ? const Color(0xFF1E3A2B) : const Color(0xFFE5EBE5),
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            p['label']!,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: isSelected ? Colors.white : AppTheme.textDark,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            p['desc']!,
                            style: TextStyle(
                              fontSize: 8.5,
                              color: isSelected ? Colors.white70 : AppTheme.textGrey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildTargetCard() {
    final domba = _selectedBaseDomba;
    final isFemale = domba?.jenisKelamin.toLowerCase() == 'betina';
    final oppositeSex = isFemale ? 'Pejantan (Sire)' : 'Induk (Dam)';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5EBE5)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isFemale ? const Color(0xFFFFEAEA) : const Color(0xFFE8F1E8),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  isFemale ? Icons.female : Icons.male,
                  color: isFemale ? Colors.red.shade800 : AppTheme.primaryDark,
                  size: 28,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            domba != null
                                ? '${domba.tagId ?? "#${domba.id}"} ${domba.nama != null && domba.nama != domba.tagId ? "(${domba.nama})" : ""}'
                                : 'Pilih Domba Target',
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, fontFamily: 'Georgia'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    if (domba != null) ...[
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppTheme.tagGreen,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              domba.ras ?? 'Lokal',
                              style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppTheme.primaryDark),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8F1E8),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              isFemale ? 'Betina' : 'Jantan',
                              style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppTheme.textDark),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${_formatAge(domba.tanggalLahir)} • ${domba.kandang ?? "Kandang Umum"} • Status: ${domba.status}',
                        style: const TextStyle(fontSize: 11, color: AppTheme.textGrey),
                      ),
                    ] else ...[
                      const Text(
                        'Pilih domba untuk memulai analisis ranking',
                        style: TextStyle(fontSize: 11, color: AppTheme.textGrey),
                      ),
                    ],
                  ],
                ),
              ),
              InkWell(
                onTap: _pickBaseDomba,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppTheme.backgroundLight,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFD9E4D9)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.swap_horiz, size: 16, color: AppTheme.primaryDark),
                      SizedBox(width: 4),
                      Text('Ganti', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.primaryDark)),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FDF9),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE8F1E8)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.search, size: 16, color: AppTheme.primaryDark),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    domba != null
                        ? 'Mencari kandidat $oppositeSex berstatus breeding stock terverifikasi lawan jenis, '
                            '${_currentMode == "gabungan" ? "diurutkan dari indeks gabungan mutu & silsilah tertinggi." : "diurutkan dari koefisien inbreeding (F) terendah."}'
                        : 'Silakan pilih domba basis untuk menampilkan ranking kandidat.',
                    style: const TextStyle(fontSize: 11, color: AppTheme.textGrey, height: 1.35),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String count, bool isSelected, {Color? color, VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF1E3A2B) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: isSelected ? null : Border.all(color: const Color(0xFFE5EBE5)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (color != null) ...[
              Icon(Icons.circle, size: 8, color: color),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : AppTheme.textDark,
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: isSelected ? Colors.white.withValues(alpha: 0.2) : Colors.black.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                count,
                style: TextStyle(
                  fontSize: 9,
                  color: isSelected ? Colors.white : AppTheme.textDark,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCandidateCard(int rank, Map<String, dynamic> candidate) {
    final int dombaId = candidate['domba_id'] ?? candidate['id'] ?? 0;
    final String tagId = candidate['tag_id']?.toString() ?? 'D-$dombaId';
    final String? nama = candidate['nama']?.toString();
    final double nilaiF = (candidate['nilai_f'] is num) ? (candidate['nilai_f'] as num).toDouble() : 0.0;
    final String labelRisiko = candidate['label_risiko']?.toString().toLowerCase() ??
        (nilaiF < 0.03125 ? 'aman' : (nilaiF <= 0.0625 ? 'waspada' : 'berisiko'));
    final String tingkatKepercayaan = candidate['tingkat_kepercayaan_data']?.toString().toLowerCase() ?? 'sedang';

    final Color riskColor = _getRiskColor(labelRisiko);
    final String relTitle = _getRelationshipTitle(nilaiF);
    final String relDesc = _getRelationshipDesc(nilaiF);

    // Mode 3 specifics
    final isModeGabungan = _currentMode == 'gabungan';
    final dynamic rawIndeks = candidate['indeks_gabungan'];
    final double? indeksGabungan = (rawIndeks is num) ? rawIndeks.toDouble() : null;

    final dynamic rawSkorPerforma = candidate['skor_performa'];
    final double? skorPerforma = (rawSkorPerforma is num) ? rawSkorPerforma.toDouble() : null;

    final dynamic rawSkorBasis = candidate['skor_basis'];
    final double? skorBasis = (rawSkorBasis is num) ? rawSkorBasis.toDouble() : null;

    final dynamic rawSkorKandidat = candidate['skor_kandidat'];
    final double? skorKandidat = (rawSkorKandidat is num) ? rawSkorKandidat.toDouble() : null;

    final bool agregasiTidakLangsung = candidate['agregasi_tidak_langsung'] == true;
    final String statusPerforma = candidate['status_data_performa']?.toString().toLowerCase() ?? 'cukup';

    final String ras = candidate['ras']?.toString() ?? 'Lokal';
    final String umurStr = _formatAge(candidate['tanggal_lahir']?.toString());

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5EBE5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Rank, Tag ID, Risk Badge
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: rank <= 3 ? AppTheme.primaryDark : const Color(0xFFE8F1E8),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '#$rank',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: rank <= 3 ? Colors.white : AppTheme.primaryDark,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tagId,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, fontFamily: 'Georgia'),
                    ),
                    if (nama != null && nama.isNotEmpty && nama != tagId)
                      Text(
                        nama,
                        style: const TextStyle(fontSize: 12, color: AppTheme.textGrey, fontWeight: FontWeight.w600),
                      ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: riskColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      labelRisiko == 'aman' ? Icons.shield_outlined : Icons.warning_amber_outlined,
                      size: 12,
                      color: riskColor,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      labelRisiko.toUpperCase(),
                      style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: riskColor),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Breed & Info
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppTheme.backgroundLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.pets, color: AppTheme.primaryDark, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('$ras • $umurStr', style: const TextStyle(fontSize: 11.5, color: AppTheme.textDark)),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(Icons.verified_outlined, size: 11, color: AppTheme.textGrey),
                        const SizedBox(width: 4),
                        Text(
                          'Kepercayaan ${tingkatKepercayaan.toUpperCase()} (${tingkatKepercayaan == 'tinggi' ? '≥90% Silsilah' : (tingkatKepercayaan == 'sedang' ? '≥50% Silsilah' : '<50% Silsilah')})',
                          style: const TextStyle(fontSize: 9.5, color: AppTheme.textGrey),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Inbreeding Coefficient Box
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FDF9),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE5EBE5)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'KOEFISIEN INBREEDING (F)',
                      style: TextStyle(fontSize: 8.5, color: AppTheme.textGrey, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '${(nilaiF * 100).toStringAsFixed(2)}%',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Georgia',
                            color: riskColor,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '(${nilaiF.toStringAsFixed(5)})',
                          style: const TextStyle(fontSize: 9, color: AppTheme.textGrey),
                        ),
                      ],
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text('Hubungan Silsilah', style: TextStyle(fontSize: 8.5, color: AppTheme.textGrey)),
                    const SizedBox(height: 4),
                    Text(
                      relTitle,
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.textDark),
                    ),
                    Text(
                      relDesc,
                      style: const TextStyle(fontSize: 9, color: AppTheme.textGrey),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Mode 3: Indeks Gabungan Box
          if (isModeGabungan) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFF4FAF4),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFD6EAD6)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'INDEKS GABUNGAN (MUTU & F)',
                            style: TextStyle(fontSize: 8.5, fontWeight: FontWeight.bold, color: AppTheme.primaryDark),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            indeksGabungan != null ? (indeksGabungan * 100).toStringAsFixed(1) : 'Data Belum Cukup',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Georgia',
                              color: indeksGabungan != null ? AppTheme.primaryDark : AppTheme.textGrey,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Text('Rata-rata Skor Mutu', style: TextStyle(fontSize: 8.5, color: AppTheme.textGrey)),
                          const SizedBox(height: 2),
                          Text(
                            skorPerforma != null ? '${(skorPerforma * 100).toStringAsFixed(1)}%' : '-',
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppTheme.textDark),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const Divider(height: 14, color: Color(0xFFE0ECE0)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Skor Basis: ${skorBasis != null ? (skorBasis * 100).toStringAsFixed(0) : "-"} • Kandidat: ${skorKandidat != null ? (skorKandidat * 100).toStringAsFixed(0) : "-"}',
                        style: const TextStyle(fontSize: 9.5, color: AppTheme.textGrey),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: statusPerforma == 'cukup' ? AppTheme.tagGreen : AppTheme.tagGrey,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          statusPerforma == 'cukup' ? 'Data Mutu Cukup' : 'Data Belum Cukup',
                          style: TextStyle(
                            fontSize: 8.5,
                            fontWeight: FontWeight.bold,
                            color: statusPerforma == 'cukup' ? AppTheme.primaryDark : AppTheme.textGrey,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (agregasiTidakLangsung) ...[
                    const SizedBox(height: 6),
                    const Row(
                      children: [
                        Icon(Icons.info_outline, size: 10, color: AppTheme.textGrey),
                        SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            'Pejantan menggunakan sinyal tidak langsung (rata-rata bobot sapih & fekunditas anak).',
                            style: TextStyle(fontSize: 8.5, color: AppTheme.textGrey, fontStyle: FontStyle.italic),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],

          const SizedBox(height: 12),

          // Simulation Button -> Navigates to CekManualScreen (Mode 1)
          SizedBox(
            width: double.infinity,
            child: TextButton(
              style: TextButton.styleFrom(
                backgroundColor: const Color(0xFFE8F1E8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              ),
              onPressed: () => _navigateToCekManual(candidate),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Cek Simulasi Pasangan Lengkap',
                    style: TextStyle(color: AppTheme.textDark, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  Icon(Icons.arrow_forward, size: 16, color: AppTheme.textDark),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaginationSection() {
    final totalKandidat = _meta?['total_kandidat'] ?? _candidates.length;

    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.backgroundLight,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5EBE5)),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.circle, size: 6, color: AppTheme.primaryDark),
              const SizedBox(width: 8),
              Text(
                'Menampilkan ${_candidates.length} dari $totalKandidat kandidat breeding stock terverifikasi',
                style: const TextStyle(fontSize: 10.5, color: AppTheme.textGrey),
              ),
            ],
          ),
          if (_hasMore) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  backgroundColor: const Color(0xFFE8F1E8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                ),
                onPressed: _isLoadingMore ? null : () => _loadRecommendations(reset: false),
                icon: _isLoadingMore
                    ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.keyboard_arrow_down, size: 18, color: AppTheme.textDark),
                label: Text(
                  _isLoadingMore ? 'Memuat kandidat...' : 'Muat Kandidat Berikutnya',
                  style: const TextStyle(color: AppTheme.textDark, fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ] else ...[
            const SizedBox(height: 6),
            const Text(
              'Seluruh kandidat dalam populasi telah dimuat.',
              style: TextStyle(fontSize: 9.5, color: AppTheme.textGrey, fontStyle: FontStyle.italic),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBatasanSection() {
    final List<dynamic> batasanRaw = _meta?['batasan'] as List<dynamic>? ?? [];
    final List<String> batasanList = batasanRaw.map((e) => e.toString()).toList();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FDF9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5EBE5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, size: 16, color: AppTheme.primaryDark),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Batasan Metodologi & Transparansi Kalkulasi',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: AppTheme.textDark),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Rekomendasi dihitung otomatis berbasis metode tabular Sewall Wright dari catatan silsilah lokal. '
                      'Estimasi berupa probabilitas matematis, bukan hasil uji genetik molekuler laboratorium.',
                      style: TextStyle(fontSize: 10, color: AppTheme.textGrey, height: 1.4),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (batasanList.isNotEmpty) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Divider(color: Color(0xFFE8F1E8)),
            ),
            ...batasanList.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('• ', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryDark)),
                    Expanded(
                      child: Text(
                        item,
                        style: const TextStyle(fontSize: 10, color: AppTheme.textDark, height: 1.35),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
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
          Icon(Icons.error_outline, size: 40, color: Colors.red.shade700),
          const SizedBox(height: 12),
          Text(
            _errorMessage ?? 'Terjadi kesalahan',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: Colors.red.shade900, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryDark,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () => _loadRecommendations(reset: true),
            icon: const Icon(Icons.refresh, size: 16, color: Colors.white),
            label: const Text('Coba Lagi', style: TextStyle(color: Colors.white, fontSize: 12)),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyCard() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5EBE5)),
      ),
      child: Column(
        children: [
          Icon(Icons.search_off, size: 48, color: Colors.grey.shade400),
          const SizedBox(height: 12),
          const Text(
            'Tidak Ada Kandidat yang Cocok',
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.textDark),
          ),
          const SizedBox(height: 6),
          const Text(
            'Tidak ditemukan ternak breeding stock aktif terverifikasi yang memenuhi filter pencarian saat ini.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: AppTheme.textGrey),
          ),
          if (_searchQuery.isNotEmpty || _selectedRiskFilter != 'semua') ...[
            const SizedBox(height: 16),
            TextButton(
              onPressed: () {
                _searchController.clear();
                setState(() {
                  _searchQuery = '';
                  _selectedRiskFilter = 'semua';
                });
              },
              child: const Text('Reset Filter Pencarian', style: TextStyle(color: AppTheme.primaryDark, fontWeight: FontWeight.bold)),
            ),
          ],
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Modal Pemilih Domba Basis dengan Filter Gender & Live Search
// ─────────────────────────────────────────────────────────────
class _SheepPickerModal extends StatefulWidget {
  final int? currentSelectedId;
  final DombaService dombaService;

  const _SheepPickerModal({
    required this.currentSelectedId,
    required this.dombaService,
  });

  @override
  State<_SheepPickerModal> createState() => _SheepPickerModalState();
}

class _SheepPickerModalState extends State<_SheepPickerModal> {
  final TextEditingController _searchCtrl = TextEditingController();
  Timer? _debounceTimer;
  List<DombaModel> _items = [];
  bool _isLoading = false;
  String _genderFilter = 'semua'; // 'semua', 'betina', 'jantan'

  @override
  void initState() {
    super.initState();
    _fetch('');
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSearchChanged(String val) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      _fetch(val.trim());
    });
  }

  Future<void> _fetch(String query) async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    try {
      final res = await widget.dombaService.getDaftarDomba(
        statusVerifikasi: 'terverifikasi',
        jenisKelamin: _genderFilter == 'semua' ? null : _genderFilter,
        search: query.isNotEmpty ? query : null,
        limit: 50,
      );

      if (!mounted) return;
      if (res['success'] == true && res['data'] is List<DombaModel>) {
        setState(() {
          _items = res['data'];
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);

    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: Material(
        color: Colors.white,
        clipBehavior: Clip.antiAlias,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: SizedBox(
          height: media.size.height * 0.78,
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(color: const Color(0xFFD5DBD4), borderRadius: BorderRadius.circular(3)),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 12, 4),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Pilih Domba Basis Analisis',
                        style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppTheme.textDark),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),

              // Search Box
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: _onSearchChanged,
                  decoration: InputDecoration(
                    hintText: 'Cari ID eartag atau nama domba...',
                    prefixIcon: const Icon(Icons.search, color: AppTheme.textGrey),
                    suffixIcon: _isLoading
                        ? const Padding(
                            padding: EdgeInsets.all(12),
                            child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                          )
                        : _searchCtrl.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 18),
                                onPressed: () {
                                  _searchCtrl.clear();
                                  _fetch('');
                                },
                              )
                            : null,
                    contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 12),
                  ),
                ),
              ),

              // Gender Filter Tabs
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: Row(
                  children: [
                    _buildGenderTab('Semua', 'semua'),
                    const SizedBox(width: 8),
                    _buildGenderTab('Betina (Dam)', 'betina'),
                    const SizedBox(width: 8),
                    _buildGenderTab('Jantan (Sire)', 'jantan'),
                  ],
                ),
              ),

              const Divider(height: 1),

              // List of Sheep
              Expanded(
                child: _isLoading && _items.isEmpty
                    ? const Center(child: CircularProgressIndicator(color: AppTheme.primaryDark))
                    : _items.isEmpty
                        ? const Center(
                            child: Text(
                              'Tidak ada domba terverifikasi yang cocok.',
                              style: TextStyle(color: AppTheme.textGrey),
                            ),
                          )
                        : ListView.separated(
                            itemCount: _items.length,
                            separatorBuilder: (_, _) => const Divider(height: 1, indent: 72),
                            itemBuilder: (_, i) {
                              final d = _items[i];
                              final isSelected = d.id == widget.currentSelectedId;
                              final isFemale = d.jenisKelamin.toLowerCase() == 'betina';

                              return ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: isFemale ? const Color(0xFFFFEAEA) : const Color(0xFFE8F1E8),
                                  child: Icon(
                                    isFemale ? Icons.female : Icons.male,
                                    color: isFemale ? Colors.red.shade800 : AppTheme.primaryDark,
                                  ),
                                ),
                                title: Row(
                                  children: [
                                    Text(
                                      d.tagId ?? '#${d.id}',
                                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                                    ),
                                    if (d.nama != null && d.nama != d.tagId) ...[
                                      const SizedBox(width: 6),
                                      Flexible(
                                        child: Text(
                                          '(${d.nama})',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontSize: 13, color: AppTheme.textGrey),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                subtitle: Text(
                                  '${d.ras ?? "Lokal"} • ${d.status} • ${d.kandang ?? "Kandang Umum"}',
                                  style: const TextStyle(fontSize: 11.5, color: AppTheme.textGrey),
                                ),
                                trailing: isSelected
                                    ? const Icon(Icons.check_circle, color: AppTheme.primaryDark)
                                    : const Icon(Icons.chevron_right, color: AppTheme.textGrey),
                                onTap: () => Navigator.pop(context, d),
                              );
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGenderTab(String label, String value) {
    final isSelected = _genderFilter == value;
    return InkWell(
      onTap: () {
        if (_genderFilter != value) {
          setState(() => _genderFilter = value);
          _fetch(_searchCtrl.text.trim());
        }
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryDark : const Color(0xFFF2F6F2),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? Colors.white : AppTheme.textDark,
          ),
        ),
      ),
    );
  }
}
