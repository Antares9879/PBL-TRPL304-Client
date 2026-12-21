import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/domba_model.dart';
import '../../services/domba_service.dart';
import '../../theme/app_theme.dart';
import '../../core/access_control.dart';
import '../../widgets/role_based_widget.dart';

class VerifikasiEntriScreen extends ConsumerStatefulWidget {
  const VerifikasiEntriScreen({super.key});

  @override
  ConsumerState<VerifikasiEntriScreen> createState() =>
      _VerifikasiEntriScreenState();
}

class _VerifikasiEntriScreenState extends ConsumerState<VerifikasiEntriScreen>
    with AccessControlMixin {
  @override
  bool checkAccess(String? userRole) {
    return AccessControl.canVerifyDomba(userRole);
  }

  @override
  String getAccessDeniedMessage() {
    return 'Halaman verifikasi entri hanya dapat diakses oleh Admin.\n\nFitur ini digunakan untuk memverifikasi data domba yang diinput oleh peternak sebelum masuk ke database utama.';
  }

  final DombaService _dombaService = DombaService();

  List<DombaModel> _allPending = [];
  bool _isLoading = true;
  String? _errorMessage;

  String _selectedFilter = 'Semua'; // 'Semua', 'Dari Kelahiran', 'Input Manual'
  String _sortOrder = 'Terlama'; // 'Terlama', 'Terbaru'
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';
  bool _isSearchVisible = false;

  final Set<int> _selectedIds = {};
  bool _isBulkVerifying = false;

  @override
  void initState() {
    super.initState();
    _fetchPendingDomba();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetchPendingDomba() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await _dombaService.getDaftarDomba(
        statusVerifikasi: 'pending',
        limit: 100,
      );

      if (!mounted) return;

      if (result['success'] == true) {
        final list = result['data'] as List<DombaModel>;
        setState(() {
          _allPending = list;
          _isLoading = false;
          // Clear selections that no longer exist
          _selectedIds.removeWhere((id) => !_allPending.any((d) => d.id == id));
        });
      } else {
        setState(() {
          _errorMessage = result['message'] ?? 'Gagal memuat entri pending';
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Terjadi kesalahan: $e';
        _isLoading = false;
      });
    }
  }

  List<DombaModel> get _filteredList {
    return _allPending.where((d) {
      // Filter tab
      if (_selectedFilter == 'Dari Kelahiran') {
        if (d.sumberEntri != 'kelahiran_tercatat') return false;
      } else if (_selectedFilter == 'Input Manual') {
        if (d.sumberEntri == 'kelahiran_tercatat') return false;
      }

      // Search query
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        final matchesId = d.id.toString().contains(q);
        final matchesTag = d.tagId?.toLowerCase().contains(q) ?? false;
        final matchesNama = d.nama?.toLowerCase().contains(q) ?? false;
        final matchesRas = d.ras?.toLowerCase().contains(q) ?? false;
        final matchesKandang = d.kandang?.toLowerCase().contains(q) ?? false;
        if (!matchesId &&
            !matchesTag &&
            !matchesNama &&
            !matchesRas &&
            !matchesKandang) {
          return false;
        }
      }

      return true;
    }).toList()..sort((a, b) {
      if (_sortOrder == 'Terlama') {
        return a.id.compareTo(b.id);
      } else {
        return b.id.compareTo(a.id);
      }
    });
  }

  int get _countKelahiran =>
      _allPending.where((d) => d.sumberEntri == 'kelahiran_tercatat').length;

  int get _countManual =>
      _allPending.where((d) => d.sumberEntri != 'kelahiran_tercatat').length;

  void _toggleSelectAll(List<DombaModel> currentList) {
    setState(() {
      final allFilteredIds = currentList.map((d) => d.id).toSet();
      if (_selectedIds.containsAll(allFilteredIds)) {
        _selectedIds.removeAll(allFilteredIds);
      } else {
        _selectedIds.addAll(allFilteredIds);
      }
    });
  }

  Future<void> _handleBulkVerify() async {
    if (_selectedIds.isEmpty) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFDCEDDC),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.playlist_add_check,
                color: Color(0xFF2C432B),
                size: 24,
              ),
            ),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Verifikasi Massal',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1B2C1A),
                ),
              ),
            ),
          ],
        ),
        content: Text(
          'Anda akan memverifikasi ${_selectedIds.length} domba yang dipilih secara sekaligus.\n\nSistem akan mengesahkan status silsilah secara otomatis. Lanjutkan?',
          style: const TextStyle(
            fontSize: 13,
            color: Color(0xFF4A5E48),
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Batal',
              style: TextStyle(color: Color(0xFF70806F)),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2C432B),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Ya, Verifikasi'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isBulkVerifying = true);

    try {
      final result = await _dombaService.bulkVerifyDomba(_selectedIds.toList());
      if (!mounted) return;

      if (result['success'] == true) {
        final data = result['data'] as Map<String, dynamic>?;
        final List berhasil = data?['berhasil'] ?? [];
        final List gagal = data?['gagal'] ?? [];

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: gagal.isEmpty
                ? const Color(0xFF2C432B)
                : const Color(0xFF8B2500),
            content: Text(
              gagal.isEmpty
                  ? 'Berhasil memverifikasi ${berhasil.length} entri domba!'
                  : '${berhasil.length} domba berhasil diverifikasi, ${gagal.length} gagal.',
            ),
            duration: const Duration(seconds: 4),
          ),
        );

        _selectedIds.clear();
        await _fetchPendingDomba();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFFBA281C),
            content: Text(result['message'] ?? 'Gagal memverifikasi massal'),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFFBA281C),
          content: Text('Terjadi error saat verifikasi massal: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isBulkVerifying = false);
      }
    }
  }

  Future<void> _handleDeactivate(DombaModel item) async {
    final reasonCtrl = TextEditingController(
      text: 'Ditolak saat verifikasi admin',
    );
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFFFFECEC),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.block,
                color: Color(0xFFBA281C),
                size: 22,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Tolak Entri #${item.id}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1B2C1A),
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Entri domba ini akan ditandai non-aktif dan dihapus dari antrean verifikasi.',
              style: TextStyle(
                fontSize: 12.5,
                color: Color(0xFF556654),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: reasonCtrl,
              decoration: InputDecoration(
                labelText: 'Alasan Penolakan',
                labelStyle: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF70806F),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text(
              'Batal',
              style: TextStyle(color: Color(0xFF70806F)),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFBA281C),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text('Tolak Entri'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final res = await _dombaService.deactivateDomba(
        item.id,
        alasan: reasonCtrl.text.trim(),
      );
      if (!mounted) return;

      if (res['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFF2C432B),
            content: Text(
              'Entri domba #${item.id} berhasil ditolak dan dinonaktifkan.',
            ),
          ),
        );
        setState(() {
          _allPending.removeWhere((d) => d.id == item.id);
          _selectedIds.remove(item.id);
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFFBA281C),
            content: Text(res['message'] ?? 'Gagal menolak entri'),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFFBA281C),
          content: Text('Error: $e'),
        ),
      );
    }
  }

  void _openVerificationDialog(DombaModel item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _VerificationSheet(
        domba: item,
        dombaService: _dombaService,
        onVerified: () {
          Navigator.pop(ctx);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: const Color(0xFF2C432B),
              content: Text(
                'Domba #${item.id} berhasil diverifikasi dan aktif di direktori!',
              ),
            ),
          );
          _fetchPendingDomba();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return buildWithAccessControl(() => _buildContent(context));
  }

  Widget _buildContent(BuildContext context) {
    final filtered = _filteredList;
    final totalCount = _allPending.length;
    final kelahiranCount = _countKelahiran;
    final manualCount = _countManual;
    final isAllSelected =
        filtered.isNotEmpty &&
        _selectedIds.containsAll(filtered.map((d) => d.id));

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppTheme.backgroundLight,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1B2C1A)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Verifikasi Entri Pending',
              style: TextStyle(
                color: Color(0xFF1B2C1A),
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Smart Breeding • Rahayu Agro',
              style: TextStyle(color: Color(0xFF70806F), fontSize: 11),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Cari Entri',
            icon: Icon(
              _isSearchVisible ? Icons.search_off : Icons.search,
              color: const Color(0xFF2C3E2B),
            ),
            onPressed: () {
              setState(() {
                _isSearchVisible = !_isSearchVisible;
                if (!_isSearchVisible) {
                  _searchCtrl.clear();
                  _searchQuery = '';
                }
              });
            },
          ),
          IconButton(
            tooltip: 'Segarkan Data',
            icon: const Icon(Icons.refresh, color: Color(0xFF2C3E2B)),
            onPressed: _isLoading ? null : _fetchPendingDomba,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        color: const Color(0xFF2C432B),
        onRefresh: _fetchPendingDomba,
        child: Column(
          children: [
            // Search field banner if active
            if (_isSearchVisible)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                color: const Color(0xFFEFF5EF),
                child: TextField(
                  controller: _searchCtrl,
                  autofocus: true,
                  onChanged: (val) => setState(() => _searchQuery = val.trim()),
                  decoration: InputDecoration(
                    hintText:
                        'Cari berdasarkan ID, Tag, Nama, Ras, atau Kandang...',
                    hintStyle: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF70806F),
                    ),
                    prefixIcon: const Icon(
                      Icons.search,
                      size: 20,
                      color: Color(0xFF2C432B),
                    ),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close, size: 18),
                            onPressed: () {
                              _searchCtrl.clear();
                              setState(() => _searchQuery = '');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 8),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFFD8E7D8)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: const BorderSide(color: Color(0xFFD8E7D8)),
                    ),
                  ),
                ),
              ),

            // Content Area
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 12.0,
                ),
                children: [
                  // Info Box Atas
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF5EF),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE2EDE2)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF253B25),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.shield_outlined,
                                    size: 12,
                                    color: Colors.white,
                                  ),
                                  SizedBox(width: 5),
                                  Text(
                                    'Akses Khusus: Admin Pemuliaan',
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Text(
                              'MOD-01 • KONTRAK API v1',
                              style: TextStyle(
                                fontSize: 9,
                                color: Color(0xFF70806F),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Kewenangan validasi silsilah, persetujuan log kawin, dan alokasi kode Ear Tag resmi peternakan sebelum tercatat permanen di direktori.',
                          style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFF556654),
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 3 Stat Cards
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          'TOTAL ANTREAN',
                          '$totalCount',
                          'Entri Pending',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildStatCard(
                          'DARI KELAHIRAN',
                          '$kelahiranCount',
                          'Log Kawin',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildStatCard(
                          'INPUT MANUAL',
                          '$manualCount',
                          'Perlu Cek',
                          highlight: manualCount > 0,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Action Bar (Select All / Sort)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      InkWell(
                        onTap: filtered.isEmpty
                            ? null
                            : () => _toggleSelectAll(filtered),
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 4,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                isAllSelected
                                    ? Icons.check_box
                                    : Icons.check_box_outline_blank,
                                size: 18,
                                color: isAllSelected
                                    ? const Color(0xFF2C432B)
                                    : const Color(0xFF70806F),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                isAllSelected
                                    ? 'Batalkan Pilih Semua'
                                    : 'Pilih Semua (${_selectedIds.length}/${filtered.length})',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1B2C1A),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      PopupMenuButton<String>(
                        initialValue: _sortOrder,
                        onSelected: (val) => setState(() => _sortOrder = val),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.swap_vert,
                              size: 16,
                              color: Color(0xFF70806F),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Urutkan: $_sortOrder',
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: Color(0xFF70806F),
                              ),
                            ),
                          ],
                        ),
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'Terlama',
                            child: Text('Urutkan: ID Terlama (Asc)'),
                          ),
                          const PopupMenuItem(
                            value: 'Terbaru',
                            child: Text('Urutkan: ID Terbaru (Desc)'),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Filter Chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _buildFilterChip('Semua', '$totalCount'),
                        const SizedBox(width: 8),
                        _buildFilterChip('Dari Kelahiran', '$kelahiranCount'),
                        const SizedBox(width: 8),
                        _buildFilterChip('Input Manual', '$manualCount'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Loading / Error / Empty / List State
                  if (_isLoading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40.0),
                      child: Center(
                        child: Column(
                          children: [
                            CircularProgressIndicator(color: Color(0xFF2C432B)),
                            SizedBox(height: 12),
                            Text(
                              'Memuat antrean verifikasi...',
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFF70806F),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else if (_errorMessage != null)
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF5F5),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFFFCCCC)),
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 36,
                            color: Color(0xFFBA281C),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            _errorMessage!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFFBA281C),
                            ),
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton.icon(
                            onPressed: _fetchPendingDomba,
                            icon: const Icon(Icons.refresh, size: 16),
                            label: const Text('Coba Lagi'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2C432B),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  else if (filtered.isEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: 36,
                        horizontal: 20,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFE5EDE5)),
                      ),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: const BoxDecoration(
                              color: Color(0xFFDCEDDC),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.check_circle_outline,
                              size: 40,
                              color: Color(0xFF2C432B),
                            ),
                          ),
                          const SizedBox(height: 14),
                          const Text(
                            'Semua Entri Terverifikasi',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1B2C1A),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _searchQuery.isNotEmpty
                                ? 'Tidak ditemukan entri yang cocok dengan pencarian "$_searchQuery".'
                                : 'Tidak ada domba baru yang sedang menunggu validasi admin.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF70806F),
                            ),
                          ),
                          const SizedBox(height: 14),
                          OutlinedButton.icon(
                            onPressed: _fetchPendingDomba,
                            icon: const Icon(
                              Icons.refresh,
                              size: 16,
                              color: Color(0xFF2C432B),
                            ),
                            label: const Text(
                              'Segarkan',
                              style: TextStyle(color: Color(0xFF2C432B)),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Color(0xFFCCDACC)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ...filtered.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 14.0),
                        child: _buildPendingCard(item),
                      ),
                    ),

                  const SizedBox(height: 12),

                  // Integrasi Otomatis Banner
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDCEDDC),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.hub_outlined,
                          color: Color(0xFF2E4B2B),
                          size: 22,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Integrasi Otomatis: Semua cempe yang disetujui akan langsung aktif pada Direktori Domba dan siap masuk kalkulasi koefisien inbreeding.',
                            style: TextStyle(
                              fontSize: 11,
                              color: Color(0xFF284826),
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 80), // spacing for floating bulk bar
                ],
              ),
            ),
          ],
        ),
      ),
      // Floating Bottom Bulk Bar when items are selected
      bottomNavigationBar: _selectedIds.isNotEmpty
          ? Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 10,
                    offset: const Offset(0, -3),
                  ),
                ],
              ),
              child: SafeArea(
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF5EF),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${_selectedIds.length} Dipilih',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2C432B),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _isBulkVerifying ? null : _handleBulkVerify,
                        icon: _isBulkVerifying
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.done_all, size: 18),
                        label: Text(
                          _isBulkVerifying
                              ? 'Memverifikasi...'
                              : 'Verifikasi Massal (${_selectedIds.length})',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2C432B),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildStatCard(
    String title,
    String count,
    String subtitle, {
    bool highlight = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: highlight ? const Color(0xFFFFF9F9) : const Color(0xFFEBF3EB),
        borderRadius: BorderRadius.circular(12),
        border: highlight ? Border.all(color: const Color(0xFFFFD4D4)) : null,
      ),
      child: Column(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 8.5,
              fontWeight: FontWeight.bold,
              color: Color(0xFF70806F),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            count,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              fontFamily: 'Georgia',
              color: highlight
                  ? const Color(0xFFBA281C)
                  : const Color(0xFF1B2C1A),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: highlight ? FontWeight.bold : FontWeight.normal,
              color: highlight
                  ? const Color(0xFFBA281C)
                  : const Color(0xFF556654),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String count) {
    final isSelected = _selectedFilter == label;
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = label),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF233923) : const Color(0xFFEFF5EF),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : const Color(0xFF2C3E2B),
                fontSize: 11.5,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.white.withValues(alpha: 0.25)
                    : Colors.black.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                count,
                style: TextStyle(
                  fontSize: 10,
                  color: isSelected ? Colors.white : const Color(0xFF2C3E2B),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPendingCard(DombaModel item) {
    final isKelahiran = item.sumberEntri == 'kelahiran_tercatat';
    final isSelected = _selectedIds.contains(item.id);
    final hasTag = item.tagId != null && item.tagId!.trim().isNotEmpty;

    final displayName = item.nama != null && item.nama!.isNotEmpty
        ? item.nama!
        : (hasTag ? item.tagId! : 'Anak Domba #${item.id}');

    final genderLabel = item.jenisKelamin.toLowerCase() == 'betina'
        ? 'Betina'
        : 'Jantan';
    final rasLabel = item.ras ?? 'Lokal';
    final kandangLabel = item.kandang ?? 'Kandang -';

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected ? const Color(0xFF2C432B) : const Color(0xFFD8E7D8),
          width: isSelected ? 1.8 : 1.0,
        ),
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: const Color(0xFF2C432B).withValues(alpha: 0.06),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Checkbox + Badge Sumber + Tanggal
          Row(
            children: [
              InkWell(
                onTap: () {
                  setState(() {
                    if (isSelected) {
                      _selectedIds.remove(item.id);
                    } else {
                      _selectedIds.add(item.id);
                    }
                  });
                },
                borderRadius: BorderRadius.circular(6),
                child: Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: Icon(
                    isSelected
                        ? Icons.check_box
                        : Icons.check_box_outline_blank,
                    size: 20,
                    color: isSelected
                        ? const Color(0xFF2C432B)
                        : const Color(0xFF8A9A89),
                  ),
                ),
              ),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isKelahiran
                        ? const Color(0xFFDCEDDC)
                        : const Color(0xFFEFF5EF),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isKelahiran ? Icons.eco_outlined : Icons.person_outline,
                        size: 11,
                        color: const Color(0xFF2C432B),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isKelahiran
                            ? 'Kelahiran Tercatat'
                            : 'Input Peternak Manual',
                        style: const TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2C432B),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Text(
                item.tanggalLahir ?? (item.createdAt?.substring(0, 10) ?? '—'),
                style: const TextStyle(fontSize: 10, color: Color(0xFF70806F)),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Title & Gender Badge
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ID #${item.id}',
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: Color(0xFF70806F),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      displayName,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1B2C1A),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 3.5,
                ),
                decoration: BoxDecoration(
                  color: item.jenisKelamin.toLowerCase() == 'betina'
                      ? const Color(0xFFFFECEC)
                      : const Color(0xFFDCEDDC),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      item.jenisKelamin.toLowerCase() == 'betina'
                          ? Icons.female
                          : Icons.male,
                      size: 11,
                      color: item.jenisKelamin.toLowerCase() == 'betina'
                          ? const Color(0xFFBA281C)
                          : const Color(0xFF2C432B),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '$genderLabel • $rasLabel',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: item.jenisKelamin.toLowerCase() == 'betina'
                            ? const Color(0xFFBA281C)
                            : const Color(0xFF2C432B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Box Alokasi Ear Tag ID
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FCF9),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE5EDE5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(
                          Icons.label_outline,
                          size: 13,
                          color: Color(0xFF556654),
                        ),
                        SizedBox(width: 4),
                        Text(
                          'ALOKASI EAR TAG ID',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF4A5E48),
                          ),
                        ),
                      ],
                    ),
                    hasTag
                        ? const Row(
                            children: [
                              Icon(
                                Icons.check_circle,
                                size: 13,
                                color: Color(0xFF2C432B),
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Terisi',
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF2C432B),
                                ),
                              ),
                            ],
                          )
                        : const Row(
                            children: [
                              Icon(
                                Icons.warning_amber_rounded,
                                size: 13,
                                color: Color(0xFFC7362E),
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Belum Terisi',
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFFC7362E),
                                ),
                              ),
                            ],
                          ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 8,
                          horizontal: 12,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(
                            color: hasTag
                                ? const Color(0xFFCCDACC)
                                : const Color(0xFFFFD4D4),
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          hasTag ? item.tagId! : '[Perlu Ditetapkan]',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12.5,
                            color: hasTag
                                ? const Color(0xFF1B2C1A)
                                : const Color(0xFFC7362E),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF5EF),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFFD4E3D4)),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.home_outlined,
                            size: 13,
                            color: Color(0xFF556654),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            kandangLabel,
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2C432B),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Silsilah Box
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF5EF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          isKelahiran ? Icons.lock_outline : Icons.tune,
                          size: 12,
                          color: const Color(0xFF556654),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          isKelahiran
                              ? 'Silsilah Terkunci Otomatis'
                              : (item.isFoundationStock
                                    ? 'Foundation Stock (Ternak Luar)'
                                    : 'Konfirmasi Silsilah Manual'),
                          style: const TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2C3E2B),
                          ),
                        ),
                      ],
                    ),
                    if (isKelahiran)
                      const Text(
                        'Tercatat',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2C432B),
                        ),
                      )
                    else if (item.isFoundationStock)
                      const Text(
                        'Outcross',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF70806F),
                        ),
                      )
                    else
                      const Text(
                        'Perlu Review',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFBA281C),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                RichText(
                  text: TextSpan(
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF1B2C1A),
                    ),
                    children: [
                      const TextSpan(
                        text: 'Sire: ',
                        style: TextStyle(color: Color(0xFF70806F)),
                      ),
                      TextSpan(
                        text: item.sireId != null
                            ? '#${item.sireId}'
                            : (item.isFoundationStock
                                  ? 'None (Outcross)'
                                  : 'Belum diisi'),
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: item.sireId != null
                              ? const Color(0xFF1B2C1A)
                              : const Color(0xFF70806F),
                        ),
                      ),
                      const TextSpan(text: '   ×   '),
                      const TextSpan(
                        text: 'Dam: ',
                        style: TextStyle(color: Color(0xFF70806F)),
                      ),
                      TextSpan(
                        text: item.damId != null
                            ? '#${item.damId}'
                            : (item.isFoundationStock
                                  ? 'None (Outcross)'
                                  : 'Belum diisi'),
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: item.damId != null
                              ? const Color(0xFF1B2C1A)
                              : const Color(0xFF70806F),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isKelahiran
                      ? 'Tetua otomatis diambil dari log perkawinan dan tidak dapat diubah.'
                      : (item.isFoundationStock
                            ? 'Kekerabatan dihitung outcross nol pada pohon silsilah.'
                            : 'Admin dapat melengkapi atau memilih tetua sebelum verifikasi.'),
                  style: const TextStyle(
                    fontSize: 9.5,
                    color: Color(0xFF70806F),
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Action Buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _handleDeactivate(item),
                  icon: const Icon(
                    Icons.close,
                    size: 15,
                    color: Color(0xFFBA281C),
                  ),
                  label: const Text(
                    'Tolak Entri',
                    style: TextStyle(
                      color: Color(0xFFBA281C),
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    side: const BorderSide(color: Color(0xFFFFD4D4)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _openVerificationDialog(item),
                  icon: const Icon(Icons.check, size: 16, color: Colors.white),
                  label: const Text(
                    'Verifikasi Entri',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2C432B),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// -------------------------------------------------------------
// Verification Modal Sheet (Single Domba)
// -------------------------------------------------------------
class _VerificationSheet extends StatefulWidget {
  final DombaModel domba;
  final DombaService dombaService;
  final VoidCallback onVerified;

  const _VerificationSheet({
    required this.domba,
    required this.dombaService,
    required this.onVerified,
  });

  @override
  State<_VerificationSheet> createState() => _VerificationSheetState();
}

class _VerificationSheetState extends State<_VerificationSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _tagIdCtrl;

  bool _isFoundation = false;
  int? _sireId;
  int? _damId;
  String? _sireLabel;
  String? _damLabel;

  bool _isSubmitting = false;
  bool _isGeneratingTag = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final d = widget.domba;
    final defaultTag = (d.tagId != null && d.tagId!.trim().isNotEmpty)
        ? d.tagId!
        : 'RA-${d.id}';
    _tagIdCtrl = TextEditingController(text: defaultTag);

    _isFoundation = d.isFoundationStock;
    _sireId = d.sireId;
    _damId = d.damId;
    if (_sireId != null) _sireLabel = 'Pejantan #$_sireId';
    if (_damId != null) _damLabel = 'Induk #$_damId';
  }

  @override
  void dispose() {
    _tagIdCtrl.dispose();
    super.dispose();
  }

  Future<void> _autoGenerateTag() async {
    setState(() {
      _isGeneratingTag = true;
      _errorMessage = null;
    });

    try {
      final result = await widget.dombaService.getDaftarDomba(limit: 100);
      var nextNumber = 1001;

      if (result['success'] == true && result['data'] is List<DombaModel>) {
        final pattern = RegExp(r'^RA-(\d+)$', caseSensitive: false);
        for (final domba in result['data'] as List<DombaModel>) {
          final match = pattern.firstMatch(domba.tagId?.trim() ?? '');
          if (match != null) {
            final number = int.tryParse(match.group(1)!);
            if (number != null && number >= nextNumber) {
              nextNumber = number + 1;
            }
          }
        }
      }

      var generatedTag = 'RA-${nextNumber.toString().padLeft(4, '0')}';
      final existingTags = <String>{};
      if (result['success'] == true && result['data'] is List<DombaModel>) {
        existingTags.addAll(
          (result['data'] as List<DombaModel>)
              .map((domba) => domba.tagId?.trim().toUpperCase() ?? '')
              .where((tag) => tag.isNotEmpty),
        );
      }

      while (existingTags.contains(generatedTag.toUpperCase())) {
        nextNumber++;
        generatedTag = 'RA-${nextNumber.toString().padLeft(4, '0')}';
      }

      if (!mounted) return;
      setState(() {
        _tagIdCtrl.text = generatedTag;
        _tagIdCtrl.selection = TextSelection.collapsed(
          offset: generatedTag.length,
        );
        _isGeneratingTag = false;
      });
    } catch (_) {
      if (!mounted) return;
      final fallbackTag = 'RA-${widget.domba.id.toString().padLeft(4, '0')}';
      setState(() {
        _tagIdCtrl.text = fallbackTag;
        _tagIdCtrl.selection = TextSelection.collapsed(
          offset: fallbackTag.length,
        );
        _isGeneratingTag = false;
      });
    }
  }

  Future<void> _pickParent(bool isSire) async {
    final result = await showModalBottomSheet<DombaModel?>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _ParentPickerModal(
        isSire: isSire,
        dombaService: widget.dombaService,
        currentId: isSire ? _sireId : _damId,
      ),
    );

    if (result != null) {
      setState(() {
        if (isSire) {
          _sireId = result.id;
          _sireLabel =
              '${result.tagId ?? '#${result.id}'} (${result.nama ?? result.ras ?? 'Domba'})';
        } else {
          _damId = result.id;
          _damLabel =
              '${result.tagId ?? '#${result.id}'} (${result.nama ?? result.ras ?? 'Domba'})';
        }
      });
    }
  }

  Future<void> _submitVerification() async {
    if (!_formKey.currentState!.validate()) return;

    final isKelahiran = widget.domba.sumberEntri == 'kelahiran_tercatat';
    final tagId = _tagIdCtrl.text.trim();

    final payload = <String, dynamic>{'tag_id': tagId};

    if (isKelahiran) {
      if (widget.domba.sireId != null) payload['sire_id'] = widget.domba.sireId;
      if (widget.domba.damId != null) payload['dam_id'] = widget.domba.damId;
      payload['is_foundation_stock'] = false;
    } else {
      payload['is_foundation_stock'] = _isFoundation;
      if (!_isFoundation) {
        if (_sireId != null) payload['sire_id'] = _sireId;
        if (_damId != null) payload['dam_id'] = _damId;
      }
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    try {
      final res = await widget.dombaService.verifyDomba(
        widget.domba.id,
        payload,
      );
      if (!mounted) return;

      if (res['success'] == true) {
        widget.onVerified();
      } else {
        String msg = res['message'] ?? 'Gagal memverifikasi domba';
        if (res['errors'] != null && res['errors'] is Map) {
          final errMap = res['errors'] as Map<String, dynamic>;
          final firstKey = errMap.keys.firstOrNull;
          if (firstKey != null && errMap[firstKey] is List) {
            msg = (errMap[firstKey] as List).first.toString();
          }
        }
        setState(() {
          _errorMessage = msg;
          _isSubmitting = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Terjadi kesalahan sistem: $e';
        _isSubmitting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.domba;
    final isKelahiran = d.sumberEntri == 'kelahiran_tercatat';

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        top: 20,
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Drag Handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD4E3D4),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Title
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Verifikasi Entri #${d.id}',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1B2C1A),
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${d.jenisKelamin.toUpperCase()} • ${d.ras ?? 'Lokal'} • ${d.kandang ?? 'Kandang -'}',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF70806F),
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Color(0xFF70806F)),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              if (_errorMessage != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF2F2),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFFFCCCC)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 18,
                        color: Color(0xFFBA281C),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFFBA281C),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              // Ear Tag Input
              const Text(
                'Alokasi Tag ID Resmi *',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1B2C1A),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _tagIdCtrl,
                      decoration: InputDecoration(
                        hintText: 'Misal: RA-1204',
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        prefixIcon: const Icon(
                          Icons.tag,
                          size: 18,
                          color: Color(0xFF2C432B),
                        ),
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Tag ID wajib diisi untuk verifikasi.';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: _isGeneratingTag ? null : _autoGenerateTag,
                    icon: _isGeneratingTag
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.auto_awesome, size: 14),
                    label: Text(
                      _isGeneratingTag ? 'Mengisi...' : 'Auto-Fill',
                      style: const TextStyle(fontSize: 11.5),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2C432B),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Silsilah Section
              if (isKelahiran) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCEDDC),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.lock,
                        size: 18,
                        color: Color(0xFF2C432B),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Silsilah Dari Perkawinan (Terkunci)',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF2C432B),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'Sire: #${d.sireId ?? '—'}   •   Dam: #${d.damId ?? '—'}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF1B2C1A),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                // Manual input: Sire / Dam / Foundation Stock
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF5EF),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFD8E7D8)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Silsilah Induk/Pejantan',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2C432B),
                            ),
                          ),
                          Row(
                            children: [
                              Checkbox(
                                value: _isFoundation,
                                activeColor: const Color(0xFF2C432B),
                                onChanged: (val) {
                                  setState(() {
                                    _isFoundation = val ?? false;
                                  });
                                },
                              ),
                              const Text(
                                'Foundation Stock',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF1B2C1A),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      if (_isFoundation) ...[
                        const Text(
                          'Ternak didatangkan dari luar tanpa catatan silsilah orang tua. Kekerabatan dihitung outcross nol.',
                          style: TextStyle(
                            fontSize: 10.5,
                            color: Color(0xFF70806F),
                          ),
                        ),
                      ] else ...[
                        const SizedBox(height: 8),
                        _buildParentTile(
                          role: 'Sire (Pejantan)',
                          label:
                              _sireLabel ??
                              (_sireId != null
                                  ? 'Pejantan #$_sireId'
                                  : 'Pilih Pejantan'),
                          icon: Icons.male,
                          onTap: () => _pickParent(true),
                          onClear: _sireId != null
                              ? () => setState(() {
                                  _sireId = null;
                                  _sireLabel = null;
                                })
                              : null,
                        ),
                        const SizedBox(height: 8),
                        _buildParentTile(
                          role: 'Dam (Induk)',
                          label:
                              _damLabel ??
                              (_damId != null
                                  ? 'Induk #$_damId'
                                  : 'Pilih Induk'),
                          icon: Icons.female,
                          onTap: () => _pickParent(false),
                          onClear: _damId != null
                              ? () => setState(() {
                                  _damId = null;
                                  _damLabel = null;
                                })
                              : null,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 22),

              // Submit Button
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isSubmitting
                          ? null
                          : () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        side: const BorderSide(color: Color(0xFFCCDACC)),
                      ),
                      child: const Text(
                        'Batal',
                        style: TextStyle(color: Color(0xFF70806F)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: _isSubmitting ? null : _submitVerification,
                      icon: _isSubmitting
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Icon(Icons.verified, size: 18),
                      label: Text(
                        _isSubmitting ? 'Menyimpan...' : 'Sahkan & Verifikasi',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2C432B),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildParentTile({
    required String role,
    required String label,
    required IconData icon,
    required VoidCallback onTap,
    VoidCallback? onClear,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFCCDACC)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: const Color(0xFF2C432B)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    role,
                    style: const TextStyle(
                      fontSize: 9.5,
                      color: Color(0xFF70806F),
                    ),
                  ),
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1B2C1A),
                    ),
                  ),
                ],
              ),
            ),
            if (onClear != null)
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(
                  Icons.clear,
                  size: 16,
                  color: Color(0xFF70806F),
                ),
                onPressed: onClear,
              )
            else
              const Icon(
                Icons.chevron_right,
                size: 18,
                color: Color(0xFF70806F),
              ),
          ],
        ),
      ),
    );
  }
}

// -------------------------------------------------------------
// Parent Picker Modal (Debounced Search)
// -------------------------------------------------------------
class _ParentPickerModal extends StatefulWidget {
  final bool isSire;
  final DombaService dombaService;
  final int? currentId;

  const _ParentPickerModal({
    required this.isSire,
    required this.dombaService,
    this.currentId,
  });

  @override
  State<_ParentPickerModal> createState() => _ParentPickerModalState();
}

class _ParentPickerModalState extends State<_ParentPickerModal> {
  final TextEditingController _searchCtrl = TextEditingController();
  Timer? _debounceTimer;
  List<DombaModel> _candidates = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchParents('');
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSearchChanged(String val) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 350), () {
      _fetchParents(val.trim());
    });
  }

  Future<void> _fetchParents(String query) async {
    setState(() => _isLoading = true);

    try {
      final res = await widget.dombaService.getDaftarDomba(
        search: query,
        jenisKelamin: widget.isSire ? 'jantan' : 'betina',
        status: 'aktif',
        limit: 30,
      );

      if (!mounted) return;

      if (res['success'] == true) {
        setState(() {
          _candidates = (res['data'] as List<DombaModel>);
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
    final title = widget.isSire ? 'Pilih Pejantan (Sire)' : 'Pilih Induk (Dam)';

    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1B2C1A),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _searchCtrl,
            onChanged: _onSearchChanged,
            decoration: InputDecoration(
              hintText: 'Cari berdasarkan Tag ID atau Nama...',
              prefixIcon: const Icon(Icons.search, size: 20),
              filled: true,
              fillColor: const Color(0xFFEFF5EF),
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFF2C432B)),
                  )
                : _candidates.isEmpty
                ? const Center(
                    child: Text(
                      'Tidak ada data domba aktif yang cocok.',
                      style: TextStyle(fontSize: 12, color: Color(0xFF70806F)),
                    ),
                  )
                : ListView.separated(
                    itemCount: _candidates.length,
                    separatorBuilder: (context, index) =>
                        const Divider(height: 1),
                    itemBuilder: (ctx, i) {
                      final item = _candidates[i];
                      final isCurrent = item.id == widget.currentId;

                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: widget.isSire
                              ? const Color(0xFFDCEDDC)
                              : const Color(0xFFFFECEC),
                          child: Icon(
                            widget.isSire ? Icons.male : Icons.female,
                            color: widget.isSire
                                ? const Color(0xFF2C432B)
                                : const Color(0xFFBA281C),
                            size: 18,
                          ),
                        ),
                        title: Text(
                          item.tagId ?? '#${item.id}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                        subtitle: Text(
                          '${item.nama ?? '—'} • ${item.ras ?? 'Lokal'} • ${item.kandang ?? 'Kandang -'}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF70806F),
                          ),
                        ),
                        trailing: isCurrent
                            ? const Icon(
                                Icons.check_circle,
                                color: Color(0xFF2C432B),
                              )
                            : null,
                        onTap: () => Navigator.pop(context, item),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
