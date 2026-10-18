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
  
  // Pedigree state
  PedigreeResponse? _pedigreeData;
  bool _isLoadingPedigree = false;
  String? _errorPedigree;
  String _pedigreeArah = 'leluhur';
  int _pedigreeKedalaman = 3;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _loadPerformaData();
    _loadPedigreeData();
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
    if (widget.domba == null) return;
    setState(() {
      _isLoadingPedigree = true;
      _errorPedigree = null;
    });

    final res = await _dombaService.getPedigree(
      widget.domba!.id,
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
    if (widget.domba == null) return;
    setState(() {
      _isLoadingPerforma = true;
      _errorPerforma = null;
    });

    final res = await _performaService.getRiwayatPerforma(widget.domba!.id);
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
      return '-';
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = widget.domba?.nama ?? 'Tanpa Nama';
    final tagId = widget.domba?.tagId ?? 'PENDING';
    final gender = widget.domba?.jenisKelamin ?? 'Jantan';
    final ras = widget.domba?.ras ?? 'Lokal';
    final isFemale = gender.toLowerCase() == 'betina';
    final statusVerifikasi = widget.domba?.statusVerifikasi ?? 'pending';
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
            Text('SMART BREEDING DOMBA', style: TextStyle(color: AppTheme.primaryDark, fontSize: 10, fontWeight: FontWeight.bold)),
            Text('Detail & Tracking Domba', style: TextStyle(color: AppTheme.textDark, fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppTheme.textDark),
            tooltip: 'Muat ulang data',
            onPressed: () {
              _loadPerformaData();
              _loadPedigreeData();
            },
          ),
          if (_isAdmin && !_isLoadingUser)
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert, color: AppTheme.textDark),
              tooltip: 'Opsi Admin',
              onSelected: (value) {
                if (value == 'change_status') {
                  _showChangeStatusDialog();
                } else if (value == 'deactivate') {
                  _showDeactivateDialog();
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'change_status',
                  child: Row(
                    children: [
                      Icon(Icons.edit, size: 20),
                      SizedBox(width: 12),
                      Text('Ubah Status Domba'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'deactivate',
                  child: Row(
                    children: [
                      Icon(Icons.block, size: 20, color: Colors.red),
                      SizedBox(width: 12),
                      Text('Nonaktifkan Domba', style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ],
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Badge
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: AppTheme.tagGreen, borderRadius: BorderRadius.circular(12)),
                  child: const Icon(Icons.badge_outlined, size: 20, color: AppTheme.primaryDark),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('REGISTRY TERNAK DATABASE', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.primaryDark)),
                    Text(
                      'Individu $gender Dewasa ($ras)',
                      style: const TextStyle(fontSize: 12, color: AppTheme.textGrey),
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
                            backgroundColor: AppTheme.tagGreen.withOpacity(0.4),
                            child: const Icon(Icons.pets, size: 32, color: AppTheme.primaryDark),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(color: AppTheme.primaryDark, shape: BoxShape.circle),
                              child: Icon(isFemale ? Icons.female : Icons.male, size: 12, color: Colors.white),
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
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: Text(
                                    name,
                                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, fontFamily: 'Georgia', color: AppTheme.textDark),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(color: AppTheme.tagGreen, borderRadius: BorderRadius.circular(12)),
                                  child: Text(ras, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.primaryDark)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text('$tagId • $gender • Kandang: ${widget.domba?.kandang ?? "-"}', style: const TextStyle(fontSize: 13, color: AppTheme.textDark)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: isVerified ? AppTheme.tagGreen : AppTheme.tagRed,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.circle, size: 8, color: isVerified ? AppTheme.primaryDark : Colors.red.shade900),
                            const SizedBox(width: 6),
                            Text(
                              isVerified ? 'Terverifikasi' : 'Pending Verifikasi',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: isVerified ? AppTheme.primaryDark : Colors.red.shade900,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(color: Colors.white.withOpacity(0.8), borderRadius: BorderRadius.circular(16)),
                        child: Text(
                          widget.domba?.status.replaceAll('_', ' ').toUpperCase() ?? 'AKTIF',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppTheme.textDark),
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
                label: const Text('Input Data Tracking / Timbangan Baru', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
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
            boxShadow: isSelected ? [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4)] : null,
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
    final ageStr = _formatAge(widget.domba?.tanggalLahir);
    final lahirStr = widget.domba?.tanggalLahir != null ? '${widget.domba!.tanggalLahir} ($ageStr)' : '-';
    final latestWeight = _riwayatPerforma.isNotEmpty ? '${_riwayatPerforma.first.berat} kg' : '-';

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
                Text('Informasi Dasar', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
            Text('DB ID: #${widget.domba?.id ?? "-"}', style: const TextStyle(fontSize: 12, color: AppTheme.textGrey, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 16),
        _buildInfoRow('Tanggal Lahir', lahirStr),
        const Divider(color: AppTheme.tagGrey),
        _buildInfoRow('Ras Ternak', widget.domba?.ras ?? '-'),
        const Divider(color: AppTheme.tagGrey),
        _buildInfoRow('Lokasi Kandang', widget.domba?.kandang ?? 'Belum ditentukan'),
        const Divider(color: AppTheme.tagGrey),
        _buildInfoRow('Pejantan (Sire ID)', widget.domba?.sireId != null ? 'Sire #${widget.domba!.sireId}' : (widget.domba?.isFoundationStock == true ? 'Foundation Stock' : 'Belum tercatat')),
        const Divider(color: AppTheme.tagGrey),
        _buildInfoRow('Indukan (Dam ID)', widget.domba?.damId != null ? 'Dam #${widget.domba!.damId}' : (widget.domba?.isFoundationStock == true ? 'Foundation Stock' : 'Belum tercatat')),
        
        const SizedBox(height: 32),
        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(Icons.show_chart, size: 20),
                SizedBox(width: 8),
                Text('Ringkasan Tracking', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            _buildPerformaCard(latestWeight, 'Bobot Terakhir', Icons.scale_outlined),
            const SizedBox(width: 12),
            _buildPerformaCard('${_riwayatPerforma.length}x', 'Total Timbang', Icons.assignment_outlined),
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
            Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 10, color: AppTheme.textGrey)),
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
            Text('Data pedigree tidak tersedia.', style: TextStyle(color: AppTheme.textGrey)),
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
            const Text('Silsilah (Pedigree)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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
                    _pedigreeKedalaman = int.parse(value.replaceFirst('depth_', ''));
                  });
                  _loadPedigreeData();
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  enabled: false,
                  child: Text('Arah Pedigree:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                ),
                PopupMenuItem(
                  value: 'arah_leluhur',
                  child: Row(
                    children: [
                      Icon(_pedigreeArah == 'leluhur' ? Icons.check : null, size: 16),
                      const SizedBox(width: 8),
                      const Text('Leluhur (Ancestors)'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'arah_keturunan',
                  child: Row(
                    children: [
                      Icon(_pedigreeArah == 'keturunan' ? Icons.check : null, size: 16),
                      const SizedBox(width: 8),
                      const Text('Keturunan (Descendants)'),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                const PopupMenuItem(
                  enabled: false,
                  child: Text('Kedalaman:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                ),
                ...List.generate(6, (i) => i + 1).map((depth) => PopupMenuItem(
                  value: 'depth_$depth',
                  child: Row(
                    children: [
                      Icon(_pedigreeKedalaman == depth ? Icons.check : null, size: 16),
                      const SizedBox(width: 8),
                      Text('$depth Generasi'),
                    ],
                  ),
                )),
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
              TextButton(onPressed: _loadPerformaData, child: const Text('Coba Lagi')),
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
            Text('Belum ada riwayat timbangan di database untuk domba ini.', style: TextStyle(color: AppTheme.textGrey)),
            SizedBox(height: 4),
            Text('Klik tombol di bawah untuk mencatat timbangan pertama.', style: TextStyle(fontSize: 12, color: AppTheme.primaryDark)),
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
            const Text('Histori Tracking Live', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            Text('${_riwayatPerforma.length} Pencatatan', style: const TextStyle(fontSize: 12, color: AppTheme.textGrey)),
          ],
        ),
        const SizedBox(height: 16),
        ..._riwayatPerforma.map((p) => _buildHistoriRecord(
          p.tanggalCatat,
          'Bobot: ${p.berat} kg',
          'BCS: ${p.bcsScore ?? "-"} • ${p.catatanKesehatan ?? "Kondisi normal"}',
        )),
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
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 4),
                Text(subtitle, style: const TextStyle(fontSize: 11, color: AppTheme.textGrey)),
              ],
            ),
          ),
          Text(date, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppTheme.primaryDark)),
        ],
      ),
    );
  }

  void _showTambahPerformaModal(BuildContext context) {
    if (widget.domba == null) return;
    final beratCtrl = TextEditingController();
    final bcsCtrl = TextEditingController();
    final catatanCtrl = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          left: 24,
          right: 24,
          top: 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Input Timbangan: ${widget.domba!.nama}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textDark),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: beratCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Berat Badan (kg) *',
                hintText: 'Contoh: 35.5',
                prefixIcon: Icon(Icons.scale),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: bcsCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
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
              decoration: const InputDecoration(
                labelText: 'Catatan Kesehatan',
                hintText: 'Contoh: Sehat, nafsu makan bagus',
                prefixIcon: Icon(Icons.notes),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () async {
                // Validasi: berat wajib diisi
                final beratText = beratCtrl.text.trim();
                if (beratText.isEmpty) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(content: Text('Berat badan wajib diisi'))
                  );
                  return;
                }

                // Parse dan validasi berat
                final berat = double.tryParse(beratText);
                if (berat == null || berat < 0.5 || berat > 200) {
                  ScaffoldMessenger.of(ctx).showSnackBar(
                    const SnackBar(content: Text('Berat harus berupa angka antara 0.5 - 200 kg'))
                  );
                  return;
                }

                // Parse BCS jika diisi
                double? bcs;
                final bcsText = bcsCtrl.text.trim();
                if (bcsText.isNotEmpty) {
                  bcs = double.tryParse(bcsText);
                  if (bcs == null || bcs < 1.0 || bcs > 5.0) {
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      const SnackBar(content: Text('BCS Score harus antara 1.0 - 5.0'))
                    );
                    return;
                  }
                }

                Navigator.pop(ctx);

                // Generate UUID untuk idempotency
                const uuid = Uuid();
                final clientUuid = uuid.v4();

                final nowStr = DateTime.now().toIso8601String().substring(0, 10);
                
                // Build request data
                final Map<String, dynamic> requestData = {
                  'client_uuid': clientUuid,
                  'domba_id': widget.domba!.id,
                  'tanggal_catat': nowStr,
                  'berat': berat,
                };

                if (bcs != null) requestData['bcs_score'] = bcs;
                
                final catatanText = catatanCtrl.text.trim();
                if (catatanText.isNotEmpty) requestData['catatan_kesehatan'] = catatanText;

                final res = await _performaService.tambahPerforma(requestData);

                if (mounted) {
                  if (res['success'] == true) {
                    ScaffoldMessenger.of(mounted ? context : ctx).showSnackBar(const SnackBar(content: Text('Data timbangan tersimpan ke database!')));
                    _loadPerformaData();
                  } else {
                    ScaffoldMessenger.of(mounted ? context : ctx).showSnackBar(SnackBar(content: Text('Gagal menyimpan: ${res['message']}')));
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Simpan ke Database'),
            ),
          ],
        ),
      ),
    );
  }

  void _showChangeStatusDialog() {
    if (widget.domba == null) return;

    final currentStatus = widget.domba!.status;
    String? selectedStatus = currentStatus;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Ubah Status Domba'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Domba: ${widget.domba!.nama} (${widget.domba!.tagId})',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              const Text('Pilih Status Baru:', style: TextStyle(fontSize: 12, color: AppTheme.textGrey)),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: selectedStatus,
                decoration: const InputDecoration(
                  labelText: 'Status',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'aktif', child: Text('Aktif')),
                  DropdownMenuItem(value: 'breeding_stock', child: Text('Breeding Stock')),
                  DropdownMenuItem(value: 'non_aktif', child: Text('Non Aktif')),
                ],
                onChanged: (value) {
                  setDialogState(() {
                    selectedStatus = value;
                  });
                },
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange.shade200),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline, size: 20, color: Colors.orange),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Perubahan status akan tercatat di audit log',
                        style: TextStyle(fontSize: 11, color: Colors.orange),
                      ),
                    ),
                  ],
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
              onPressed: selectedStatus == currentStatus
                  ? null
                  : () async {
                      final navigator = Navigator.of(context);
                      final scaffoldMessenger = ScaffoldMessenger.of(context);
                      
                      Navigator.pop(ctx);
                      
                      // Show loading
                      showDialog(
                        context: context,
                        barrierDismissible: false,
                        builder: (ctx) => const Center(child: CircularProgressIndicator()),
                      );

                      final result = await _dombaService.updateDomba(
                        widget.domba!.id,
                        {'status': selectedStatus},
                      );

                      if (mounted) {
                        navigator.pop(); // Close loading
                        
                        if (result['success'] == true) {
                          scaffoldMessenger.showSnackBar(
                            SnackBar(
                              content: Text('Status domba berhasil diubah ke ${selectedStatus?.replaceAll('_', ' ').toUpperCase()}'),
                              backgroundColor: Colors.green,
                            ),
                          );
                          // Pop back to list
                          navigator.pop(true);
                        } else {
                          scaffoldMessenger.showSnackBar(
                            SnackBar(
                              content: Text('Gagal mengubah status: ${result['message']}'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      }
                    },
              child: const Text('Simpan Perubahan'),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeactivateDialog() {
    if (widget.domba == null) return;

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
            Text(
              'Anda akan menonaktifkan domba:',
              style: const TextStyle(fontSize: 12, color: AppTheme.textGrey),
            ),
            const SizedBox(height: 8),
            Text(
              '${widget.domba!.nama} (${widget.domba!.tagId})',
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
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.red),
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
                  content: const Text('Apakah Anda yakin ingin menonaktifkan domba ini?'),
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
                  builder: (ctx) => const Center(child: CircularProgressIndicator()),
                );
              }

              final alasan = alasanCtrl.text.trim();
              final result = await _dombaService.deactivateDomba(
                widget.domba!.id,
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
                      content: Text('Gagal menonaktifkan: ${result['message']}'),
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
