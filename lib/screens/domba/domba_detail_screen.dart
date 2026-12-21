import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../../theme/app_theme.dart';
import '../../models/domba_model.dart';
import '../../models/performa_model.dart';
import '../../models/pedigree_model.dart';
import '../../models/user_model.dart';
import '../../services/performa_service.dart';
import '../../services/domba_service.dart';
import '../../services/auth_service.dart';
import '../../widgets/pedigree_tree_widget.dart';
import 'edit_domba_sheet.dart';

class DombaDetailScreen extends StatefulWidget {
  final DombaModel? domba;
  const DombaDetailScreen({super.key, this.domba});

  @override
  State<DombaDetailScreen> createState() => _DombaDetailScreenState();
}

class _DombaDetailScreenState extends State<DombaDetailScreen> {
  int _selectedTabIndex = 0;
  final PerformaService _performaService = PerformaService();
  final DombaService _dombaService = DombaService();
  final AuthService _authService = AuthService();
  List<PerformaModel> _riwayatPerforma = [];
  bool _isLoadingPerforma = false;
  String? _errorPerforma;
  UserModel? _currentUser;
  bool _isLoadingUser = true;
  DombaModel? _currentDomba;

  // Pedigree state
  PedigreeResponse? _pedigreeData;
  bool _isLoadingPedigree = false;
  String? _errorPedigree;
  String _pedigreeArah = 'leluhur';
  int _pedigreeKedalaman = 3;

  // Offline sync state
  int _pendingSyncCount = 0;

  @override
  void initState() {
    super.initState();
    _currentDomba = widget.domba;
    _loadUserData();
    _loadPerformaData();
    _loadPedigreeData();
    // Proses antrean offline saat layar dibuka
    _syncOfflinePerforma();
    // Load pending count
    _checkPendingSync();
  }

  Future<void> _syncOfflinePerforma() async {
    try {
      await _performaService.syncOfflineData();
      // Refresh pending count setelah sync
      await _checkPendingSync();
    } catch (e) {
      if (kDebugMode) debugPrint('Error sync offline performa: $e');
    }
  }

  Future<void> _checkPendingSync() async {
    try {
      final count = await _performaService.getPendingSyncCount();
      if (mounted) {
        setState(() => _pendingSyncCount = count);
      }
    } catch (e) {
      if (kDebugMode) debugPrint('Error checking pending sync: $e');
    }
  }

  Future<void> _handleRefresh() async {
    // Trigger sync dan reload data
    await Future.wait([
      _syncOfflinePerforma(),
      _loadPerformaData(),
      _loadPedigreeData(),
    ]);
  }

  Future<void> _loadUserData() async {
    final user = await _authService.getMe();
    if (mounted) {
      setState(() {
        _currentUser = user;
        _isLoadingUser = false;
      });
    }
  }

  bool get _isAdmin => _currentUser?.role.toLowerCase() == 'admin';

  Future<void> _loadPedigreeData() async {
    if (_currentDomba == null) return;
    setState(() {
      _isLoadingPedigree = true;
      _errorPedigree = null;
    });

    final res = await _dombaService.getPedigree(
      _currentDomba!.id,
      arah: _pedigreeArah,
      kedalaman: _pedigreeKedalaman,
    );

    if (mounted) {
      if (res['success'] == true) {
        setState(() {
          _pedigreeData = res['data'] as PedigreeResponse;
          _isLoadingPedigree = false;
        });
      } else {
        setState(() {
          _errorPedigree = res['message'];
          _isLoadingPedigree = false;
        });
      }
    }
  }

  Future<void> _loadPerformaData() async {
    if (_currentDomba == null) return;
    setState(() {
      _isLoadingPerforma = true;
      _errorPerforma = null;
    });

    final res = await _performaService.getRiwayatPerforma(_currentDomba!.id);
    if (mounted) {
      if (res['success'] == true) {
        setState(() {
          _riwayatPerforma = res['data'] as List<PerformaModel>;
          _isLoadingPerforma = false;
        });
      } else {
        setState(() {
          _errorPerforma = res['message'];
          _isLoadingPerforma = false;
        });
      }
    }
  }

  String _formatAge(String? birthDateStr) {
    if (birthDateStr == null || birthDateStr.isEmpty) return '-';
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
      return '-';
    }
  }

  Future<void> _handlePedigreeNodeTap(int dombaId) async {
    // Fetch domba data by ID
    final res = await _dombaService.getDetailDomba(dombaId);

    if (res['success'] == true && mounted) {
      final dombaData = res['data'] as DombaModel;

      // Navigate to new DombaDetailScreen with the selected domba
      // Set initialTabIndex to 0 (Biodata tab) - which is the default
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => DombaDetailScreen(domba: dombaData),
        ),
      );

      // Refresh data when coming back
      _loadPedigreeData();
      _loadPerformaData();
    } else if (mounted) {
      // Show error snackbar if failed to fetch domba
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal memuat data domba: ${res['message'] ?? 'Unknown error'}',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = _currentDomba?.nama ?? 'Tanpa Nama';
    final tagId = _currentDomba?.tagId ?? 'PENDING';
    final gender = _currentDomba?.jenisKelamin ?? 'Jantan';
    final ras = _currentDomba?.ras ?? 'Lokal';
    final isFemale = gender.toLowerCase() == 'betina';
    final statusVerifikasi = _currentDomba?.statusVerifikasi ?? 'pending';
    final isVerified = statusVerifikasi.toLowerCase() == 'terverifikasi';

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
              'SMART BREEDING DOMBA',
              style: TextStyle(
                color: AppTheme.primaryDark,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Detail & Tracking Domba',
              style: TextStyle(
                color: AppTheme.textDark,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          // Sync indicator & manual sync button
          if (_pendingSyncCount > 0)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade100,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.orange.shade300),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.cloud_upload,
                        size: 14,
                        color: Colors.orange.shade700,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$_pendingSyncCount pending',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.refresh, color: AppTheme.textDark),
            tooltip: 'Muat ulang data',
            onPressed: () {
              _loadPerformaData();
              _loadPedigreeData();
              _checkPendingSync();
            },
          ),
          if (_isAdmin && !_isLoadingUser) ...[
            IconButton(
              icon: const Icon(Icons.edit_outlined, color: AppTheme.textDark),
              tooltip: 'Edit Data Domba',
              onPressed: _showEditDombaSheet,
            ),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert, color: AppTheme.textDark),
              tooltip: 'Opsi Admin',
              onSelected: (value) {
                if (value == 'edit_domba') {
                  _showEditDombaSheet();
                } else if (value == 'deactivate') {
                  _showDeactivateDialog();
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'edit_domba',
                  child: Row(
                    children: [
                      Icon(
                        Icons.edit_outlined,
                        size: 20,
                        color: AppTheme.primaryDark,
                      ),
                      SizedBox(width: 12),
                      Text('Edit Data Domba'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'deactivate',
                  child: Row(
                    children: [
                      Icon(Icons.block, size: 20, color: Colors.red),
                      SizedBox(width: 12),
                      Text(
                        'Nonaktifkan Domba',
                        style: TextStyle(color: Colors.red),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _handleRefresh,
        color: AppTheme.primaryDark,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Badge
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.tagGreen,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.badge_outlined,
                      size: 20,
                      color: AppTheme.primaryDark,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'REGISTRY TERNAK DATABASE',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.primaryDark,
                        ),
                      ),
                      Text(
                        'Individu $gender Dewasa ($ras)',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppTheme.textGrey,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Header Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F1E8),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Stack(
                          children: [
                            CircleAvatar(
                              radius: 32,
                              backgroundColor: AppTheme.tagGreen.withValues(
                                alpha: 0.4,
                              ),
                              child: const Icon(
                                Icons.pets,
                                size: 32,
                                color: AppTheme.primaryDark,
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: const BoxDecoration(
                                  color: AppTheme.primaryDark,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  isFemale ? Icons.female : Icons.male,
                                  size: 12,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Flexible(
                                    child: Text(
                                      name,
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                        fontFamily: 'Georgia',
                                        color: AppTheme.textDark,
                                      ),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppTheme.tagGreen,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      ras,
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.primaryDark,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '$tagId • $gender • Kandang: ${_currentDomba?.kandang ?? "-"}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppTheme.textDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: isVerified
                                ? AppTheme.tagGreen
                                : AppTheme.tagRed,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.circle,
                                size: 8,
                                color: isVerified
                                    ? AppTheme.primaryDark
                                    : Colors.red.shade900,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                isVerified
                                    ? 'Terverifikasi'
                                    : 'Pending Verifikasi',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: isVerified
                                      ? AppTheme.primaryDark
                                      : Colors.red.shade900,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.8),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            _currentDomba?.status
                                    .replaceAll('_', ' ')
                                    .toUpperCase() ??
                                'AKTIF',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Tabs
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F1E8),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    _buildTab('Biodata', 0),
                    _buildTab('Pedigree', 1),
                    _buildTab('Tracking Bobot (${_riwayatPerforma.length})', 2),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Tab Content
              if (_selectedTabIndex == 0) _buildBiodataTab(),
              if (_selectedTabIndex == 1) _buildPedigreeTab(),
              if (_selectedTabIndex == 2) _buildPerformaTab(),

              const SizedBox(height: 24),

              // Action Buttons
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => _showTambahPerformaModal(context),
                  icon: const Icon(Icons.add_circle_outline),
                  label: const Text(
                    'Input Data Tracking / Timbangan Baru',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),

              // Pull to refresh hint
              const SizedBox(height: 32),
              Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.swipe_down,
                      size: 16,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Tarik ke bawah untuk menyinkronkan data',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade500,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTab(String title, int index) {
    final isSelected = _selectedTabIndex == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedTabIndex = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 4,
                    ),
                  ]
                : null,
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected ? AppTheme.textDark : AppTheme.textGrey,
              fontSize: 11,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBiodataTab() {
    final ageStr = _formatAge(_currentDomba?.tanggalLahir);
    final lahirStr = _currentDomba?.tanggalLahir != null
        ? '${_currentDomba!.tanggalLahir} ($ageStr)'
        : '-';
    final latestBeratEntry = _riwayatPerforma
        .where((p) => p.berat != null)
        .firstOrNull;
    final latestWeight = latestBeratEntry != null
        ? '${latestBeratEntry.berat} kg'
        : '-';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Row(
              children: [
                Icon(Icons.info_outline, size: 20),
                SizedBox(width: 8),
                Text(
                  'Informasi Dasar',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            if (_isAdmin)
              TextButton.icon(
                onPressed: _showEditDombaSheet,
                icon: const Icon(Icons.edit_outlined, size: 16),
                label: const Text(
                  'Edit Data',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: AppTheme.primaryDark,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                ),
              )
            else
              Text(
                'DB ID: #${_currentDomba?.id ?? "-"}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textGrey,
                  fontWeight: FontWeight.bold,
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        _buildInfoRow('Tanggal Lahir', lahirStr),
        const Divider(color: AppTheme.tagGrey),
        _buildInfoRow('Ras Ternak', _currentDomba?.ras ?? '-'),
        const Divider(color: AppTheme.tagGrey),
        _buildInfoRow(
          'Lokasi Kandang',
          _currentDomba?.kandang ?? 'Belum ditentukan',
        ),
        const Divider(color: AppTheme.tagGrey),
        _buildInfoRow(
          'Pejantan (Sire ID)',
          _currentDomba?.sireId != null
              ? 'Sire #${_currentDomba!.sireId}'
              : (_currentDomba?.isFoundationStock == true
                    ? 'Foundation Stock'
                    : 'Belum tercatat'),
        ),
        const Divider(color: AppTheme.tagGrey),
        _buildInfoRow(
          'Indukan (Dam ID)',
          _currentDomba?.damId != null
              ? 'Dam #${_currentDomba!.damId}'
              : (_currentDomba?.isFoundationStock == true
                    ? 'Foundation Stock'
                    : 'Belum tercatat'),
        ),

        const SizedBox(height: 32),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(Icons.show_chart, size: 20),
                SizedBox(width: 8),
                Text(
                  'Ringkasan Tracking',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            _buildPerformaCard(
              latestWeight,
              'Bobot Terakhir',
              Icons.scale_outlined,
            ),
            const SizedBox(width: 12),
            _buildPerformaCard(
              '${_riwayatPerforma.length}x',
              'Total Timbang',
              Icons.assignment_outlined,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppTheme.textGrey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildPerformaCard(String value, String label, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE5EBE5)),
        ),
        child: Column(
          children: [
            Icon(icon, size: 20, color: AppTheme.primaryDark),
            const SizedBox(height: 12),
            Text(
              value,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(fontSize: 10, color: AppTheme.textGrey),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPedigreeTab() {
    if (_isLoadingPedigree) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_errorPedigree != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 48),
              const SizedBox(height: 8),
              Text('Gagal memuat data pedigree: $_errorPedigree'),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _loadPedigreeData,
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (_pedigreeData == null) {
      return Container(
        padding: const EdgeInsets.all(24),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Column(
          children: [
            Icon(Icons.account_tree, size: 48, color: AppTheme.textGrey),
            SizedBox(height: 12),
            Text(
              'Data pedigree tidak tersedia.',
              style: TextStyle(color: AppTheme.textGrey),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Silsilah (Pedigree)',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            PopupMenuButton<String>(
              icon: const Icon(Icons.tune, size: 20),
              tooltip: 'Atur tampilan pedigree',
              onSelected: (value) {
                if (value.startsWith('arah_')) {
                  setState(() {
                    _pedigreeArah = value.replaceFirst('arah_', '');
                  });
                  _loadPedigreeData();
                } else if (value.startsWith('depth_')) {
                  setState(() {
                    _pedigreeKedalaman = int.parse(
                      value.replaceFirst('depth_', ''),
                    );
                  });
                  _loadPedigreeData();
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  enabled: false,
                  child: Text(
                    'Arah Pedigree:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ),
                PopupMenuItem(
                  value: 'arah_leluhur',
                  child: Row(
                    children: [
                      Icon(
                        _pedigreeArah == 'leluhur' ? Icons.check : null,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      const Text('Leluhur (Ancestors)'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'arah_keturunan',
                  child: Row(
                    children: [
                      Icon(
                        _pedigreeArah == 'keturunan' ? Icons.check : null,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      const Text('Keturunan (Descendants)'),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                const PopupMenuItem(
                  enabled: false,
                  child: Text(
                    'Kedalaman:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ),
                ...List.generate(6, (i) => i + 1).map(
                  (depth) => PopupMenuItem(
                    value: 'depth_$depth',
                    child: Row(
                      children: [
                        Icon(
                          _pedigreeKedalaman == depth ? Icons.check : null,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Text('$depth Generasi'),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFE8F1E8),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '${_pedigreeData!.arah == "leluhur" ? "Leluhur" : "Keturunan"} • ${_pedigreeData!.kedalaman} gen • ${_pedigreeData!.jumlahSimpul} simpul${_pedigreeData!.terpotong ? " (terpotong)" : ""}',
            style: const TextStyle(fontSize: 11, color: AppTheme.textDark),
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE5EBE5)),
          ),
          child: PedigreeTreeWidget(
            pedigreeData: _pedigreeData!,
            arah: _pedigreeArah,
            onNodeTap: _handlePedigreeNodeTap,
          ),
        ),
      ],
    );
  }

  Widget _buildPerformaTab() {
    if (_isLoadingPerforma) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(32.0),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_errorPerforma != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              const Icon(Icons.error_outline, color: Colors.red),
              const SizedBox(height: 8),
              Text('Gagal memuat tracking data: $_errorPerforma'),
              TextButton(
                onPressed: _loadPerformaData,
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (_riwayatPerforma.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(24),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Column(
          children: [
            Icon(Icons.scale, size: 48, color: AppTheme.textGrey),
            SizedBox(height: 12),
            Text(
              'Belum ada riwayat timbangan di database untuk domba ini.',
              style: TextStyle(color: AppTheme.textGrey),
            ),
            SizedBox(height: 4),
            Text(
              'Klik tombol di bawah untuk mencatat timbangan pertama.',
              style: TextStyle(fontSize: 12, color: AppTheme.primaryDark),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Histori Tracking Live',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(
              '${_riwayatPerforma.length} Pencatatan',
              style: const TextStyle(fontSize: 12, color: AppTheme.textGrey),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ..._riwayatPerforma.map((p) {
          final titleParts = <String>[
            if (p.berat != null) 'Bobot: ${p.berat} kg',
            if (p.bcsScore != null) 'BCS: ${p.bcsScore}',
          ];
          final title = titleParts.isNotEmpty
              ? titleParts.join(' • ')
              : 'Catatan Kesehatan';
          final subtitle = p.catatanKesehatan?.isNotEmpty == true
              ? p.catatanKesehatan!
              : (p.bcsScore != null
                    ? 'Skor kondisi tubuh ${p.bcsScore}/5'
                    : 'Kondisi normal');
          return _buildHistoriRecord(p.tanggalCatat, title, subtitle);
        }),
      ],
    );
  }

  Widget _buildHistoriRecord(String date, String title, String subtitle) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5EBE5)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textGrey,
                  ),
                ),
              ],
            ),
          ),
          Text(
            date,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppTheme.primaryDark,
            ),
          ),
        ],
      ),
    );
  }

  void _showTambahPerformaModal(BuildContext context) {
    if (_currentDomba == null) return;
    final beratCtrl = TextEditingController();
    final bcsCtrl = TextEditingController();
    final catatanCtrl = TextEditingController();
    DateTime selectedDate = DateTime.now();
    bool isSubmitting = false;

    String isoDate(DateTime d) =>
        '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
            left: 24,
            right: 24,
            top: 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Input Performa: ${_currentDomba!.nama}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Isi minimal salah satu dari Berat Badan, BCS Score, atau Catatan Kesehatan.',
                  style: TextStyle(fontSize: 11.5, color: AppTheme.textGrey),
                ),
                const SizedBox(height: 16),
                InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () async {
                    final now = DateTime.now();
                    final birth = _currentDomba?.tanggalLahir != null
                        ? DateTime.tryParse(_currentDomba!.tanggalLahir!)
                        : null;
                    final firstDate = birth ?? DateTime(2015);
                    final lastDate = now.add(const Duration(days: 1));
                    final initial = selectedDate.isBefore(firstDate)
                        ? firstDate
                        : selectedDate;
                    final picked = await showDatePicker(
                      context: ctx,
                      initialDate: initial.isAfter(lastDate) ? now : initial,
                      firstDate: firstDate,
                      lastDate: lastDate,
                    );
                    if (picked != null) {
                      setModalState(() => selectedDate = picked);
                    }
                  },
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Tanggal Catat *',
                      prefixIcon: Icon(Icons.calendar_today),
                    ),
                    child: Text(isoDate(selectedDate)),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: beratCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Berat Badan (kg)',
                    hintText: 'Contoh: 35.5 (0,5 - 200)',
                    prefixIcon: Icon(Icons.scale),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: bcsCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'BCS Score (1.0 - 5.0)',
                    hintText: 'Contoh: 3.5',
                    prefixIcon: Icon(Icons.grade_outlined),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: catatanCtrl,
                  maxLines: 2,
                  maxLength: 2000,
                  decoration: const InputDecoration(
                    labelText: 'Catatan Kesehatan',
                    hintText: 'Contoh: Sehat, nafsu makan bagus',
                    prefixIcon: Icon(Icons.notes),
                  ),
                ),
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: isSubmitting
                      ? null
                      : () async {
                          final beratText = beratCtrl.text.trim().replaceAll(
                            ',',
                            '.',
                          );
                          final bcsText = bcsCtrl.text.trim().replaceAll(
                            ',',
                            '.',
                          );
                          final catatanText = catatanCtrl.text.trim();

                          if (beratText.isEmpty &&
                              bcsText.isEmpty &&
                              catatanText.isEmpty) {
                            ScaffoldMessenger.of(ctx).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Isi minimal salah satu: Berat Badan, BCS Score, atau Catatan Kesehatan.',
                                ),
                              ),
                            );
                            return;
                          }

                          double? berat;
                          if (beratText.isNotEmpty) {
                            berat = double.tryParse(beratText);
                            if (berat == null || berat < 0.5 || berat > 200) {
                              ScaffoldMessenger.of(ctx).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Berat harus berupa angka antara 0.5 - 200 kg',
                                  ),
                                ),
                              );
                              return;
                            }
                            berat = double.parse(berat.toStringAsFixed(2));
                          }

                          double? bcs;
                          if (bcsText.isNotEmpty) {
                            bcs = double.tryParse(bcsText);
                            if (bcs == null || bcs < 1.0 || bcs > 5.0) {
                              ScaffoldMessenger.of(ctx).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'BCS Score harus antara 1.0 - 5.0',
                                  ),
                                ),
                              );
                              return;
                            }
                            bcs = double.parse(bcs.toStringAsFixed(1));
                          }

                          setModalState(() => isSubmitting = true);

                          const uuid = Uuid();
                          final clientUuid = uuid.v4();

                          final Map<String, dynamic> requestData = {
                            'client_uuid': clientUuid,
                            'domba_id': widget.domba!.id,
                            'tanggal_catat': isoDate(selectedDate),
                            'berat': ?berat,
                            'bcs_score': ?bcs,
                            if (catatanText.isNotEmpty)
                              'catatan_kesehatan': catatanText,
                          };

                          final res = await _performaService.tambahPerforma(
                            requestData,
                          );

                          if (!ctx.mounted) return;
                          Navigator.pop(ctx);

                          if (mounted) {
                            if (res['success'] == true) {
                              final isOffline = res['is_offline'] == true;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Row(
                                    children: [
                                      Container(
                                        width: 4,
                                        height: 20,
                                        decoration: BoxDecoration(
                                          color: isOffline
                                              ? Colors.orange
                                              : Colors.green,
                                          borderRadius: BorderRadius.circular(
                                            2,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          isOffline
                                              ? 'Data performa tersimpan offline dan akan dikirim saat online'
                                              : 'Data performa berhasil tersimpan ke database',
                                          style: const TextStyle(
                                            color: AppTheme.textDark,
                                          ),
                                        ),
                                      ),
                                      Icon(
                                        isOffline
                                            ? Icons.cloud_off
                                            : Icons.check_circle,
                                        size: 20,
                                        color: isOffline
                                            ? Colors.orange
                                            : Colors.green,
                                      ),
                                    ],
                                  ),
                                  backgroundColor: Colors.white,
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  duration: Duration(
                                    seconds: isOffline ? 4 : 2,
                                  ),
                                ),
                              );
                              // Proses antrean offline jika ada & refresh pending count
                              _syncOfflinePerforma();
                              _loadPerformaData();
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Row(
                                    children: [
                                      Container(
                                        width: 4,
                                        height: 20,
                                        decoration: BoxDecoration(
                                          color: Colors.red,
                                          borderRadius: BorderRadius.circular(
                                            2,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          'Gagal menyimpan: ${res['message']}',
                                          style: const TextStyle(
                                            color: AppTheme.textDark,
                                          ),
                                        ),
                                      ),
                                      const Icon(
                                        Icons.error,
                                        size: 20,
                                        color: Colors.red,
                                      ),
                                    ],
                                  ),
                                  backgroundColor: Colors.white,
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              );
                            }
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Simpan ke Database'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showEditDombaSheet() async {
    if (_currentDomba == null) return;

    DombaModel? initialSire;
    DombaModel? initialDam;

    final rootSire = _pedigreeData?.root.sire;
    if (rootSire != null && rootSire.id == _currentDomba!.sireId) {
      initialSire = DombaModel(
        id: rootSire.id,
        tagId: rootSire.tagId,
        nama: rootSire.nama,
        jenisKelamin: rootSire.jenisKelamin,
        tanggalLahir: rootSire.tanggalLahir,
        ras: rootSire.ras,
        status: rootSire.status,
        statusVerifikasi: rootSire.statusVerifikasi,
        isFoundationStock: false,
      );
    }

    final rootDam = _pedigreeData?.root.dam;
    if (rootDam != null && rootDam.id == _currentDomba!.damId) {
      initialDam = DombaModel(
        id: rootDam.id,
        tagId: rootDam.tagId,
        nama: rootDam.nama,
        jenisKelamin: rootDam.jenisKelamin,
        tanggalLahir: rootDam.tanggalLahir,
        ras: rootDam.ras,
        status: rootDam.status,
        statusVerifikasi: rootDam.statusVerifikasi,
        isFoundationStock: false,
      );
    }

    final updated = await EditDombaSheet.show(
      context,
      domba: _currentDomba!,
      initialSire: initialSire,
      initialDam: initialDam,
    );

    if (updated != null && mounted) {
      setState(() {
        _currentDomba = updated;
      });
      _loadPedigreeData();
      _loadPerformaData();
    }
  }

  void _showDeactivateDialog() {
    if (_currentDomba == null) return;

    final alasanCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning, color: Colors.red),
            SizedBox(width: 8),
            Text('Nonaktifkan Domba'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Anda akan menonaktifkan domba:',
              style: TextStyle(fontSize: 12, color: AppTheme.textGrey),
            ),
            const SizedBox(height: 8),
            Text(
              '${_currentDomba!.nama} (${_currentDomba!.tagId})',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red.shade200),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.info_outline, size: 20, color: Colors.red),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Perhatian:',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.red,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 6),
                  Text(
                    '• Data domba tetap tersimpan (tidak dihapus)\n• Untuk menjaga integritas silsilah\n• Aksi ini tercatat di audit log',
                    style: TextStyle(fontSize: 11, color: Colors.red),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: alasanCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Alasan (opsional)',
                hintText: 'Contoh: Dijual, mati, dipindahkan',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () async {
              final navigator = Navigator.of(context);
              final scaffoldMessenger = ScaffoldMessenger.of(context);

              Navigator.pop(ctx);

              // Show confirmation
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Konfirmasi'),
                  content: const Text(
                    'Apakah Anda yakin ingin menonaktifkan domba ini?',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Tidak'),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('Ya, Nonaktifkan'),
                    ),
                  ],
                ),
              );

              if (confirm != true) return;

              // Show loading
              if (mounted) {
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (ctx) =>
                      const Center(child: CircularProgressIndicator()),
                );
              }

              final alasan = alasanCtrl.text.trim();
              final result = await _dombaService.deactivateDomba(
                _currentDomba!.id,
                alasan: alasan.isNotEmpty ? alasan : null,
              );

              if (mounted) {
                navigator.pop(); // Close loading

                if (result['success'] == true) {
                  scaffoldMessenger.showSnackBar(
                    const SnackBar(
                      content: Text('Domba berhasil dinonaktifkan'),
                      backgroundColor: Colors.green,
                    ),
                  );
                  // Pop back to list
                  navigator.pop(true);
                } else {
                  scaffoldMessenger.showSnackBar(
                    SnackBar(
                      content: Text(
                        'Gagal menonaktifkan: ${result['message']}',
                      ),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text('Nonaktifkan'),
          ),
        ],
      ),
    );
  }
}
