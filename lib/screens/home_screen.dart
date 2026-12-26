import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/access_control.dart';
import '../models/audit_log_model.dart';
import '../providers/auth_provider.dart';
import '../services/audit_log_service.dart';
import '../services/dashboard_service.dart';
import '../theme/app_theme.dart';
import 'admin/audit_log_screen.dart';
import 'admin/verifikasi_entri_screen.dart';
import 'domba/domba_list_screen.dart';
import 'kekerabatan/cek_manual_screen.dart';
import 'kekerabatan/pilih_analisis_screen.dart';
import 'kekerabatan/rekomendasi_gabungan_screen.dart';
import 'kekerabatan/rekomendasi_ranking_screen.dart';
import 'perkawinan/catat_perkawinan_screen.dart';
import 'perkawinan/lapor_kelahiran_screen.dart';
import 'perkawinan/riwayat_perkawinan_screen.dart';
import 'profile/profile_screen.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final DashboardService _dashboardService = DashboardService();
  final AuditLogService _auditLogService = AuditLogService();

  int _currentIndex = 0;
  DashboardSummary? _summary;
  bool _isLoadingSummary = false;
  String? _summaryError;
  DateTime? _lastUpdated;
  List<AuditLogModel> _recentLogs = [];

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    if (!mounted) return;
    setState(() {
      _isLoadingSummary = true;
      _summaryError = null;
    });

    final summaryRes = await _dashboardService.getSummary();
    if (!mounted) return;

    List<AuditLogModel> recentLogs = _recentLogs;
    final role = ref.read(authProvider).user?.role;
    if (AccessControl.canViewAuditLog(role)) {
      final logRes = await _auditLogService.getAuditLogs(limit: 3);
      if (mounted && logRes['success'] == true) {
        recentLogs = logRes['data'] as List<AuditLogModel>? ?? [];
      }
    } else {
      recentLogs = [];
    }

    if (!mounted) return;
    setState(() {
      _isLoadingSummary = false;
      _recentLogs = recentLogs;
      if (summaryRes['success'] == true &&
          summaryRes['data'] is DashboardSummary) {
        _summary = summaryRes['data'] as DashboardSummary;
        _lastUpdated = DateTime.now();
        _summaryError = null;
      } else {
        _summaryError = summaryRes['message']?.toString();
      }
    });
  }

  String _formatCount(int? value) {
    if (value == null) return _isLoadingSummary ? '...' : '-';
    final s = value.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final revIdx = s.length - i;
      if (i > 0 && revIdx % 3 == 0) buf.write('.');
      buf.write(s[i]);
    }
    return buf.toString();
  }

  String _greetingText() {
    final hour = DateTime.now().hour;
    if (hour < 11) return 'Selamat\npagi,';
    if (hour < 15) return 'Selamat\nsiang,';
    if (hour < 18) return 'Selamat\nsore,';
    return 'Selamat\nmalam,';
  }

  String _lastUpdatedLabel() {
    if (_lastUpdated == null) {
      return _isLoadingSummary ? 'Memuat...' : 'Tarik untuk segarkan';
    }
    final h = _lastUpdated!.hour.toString().padLeft(2, '0');
    final m = _lastUpdated!.minute.toString().padLeft(2, '0');
    return 'Update: $h:$m WIB';
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;

    final List<Widget> pages = [
      _buildDashboard(context, user?.nama, user?.role),
      const DombaListScreen(),
      _buildBreedingTab(context),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        selectedItemColor: const Color(0xFF2C3E2B),
        unselectedItemColor: const Color(0xFF8A9A89),
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 11,
        ),
        unselectedLabelStyle: const TextStyle(fontSize: 11),
        elevation: 8,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.yard_outlined),
            activeIcon: Icon(Icons.yard),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.pets_outlined),
            activeIcon: Icon(Icons.pets),
            label: 'Domba',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_tree_outlined),
            activeIcon: Icon(Icons.account_tree),
            label: 'Breeding',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.badge_outlined),
            activeIcon: Icon(Icons.badge),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  Widget _buildDashboard(BuildContext context, String? nama, String? role) {
    final isAdmin = AccessControl.canAccessAdminMenu(role);
    final canViewAuditLog = AccessControl.canViewAuditLog(role);
    final pendingCount = _summary?.pendingVerifikasi ?? 0;

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: _loadDashboardData,
        color: AppTheme.primaryDark,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 14.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFE2EDE2)),
                        ),
                        child: Image.asset(
                          'assets/images/app_logo_mark.png',
                          width: 28,
                          height: 28,
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'RAHAYU AGRO FARM',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 9,
                              letterSpacing: 0.8,
                              color: Color(0xFF4A5E48),
                            ),
                          ),
                          Text(
                            'Beranda',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: Color(0xFF1B2C1A),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      IconButton(
                        tooltip: 'Segarkan ringkasan',
                        icon: _isLoadingSummary
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Color(0xFF2C3E2B),
                                ),
                              )
                            : const Icon(
                                Icons.refresh,
                                size: 22,
                                color: Color(0xFF2C3E2B),
                              ),
                        onPressed: _isLoadingSummary
                            ? null
                            : _loadDashboardData,
                      ),
                      GestureDetector(
                        onTap: isAdmin
                            ? () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const VerifikasiEntriScreen(),
                                  ),
                                );
                                _loadDashboardData();
                              }
                            : null,
                        child: Stack(
                          children: [
                            const Icon(
                              Icons.notifications_none,
                              size: 26,
                              color: Color(0xFF2C3E2B),
                            ),
                            if (pendingCount > 0)
                              Positioned(
                                right: 1,
                                top: 1,
                                child: Container(
                                  width: 7.5,
                                  height: 7.5,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFFD32F2F),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 14),
                      GestureDetector(
                        onTap: () => setState(() => _currentIndex = 3),
                        child: Container(
                          width: 32,
                          height: 32,
                          decoration: const BoxDecoration(
                            color: Color(0xFF263C26),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.person,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Greeting
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'RAHAYU AGRO FARM',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF385237),
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${_greetingText()}\n${nama ?? 'Pengguna'}',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Georgia',
                            color: Color(0xFF1B2C1A),
                            height: 1.15,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Stack(
                    children: [
                      CircleAvatar(
                        backgroundColor: const Color(0xFFE4EFE4),
                        radius: 25,
                        child: Text(
                          nama != null && nama.isNotEmpty
                              ? nama[0].toUpperCase()
                              : 'U',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2C432B),
                            fontSize: 20,
                          ),
                        ),
                      ),
                      Positioned(
                        top: 1,
                        right: 1,
                        child: Container(
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(
                            color: const Color(0xFF385237),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 1.8),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Banner Ringkasan Hari Ini
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: const Color(0xFF395138),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF395138).withValues(alpha: 0.25),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: -12,
                      bottom: -18,
                      child: Opacity(
                        opacity: 0.14,
                        child: Image.asset(
                          'assets/images/app_logo_mark.png',
                          width: 135,
                          height: 135,
                          color: Colors.white,
                          colorBlendMode: BlendMode.srcIn,
                        ),
                      ),
                    ),
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.circle,
                              color: Color(0xFFC7E2C6),
                              size: 7,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'RINGKASAN HARI INI',
                              style: TextStyle(
                                color: Color(0xFFC7E2C6),
                                fontSize: 9.5,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.0,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12),
                        Text(
                          'Data ternak,\nkeputusan lebih tepat.',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Georgia',
                            height: 1.25,
                          ),
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Pantau kesehatan populasi dan pilih\npasangan breeding dengan percaya diri.',
                          style: TextStyle(
                            color: Color(0xFFD3E4D2),
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 26),

              // Kondisi Populasi
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Kondisi populasi',
                    style: TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1B2C1A),
                    ),
                  ),
                  Text(
                    _lastUpdatedLabel(),
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF6B7A6A),
                    ),
                  ),
                ],
              ),
              if (_summaryError != null) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF4F4),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.cloud_off,
                        size: 16,
                        color: Colors.red.shade700,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _summaryError!,
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.red.shade900,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 14),
              Row(
                children: [
                  _buildStatCard(
                    _formatCount(_summary?.totalDomba),
                    'Total domba',
                    Icons.pets,
                  ),
                  const SizedBox(width: 10),
                  _buildStatCard(
                    _formatCount(_summary?.breedingStockAktif),
                    'Breeding aktif',
                    Icons.account_tree_outlined,
                  ),
                  const SizedBox(width: 10),
                  _buildStatCard(
                    _formatCount(_summary?.pendingVerifikasi),
                    'Verifikasi',
                    Icons.access_time,
                  ),
                ],
              ),
              const SizedBox(height: 26),
              // Aksi Cepat
              const Text(
                'Aksi cepat',
                style: TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1B2C1A),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildActionButton(
                    context,
                    'Tambah\ndomba',
                    Icons.add_circle_outline,
                    onTap: () {
                      setState(() => _currentIndex = 1);
                    },
                  ),
                  _buildActionButton(
                    context,
                    'Cek\npasangan',
                    Icons.swap_calls_outlined,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const PilihAnalisisScreen(),
                        ),
                      );
                    },
                  ),
                  _buildActionButton(
                    context,
                    'Lihat\nsilsilah',
                    Icons.account_tree_outlined,
                    onTap: () {
                      setState(() => _currentIndex = 2);
                    },
                  ),
                  _buildActionButton(
                    context,
                    'Perkawinan',
                    Icons.bar_chart,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const RiwayatPerkawinanScreen(),
                        ),
                      );
                    },
                  ),
                ],
              ),

              const SizedBox(height: 26),
              // Aktivitas Terbaru (Audit Log untuk Admin, ringkasan info untuk Peternak)
              if (canViewAuditLog) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Aktivitas terbaru',
                      style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1B2C1A),
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AuditLogScreen(),
                          ),
                        );
                      },
                      child: const Text(
                        'Semua',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: Color(0xFF385237),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                if (_recentLogs.isEmpty)
                  _buildActivityItem(
                    'Belum ada log aktivitas terbaru',
                    'Aktivitas audit sistem akan tampil di sini',
                    'Log',
                    Icons.history,
                  )
                else
                  ..._recentLogs.map(
                    (log) => _buildActivityItem(
                      '${log.action.toUpperCase()} • ${log.objectTable ?? "sistem"}',
                      '${log.actorName ?? "User #${log.actorUserId ?? "-"}"} • ${log.createdAt ?? "-"}',
                      (log.result ?? 'ok').toUpperCase(),
                      Icons.verified_outlined,
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard(String value, String label, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE5EDE5)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.015),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: const Color(0xFFEBF3EB),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 16, color: const Color(0xFF385237)),
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                fontFamily: 'Georgia',
                color: Color(0xFF1B2C1A),
              ),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: const TextStyle(fontSize: 11, color: Color(0xFF70806F)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context,
    String label,
    IconData icon, {
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: const Color(0xFFEBF3EB),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(icon, color: const Color(0xFF385237), size: 22),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1B2C1A),
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActivityItem(
    String title,
    String subtitle,
    String status,
    IconData icon,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5EDE5)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF5EF),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 18, color: const Color(0xFF385237)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12.5,
                    color: Color(0xFF1B2C1A),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 10.5,
                    color: Color(0xFF70806F),
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFE4EDE4),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              status,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2C432B),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBreedingTab(BuildContext context) {
    final user = ref.watch(authProvider).user;
    final userRole = user?.role;
    final isAdmin = AccessControl.canAccessAdminMenu(userRole);
    final pendingCount = _summary?.pendingVerifikasi;

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: _loadDashboardData,
        color: AppTheme.primaryDark,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Alert Banner Notifikasi Verifikasi (HANYA UNTUK ADMIN)
              if (isAdmin && (pendingCount == null || pendingCount > 0))
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF9E7),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: const Color(0xFFFDECB2),
                      width: 1.2,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: const Color(0xFFFDECB2).withValues(alpha: 0.6),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.notifications_active_outlined,
                          color: Color(0xFFB8820E),
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              pendingCount != null
                                  ? '$pendingCount entri menunggu verifikasi admin'
                                  : 'Memeriksa antrean verifikasi admin',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF5A3C08),
                                fontSize: 12.5,
                                height: 1.2,
                              ),
                            ),
                            const SizedBox(height: 3),
                            const Text(
                              'Tinjau entri baru dari kelahiran & input peternak',
                              style: TextStyle(
                                color: Color(0xFF876020),
                                fontSize: 10.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const VerifikasiEntriScreen(),
                            ),
                          );
                          _loadDashboardData();
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF6D679),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Verifikasi',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 10.5,
                                  color: Color(0xFF4A3205),
                                ),
                              ),
                              SizedBox(width: 2),
                              Icon(
                                Icons.chevron_right,
                                size: 13,
                                color: Color(0xFF4A3205),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              if (isAdmin && (pendingCount == null || pendingCount > 0))
                const SizedBox(height: 18),

              // 2. Header Section
              const Row(
                children: [
                  Icon(
                    Icons.hub_outlined,
                    size: 14,
                    color: AppTheme.primaryDark,
                  ),
                  SizedBox(width: 6),
                  Text(
                    'PUSAT KENDALI PEMULIAAN',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryDark,
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              const Text(
                'Menu Pemuliaan (Breeding)',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Georgia',
                  color: Color(0xFF1B2C1A),
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Kelola silsilah terencana, perkawinan, serta evaluasi risiko kekerabatan kawanan domba.',
                style: TextStyle(
                  fontSize: 12.5,
                  color: AppTheme.textGrey,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),

              // 3. Card Modul 07 - Analisis Kekerabatan
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE4EDE4)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.02),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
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
                            color: const Color(0xFFDCEDDC),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'Analisis Kekerabatan',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2E4B2B),
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF384E37),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.grid_view,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Cek Pasangan & Rekomendasi',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1F2F1E),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Cek tingkat kekerabatan calon pasangan, lihat ranking kandidat teraman, atau cari rekomendasi yang menyeimbangkan risiko kekerabatan dengan mutu genetik.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF556054),
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        _buildBreedingPill(
                          context,
                          'Cek Pasangan Spesifik',
                          Icons.swap_calls_outlined,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const CekManualScreen(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 8),
                        _buildBreedingPill(
                          context,
                          'Ranking Teraman',
                          Icons.check_circle_outlined,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const RekomendasiRankingScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _buildBreedingPill(
                      context,
                      'Rekomendasi Gabungan (Mutu + Kekerabatan)',
                      Icons.balance,
                      isFullWidth: true,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                const RekomendasiGabunganScreen(),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF3B5139),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const PilihAnalisisScreen(),
                            ),
                          );
                        },
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Mulai Analisis Pasangan',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13.5,
                              ),
                            ),
                            SizedBox(width: 8),
                            Icon(Icons.arrow_forward, size: 16),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // 4. Card Modul 04 - Siklus Reproduksi
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE4EDE4)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.02),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF5EF),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Siklus Reproduksi',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF4A5C49),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Badge antrean verifikasi
                    if (pendingCount != null && pendingCount > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFFDF5),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE6A74C)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.circle,
                              color: Color(0xFFE6A74C),
                              size: 7,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              '$pendingCount entri menunggu verifikasi admin',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF85581A),
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 12),
                    const Text(
                      'Riwayat Perkawinan',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1F2F1E),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Catat histori perkawinan, laporkan hasil kelahiran termasuk anak kembar, dan pantau data langsung masuk ke silsilah setelah diverifikasi.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Color(0xFF556054),
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        _buildBreedingPill(
                          context,
                          'Catat Perkawinan Baru',
                          Icons.calendar_month_outlined,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const CatatPerkawinanScreen(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 8),
                        _buildBreedingPill(
                          context,
                          'Laporkan Kelahiran',
                          Icons.child_friendly_outlined,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const LaporKelahiranScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(
                            color: Color(0xFF3B5139),
                            width: 1.2,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const RiwayatPerkawinanScreen(),
                            ),
                          );
                        },
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Buka Riwayat Perkawinan',
                              style: TextStyle(
                                color: Color(0xFF3B5139),
                                fontWeight: FontWeight.bold,
                                fontSize: 13.5,
                              ),
                            ),
                            SizedBox(width: 8),
                            Icon(
                              Icons.arrow_forward,
                              size: 16,
                              color: Color(0xFF3B5139),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // 5. Card Banner Data Kekerabatan Tercatat & Terverifikasi
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE4EDE4)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.02),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Gambar Banner Domba dengan Overlay
                    Container(
                      height: 140,
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        color: Color(0xFF2C3E2B),
                        image: DecorationImage(
                          image: NetworkImage(
                            'https://images.unsplash.com/photo-1484557052118-f32bd25b45b5?auto=format&fit=crop&w=900&q=80',
                          ),
                          fit: BoxFit.cover,
                        ),
                      ),
                      child: Stack(
                        children: [
                          // Gradient Overlay Hitam Transparan di bawah
                          Positioned.fill(
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.black.withValues(alpha: 0.1),
                                    Colors.black.withValues(alpha: 0.75),
                                  ],
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            left: 16,
                            bottom: 14,
                            right: 16,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.45),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: Colors.white.withValues(
                                        alpha: 0.3,
                                      ),
                                      width: 0.8,
                                    ),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.check_circle_outline,
                                        color: Colors.white,
                                        size: 12,
                                      ),
                                      SizedBox(width: 4),
                                      Text(
                                        'SILSILAH TERCATAT',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.bold,
                                          letterSpacing: 0.6,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  'Data Kekerabatan Tercatat & Terverifikasi',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Keterangan di bawah banner
                    const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Text(
                        'Kalkulasi koefisien kekerabatan (metode tabular Wright) berbasis arsip silsilah ternak tercatat hingga 3 generasi.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF556054),
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // 6. Card Edukasi "Mengapa pemuliaan terencana penting?"
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFFF7F5EB),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFEBE6D5)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE6DEC9),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.info_outline,
                        color: Color(0xFF6B5833),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Mengapa pemuliaan terencana penting?',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF332B1A),
                            ),
                          ),
                          const SizedBox(height: 8),
                          RichText(
                            text: const TextSpan(
                              style: TextStyle(
                                fontSize: 11.5,
                                color: Color(0xFF574E3C),
                                height: 1.5,
                                fontFamily: 'Roboto',
                              ),
                              children: [
                                TextSpan(
                                  text: 'Perkawinan sedarah (inbreeding tinggi) dapat memicu ',
                                ),
                                TextSpan(
                                  text: 'depresi inbreeding',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF2C2415),
                                  ),
                                ),
                                TextSpan(
                                  text: ', seperti penurunan bobot lahir, daya tahan tubuh rentan penyakit, serta meningkatnya risiko kelainan fisik atau cacat bawaan pada cempe. Pencatatan silsilah yang teliti menjaga kebugaran genetik kawanan secara berkelanjutan.',
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBreedingPill(
    BuildContext context,
    String label,
    IconData icon, {
    VoidCallback? onTap,
    bool isFullWidth = false,
  }) {
    final content = InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFE8F1E8),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: isFullWidth ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: isFullWidth
              ? MainAxisAlignment.center
              : MainAxisAlignment.start,
          children: [
            Icon(icon, size: 14, color: const Color(0xFF355234)),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF2C432B),
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );

    if (isFullWidth) {
      return SizedBox(width: double.infinity, child: content);
    }
    return Expanded(child: content);
  }
}
