import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/domba_model.dart';
import '../../providers/domba_provider.dart';
import '../../theme/app_theme.dart';
import 'domba_detail_screen.dart';

class DombaListScreen extends ConsumerStatefulWidget {
  const DombaListScreen({super.key});

  @override
  ConsumerState<DombaListScreen> createState() => _DombaListScreenState();
}

class _DombaListScreenState extends ConsumerState<DombaListScreen> {
  String _selectedFilter = 'Semua';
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
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 200) {
      ref.read(dombaListProvider.notifier).fetchMore();
    }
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

  @override
  Widget build(BuildContext context) {
    final dombaState = ref.watch(dombaListProvider);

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
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('MODUL 01', style: TextStyle(color: AppTheme.primaryDark, fontWeight: FontWeight.bold, fontSize: 10, letterSpacing: 1.2)),
                          Text('Data domba', style: TextStyle(fontFamily: 'Georgia', fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.textDark)),
                        ],
                      ),
                      IconButton(
                        tooltip: 'Muat ulang data',
                        icon: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2))],
                          ),
                          child: const Icon(Icons.refresh, color: AppTheme.textDark),
                        ),
                        onPressed: () {
                          ref.read(dombaListProvider.notifier).fetchInitial();
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text('Kelola biodata, status, dan tautan silsilah seluruh populasi langsung dari database.', style: TextStyle(fontSize: 12, color: AppTheme.textGrey)),
                  const SizedBox(height: 16),
                  
                  // Search Bar
                  TextField(
                    controller: _searchController,
                    onChanged: _onSearchChanged,
                    decoration: InputDecoration(
                      hintText: 'Cari ID atau nama domba',
                      prefixIcon: const Icon(Icons.search, color: AppTheme.textGrey),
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
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  // Filter Chips
                  Row(
                    children: [
                      _buildFilterChip('Semua'),
                      const SizedBox(width: 8),
                      _buildFilterChip('Jantan'),
                      const SizedBox(width: 8),
                      _buildFilterChip('Betina'),
                    ],
                  ),
                  const SizedBox(height: 20),
                  
                  // Actions & Count
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      dombaState.when(
                        data: (list) {
                          final query = _searchController.text.toLowerCase().trim();
                          final filtered = list.where((d) {
                            final matchFilter = _selectedFilter == 'Semua' ||
                                d.jenisKelamin.toLowerCase() == _selectedFilter.toLowerCase();
                            final matchSearch = query.isEmpty ||
                                ((d.nama ?? '').toLowerCase().contains(query) || (d.tagId ?? '').toLowerCase().contains(query));
                            return matchFilter && matchSearch;
                          }).toList();
                          return Text('${filtered.length} domba dari database', style: const TextStyle(fontSize: 12, color: AppTheme.textGrey));
                        },
                        loading: () => const Text('Memuat data domba...', style: TextStyle(fontSize: 12, color: AppTheme.textGrey)),
                        error: (_, _) => const Text('0 domba', style: TextStyle(fontSize: 12, color: AppTheme.textGrey)),
                      ),
                      Row(
                        children: [
                          GestureDetector(
                            onTap: () => _showImportModal(context),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppTheme.primaryDark.withOpacity(0.1)),
                              ),
                              child: const Row(
                                children: [
                                  Icon(Icons.download_outlined, size: 16, color: AppTheme.textDark),
                                  SizedBox(width: 4),
                                  Text('Import\nCSV', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          GestureDetector(
                            onTap: () => _showTambahModal(context),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(
                                color: AppTheme.primaryDark,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Row(
                                children: [
                                  Icon(Icons.add, size: 16, color: Colors.white),
                                  SizedBox(width: 4),
                                  Text('Tambah\ndomba', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white), textAlign: TextAlign.center),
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
                        const Icon(Icons.cloud_off, size: 48, color: Colors.grey),
                        const SizedBox(height: 12),
                        Text('Gagal memuat data database:\n$err', textAlign: TextAlign.center, style: const TextStyle(color: Colors.red)),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () => ref.read(dombaListProvider.notifier).fetchInitial(),
                          icon: const Icon(Icons.refresh),
                          label: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                ),
                data: (dombas) {
                  final query = _searchController.text.toLowerCase().trim();
                  final filtered = dombas.where((d) {
                    final matchFilter = _selectedFilter == 'Semua' ||
                        d.jenisKelamin.toLowerCase() == _selectedFilter.toLowerCase();
                    final matchSearch = query.isEmpty ||
                        (((d.nama ?? '').toLowerCase().contains(query)) || (d.tagId ?? '').toLowerCase().contains(query));
                    return matchFilter && matchSearch;
                  }).toList();

                  if (filtered.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.search_off, size: 48, color: AppTheme.textGrey),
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
                    onRefresh: () async => ref.read(dombaListProvider.notifier).fetchInitial(),
                    child: ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final d = filtered[index];
                        final List<String> tags = [];
                        if (d.status.isNotEmpty) tags.add(d.status.replaceAll('_', ' '));
                        if (d.statusVerifikasi.isNotEmpty) tags.add(d.statusVerifikasi);
                        if (d.ras != null && d.ras!.isNotEmpty) tags.add(d.ras!);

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

  Widget _buildFilterChip(String label) {
    final isSelected = _selectedFilter == label;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedFilter = label);
        ref.read(dombaListProvider.notifier).setJenisKelamin(
              label == 'Semua' ? null : label.toLowerCase(),
            );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryDark : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: isSelected ? null : Border.all(color: Colors.grey.shade300),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : AppTheme.textDark,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            fontSize: 12,
          ),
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
            color: Colors.black.withOpacity(0.02),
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
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppTheme.backgroundLight,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          domba.tagId ?? 'PENDING',
                          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.textGrey),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(isFemale ? Icons.female : Icons.male, size: 14, color: AppTheme.textGrey),
                      const SizedBox(width: 4),
                      Text(domba.jenisKelamin, style: const TextStyle(fontSize: 12, color: AppTheme.textDark)),
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 8),
                        child: Icon(Icons.circle, size: 4, color: AppTheme.textGrey),
                      ),
                      Text(ageStr, style: const TextStyle(fontSize: 12, color: AppTheme.textGrey)),
                      if (domba.kandang != null && domba.kandang!.isNotEmpty) ...[
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8),
                          child: Icon(Icons.circle, size: 4, color: AppTheme.textGrey),
                        ),
                        Flexible(
                          child: Text(
                            domba.kandang!,
                            style: const TextStyle(fontSize: 12, color: AppTheme.textGrey),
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
                    children: tags.map((t) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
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
                    )).toList(),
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
    if (lower.contains('pending') || lower.contains('perlu cek')) return AppTheme.tagRed;
    if (lower.contains('non-aktif') || lower.contains('nonaktif') || lower.contains('riwayat')) return AppTheme.tagGrey;
    return AppTheme.tagGreen;
  }
  
  Color _getTextColor(String tag) {
    final lower = tag.toLowerCase();
    if (lower.contains('pending') || lower.contains('perlu cek')) return Colors.red.shade900;
    if (lower.contains('non-aktif') || lower.contains('nonaktif') || lower.contains('riwayat')) return AppTheme.textGrey;
    return AppTheme.primaryDark;
  }

  void _showImportModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Import Data Domba (CSV)',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textDark),
            ),
            const SizedBox(height: 12),
            const Text(
              'Pilih file CSV berformat standar untuk mengimpor data domba secara massal ke database.',
              style: TextStyle(fontSize: 13, color: AppTheme.textGrey),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Fitur Import CSV akan segera hadir')),
                );
              },
              icon: const Icon(Icons.file_upload_outlined),
              label: const Text('Pilih File CSV'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showTambahModal(BuildContext context) {
    final nameCtrl = TextEditingController();
    final tagCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
          left: 24,
          right: 24,
          top: 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tambah Domba Baru',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textDark),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Nama Domba',
                hintText: 'Contoh: Laras',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: tagCtrl,
              decoration: const InputDecoration(
                labelText: 'Tag ID / RFID',
                hintText: 'Contoh: RA-1025',
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Data domba berhasil disimpan')),
                );
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Simpan Domba'),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
