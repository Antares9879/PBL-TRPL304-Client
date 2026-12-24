import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/access_control.dart';
import '../../models/domba_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/domba_provider.dart';
import '../../theme/app_theme.dart';
import 'domba_detail_screen.dart';
import 'domba_import_sheet.dart';
import 'tambah_domba_sheet.dart';

class DombaListScreen extends ConsumerStatefulWidget {
  const DombaListScreen({super.key});

  @override
  ConsumerState<DombaListScreen> createState() => _DombaListScreenState();
}

class _DombaListScreenState extends ConsumerState<DombaListScreen> {
  String _selectedFilter = 'Semua';
  String? _selectedStatus;
  String? _selectedStatusVerifikasi;
  String? _selectedRas;
  DateTime? _birthDateStart;
  DateTime? _birthDateEnd;
  String _sortField = 'id';
  String _sortDirection = 'asc';
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    setState(() {});
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      ref.read(dombaListProvider.notifier).setSearch(value);
    });
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      ref.read(dombaListProvider.notifier).fetchMore();
    }
  }

  int get _activeFilterCount {
    var count = 0;
    if (_selectedFilter != 'Semua') count++;
    if (_selectedStatus != null) count++;
    if (_selectedStatusVerifikasi != null) count++;
    if (_selectedRas != null) count++;
    if (_birthDateStart != null || _birthDateEnd != null) count++;
    return count;
  }

  List<DombaModel> _getFilteredDombas(List<DombaModel> dombas) {
    final query = _searchController.text.toLowerCase().trim();
    var filtered = dombas.where((domba) {
      final matchGender =
          _selectedFilter == 'Semua' ||
          domba.jenisKelamin.toLowerCase() == _selectedFilter.toLowerCase();
      final matchStatus =
          _selectedStatus == null ||
          domba.status.toLowerCase() == _selectedStatus;
      final matchVerification =
          _selectedStatusVerifikasi == null ||
          domba.statusVerifikasi.toLowerCase() == _selectedStatusVerifikasi;
      final matchBreed =
          _selectedRas == null ||
          (domba.ras ?? '').toLowerCase() == _selectedRas;
      final matchSearch =
          query.isEmpty ||
          (domba.nama ?? '').toLowerCase().contains(query) ||
          (domba.tagId ?? '').toLowerCase().contains(query);
      return matchGender &&
          matchStatus &&
          matchVerification &&
          matchBreed &&
          matchSearch;
    }).toList();
    filtered = filterDombasByBirthDateRange(
      filtered,
      _birthDateStart,
      _birthDateEnd,
    );
    return sortDombas(filtered, _sortField, _sortDirection);
  }

  void _applyApiFilters() {
    ref
        .read(dombaListProvider.notifier)
        .setFilters(
          jenisKelamin: _selectedFilter == 'Semua'
              ? null
              : _selectedFilter.toLowerCase(),
          status: _selectedStatus,
          statusVerifikasi: _selectedStatusVerifikasi,
          ras: _selectedRas,
        );
  }

  void _resetFilters() {
    setState(() {
      _selectedFilter = 'Semua';
      _selectedStatus = null;
      _selectedStatusVerifikasi = null;
      _selectedRas = null;
      _birthDateStart = null;
      _birthDateEnd = null;
    });
    _applyApiFilters();
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  String _formatAge(String? birthDateStr) {
    if (birthDateStr == null || birthDateStr.isEmpty) return 'Umur -';
    try {
      final birthDate = DateTime.parse(birthDateStr);
      final now = DateTime.now();
      int months =
          (now.year - birthDate.year) * 12 + now.month - birthDate.month;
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

  @override
  Widget build(BuildContext context) {
    final dombaState = ref.watch(dombaListProvider);
    final userRole = ref.watch(authProvider).user?.role;
    final canImport = AccessControl.canImportDomba(userRole);

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Data domba',
                        style: TextStyle(
                          fontFamily: 'Georgia',
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textDark,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Muat ulang data',
                        icon: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.05),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.refresh,
                            color: AppTheme.textDark,
                          ),
                        ),
                        onPressed: () {
                          ref.read(dombaListProvider.notifier).fetchInitial();
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Kelola biodata, status, dan tautan silsilah seluruh populasi langsung dari database.',
                    style: TextStyle(fontSize: 12, color: AppTheme.textGrey),
                  ),
                  const SizedBox(height: 16),

                  // Search Bar
                  TextField(
                    controller: _searchController,
                    onChanged: _onSearchChanged,
                    decoration: InputDecoration(
                      hintText: 'Cari ID atau nama domba',
                      prefixIcon: const Icon(
                        Icons.search,
                        color: AppTheme.textGrey,
                      ),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                _onSearchChanged('');
                              },
                            )
                          : const Icon(Icons.tune, color: AppTheme.textGrey),
                      contentPadding: const EdgeInsets.symmetric(vertical: 0),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Filter & Sort
                  Row(
                    children: [
                      Expanded(child: _buildFilterButton()),
                      const SizedBox(width: 8),
                      _buildSortButton(),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Actions & Count
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      dombaState.when(
                        data: (list) {
                          final filtered = _getFilteredDombas(list);
                          return Text(
                            '${filtered.length} domba dari database',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.textGrey,
                            ),
                          );
                        },
                        loading: () => const Text(
                          'Memuat data domba...',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.textGrey,
                          ),
                        ),
                        error: (_, _) => const Text(
                          '0 domba',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.textGrey,
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          if (canImport) ...[
                            GestureDetector(
                              onTap: () => _showImportModal(context),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: AppTheme.primaryDark.withValues(
                                      alpha: 0.1,
                                    ),
                                  ),
                                ),
                                child: const Row(
                                  children: [
                                    Icon(
                                      Icons.download_outlined,
                                      size: 16,
                                      color: AppTheme.textDark,
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      'Import\nData',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                          GestureDetector(
                            onTap: () => _showTambahModal(context),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryDark,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Row(
                                children: [
                                  Icon(
                                    Icons.add,
                                    size: 16,
                                    color: Colors.white,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'Tambah\ndomba',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // List
            Expanded(
              child: dombaState.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, stack) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.cloud_off,
                          size: 48,
                          color: Colors.grey,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Gagal memuat data database:\n$err',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.red),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () => ref
                              .read(dombaListProvider.notifier)
                              .fetchInitial(),
                          icon: const Icon(Icons.refresh),
                          label: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                ),
                data: (dombas) {
                  final filtered = _getFilteredDombas(dombas);

                  if (filtered.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.search_off,
                            size: 48,
                            color: AppTheme.textGrey,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            dombas.isEmpty ? 'Database domba masih kosong.' : 'Tidak ada domba yang cocok dengan pencarian.',
                            style: const TextStyle(color: AppTheme.textGrey),
                          ),
                        ],
                      ),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () async =>
                        ref.read(dombaListProvider.notifier).fetchInitial(),
                    child: ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final d = filtered[index];
                        final List<String> tags = [];
                        if (d.status.isNotEmpty) {
                          tags.add(d.status.replaceAll('_', ' '));
                        }
                        if (d.statusVerifikasi.isNotEmpty) {
                          tags.add(d.statusVerifikasi);
                        }
                        if (d.ras != null && d.ras!.isNotEmpty) {
                          tags.add(d.ras!);
                        }

                        return _buildDombaCard(d, tags);
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterButton() {
    final activeCount = _activeFilterCount;
    return GestureDetector(
      onTap: _showFilterSheet,
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: activeCount > 0
                ? AppTheme.primaryDark
                : const Color(0xFFDCE6DC),
          ),
        ),
        child: Row(
          children: [
            const Icon(Icons.tune, size: 17, color: AppTheme.primaryDark),
            const SizedBox(width: 7),
            const Text(
              'Filter',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: AppTheme.textDark,
              ),
            ),
            if (activeCount > 0) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: AppTheme.tagGreen,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$activeCount aktif',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryDark,
                  ),
                ),
              ),
              const SizedBox(width: 2),
              GestureDetector(
                onTap: _resetFilters,
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(Icons.close, size: 16, color: Color(0xFFBA281C)),
                ),
              ),
            ],
            const Spacer(),
            const Icon(
              Icons.chevron_right,
              size: 18,
              color: AppTheme.primaryDark,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSortButton() {
    final sortLabel = _sortField == 'id'
        ? 'ID'
        : _sortField == 'tanggal_lahir'
        ? 'Tanggal lahir'
        : 'Terbaru';
    return GestureDetector(
      onTap: _showSortSheet,
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: AppTheme.primaryDark,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _sortDirection == 'asc'
                  ? Icons.arrow_upward
                  : Icons.arrow_downward,
              size: 16,
              color: Colors.white,
            ),
            const SizedBox(width: 5),
            Text(
              '$sortLabel ${_sortDirection.toUpperCase()}',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDombaCard(DombaModel domba, List<String> tags) {
    final ageStr = _formatAge(domba.tanggalLahir);
    final isFemale = domba.jenisKelamin.toLowerCase() == 'betina';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DombaDetailScreen(domba: domba),
            ),
          );
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          domba.nama ?? 'Domba #${domba.id}',
                          style: const TextStyle(
                            fontFamily: 'Georgia',
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textDark,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.backgroundLight,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          domba.tagId ?? 'PENDING',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textGrey,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        isFemale ? Icons.female : Icons.male,
                        size: 14,
                        color: AppTheme.textGrey,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        domba.jenisKelamin,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textDark,
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: Icon(
                          Icons.circle,
                          size: 4,
                          color: AppTheme.textGrey,
                        ),
                      ),
                      Text(
                        ageStr,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textGrey,
                        ),
                      ),
                      if (domba.kandang != null &&
                          domba.kandang!.isNotEmpty) ...[
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8),
                          child: Icon(
                            Icons.circle,
                            size: 4,
                            color: AppTheme.textGrey,
                          ),
                        ),
                        Flexible(
                          child: Text(
                            domba.kandang!,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppTheme.textGrey,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: tags
                        .map(
                          (t) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: _getTagColor(t),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              t,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: _getTextColor(t),
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppTheme.textGrey),
          ],
        ),
      ),
    );
  }

  Color _getTagColor(String tag) {
    final lower = tag.toLowerCase();
    if (lower.contains('pending') || lower.contains('perlu cek')) {
      return AppTheme.tagRed;
    }
    if (lower.contains('non-aktif') ||
        lower.contains('nonaktif') ||
        lower.contains('riwayat')) {
      return AppTheme.tagGrey;
    }
    return AppTheme.tagGreen;
  }

  Color _getTextColor(String tag) {
    final lower = tag.toLowerCase();
    if (lower.contains('pending') || lower.contains('perlu cek')) {
      return Colors.red.shade900;
    }
    if (lower.contains('non-aktif') ||
        lower.contains('nonaktif') ||
        lower.contains('riwayat')) {
      return AppTheme.textGrey;
    }
    return AppTheme.primaryDark;
  }

  Future<void> _showFilterSheet() async {
    var tempGender = _selectedFilter;
    var tempStatus = _selectedStatus;
    var tempVerification = _selectedStatusVerifikasi;
    var tempRas = _selectedRas;
    var tempStart = _birthDateStart;
    var tempEnd = _birthDateEnd;
    String? localError;

    final applied = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetStateContext, setSheetState) {
            Widget choiceGroup({
              required List<(String label, String? value)> options,
              required String? selected,
              required ValueChanged<String?> onSelected,
            }) {
              return Wrap(
                spacing: 8,
                runSpacing: 6,
                children: options.map((option) {
                  final isSelected = selected == option.$2;
                  return ChoiceChip(
                    label: Text(
                      option.$1,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.w500,
                        color: isSelected
                            ? Colors.white
                            : const Color(0xFF425441),
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: const Color(0xFF233923),
                    backgroundColor: const Color(0xFFF4F8F4),
                    showCheckmark: false,
                    onSelected: (_) => setSheetState(() {
                      onSelected(option.$2);
                      localError = null;
                    }),
                  );
                }).toList(),
              );
            }

            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 16,
                bottom: MediaQuery.of(sheetStateContext).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: const Color(0xFFD5DBD4),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Filter Domba',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textDark,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () =>
                              Navigator.pop(sheetStateContext, false),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Jenis Kelamin',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    choiceGroup(
                      options: const [
                        ('Semua', 'Semua'),
                        ('Jantan', 'Jantan'),
                        ('Betina', 'Betina'),
                      ],
                      selected: tempGender,
                      onSelected: (value) => tempGender = value ?? 'Semua',
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Status',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    choiceGroup(
                      options: const [
                        ('Semua', null),
                        ('Aktif', 'aktif'),
                        ('Non-aktif', 'non-aktif'),
                        ('Riwayat', 'riwayat'),
                      ],
                      selected: tempStatus,
                      onSelected: (value) => tempStatus = value,
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Status Verifikasi',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    choiceGroup(
                      options: const [
                        ('Semua', null),
                        ('Terverifikasi', 'terverifikasi'),
                        ('Pending', 'pending'),
                        ('Ditolak', 'ditolak'),
                      ],
                      selected: tempVerification,
                      onSelected: (value) => tempVerification = value,
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Ras',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    choiceGroup(
                      options: const [
                        ('Semua', null),
                        ('Garut', 'garut'),
                        ('Dorper', 'dorper'),
                        ('Texel', 'texel'),
                        ('Cross', 'cross'),
                        ('Lokal', 'lokal'),
                      ],
                      selected: tempRas,
                      onSelected: (value) => tempRas = value,
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Rentang Tanggal Lahir',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final picked = await showDatePicker(
                                context: sheetStateContext,
                                initialDate: tempStart ?? DateTime.now(),
                                firstDate: DateTime(1990),
                                lastDate: DateTime.now(),
                              );
                              if (picked != null) {
                                setSheetState(() {
                                  tempStart = picked;
                                  localError = null;
                                });
                              }
                            },
                            icon: const Icon(Icons.calendar_month, size: 16),
                            label: Text(
                              tempStart == null
                                  ? 'Tanggal mulai'
                                  : _formatDate(tempStart!),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final picked = await showDatePicker(
                                context: sheetStateContext,
                                initialDate: tempEnd ?? DateTime.now(),
                                firstDate: DateTime(1990),
                                lastDate: DateTime.now(),
                              );
                              if (picked != null) {
                                setSheetState(() {
                                  tempEnd = picked;
                                  localError = null;
                                });
                              }
                            },
                            icon: const Icon(Icons.calendar_month, size: 16),
                            label: Text(
                              tempEnd == null
                                  ? 'Tanggal selesai'
                                  : _formatDate(tempEnd!),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (tempStart != null || tempEnd != null)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton(
                          onPressed: () => setSheetState(() {
                            tempStart = null;
                            tempEnd = null;
                          }),
                          child: const Text('Hapus rentang tanggal'),
                        ),
                      ),
                    if (localError != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        localError!,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.red.shade800,
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              setSheetState(() {
                                tempGender = 'Semua';
                                tempStatus = null;
                                tempVerification = null;
                                tempRas = null;
                                tempStart = null;
                                tempEnd = null;
                                localError = null;
                              });
                            },
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text('Reset'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton(
                            onPressed: () {
                              if (tempStart != null &&
                                  tempEnd != null &&
                                  tempStart!.isAfter(tempEnd!)) {
                                setSheetState(() {
                                  localError = 'Tanggal mulai tidak boleh setelah tanggal selesai.';
                                });
                                return;
                              }
                              setState(() {
                                _selectedFilter = tempGender;
                                _selectedStatus = tempStatus;
                                _selectedStatusVerifikasi = tempVerification;
                                _selectedRas = tempRas;
                                _birthDateStart = tempStart;
                                _birthDateEnd = tempEnd;
                              });
                              _applyApiFilters();
                              Navigator.pop(sheetStateContext, true);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryDark,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text('Terapkan Filter'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
    if (applied != true) return;
  }

  Future<void> _showSortSheet() async {
    var tempField = _sortField;
    var tempDirection = _sortDirection;

    await showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (sheetStateContext, setSheetState) {
            Widget sortChoice(String label, String value) {
              final selected = tempField == value;
              return ChoiceChip(
                label: Text(
                  label,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                    color: selected ? Colors.white : const Color(0xFF425441),
                  ),
                ),
                selected: selected,
                selectedColor: const Color(0xFF233923),
                backgroundColor: const Color(0xFFF4F8F4),
                showCheckmark: false,
                onSelected: (_) => setSheetState(() => tempField = value),
              );
            }

            Widget directionChoice(String label, String value) {
              final selected = tempDirection == value;
              return ChoiceChip(
                label: Text(
                  label,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                    color: selected ? Colors.white : const Color(0xFF425441),
                  ),
                ),
                selected: selected,
                selectedColor: const Color(0xFF233923),
                backgroundColor: const Color(0xFFF4F8F4),
                showCheckmark: false,
                onSelected: (_) => setSheetState(() => tempDirection = value),
              );
            }

            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFD5DBD4),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Urutkan Domba',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Urutkan berdasarkan',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      sortChoice('ID Domba', 'id'),
                      sortChoice('Tanggal Lahir', 'tanggal_lahir'),
                      sortChoice('Terbaru Ditambahkan', 'created_at'),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Arah urutan',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    children: [
                      directionChoice('Ascending', 'asc'),
                      directionChoice('Descending', 'desc'),
                    ],
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _sortField = tempField;
                          _sortDirection = tempDirection;
                        });
                        Navigator.pop(sheetStateContext);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryDark,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text('Terapkan Urutan'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showImportModal(BuildContext context) {
    DombaImportSheet.show(context);
  }

  void _showTambahModal(BuildContext context) {
    TambahDombaSheet.show(context);
  }
}
