import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class VerifikasiEntriScreen extends StatefulWidget {
  const VerifikasiEntriScreen({super.key});

  @override
  State<VerifikasiEntriScreen> createState() => _VerifikasiEntriScreenState();
}

class _VerifikasiEntriScreenState extends State<VerifikasiEntriScreen> {
  String _selectedFilter = 'Semua';

  @override
  Widget build(BuildContext context) {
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
            icon: const Icon(Icons.tune, color: Color(0xFF2C3E2B)),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Color(0xFF2C3E2B)),
            onPressed: () {},
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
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
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: const Color(0xFF253B25),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.shield_outlined, size: 12, color: Colors.white),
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
                            'MOD-04 / REV-V2',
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
                    Expanded(child: _buildStatCard('TOTAL ANTREAN', '5', 'Entri Siap')),
                    const SizedBox(width: 10),
                    Expanded(child: _buildStatCard('DARI MODUL 04', '3', 'Log Kawin')),
                    const SizedBox(width: 10),
                    Expanded(child: _buildStatCard('INPUT MANUAL', '2', 'Perlu Cek', highlight: true)),
                  ],
                ),
                const SizedBox(height: 16),

                // Action Bar
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.check, size: 14, color: Color(0xFF2C3E2B)),
                        SizedBox(width: 6),
                        Text(
                          'Verifikasi Semua yang Lengkap',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1B2C1A),
                          ),
                        ),
                      ],
                    ),
                    Row(
                      children: [
                        const Icon(Icons.swap_vert, size: 15, color: Color(0xFF70806F)),
                        const SizedBox(width: 4),
                        const Text(
                          'Urutkan: Terlama',
                          style: TextStyle(fontSize: 11, color: Color(0xFF70806F)),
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
                      _buildFilterChip('Semua', '5'),
                      const SizedBox(width: 8),
                      _buildFilterChip('Dari Kelahiran', '3'),
                      const SizedBox(width: 8),
                      _buildFilterChip('Input Manual', '2'),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Card 1: Cempe Garut Silang
                _buildKelahiranCard(
                  'Anak Domba #1',
                  'Cempe Garut Silang',
                  'Jantan • 3.6 kg',
                  'RA-1204',
                  'RA-0471 (Bima)',
                  'RA-1024 (Laras)',
                  'Ahmad K. (Kandang B-02)',
                  '07 Mar (3 hr lalu)',
                ),
                const SizedBox(height: 14),

                // Card 2: RA-1205
                _buildKelahiranCardTerverifikasi(
                  'RA-1205',
                  '(Kembaran RA-1204)',
                  'Betina • 3.2 kg',
                  'RA-0471',
                  'RA-1024',
                  '07 Mar 2025',
                ),
                const SizedBox(height: 14),

                // Card 3: RA-1203
                _buildManualInputCard(
                  'RA-1203',
                  'Dorper F1',
                  'Jantan • 18.5 kg',
                  'RA-0312 (Arga)',
                  'RA-0988 (Sari)',
                  '12 Jan (Umur ~2 Bln)',
                ),
                const SizedBox(height: 14),

                // Card 4: RA-1202
                _buildOutcrossCard(
                  'RA-1202',
                  'Dormer Cross',
                  'Betina • 16.0 kg',
                  'Pejantan Luar',
                  'RA-0881 (Mega)',
                  'Beli Pasar Hewan',
                ),
                const SizedBox(height: 16),

                // Integrasi Otomatis Banner
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCEDDC),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.hub_outlined, color: Color(0xFF2E4B2B), size: 22),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Integrasi Otomatis: Semua cempe yang disetujui akan langsung aktif pada Direktori Domba dan siap masuk kalkulasi koefisien inbreeding Modul 07.',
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
                const SizedBox(height: 20),
              ],
            ),
          ),

          // Bottom Navigation Mockup
          Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Color(0xFFE5EDE5))),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildBottomNav(Icons.spa_outlined, 'Breeding Hub', false),
                _buildBottomNav(Icons.alt_route, 'Kawin', false),
                _buildBottomNav(Icons.verified_user, 'Verifikasi', true),
                _buildBottomNav(Icons.menu_book_outlined, 'Direktori', false),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav(IconData icon, String label, bool isSelected) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          color: isSelected ? const Color(0xFF2C432B) : const Color(0xFF8A9A89),
          size: 22,
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? const Color(0xFF2C432B) : const Color(0xFF8A9A89),
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String count, String subtitle, {bool highlight = false}) {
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
              color: highlight ? const Color(0xFFBA281C) : const Color(0xFF1B2C1A),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 9.5,
              fontWeight: highlight ? FontWeight.bold : FontWeight.normal,
              color: highlight ? const Color(0xFFBA281C) : const Color(0xFF556654),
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

  Widget _buildKelahiranCard(
    String tagSubtitle,
    String name,
    String genderWeight,
    String eartag,
    String sire,
    String dam,
    String reporter,
    String time,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD8E7D8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCEDDC),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.eco_outlined, size: 11, color: Color(0xFF2C432B)),
                    SizedBox(width: 4),
                    Text(
                      'Kelahiran Tercatat • Modul 04',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2C432B),
                      ),
                    ),
                  ],
                ),
              ),
              Text(time, style: const TextStyle(fontSize: 10, color: Color(0xFF70806F))),
            ],
          ),
          const SizedBox(height: 10),
          Text(tagSubtitle, style: const TextStyle(fontSize: 10.5, color: Color(0xFF70806F))),
          const SizedBox(height: 2),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                name,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1B2C1A),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCEDDC),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  genderWeight,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2C432B),
                  ),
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
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.label_outline, size: 13, color: Color(0xFF556654)),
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
                    Row(
                      children: [
                        Icon(Icons.warning_amber_rounded, size: 13, color: Color(0xFFC7362E)),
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
                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          border: Border.all(color: const Color(0xFFCCDACC)),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          eartag,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12.5,
                            color: Color(0xFF1B2C1A),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: () {},
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2C432B),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Row(
                          children: [
                            Icon(Icons.auto_awesome, size: 13, color: Colors.white),
                            SizedBox(width: 5),
                            Text(
                              'Auto-Fill',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Silsilah Terkunci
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
                    const Row(
                      children: [
                        Icon(Icons.lock_outline, size: 12, color: Color(0xFF556654)),
                        SizedBox(width: 4),
                        Text(
                          'Silsilah Terkunci Otomatis',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2C3E2B),
                          ),
                        ),
                      ],
                    ),
                    const Text(
                      '#MAT-202504-019',
                      style: TextStyle(fontSize: 9, color: Color(0xFF70806F)),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                RichText(
                  text: TextSpan(
                    style: const TextStyle(fontSize: 11, color: Color(0xFF1B2C1A)),
                    children: [
                      const TextSpan(text: 'Sire: ', style: TextStyle(color: Color(0xFF70806F))),
                      TextSpan(text: sire, style: const TextStyle(fontWeight: FontWeight.w600)),
                      const TextSpan(text: ' × '),
                      const TextSpan(text: 'Dam: ', style: TextStyle(color: Color(0xFF70806F))),
                      TextSpan(text: dam, style: const TextStyle(fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Dilaporkan oleh Peternak: $reporter',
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
                  onPressed: () {},
                  icon: const Icon(Icons.edit_note, size: 16, color: Color(0xFF1B2C1A)),
                  label: const Text(
                    'Perbaiki / Tolak',
                    style: TextStyle(color: Color(0xFF1B2C1A), fontSize: 11.5),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    side: const BorderSide(color: Color(0xFFCCDACC)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {},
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
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildKelahiranCardTerverifikasi(
    String id,
    String desc,
    String genderWeight,
    String sire,
    String dam,
    String time,
  ) {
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCEDDC),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.eco_outlined, size: 11, color: Color(0xFF2C432B)),
                    SizedBox(width: 4),
                    Text(
                      'Kelahiran Tercatat • Modul 04',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2C432B),
                      ),
                    ),
                  ],
                ),
              ),
              Text(time, style: const TextStyle(fontSize: 10, color: Color(0xFF70806F))),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE5ECE5),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      id,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: Color(0xFF1B2C1A),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    desc,
                    style: const TextStyle(fontSize: 11, color: Color(0xFF70806F)),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFECEC),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.female, size: 12, color: Color(0xFFBA281C)),
                    const SizedBox(width: 4),
                    Text(
                      genderWeight,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFBA281C),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF5EF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.check_circle_outline, size: 12, color: Color(0xFF2C432B)),
                        SizedBox(width: 4),
                        Text(
                          'Silsilah Terverifikasi Log Kawin',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2C432B),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '#MAT-202504-019',
                      style: TextStyle(fontSize: 9, color: Color(0xFF70806F)),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                RichText(
                  text: TextSpan(
                    style: const TextStyle(fontSize: 11, color: Color(0xFF1B2C1A)),
                    children: [
                      const TextSpan(text: 'Sire: ', style: TextStyle(color: Color(0xFF70806F))),
                      TextSpan(text: sire, style: const TextStyle(fontWeight: FontWeight.w600)),
                      const TextSpan(text: ' × '),
                      const TextSpan(text: 'Dam: ', style: TextStyle(color: Color(0xFF70806F))),
                      TextSpan(text: dam, style: const TextStyle(fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Format Ear Tag ID telah tervalidasi otomatis oleh sistem.',
                  style: TextStyle(
                    fontSize: 9.5,
                    color: Color(0xFF70806F),
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.close, size: 15, color: Color(0xFF1B2C1A)),
                  label: const Text(
                    'Tolak Entri',
                    style: TextStyle(color: Color(0xFF1B2C1A), fontSize: 11.5),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    side: const BorderSide(color: Color(0xFFCCDACC)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {},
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
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildManualInputCard(
    String id,
    String breed,
    String genderWeight,
    String sire,
    String dam,
    String time,
  ) {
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF5EF),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.person_outline, size: 11, color: Color(0xFF2C432B)),
                    SizedBox(width: 4),
                    Text(
                      'Input Peternak Manual',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2C432B),
                      ),
                    ),
                  ],
                ),
              ),
              Text(time, style: const TextStyle(fontSize: 10, color: Color(0xFF70806F))),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE5ECE5),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      id,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                        color: Color(0xFF1B2C1A),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    breed,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1B2C1A),
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCEDDC),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.male, size: 12, color: Color(0xFF2C432B)),
                    const SizedBox(width: 4),
                    Text(
                      genderWeight,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2C432B),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF9FCF9),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFD4E3D4)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.tune, size: 12, color: Color(0xFF2C432B)),
                        SizedBox(width: 4),
                        Text(
                          'KONFIRMASI SILSILAH MANUAL',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2C432B),
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDCEDDC),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Perlu Review',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2C432B),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Sire (Pejantan)',
                            style: TextStyle(fontSize: 9.5, color: Color(0xFF70806F)),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFFCCDACC)),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  sire,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF1B2C1A),
                                  ),
                                ),
                                const Icon(Icons.arrow_drop_down, size: 16),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Dam (Induk)',
                            style: TextStyle(fontSize: 9.5, color: Color(0xFF70806F)),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFFCCDACC)),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  dam,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF1B2C1A),
                                  ),
                                ),
                                const Icon(Icons.arrow_drop_down, size: 16),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.warning_amber_rounded, size: 13, color: Color(0xFFE6A74C)),
                    SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        'Silsilah diinput manual oleh peternak. Pastikan eartag fisik dan buku kandang cocok sebelum approve.',
                        style: TextStyle(fontSize: 9.5, color: Color(0xFF70806F)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.refresh, size: 15, color: Color(0xFF1B2C1A)),
                  label: const Text(
                    'Minta Revisi',
                    style: TextStyle(color: Color(0xFF1B2C1A), fontSize: 11.5),
                  ),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    side: const BorderSide(color: Color(0xFFCCDACC)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.check, size: 16, color: Colors.white),
                  label: const Text(
                    'Verifikasi Silsilah',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2C432B),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOutcrossCard(
    String id,
    String breed,
    String genderWeight,
    String sire,
    String dam,
    String time,
  ) {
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF5EF),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.person_outline, size: 11, color: Color(0xFF2C3E2B)),
                    SizedBox(width: 4),
                    Text(
                      'Input Peternak Manual',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF2C3E2B),
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                time,
                style: const TextStyle(fontSize: 10, color: Color(0xFF70806F)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFE5ECE5),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      id,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 11.5,
                        color: Color(0xFF1B2C1A),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    breed,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1B2C1A),
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFECEC),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.female, size: 12, color: Color(0xFFBA281C)),
                    const SizedBox(width: 4),
                    Text(
                      genderWeight,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFBA281C),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF2F7F2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'REKAM SILSILAH ASAL',
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF4A5E48),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('SIRE', style: TextStyle(fontSize: 8.5, color: Color(0xFF70806F))),
                          const SizedBox(height: 2),
                          Text(
                            '[ $sire ]',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1B2C1A),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('DAM', style: TextStyle(fontSize: 8.5, color: Color(0xFF70806F))),
                          const SizedBox(height: 2),
                          Text(
                            dam,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1B2C1A),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Kekerabatan akan dihitung sebagai outcross/foundation stock.',
                  style: TextStyle(fontSize: 9.5, color: Color(0xFF6B7A6A)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.block, size: 15, color: Color(0xFF1B2C1A)),
                  label: const Text('Tolak', style: TextStyle(color: Color(0xFF1B2C1A), fontSize: 12)),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    side: const BorderSide(color: Color(0xFFCCDACC)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.check, size: 16, color: Colors.white),
                  label: const Text(
                    'Verifikasi',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2C432B),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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
