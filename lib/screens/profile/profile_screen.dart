import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/access_control.dart';
import '../../providers/auth_provider.dart';
import '../../services/auth_service.dart';
import '../../services/dashboard_service.dart';
import '../../services/offline_sync_service.dart';
import '../../theme/app_theme.dart';
import '../admin/audit_log_screen.dart';
import '../admin/manajemen_pengguna_screen.dart';
import '../admin/verifikasi_entri_screen.dart';
import '../domba/domba_import_sheet.dart';
import '../perkawinan/riwayat_perkawinan_screen.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final DashboardService _dashboardService = DashboardService();
  bool _offlineSyncEnabled = true;
  bool _isSyncing = false;
  int? _pendingVerifikasi;

  @override
  void initState() {
    super.initState();
    _loadPendingCount();
  }

  Future<void> _loadPendingCount() async {
    final res = await _dashboardService.getSummary();
    if (!mounted) return;
    if (res['success'] == true && res['data'] is DashboardSummary) {
      setState(() {
        _pendingVerifikasi = (res['data'] as DashboardSummary).pendingVerifikasi;
      });
    }
  }

  Future<void> _syncNow() async {
    setState(() => _isSyncing = true);
    await OfflineSyncService().processQueue();
    if (!mounted) return;
    setState(() => _isSyncing = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Sinkronisasi antrean offline selesai diperiksa.'),
        backgroundColor: AppTheme.primaryDark,
      ),
    );
  }

  Future<void> _openChangePasswordSheet() async {
    final changed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _ChangePasswordSheet(),
    );

    if (changed == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password berhasil diubah. Token sesi lain telah dicabut.'),
          backgroundColor: AppTheme.primaryDark,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final user = authState.user;

    final userName = user?.nama ?? 'Pengguna';
    final userEmail = user?.email ?? '-';
    final userRole = user?.role ?? 'peternak';
    final isAdmin = AccessControl.canAccessAdminMenu(userRole);
    final userIdLabel = user != null ? 'USR-${user.id.toString().padLeft(3, '0')}' : '-';
    final kandangLabel = (user?.kandangTugas != null && user!.kandangTugas!.isNotEmpty)
        ? user.kandangTugas!
        : 'Semua Kandang';

    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth > 600;
          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isWide ? 32.0 : 16.0,
              vertical: 12.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Bar: Rahayu Agro Farm + Logo / Avatar
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SizedBox(), // Spacer kiri
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              'Rahayu',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                height: 1.1,
                                color: Color(0xFF1B2C1A),
                              ),
                            ),
                            Text(
                              'Agro',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                height: 1.1,
                                color: Color(0xFF1B2C1A),
                              ),
                            ),
                            Text(
                              'Farm',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                height: 1.1,
                                color: Color(0xFF1B2C1A),
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'SMART\nBREEDING',
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                fontSize: 6.5,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF385036),
                                letterSpacing: 0.8,
                                height: 1.1,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 8),
                        Container(
                          width: 38,
                          height: 38,
                          padding: const EdgeInsets.all(5),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(color: const Color(0xFFDDE6DD)),
                          ),
                          child: Image.asset(
                            'assets/images/app_logo_mark.png',
                            fit: BoxFit.contain,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Title & Status Badge
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: Color(0xFF1B2C1A),
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              'AKUN & AKSES',
                              style: TextStyle(
                                fontSize: 9.5,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF4A5E48),
                                letterSpacing: 1.0,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Profil',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Georgia',
                            color: Color(0xFF1B2C1A),
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEAF3EA),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.cloud_outlined, size: 14, color: Color(0xFF3B563A)),
                          SizedBox(width: 5),
                          Text(
                            'Tersinkronisasi',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF3B563A),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // User Identity Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFE5EDE5)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.02),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Stack(
                            children: [
                              CircleAvatar(
                                radius: 28,
                                backgroundColor: const Color(0xFF223821),
                                child: Text(
                                  userName.isNotEmpty ? userName[0].toUpperCase() : 'A',
                                  style: const TextStyle(
                                    fontSize: 22,
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.check_circle,
                                    size: 14,
                                    color: Color(0xFF4C7B49),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  userName,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF1B2C1A),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  userEmail,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: Color(0xFF6B7A6A),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF233923),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    isAdmin ? 'Admin Pemuliaan' : 'Peternak Lapangan',
                                    style: const TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            tooltip: 'Ganti Password',
                            icon: const Icon(Icons.lock_reset, color: Color(0xFF465645), size: 20),
                            onPressed: _openChangePasswordSheet,
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF2F7F2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.badge_outlined, size: 15, color: Color(0xFF486146)),
                            const SizedBox(width: 6),
                            const Text(
                              'ID: ',
                              style: TextStyle(fontSize: 11, color: Color(0xFF6B7A6A)),
                            ),
                            Text(
                              userIdLabel,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1B2C1A),
                              ),
                            ),
                            const Spacer(),
                            const Text('•', style: TextStyle(color: Color(0xFFA5B4A4))),
                            const Spacer(),
                            const Icon(Icons.cottage_outlined, size: 14, color: Color(0xFF486146)),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                kandangLabel,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1B2C1A),
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Section: Pratinjau Hak Akses
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Pratinjau Hak Akses',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1B2C1A),
                      ),
                    ),
                    Text(
                      'MATRIKS PERAN',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF4A5E48),
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Card 1: Admin Pemuliaan (Peran Aktif)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEAF3EA),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFD4E5D4)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(7),
                            decoration: BoxDecoration(
                              color: const Color(0xFF263C26),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.admin_panel_settings_outlined,
                              color: Colors.white,
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Admin Pemuliaan',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: Color(0xFF1B2C1A),
                                  ),
                                ),
                                Text(
                                  'Otoritas Penuh Sistem',
                                  style: TextStyle(fontSize: 11, color: Color(0xFF60725F)),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: isAdmin ? const Color(0xFFC7E2C6) : const Color(0xFFEFF4EF),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (isAdmin) ...[
                                  const Icon(Icons.circle, size: 6, color: Color(0xFF2E4B2B)),
                                  const SizedBox(width: 4),
                                ],
                                Text(
                                  isAdmin ? 'Peran Aktif Saat Ini' : 'Khusus Admin',
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.bold,
                                    color: isAdmin ? const Color(0xFF2E4B2B) : const Color(0xFF657564),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Kelola data penuh, verifikasi silsilah baru, bulk import XLSX/CSV, dan manajemen tim/pengguna.',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: Color(0xFF556654),
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Row(
                        children: [
                          Icon(Icons.check_circle_outline, size: 14, color: Color(0xFF385237)),
                          SizedBox(width: 4),
                          Text(
                            'Audit Trail & Log',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF2C3E2B),
                            ),
                          ),
                          SizedBox(width: 20),
                          Icon(Icons.check_circle_outline, size: 14, color: Color(0xFF385237)),
                          SizedBox(width: 4),
                          Text(
                            'Approval Silsilah',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF2C3E2B),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                // Card 2: Peternak / Lapangan (Tersedia untuk Staf)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFE5EDE5)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(7),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEFF5EF),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(
                              Icons.agriculture_outlined,
                              color: Color(0xFF6B7A6A),
                              size: 18,
                            ),
                          ),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Peternak / Lapangan',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: Color(0xFF1B2C1A),
                                  ),
                                ),
                                Text(
                                  'Akses Lapangan Terbatas',
                                  style: TextStyle(fontSize: 11, color: Color(0xFF70806F)),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: !isAdmin ? const Color(0xFFC7E2C6) : const Color(0xFFEFF4EF),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              !isAdmin ? 'Peran Aktif\nSaat Ini' : 'Tersedia untuk\nStaf',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: !isAdmin ? FontWeight.bold : FontWeight.normal,
                                color: !isAdmin ? const Color(0xFF2E4B2B) : const Color(0xFF657564),
                                height: 1.15,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Pencatatan performa lapangan, histori append-only, lihat silsilah & rekomendasi kawin.',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: Color(0xFF6B7A6A),
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Section: Menu Pengelolaan Sistem (HANYA UNTUK ADMIN)
                if (isAdmin) ...[
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Menu Pengelolaan Sistem',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1B2C1A),
                        ),
                      ),
                      Text(
                        'TINDAKAN CEPAT',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF4A5E48),
                          letterSpacing: 0.8,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Menu Items Card
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFE5EDE5)),
                    ),
                    child: Column(
                      children: [
                        _buildAdminMenuItem(
                          icon: Icons.assignment_turned_in_outlined,
                          title: 'Verifikasi Entri Pending',
                          badge: _pendingVerifikasi != null ? '$_pendingVerifikasi antrean' : 'Antrean',
                          badgeColor: const Color(0xFFFFECEB),
                          badgeTextColor: const Color(0xFFBA281C),
                          subtitle: 'Tinjau domba baru dari kelahiran & input peternak',
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const VerifikasiEntriScreen()),
                            );
                            _loadPendingCount();
                          },
                          showDivider: true,
                        ),
                        _buildAdminMenuItem(
                          icon: Icons.people_outline,
                          title: 'Manajemen Pengguna',
                          subtitle: 'Atur peran, reset password, dan status tim',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const ManajemenPenggunaScreen()),
                            );
                          },
                          showDivider: true,
                        ),
                        _buildAdminMenuItem(
                          icon: Icons.description_outlined,
                          title: 'Bulk Import Data',
                          badge: 'XLSX/CSV',
                          badgeColor: const Color(0xFFEFF5EF),
                          badgeTextColor: const Color(0xFF4C5E4B),
                          subtitle: 'Unggah XLSX/CSV populasi & pantau status impor',
                          onTap: () {
                            DombaImportSheet.show(context);
                          },
                          showDivider: true,
                        ),
                        _buildAdminMenuItem(
                          icon: Icons.history_edu,
                          title: 'Audit Log Aktivitas',
                          badge: 'Admin',
                          badgeColor: const Color(0xFFE8F1E8),
                          badgeTextColor: const Color(0xFF284826),
                          subtitle: 'Jejak aktivitas create, update, verify, dan deactivate',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const AuditLogScreen()),
                            );
                          },
                          showDivider: true,
                        ),
                        _buildAdminMenuItem(
                          icon: Icons.transit_enterexit,
                          title: 'Riwayat Perkawinan',
                          subtitle: 'Log perkawinan aktif & arsip kelahiran',
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const RiwayatPerkawinanScreen()),
                            );
                          },
                          showDivider: false,
                        ),
                      ],
                  ),
                ),
                  const SizedBox(height: 24),
                ],

                // Section: Preferensi & Sistem
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Preferensi & Sistem',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1B2C1A),
                      ),
                    ),
                    Text(
                      'KONEKTIVITAS',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF4A5E48),
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFE5EDE5)),
                  ),
                  child: Column(
                    children: [
                      InkWell(
                        onTap: _openChangePasswordSheet,
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFEFF5EF),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.lock_outline,
                                  color: Color(0xFF385237),
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Ganti Password Akun',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13.5,
                                        color: Color(0xFF1B2C1A),
                                      ),
                                    ),
                                    SizedBox(height: 2),
                                    Text(
                                      'Ubah kata sandi akun yang sedang aktif',
                                      style: TextStyle(fontSize: 11, color: Color(0xFF70806F)),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.chevron_right, color: Color(0xFF9FB09E), size: 20),
                            ],
                          ),
                        ),
                      ),
                      const Divider(height: 1, color: Color(0xFFEAF1EA)),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEFF5EF),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.sync,
                              color: Color(0xFF385237),
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Mode Offline Sync',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13.5,
                                    color: Color(0xFF1B2C1A),
                                  ),
                                ),
                                SizedBox(height: 2),
                                Text(
                                  'Aktif (Auto-sync saat online)',
                                  style: TextStyle(fontSize: 11, color: Color(0xFF70806F)),
                                ),
                              ],
                            ),
                          ),
                          TextButton(
                            onPressed: _isSyncing ? null : _syncNow,
                            child: Text(
                              _isSyncing ? 'Sync...' : 'Sync',
                              style: const TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryDark,
                              ),
                            ),
                          ),
                          Switch(
                            value: _offlineSyncEnabled,
                            activeThumbColor: Colors.white,
                            activeTrackColor: const Color(0xFF263C26),
                            onChanged: (val) {
                              setState(() => _offlineSyncEnabled = val);
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF2F7F2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.verified_outlined, size: 14, color: Color(0xFF486146)),
                            SizedBox(width: 8),
                            Text(
                              'Versi Aplikasi',
                              style: TextStyle(
                                fontSize: 11,
                                color: Color(0xFF556654),
                              ),
                            ),
                            Spacer(),
                            Text(
                              'v1.2.4-academic-pbl (Build 202503)',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF233923),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Logout Button
                SizedBox(
                  width: double.infinity,
                  child: TextButton.icon(
                    style: TextButton.styleFrom(
                      backgroundColor: const Color(0xFFFBECEC),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () {
                      ref.read(authProvider.notifier).logout();
                    },
                    icon: const Icon(Icons.logout, color: Color(0xFFC7362E), size: 18),
                    label: const Text(
                      'Keluar dari Akun',
                      style: TextStyle(
                        color: Color(0xFFC7362E),
                        fontWeight: FontWeight.bold,
                        fontSize: 13.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Footer note
                const Center(
                  child: Text(
                    'Prototype Akademik • PBL Semester 3 • Rahayu Agro Farm Batam',
                    style: TextStyle(
                      fontSize: 9.5,
                      color: Color(0xFF7D8C7C),
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildAdminMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    String? badge,
    Color? badgeColor,
    Color? badgeTextColor,
    required VoidCallback onTap,
    required bool showDivider,
  }) {
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEFF5EF),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, color: const Color(0xFF355034), size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              title,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13.5,
                                color: Color(0xFF1B2C1A),
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (badge != null) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                              decoration: BoxDecoration(
                                color: badgeColor ?? const Color(0xFFDCEDDC),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                badge,
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.bold,
                                  color: badgeTextColor ?? const Color(0xFF284826),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF70806F),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: Color(0xFF9FB09E), size: 20),
              ],
            ),
          ),
        ),
        if (showDivider)
          const Divider(
            height: 1,
            thickness: 0.8,
            indent: 52,
            endIndent: 14,
            color: Color(0xFFEAF1EA),
          ),
      ],
    );
  }
}

class _ChangePasswordSheet extends StatefulWidget {
  const _ChangePasswordSheet();

  @override
  State<_ChangePasswordSheet> createState() => _ChangePasswordSheetState();
}

class _ChangePasswordSheetState extends State<_ChangePasswordSheet> {
  final _formKey = GlobalKey<FormState>();
  final _authService = AuthService();

  final _oldCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  bool _obscureOld = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _isSubmitting = false;
  String? _serverError;
  Map<String, dynamic>? _fieldErrors;

  @override
  void dispose() {
    _oldCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
      _serverError = null;
      _fieldErrors = null;
    });

    final res = await _authService.changePassword(
      passwordLama: _oldCtrl.text,
      passwordBaru: _newCtrl.text,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (res['success'] == true) {
      Navigator.pop(context, true);
    } else {
      setState(() {
        _serverError = res['message']?.toString() ?? 'Gagal mengubah password.';
        if (res['errors'] is Map) {
          _fieldErrors = Map<String, dynamic>.from(res['errors']);
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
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
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Ganti Password Akun',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textDark,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const Text(
                'Password baru minimal 8 karakter, mengandung huruf & angka, dan berbeda dari password lama.',
                style: TextStyle(fontSize: 12, color: AppTheme.textGrey),
              ),
              const SizedBox(height: 16),
              if (_serverError != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF2F2),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Text(
                    _serverError!,
                    style: TextStyle(fontSize: 12, color: Colors.red.shade900),
                  ),
                ),
                const SizedBox(height: 14),
              ],
              TextFormField(
                controller: _oldCtrl,
                obscureText: _obscureOld,
                decoration: InputDecoration(
                  labelText: 'Password Lama *',
                  prefixIcon: const Icon(Icons.lock_clock_outlined, size: 18),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureOld ? Icons.visibility_off : Icons.visibility,
                      size: 18,
                    ),
                    onPressed: () => setState(() => _obscureOld = !_obscureOld),
                  ),
                  errorText: _fieldErrors?['password_lama'] is List
                      ? (_fieldErrors!['password_lama'] as List).first.toString()
                      : null,
                ),
                validator: (val) {
                  if (val == null || val.isEmpty) {
                    return 'Password lama wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _newCtrl,
                obscureText: _obscureNew,
                decoration: InputDecoration(
                  labelText: 'Password Baru *',
                  prefixIcon: const Icon(Icons.lock_outline, size: 18),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureNew ? Icons.visibility_off : Icons.visibility,
                      size: 18,
                    ),
                    onPressed: () => setState(() => _obscureNew = !_obscureNew),
                  ),
                  errorText: _fieldErrors?['password_baru'] is List
                      ? (_fieldErrors!['password_baru'] as List).first.toString()
                      : null,
                ),
                validator: (val) {
                  final v = val ?? '';
                  if (v.isEmpty) return 'Password baru wajib diisi';
                  if (v.length < 8) return 'Password minimal 8 karakter';
                  if (utf8.encode(v).length > 72) {
                    return 'Password maksimal 72 byte';
                  }
                  if (!RegExp(r'[A-Za-z]').hasMatch(v) ||
                      !RegExp(r'[0-9]').hasMatch(v)) {
                    return 'Password harus mengandung huruf dan angka';
                  }
                  if (v == _oldCtrl.text) {
                    return 'Password baru harus berbeda dari password lama';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _confirmCtrl,
                obscureText: _obscureConfirm,
                decoration: InputDecoration(
                  labelText: 'Konfirmasi Password Baru *',
                  prefixIcon: const Icon(Icons.lock_person_outlined, size: 18),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureConfirm ? Icons.visibility_off : Icons.visibility,
                      size: 18,
                    ),
                    onPressed: () =>
                        setState(() => _obscureConfirm = !_obscureConfirm),
                  ),
                ),
                validator: (val) {
                  if (val != _newCtrl.text) {
                    return 'Konfirmasi password tidak cocok';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF283D27),
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: _isSubmitting ? null : _submit,
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Simpan Password Baru',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
