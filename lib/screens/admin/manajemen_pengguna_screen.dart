import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../theme/app_theme.dart';
import '../../core/access_control.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/role_based_widget.dart';

class ManajemenPenggunaScreen extends ConsumerStatefulWidget {
  const ManajemenPenggunaScreen({super.key});

  @override
  ConsumerState<ManajemenPenggunaScreen> createState() => _ManajemenPenggunaScreenState();
}

class _ManajemenPenggunaScreenState extends ConsumerState<ManajemenPenggunaScreen>
    with AccessControlMixin {
  @override
  bool checkAccess(String? userRole) {
    return AccessControl.canViewUsers(userRole);
  }

  @override
  String getAccessDeniedMessage() {
    return 'Halaman manajemen pengguna hanya dapat diakses oleh Admin.\n\nFitur ini digunakan untuk mengelola akun pengguna sistem, termasuk menambah, mengedit, dan menonaktifkan akun.';
  }

  String _selectedFilter = 'Semua (4)';

  @override
  Widget build(BuildContext context) {
    return buildWithAccessControl(() => _buildContent(context));
  }

  Widget _buildContent(BuildContext context) {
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
          const Center(
            child: Text(
              'M',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Color(0xFF1B2C1A),
              ),
            ),
          ),
          const SizedBox(width: 14),
          IconButton(
            icon: const Icon(Icons.tune, color: Color(0xFF1B2C1A)),
            onPressed: () {},
          ),
          const SizedBox(width: 4),
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              color: Color(0xFF263C26),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.person, color: Colors.white, size: 18),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 18.0, vertical: 10.0),
        children: [
          // Header Section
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
                child: const Icon(Icons.groups_outlined, color: Color(0xFF385237), size: 22),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Info Banner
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
                    'Atur peran, hak akses, dan status operasional tim kandang yang menggunakan Smart Breeding.',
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

          // 3 Stat Cards
          Row(
            children: [
              Expanded(child: _buildStatCard('Total', '4', 'Pengguna')),
              const SizedBox(width: 10),
              Expanded(child: _buildStatCard('Akses', '1', 'Admin')),
              const SizedBox(width: 10),
              Expanded(child: _buildStatCard('Lapangan', '3', 'Peternak')),
            ],
          ),
          const SizedBox(height: 18),

          // Big Button Tambah Pengguna Baru
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF283D27),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              onPressed: () {},
              icon: const Icon(Icons.person_add_alt_1_outlined, size: 18),
              label: const Text(
                'Tambah Pengguna Baru',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Search Input
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE5EDE5)),
            ),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Cari nama atau email...',
                hintStyle: TextStyle(fontSize: 12.5, color: Color(0xFF8A9A89)),
                prefixIcon: Icon(Icons.search, color: Color(0xFF70806F), size: 20),
                suffixIcon: Icon(Icons.tune, color: Color(0xFF70806F), size: 18),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip('Semua (4)'),
                const SizedBox(width: 8),
                _buildFilterChip('Admin (1)'),
                const SizedBox(width: 8),
                _buildFilterChip('Peternak (3)'),
                const SizedBox(width: 8),
                _buildFilterChip('Aktif (3)'),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // User 1: Ayu Rahma
          _buildUserCard(
            initials: 'AR',
            name: 'Ayu Rahma',
            email: 'admin@rahayuagro.id',
            role: 'Admin Pemuliaan',
            isActive: true,
            desc: 'Akses penuh database & validasi silsilah',
            descIcon: Icons.shield_outlined,
            isDarkAvatar: true,
          ),
          const SizedBox(height: 12),

          // User 2: Budi Santoso
          _buildUserCard(
            initials: 'BS',
            name: 'Budi Santoso',
            email: 'peternak@rahayuagro.id',
            role: 'Peternak Lapangan',
            isActive: true,
            desc: 'Pencatatan kandang A & B • 24 entri performa',
            descIcon: Icons.cottage_outlined,
            isDarkAvatar: false,
          ),
          const SizedBox(height: 12),

          // User 3: Sari Wijaya
          _buildUserCard(
            initials: 'SW',
            name: 'Sari Wijaya',
            email: 'sari@rahayuagro.id',
            role: 'Peternak Lapangan',
            isActive: true,
            desc: 'Pencatatan kandang C • 18 entri performa',
            descIcon: Icons.cottage_outlined,
            isDarkAvatar: false,
          ),
          const SizedBox(height: 12),

          // User 4: Dimas Putra
          _buildUserCard(
            initials: 'DP',
            name: 'Dimas Putra',
            email: 'dimas@rahayuagro.id',
            role: 'Peternak Lapangan',
            isActive: false,
            desc: 'Akun ditangguhkan sejak Feb 2025',
            descIcon: Icons.pause_circle_outline,
            isDarkAvatar: false,
            isSuspended: true,
          ),
          const SizedBox(height: 24),
        ],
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
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1B2C1A),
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
          const SizedBox(height: 3),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 10, color: Color(0xFF70806F)),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label) {
    final isSelected = _selectedFilter == label;
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = label),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF283D27) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: isSelected ? null : Border.all(color: const Color(0xFFD4E3D4)),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : const Color(0xFF2C3E2B),
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            fontSize: 11.5,
          ),
        ),
      ),
    );
  }

  Widget _buildUserCard({
    required String initials,
    required String name,
    required String email,
    required String role,
    required bool isActive,
    required String desc,
    required IconData descIcon,
    bool isDarkAvatar = false,
    bool isSuspended = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5EDE5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: isDarkAvatar
                    ? const Color(0xFF2C432B)
                    : (isSuspended ? const Color(0xFFEAEAEA) : const Color(0xFFDCE6DC)),
                child: Text(
                  initials,
                  style: TextStyle(
                    color: isDarkAvatar
                        ? Colors.white
                        : (isSuspended ? const Color(0xFF70806F) : const Color(0xFF2C432B)),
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
                    Text(
                      name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14.5,
                        color: Color(0xFF1B2C1A),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      email,
                      style: const TextStyle(fontSize: 11, color: Color(0xFF70806F)),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                          decoration: BoxDecoration(
                            color: role == 'Admin Pemuliaan'
                                ? const Color(0xFF233923)
                                : const Color(0xFFEFF5EF),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            role,
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.bold,
                              color: role == 'Admin Pemuliaan'
                                  ? Colors.white
                                  : const Color(0xFF2C3E2B),
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                          decoration: BoxDecoration(
                            color: isSuspended ? const Color(0xFFEBEBEB) : const Color(0xFFCDE2CD),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.circle,
                                size: 5.5,
                                color: isSuspended
                                    ? const Color(0xFF70806F)
                                    : const Color(0xFF2C432B),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                isActive ? 'Aktif' : 'Nonaktif',
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.bold,
                                  color: isSuspended
                                      ? const Color(0xFF70806F)
                                      : const Color(0xFF2C432B),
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
              const Icon(Icons.more_vert, color: Color(0xFF8A9A89), size: 20),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF5EF),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  descIcon,
                  size: 14,
                  color: isSuspended ? const Color(0xFF70806F) : const Color(0xFF385237),
                ),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    desc,
                    style: TextStyle(
                      fontSize: 10.5,
                      color: isSuspended ? const Color(0xFF70806F) : const Color(0xFF2C3E2B),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
