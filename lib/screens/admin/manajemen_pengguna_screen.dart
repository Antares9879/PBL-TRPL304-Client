import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/access_control.dart';
import '../../models/user_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/user_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/role_based_widget.dart';

class ManajemenPenggunaScreen extends ConsumerStatefulWidget {
  const ManajemenPenggunaScreen({super.key});

  @override
  ConsumerState<ManajemenPenggunaScreen> createState() =>
      _ManajemenPenggunaScreenState();
}

class _ManajemenPenggunaScreenState
    extends ConsumerState<ManajemenPenggunaScreen> with AccessControlMixin {
  @override
  bool checkAccess(String? userRole) {
    return AccessControl.canViewUsers(userRole);
  }

  @override
  String getAccessDeniedMessage() {
    return 'Halaman manajemen pengguna hanya dapat diakses oleh Admin.\n\nFitur ini digunakan untuk mengelola akun pengguna sistem, termasuk menambah, mengedit, dan menonaktifkan akun.';
  }

  final UserService _userService = UserService();

  List<UserModel> _users = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _errorMessage;
  bool _isForbidden = false;

  String? _nextCursor;
  bool _hasMore = false;

  final TextEditingController _searchCtrl = TextEditingController();
  Timer? _debounceTimer;
  String _selectedFilter = 'semua'; // 'semua', 'admin', 'peternak', 'aktif', 'non_aktif'

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider).user;
    if (user == null || AccessControl.canViewUsers(user.role)) {
      _loadUsers(reset: true);
    }
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _debounceTimer?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String val) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 350), () {
      _loadUsers(reset: true);
    });
  }

  Future<void> _loadUsers({bool reset = false}) async {
    if (reset) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
        _isForbidden = false;
        _nextCursor = null;
        _hasMore = false;
        _users.clear();
      });
    } else {
      if (_isLoadingMore || !_hasMore || _nextCursor == null) return;
      setState(() => _isLoadingMore = true);
    }

    String? roleParam;
    String? statusParam;

    if (_selectedFilter == 'admin') {
      roleParam = 'admin';
    } else if (_selectedFilter == 'peternak') {
      roleParam = 'peternak';
    } else if (_selectedFilter == 'aktif') {
      statusParam = 'aktif';
    } else if (_selectedFilter == 'non_aktif') {
      statusParam = 'non_aktif';
    }

    final res = await _userService.getUsers(
      cursor: reset ? null : _nextCursor,
      search: _searchCtrl.text.trim().isNotEmpty ? _searchCtrl.text.trim() : null,
      role: roleParam,
      status: statusParam,
      limit: 20,
    );

    if (!mounted) return;

    setState(() {
      _isLoading = false;
      _isLoadingMore = false;

      if (res['success'] == true) {
        final List<UserModel> fetched =
            res['data'] is List<UserModel> ? res['data'] as List<UserModel> : [];
        if (reset) {
          _users = fetched;
        } else {
          _users.addAll(fetched);
        }

        final meta = res['meta'];
        _nextCursor = meta is Map ? meta['next_cursor']?.toString() : null;
        _hasMore = meta is Map && meta['has_more'] == true;
        _errorMessage = null;
      } else {
        final msg = res['message']?.toString() ?? 'Gagal memuat pengguna';
        final code = res['status_code'];
        if (code == 403 || msg.contains('tidak memiliki akses') || msg.contains('403')) {
          _isForbidden = true;
        }
        _errorMessage = msg;
      }
    });
  }

  void _onFilterChanged(String filterKey) {
    if (_selectedFilter == filterKey) return;
    setState(() => _selectedFilter = filterKey);
    _loadUsers(reset: true);
  }

  Future<void> _openAddUserModal() async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _UserFormModal(
        isEdit: false,
        userService: _userService,
      ),
    );

    if (result == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pengguna baru berhasil ditambahkan!'),
          backgroundColor: AppTheme.primaryDark,
        ),
      );
      _loadUsers(reset: true);
    }
  }

  Future<void> _openEditUserModal(UserModel user) async {
    final currentUserId = ref.read(authProvider).user?.id;
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _UserFormModal(
        isEdit: true,
        userToEdit: user,
        isCurrentUser: currentUserId == user.id,
        userService: _userService,
      ),
    );

    if (result == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Data pengguna berhasil diperbarui!'),
          backgroundColor: AppTheme.primaryDark,
        ),
      );
      _loadUsers(reset: true);
    }
  }

  Future<void> _openResetPasswordDialog(UserModel user) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (_) => _ResetPasswordDialog(
        user: user,
        userService: _userService,
      ),
    );

    if (result == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Password akun ${user.nama} berhasil direset.'),
          backgroundColor: AppTheme.primaryDark,
        ),
      );
    }
  }

  Future<void> _toggleUserStatus(UserModel user) async {
    final currentUserId = ref.read(authProvider).user?.id;
    if (currentUserId == user.id) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Admin tidak boleh menonaktifkan akunnya sendiri.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final isCurrentlyActive = user.status.toLowerCase() == 'aktif';
    final newStatus = isCurrentlyActive ? 'non_aktif' : 'aktif';
    final actionText = isCurrentlyActive ? 'menonaktifkan' : 'mengaktifkan';

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          '${isCurrentlyActive ? "Nonaktifkan" : "Aktifkan"} Pengguna?',
        ),
        content: Text(
          isCurrentlyActive
              ? 'Apakah Anda yakin ingin $actionText akun ${user.nama}? Semua sesi/token aktif akun ini akan dicabut.'
              : 'Apakah Anda yakin ingin $actionText akun ${user.nama}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal', style: TextStyle(color: AppTheme.textGrey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  isCurrentlyActive ? Colors.red.shade700 : AppTheme.primaryDark,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              isCurrentlyActive ? 'Nonaktifkan' : 'Aktifkan',
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final res = await _userService.updateUser(user.id, {'status': newStatus});
    if (!mounted) return;

    if (res['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Status ${user.nama} berhasil diubah menjadi ${newStatus == "aktif" ? "Aktif" : "Nonaktif"}.',
          ),
          backgroundColor: AppTheme.primaryDark,
        ),
      );
      _loadUsers(reset: true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            res['message']?.toString() ?? 'Gagal mengubah status pengguna.',
          ),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  String _getInitials(String name) {
    if (name.trim().isEmpty) return 'U';
    final parts = name.trim().split(' ').where((p) => p.isNotEmpty).toList();
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts[0].substring(0, parts[0].length >= 2 ? 2 : 1).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return buildWithAccessControl(() => _buildContent(context));
  }

  Widget _buildContent(BuildContext context) {
    final currentUserId = ref.watch(authProvider).user?.id;
    final totalCount = _users.length;
    final adminCount =
        _users.where((u) => u.role.toLowerCase() == 'admin').length;
    final peternakCount =
        _users.where((u) => u.role.toLowerCase() == 'peternak').length;

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppTheme.backgroundLight,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1B2C1A)),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.tagGreen,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              children: [
                Icon(Icons.shield_outlined, size: 12, color: AppTheme.primaryDark),
                SizedBox(width: 4),
                Text(
                  'ROLE: ADMIN',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryDark,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.refresh, color: Color(0xFF1B2C1A)),
            tooltip: 'Segarkan data',
            onPressed: () => _loadUsers(reset: true),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => _loadUsers(reset: true),
        color: AppTheme.primaryDark,
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 10.0),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ADMINISTRASI TIM',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF385237),
                        letterSpacing: 0.8,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Manajemen Pengguna',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Georgia',
                        color: Color(0xFF1B2C1A),
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F1E8),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.groups_outlined,
                    color: Color(0xFF385237),
                    size: 22,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F1E8),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.shield_outlined, size: 16, color: Color(0xFF385237)),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Atur peran, hak akses, reset password, dan status operasional tim kandang yang menggunakan Smart Breeding.',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFF556654),
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            Row(
              children: [
                Expanded(child: _buildStatCard('Total', '$totalCount', 'Pengguna')),
                const SizedBox(width: 10),
                Expanded(child: _buildStatCard('Akses', '$adminCount', 'Admin')),
                const SizedBox(width: 10),
                Expanded(
                  child: _buildStatCard('Lapangan', '$peternakCount', 'Peternak'),
                ),
              ],
            ),
            const SizedBox(height: 18),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF283D27),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 0,
                ),
                onPressed: _openAddUserModal,
                icon: const Icon(Icons.person_add_alt_1_outlined, size: 18),
                label: const Text(
                  'Tambah Pengguna Baru',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 16),

            TextField(
              controller: _searchCtrl,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Cari nama atau email tim kandang...',
                hintStyle: const TextStyle(color: Color(0xFF8A9A89), fontSize: 12.5),
                prefixIcon: const Icon(Icons.search, color: Color(0xFF70806F), size: 20),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18, color: Color(0xFF70806F)),
                        onPressed: () {
                          _searchCtrl.clear();
                          _loadUsers(reset: true);
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFE5EDE5)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFE5EDE5)),
                ),
              ),
            ),
            const SizedBox(height: 14),

            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip('Semua', 'semua'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Admin', 'admin'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Peternak', 'peternak'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Aktif', 'aktif'),
                  const SizedBox(width: 8),
                  _buildFilterChip('Nonaktif', 'non_aktif'),
                ],
              ),
            ),
            const SizedBox(height: 18),

            if (_isLoading && _users.isEmpty) ...[
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 40),
                child: Center(
                  child: Column(
                    children: [
                      CircularProgressIndicator(color: AppTheme.primaryDark),
                      SizedBox(height: 12),
                      Text(
                        'Memuat data pengguna...',
                        style: TextStyle(color: AppTheme.textGrey, fontSize: 12.5),
                      ),
                    ],
                  ),
                ),
              ),
            ] else if (_isForbidden) ...[
              _buildForbiddenCard(),
            ] else if (_errorMessage != null && _users.isEmpty) ...[
              _buildErrorCard(),
            ] else if (_users.isEmpty) ...[
              _buildEmptyCard(),
            ] else ...[
              ..._users.map(
                (u) => Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: _buildUserCard(
                    u,
                    isCurrentUser: currentUserId != null && currentUserId == u.id,
                  ),
                ),
              ),
              _buildPaginationSection(),
            ],

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String title, String count, String subtitle) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5EDE5)),
      ),
      child: Column(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 10.5,
              color: Color(0xFF70806F),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            count,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              fontFamily: 'Georgia',
              color: Color(0xFF1B2C1A),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 10,
              color: Color(0xFF70806F),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String key) {
    final isSelected = _selectedFilter == key;
    return InkWell(
      onTap: () => _onFilterChanged(key),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF233923) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? const Color(0xFF233923) : const Color(0xFFDCE6DC),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected ? Colors.white : const Color(0xFF556654),
          ),
        ),
      ),
    );
  }

  Widget _buildUserCard(UserModel user, {required bool isCurrentUser}) {
    final isAdmin = user.role.toLowerCase() == 'admin';
    final isActive = user.status.toLowerCase() == 'aktif';
    final initials = _getInitials(user.nama);
    final rincian = user.rincianEntri;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: !isActive ? const Color(0xFFF3DADA) : const Color(0xFFE5EDE5),
        ),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: !isActive
                    ? const Color(0xFFEAEAEA)
                    : (isAdmin ? const Color(0xFF2C432B) : const Color(0xFFDCE6DC)),
                child: Text(
                  initials,
                  style: TextStyle(
                    color: !isActive
                        ? const Color(0xFF70806F)
                        : (isAdmin ? Colors.white : const Color(0xFF2C432B)),
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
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
                            user.nama,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14.5,
                              color: Color(0xFF1B2C1A),
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (isCurrentUser) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8F1E8),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'Anda',
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryDark,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      user.email ?? 'Tidak ada email',
                      style: const TextStyle(fontSize: 11, color: Color(0xFF70806F)),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3.5,
                          ),
                          decoration: BoxDecoration(
                            color: isAdmin
                                ? const Color(0xFF233923)
                                : const Color(0xFFEFF5EF),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            isAdmin ? 'Admin Pemuliaan' : 'Peternak Lapangan',
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.bold,
                              color: isAdmin ? Colors.white : const Color(0xFF2C3E2B),
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3.5,
                          ),
                          decoration: BoxDecoration(
                            color: !isActive
                                ? const Color(0xFFFBECEC)
                                : const Color(0xFFCDE2CD),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.circle,
                                size: 5.5,
                                color: !isActive
                                    ? Colors.red.shade700
                                    : const Color(0xFF2C3E2B),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                isActive ? 'Aktif' : 'Nonaktif',
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.bold,
                                  color: !isActive
                                      ? Colors.red.shade800
                                      : const Color(0xFF2C3E2B),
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
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert, color: Color(0xFF8A9A89), size: 20),
                onSelected: (action) {
                  if (action == 'edit') {
                    _openEditUserModal(user);
                  } else if (action == 'reset_password') {
                    _openResetPasswordDialog(user);
                  } else if (action == 'toggle') {
                    _toggleUserStatus(user);
                  }
                },
                itemBuilder: (ctx) => [
                  const PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined, size: 16, color: AppTheme.textDark),
                        SizedBox(width: 8),
                        Text('Edit Pengguna', style: TextStyle(fontSize: 12.5)),
                      ],
                    ),
                  ),
                  if (!isCurrentUser)
                    const PopupMenuItem(
                      value: 'reset_password',
                      child: Row(
                        children: [
                          Icon(Icons.lock_reset, size: 16, color: AppTheme.primaryDark),
                          SizedBox(width: 8),
                          Text('Reset Password', style: TextStyle(fontSize: 12.5)),
                        ],
                      ),
                    ),
                  if (!isCurrentUser)
                    PopupMenuItem(
                      value: 'toggle',
                      child: Row(
                        children: [
                          Icon(
                            isActive
                                ? Icons.block_outlined
                                : Icons.check_circle_outline,
                            size: 16,
                            color: isActive
                                ? Colors.red.shade700
                                : Colors.green.shade700,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            isActive ? 'Nonaktifkan Akun' : 'Aktifkan Akun',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: isActive
                                  ? Colors.red.shade700
                                  : Colors.green.shade800,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF5EF),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      isAdmin ? Icons.shield_outlined : Icons.cottage_outlined,
                      size: 14,
                      color: !isActive
                          ? const Color(0xFF70806F)
                          : const Color(0xFF385237),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        isAdmin
                            ? 'Akses penuh database & validasi silsilah • ${user.jumlahEntri} aktivitas'
                            : '${user.kandangTugas != null && user.kandangTugas!.isNotEmpty ? "Penugasan ${user.kandangTugas}" : "Seluruh kandang"} • ${user.jumlahEntri} entri dicatat',
                        style: TextStyle(
                          fontSize: 10.5,
                          color: !isActive
                              ? const Color(0xFF70806F)
                              : const Color(0xFF2C3E2B),
                        ),
                      ),
                    ),
                  ],
                ),
                if (rincian != null) ...[
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      _buildRincianPill('Performa', rincian['performa'] ?? 0),
                      _buildRincianPill('Domba', rincian['domba_dibuat'] ?? 0),
                      _buildRincianPill('Perkawinan', rincian['perkawinan'] ?? 0),
                      _buildRincianPill(
                        'Kelahiran',
                        rincian['kelahiran_dilaporkan'] ?? 0,
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRincianPill(String label, int count) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFFD7E4D7)),
      ),
      child: Text(
        '$label: $count',
        style: const TextStyle(fontSize: 9.5, color: Color(0xFF385237)),
      ),
    );
  }

  Widget _buildPaginationSection() {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.backgroundLight,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.circle, size: 6, color: AppTheme.primaryDark),
              const SizedBox(width: 8),
              Text(
                'Menampilkan ${_users.length} pengguna',
                style: const TextStyle(fontSize: 11, color: AppTheme.textGrey),
              ),
            ],
          ),
          if (_hasMore) ...[
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  backgroundColor: const Color(0xFFE8F1E8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                ),
                onPressed: _isLoadingMore ? null : () => _loadUsers(reset: false),
                icon: _isLoadingMore
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(
                        Icons.keyboard_arrow_down,
                        size: 18,
                        color: AppTheme.textDark,
                      ),
                label: Text(
                  _isLoadingMore ? 'Memuat data...' : 'Muat Pengguna Berikutnya',
                  style: const TextStyle(
                    color: AppTheme.textDark,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ] else ...[
            const SizedBox(height: 4),
            const Text(
              'Seluruh data pengguna telah dimuat.',
              style: TextStyle(
                fontSize: 9.5,
                color: AppTheme.textGrey,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildForbiddenCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4F4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Column(
        children: [
          Icon(Icons.gpp_bad_outlined, size: 48, color: Colors.red.shade700),
          const SizedBox(height: 12),
          const Text(
            'Akses Dibatasi (403 Forbidden)',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.red,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Halaman Manajemen Pengguna ini khusus untuk pengguna dengan peran Admin. '
            'Akun Anda tidak memiliki hak akses untuk mengelola data pengguna.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: AppTheme.textGrey,
              height: 1.4,
            ),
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
          Icon(Icons.error_outline, size: 40, color: Colors.red.shade700),
          const SizedBox(height: 12),
          Text(
            _errorMessage ?? 'Terjadi kesalahan saat memuat data pengguna.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: Colors.red.shade900,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primaryDark,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () => _loadUsers(reset: true),
            icon: const Icon(Icons.refresh, size: 16, color: Colors.white),
            label: const Text(
              'Coba Lagi',
              style: TextStyle(color: Colors.white, fontSize: 12),
            ),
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
        border: Border.all(color: const Color(0xFFE5EDE5)),
      ),
      child: Column(
        children: [
          Icon(Icons.person_off_outlined, size: 48, color: Colors.grey.shade400),
          const SizedBox(height: 12),
          const Text(
            'Tidak Ada Pengguna yang Ditemukan',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppTheme.textDark,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Tidak ada data pengguna yang cocok dengan kriteria pencarian atau filter yang dipilih.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: AppTheme.textGrey),
          ),
          if (_searchCtrl.text.isNotEmpty || _selectedFilter != 'semua') ...[
            const SizedBox(height: 16),
            TextButton(
              onPressed: () {
                _searchCtrl.clear();
                setState(() => _selectedFilter = 'semua');
                _loadUsers(reset: true);
              },
              child: const Text(
                'Reset Filter Pencarian',
                style: TextStyle(
                  color: AppTheme.primaryDark,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

String? _validatePasswordStrength(String? val, {required bool requiredField}) {
  final value = val ?? '';
  if (value.isEmpty) {
    return requiredField ? 'Password wajib diisi' : null;
  }
  if (value.length < 8) {
    return 'Password minimal 8 karakter';
  }
  if (utf8.encode(value).length > 72) {
    return 'Password maksimal 72 byte';
  }
  final hasLetter = RegExp(r'[A-Za-z]').hasMatch(value);
  final hasNumber = RegExp(r'[0-9]').hasMatch(value);
  if (!hasLetter || !hasNumber) {
    return 'Password harus mengandung huruf dan angka';
  }
  return null;
}

class _ResetPasswordDialog extends StatefulWidget {
  final UserModel user;
  final UserService userService;

  const _ResetPasswordDialog({
    required this.user,
    required this.userService,
  });

  @override
  State<_ResetPasswordDialog> createState() => _ResetPasswordDialogState();
}

class _ResetPasswordDialogState extends State<_ResetPasswordDialog> {
  final _formKey = GlobalKey<FormState>();
  final _passwordCtrl = TextEditingController();
  bool _obscure = true;
  bool _isSubmitting = false;
  String? _errorMsg;

  @override
  void dispose() {
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
      _errorMsg = null;
    });

    final res = await widget.userService.resetPassword(
      widget.user.id,
      _passwordCtrl.text,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (res['success'] == true) {
      Navigator.pop(context, true);
    } else {
      setState(() {
        _errorMsg = res['message']?.toString() ?? 'Gagal mereset password.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Reset Password Pengguna'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tetapkan password baru untuk ${widget.user.nama} (${widget.user.email ?? '-'}). Semua sesi/token aktif akun ini akan dicabut.',
              style: const TextStyle(fontSize: 12, color: AppTheme.textGrey),
            ),
            const SizedBox(height: 14),
            if (_errorMsg != null) ...[
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF2F2),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Text(
                  _errorMsg!,
                  style: TextStyle(fontSize: 11.5, color: Colors.red.shade800),
                ),
              ),
              const SizedBox(height: 12),
            ],
            TextFormField(
              controller: _passwordCtrl,
              obscureText: _obscure,
              decoration: InputDecoration(
                labelText: 'Password Baru *',
                hintText: 'Min. 8 karakter, huruf & angka',
                prefixIcon: const Icon(Icons.lock_outline, size: 18),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscure ? Icons.visibility_off : Icons.visibility,
                    size: 18,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
              validator: (val) =>
                  _validatePasswordStrength(val, requiredField: true),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isSubmitting ? null : () => Navigator.pop(context, false),
          child: const Text('Batal', style: TextStyle(color: AppTheme.textGrey)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: AppTheme.primaryDark),
          onPressed: _isSubmitting ? null : _submit,
          child: _isSubmitting
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text(
                  'Reset Password',
                  style: TextStyle(color: Colors.white),
                ),
        ),
      ],
    );
  }
}

class _UserFormModal extends StatefulWidget {
  final bool isEdit;
  final UserModel? userToEdit;
  final bool isCurrentUser;
  final UserService userService;

  const _UserFormModal({
    required this.isEdit,
    this.userToEdit,
    this.isCurrentUser = false,
    required this.userService,
  });

  @override
  State<_UserFormModal> createState() => _UserFormModalState();
}

class _UserFormModalState extends State<_UserFormModal> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _namaCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _passwordCtrl;
  late TextEditingController _kandangCtrl;

  late String _role; // 'peternak' or 'admin'
  late String _status; // 'aktif' or 'non_aktif'
  bool _obscurePassword = true;
  bool _isSubmitting = false;
  String? _serverError;
  Map<String, dynamic>? _fieldErrors;

  @override
  void initState() {
    super.initState();
    final u = widget.userToEdit;
    _namaCtrl = TextEditingController(text: u?.nama ?? '');
    _emailCtrl = TextEditingController(text: u?.email ?? '');
    _passwordCtrl = TextEditingController();
    _kandangCtrl = TextEditingController(text: u?.kandangTugas ?? '');
    _role = u?.role.toLowerCase() == 'admin' ? 'admin' : 'peternak';
    _status = u?.status.toLowerCase() == 'non_aktif' ? 'non_aktif' : 'aktif';
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _kandangCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSubmitting = true;
      _serverError = null;
      _fieldErrors = null;
    });

    final nama = _namaCtrl.text.trim();
    final email = _emailCtrl.text.trim().toLowerCase();
    final kandang = _kandangCtrl.text.trim();

    late final Map<String, dynamic> res;
    if (widget.isEdit) {
      final original = widget.userToEdit!;
      final payload = <String, dynamic>{};
      if (nama != original.nama.trim()) payload['nama'] = nama;
      if (email != (original.email ?? '').trim().toLowerCase()) {
        payload['email'] = email;
      }
      if (_role != original.role.toLowerCase()) payload['role'] = _role;
      if (_status != original.status.toLowerCase()) payload['status'] = _status;
      final origKandang = (original.kandangTugas ?? '').trim();
      if (kandang != origKandang) {
        payload['kandang_tugas'] = kandang.isEmpty ? null : kandang;
      }

      if (payload.isEmpty) {
        setState(() => _isSubmitting = false);
        Navigator.pop(context, false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tidak ada perubahan data untuk disimpan.')),
        );
        return;
      }

      res = await widget.userService.updateUser(original.id, payload);
    } else {
      final payload = <String, dynamic>{
        'nama': nama,
        'email': email,
        'role': _role,
        if (kandang.isNotEmpty) 'kandang_tugas': kandang,
        'password': _passwordCtrl.text,
      };
      res = await widget.userService.createUser(payload);
    }

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (res['success'] == true) {
      Navigator.pop(context, true);
    } else {
      setState(() {
        _serverError =
            res['message']?.toString() ?? 'Gagal menyimpan data pengguna.';
        if (res['errors'] is Map) {
          _fieldErrors = Map<String, dynamic>.from(res['errors']);
        }
      });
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
          height: media.size.height * 0.85,
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: const Color(0xFFD5DBD4),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 12, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.isEdit
                            ? 'Edit Data Pengguna'
                            : 'Tambah Pengguna Baru',
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textDark,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),

              Expanded(
                child: Form(
                  key: _formKey,
                  child: ListView(
                    padding: const EdgeInsets.all(20),
                    children: [
                      if (_serverError != null) ...[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF2F2),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.red.shade200),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.error_outline,
                                    color: Colors.red.shade700,
                                    size: 18,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _serverError!,
                                      style: TextStyle(
                                        color: Colors.red.shade900,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (_fieldErrors != null &&
                                  _fieldErrors!.isNotEmpty) ...[
                                const SizedBox(height: 6),
                                ..._fieldErrors!.entries.map((entry) {
                                  final msg = entry.value is List
                                      ? (entry.value as List).join(', ')
                                      : entry.value.toString();
                                  return Padding(
                                    padding:
                                        const EdgeInsets.only(left: 26, top: 2),
                                    child: Text(
                                      '• ${entry.key}: $msg',
                                      style: TextStyle(
                                        color: Colors.red.shade800,
                                        fontSize: 11,
                                      ),
                                    ),
                                  );
                                }),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      const Text(
                        'Nama Lengkap *',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textDark,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _namaCtrl,
                        maxLength: 150,
                        decoration: InputDecoration(
                          hintText: 'Contoh: Budi Santoso',
                          counterText: '',
                          prefixIcon: const Icon(Icons.person_outline, size: 18),
                          errorText: _fieldErrors?['nama'] is List
                              ? (_fieldErrors!['nama'] as List).first.toString()
                              : null,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Nama wajib diisi';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      const Text(
                        'Alamat Email *',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textDark,
                        ),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _emailCtrl,
                        maxLength: 150,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          hintText: 'Contoh: budi@rahayuagro.id',
                          counterText: '',
                          prefixIcon: const Icon(Icons.mail_outline, size: 18),
                          errorText: _fieldErrors?['email'] is List
                              ? (_fieldErrors!['email'] as List).first.toString()
                              : null,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                        ),
                        validator: (val) {
                          if (val == null || val.trim().isEmpty) {
                            return 'Email wajib diisi';
                          }
                          if (!val.contains('@') || !val.contains('.')) {
                            return 'Format email tidak valid';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      if (!widget.isEdit) ...[
                        const Text(
                          'Password Masuk *',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textDark,
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _passwordCtrl,
                          obscureText: _obscurePassword,
                          decoration: InputDecoration(
                            hintText: 'Min. 8 karakter, ada huruf & angka',
                            prefixIcon: const Icon(Icons.lock_outline, size: 18),
                            suffixIcon: IconButton(
                              icon: Icon(
                                _obscurePassword
                                    ? Icons.visibility_off
                                    : Icons.visibility,
                                size: 18,
                              ),
                              onPressed: () => setState(
                                () => _obscurePassword = !_obscurePassword,
                              ),
                            ),
                            errorText: _fieldErrors?['password'] is List
                                ? (_fieldErrors!['password'] as List)
                                    .first
                                    .toString()
                                : null,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                          ),
                          validator: (val) => _validatePasswordStrength(
                            val,
                            requiredField: true,
                          ),
                        ),
                        const SizedBox(height: 18),
                      ],

                      const Text(
                        'Peran Pengguna (Hak Akses) *',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textDark,
                        ),
                      ),
                      if (widget.isCurrentUser) ...[
                        const SizedBox(height: 4),
                        const Text(
                          'Peran dan status akun yang sedang login tidak dapat diturunkan/dinonaktifkan sendiri.',
                          style: TextStyle(fontSize: 10.5, color: Colors.orange),
                        ),
                      ],
                      const SizedBox(height: 8),
                      IgnorePointer(
                        ignoring: widget.isCurrentUser,
                        child: Opacity(
                          opacity: widget.isCurrentUser ? 0.6 : 1.0,
                          child: Row(
                            children: [
                              Expanded(
                                child: _buildRoleCard(
                                  title: 'Peternak',
                                  subtitle: 'Pencatatan lapangan & histori',
                                  icon: Icons.cottage_outlined,
                                  isSelected: _role == 'peternak',
                                  onTap: () => setState(() => _role = 'peternak'),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _buildRoleCard(
                                  title: 'Admin',
                                  subtitle: 'Akses penuh & approval silsilah',
                                  icon: Icons.shield_outlined,
                                  isSelected: _role == 'admin',
                                  onTap: () => setState(() => _role = 'admin'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),

                      const Text(
                        'Kandang Tugas (Penugasan Lapangan)',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textDark,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Pemisah koma bila lebih dari 1 kandang (mis. Kandang A, Kandang B)',
                        style: TextStyle(fontSize: 10.5, color: AppTheme.textGrey),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _kandangCtrl,
                        maxLength: 255,
                        decoration: InputDecoration(
                          hintText: 'Contoh: Kandang A, Kandang B',
                          counterText: '',
                          prefixIcon: const Icon(Icons.grid_view_outlined, size: 18),
                          errorText: _fieldErrors?['kandang_tugas'] is List
                              ? (_fieldErrors!['kandang_tugas'] as List)
                                  .first
                                  .toString()
                              : null,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        children: [
                          _buildKandangTag('Kandang A'),
                          _buildKandangTag('Kandang B'),
                          _buildKandangTag('Kandang C'),
                          _buildKandangTag('Kandang Karantina'),
                        ],
                      ),

                      if (widget.isEdit && !widget.isCurrentUser) ...[
                        const SizedBox(height: 18),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF9FDF9),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFE5EDE5)),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Status Akun Pengguna',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: AppTheme.textDark,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      _status == 'aktif'
                                          ? 'Akun aktif dan dapat masuk ke aplikasi'
                                          : 'Akun nonaktif / semua token dicabut',
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        color: _status == 'aktif'
                                            ? Colors.green.shade800
                                            : Colors.red.shade800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Switch(
                                value: _status == 'aktif',
                                activeThumbColor: AppTheme.primaryDark,
                                onChanged: (val) {
                                  setState(
                                    () => _status = val ? 'aktif' : 'non_aktif',
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 24),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF283D27),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: _isSubmitting ? null : _submit,
                          child: _isSubmitting
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  widget.isEdit
                                      ? 'Simpan Perubahan'
                                      : 'Tambahkan Pengguna',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRoleCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF233923) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color:
                isSelected ? const Color(0xFF233923) : const Color(0xFFD4E3D4),
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(
                  icon,
                  size: 20,
                  color: isSelected ? Colors.white : AppTheme.primaryDark,
                ),
                if (isSelected)
                  const Icon(Icons.check_circle, size: 16, color: Colors.white)
                else
                  const Icon(
                    Icons.radio_button_unchecked,
                    size: 16,
                    color: Color(0xFFC0CDC0),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : AppTheme.textDark,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 10,
                color: isSelected ? Colors.white70 : AppTheme.textGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKandangTag(String kandang) {
    return ActionChip(
      label: Text(kandang, style: const TextStyle(fontSize: 10)),
      backgroundColor: const Color(0xFFF2F7F2),
      side: const BorderSide(color: Color(0xFFD4E3D4)),
      padding: EdgeInsets.zero,
      onPressed: () {
        final current = _kandangCtrl.text.trim();
        if (current.isEmpty) {
          _kandangCtrl.text = kandang;
        } else if (!current.contains(kandang)) {
          _kandangCtrl.text = '$current, $kandang';
        }
      },
    );
  }
}
