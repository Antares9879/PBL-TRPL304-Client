import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class CekManualScreen extends StatefulWidget {
  const CekManualScreen({super.key});

  @override
  State<CekManualScreen> createState() => _CekManualScreenState();
}

class _CekManualScreenState extends State<CekManualScreen> {
  bool _hasResult = false; // Toggle to true to see the result UI

  @override
  Widget build(BuildContext context) {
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
            Text('SMART BREEDING', style: TextStyle(color: AppTheme.primaryDark, fontSize: 10, fontWeight: FontWeight.bold)),
            Text('Cek Kekerabatan Pasangan', style: TextStyle(color: AppTheme.textDark, fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: CircleAvatar(
              backgroundColor: AppTheme.primaryDark,
              radius: 16,
              child: const Icon(Icons.person, color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: AppTheme.tagGreen, borderRadius: BorderRadius.circular(12)),
              child: const Text('MODE 1 • CEK PASANGAN SPESIFIK', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.primaryDark)),
            ),
            const SizedBox(height: 16),
            const Text('Evaluasi Risiko Perkawinan Sekerabat', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, fontFamily: 'Georgia')),
            const SizedBox(height: 8),
            const Text('Pilih 1 kandidat pejantan dan 1 kandidat induk untuk menghitung estimasi koefisien inbreeding (F) berdasarkan metode tabular Wright.', style: TextStyle(fontSize: 12, color: AppTheme.textGrey, height: 1.5)),
            const SizedBox(height: 24),
            
            // Input Selection Box
            Stack(
              clipBehavior: Clip.none,
              children: [
                Column(
                  children: [
                    _buildCandidateCard('KANDIDAT PEJANTAN (SIRE)', 'RA-0471', 'Bima', 'Garut Komposit • 2.4 Thn • 78.5kg', 'assets/domba_placeholder.png'),
                    const SizedBox(height: 16),
                    _buildCandidateCard('KANDIDAT INDUK (DAM)', 'RA-1024', 'Laras', 'Dorper Cross • 1.9 Thn • 54.2kg', 'assets/domba_placeholder.png'),
                  ],
                ),
                Positioned(
                  top: 96,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: AppTheme.primaryDark,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.merge_type, color: Colors.white, size: 16),
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  setState(() => _hasResult = true);
                },
                icon: const Icon(Icons.calculate_outlined),
                label: const Text('Cek Kekerabatan Sekarang', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ),
            
            if (_hasResult) ...[
              const SizedBox(height: 32),
              _buildResultBox(),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Validasi Pohon Silsilah Terpisah', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text('Modul 02', style: TextStyle(fontSize: 12, color: AppTheme.textGrey)),
                ],
              ),
              const SizedBox(height: 12),
              _buildPedigreeLinkCard('Silsilah Pejantan: RA-0471 (Bima)', 'Lihat 3 generasi lengkap tetua jantan'),
              _buildPedigreeLinkCard('Silsilah Induk: RA-1024 (Laras)', 'Lihat 3 generasi lengkap tetua betina'),
              
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: const Color(0xFFE8F1E8), borderRadius: BorderRadius.circular(16)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.info_outline, size: 20),
                        const SizedBox(width: 8),
                        const Text('Transparansi Kalkulasi & Batasan\nMetodologi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text('Estimasi koefisien inbreeding (F) dihitung otomatis berbasis metode tabular Wright dari silsilah tercatat pada database Rahayu Agro Farm, bukan hasil uji genetik molekuler laboratorium. Silsilah dangkal atau tetua luar yang tidak lengkap dapat membuat nilai F terhitung lebih rendah dari kemungkinan sebenarnya di lapangan.', style: TextStyle(fontSize: 11, color: AppTheme.textGrey, height: 1.4)),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
                      child: const Row(
                        children: [
                          Icon(Icons.description_outlined, size: 16, color: AppTheme.primaryDark),
                          SizedBox(width: 8),
                          Text('Algoritma: Wright\'s Relationship Matrix (Tabular A-\nMatrix) v2.4', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCandidateCard(String title, String tagId, String name, String subtitle, String imgPath) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5EBE5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.circle, size: 8, color: AppTheme.primaryDark),
                  const SizedBox(width: 8),
                  Text(title, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: AppTheme.tagGreen, borderRadius: BorderRadius.circular(12)),
                child: const Text('Breeding Aktif', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppTheme.primaryDark)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: AppTheme.tagGrey,
                ),
                child: const Icon(Icons.pets, color: Colors.white), // Placeholder image
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(
                      text: TextSpan(
                        style: const TextStyle(color: AppTheme.textDark, fontFamily: 'Georgia', fontSize: 16),
                        children: [
                          TextSpan(text: '$tagId ', style: const TextStyle(fontWeight: FontWeight.bold)),
                          TextSpan(text: '($name)', style: const TextStyle(fontSize: 14)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(subtitle, style: const TextStyle(fontSize: 11, color: AppTheme.textGrey)),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: AppTheme.backgroundLight, borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.swap_horiz, size: 20, color: AppTheme.textDark),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildResultBox() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5EBE5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: AppTheme.tagGreen, borderRadius: BorderRadius.circular(12)),
                      child: Row(
                        children: [
                          Icon(Icons.circle, size: 8, color: Colors.green.shade700),
                          const SizedBox(width: 4),
                          Text('AMAN (RISIKO RENDAH) | F ≤ 3.125%', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.green.shade900)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: AppTheme.backgroundLight, borderRadius: BorderRadius.circular(12)),
                      child: const Row(
                        children: [
                          Icon(Icons.check_circle_outline, size: 12, color: AppTheme.primaryDark),
                          SizedBox(width: 4),
                          Text('Silsilah 3 Gen Lengkap', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppTheme.primaryDark)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Text('KOEFISIEN INBREEDING (F)', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('F = 1.56%', style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold, fontFamily: 'Georgia', color: AppTheme.textDark)),
                const SizedBox(height: 8),
                RichText(
                  text: const TextSpan(
                    style: TextStyle(color: AppTheme.textDark, fontSize: 13),
                    children: [
                      TextSpan(text: 'Hubungan Kekerabatan: '),
                      TextSpan(text: 'Sepupu Jauh', style: TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                const Text('(Dua pasang kakek/nenek berbeda silsilah langsung)', style: TextStyle(fontSize: 11, color: AppTheme.textGrey)),
                const SizedBox(height: 24),
                
                // Progress Bar
                Row(
                  children: [
                    Expanded(flex: 3, child: Container(height: 8, color: AppTheme.tagGreen)),
                    Expanded(flex: 3, child: Container(height: 8, color: Colors.orange.shade200)),
                    Expanded(flex: 4, child: Container(height: 8, color: AppTheme.tagRed)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(flex: 3, child: Column(children: [const Icon(Icons.arrow_drop_up, size: 16), Text('Aman\n0-3.12%', textAlign: TextAlign.center, style: TextStyle(fontSize: 9, color: Colors.green.shade900, fontWeight: FontWeight.bold))])),
                    Expanded(flex: 3, child: Column(children: [const SizedBox(height: 16), Text('Waspada\n3.13-6.25%', textAlign: TextAlign.center, style: TextStyle(fontSize: 9, color: Colors.orange.shade900, fontWeight: FontWeight.bold))])),
                    Expanded(flex: 4, child: Column(children: [const SizedBox(height: 16), Text('Berisiko\n> 6.25%', textAlign: TextAlign.center, style: TextStyle(fontSize: 9, color: Colors.red.shade900, fontWeight: FontWeight.bold))])),
                  ],
                ),
              ],
            ),
          ),
          
          Container(
            padding: const EdgeInsets.all(20),
            color: const Color(0xFFF9FDF9),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: AppTheme.backgroundLight, borderRadius: BorderRadius.circular(8)),
                      child: const Icon(Icons.account_tree_outlined, size: 20, color: AppTheme.primaryDark),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('TETUA BERSAMA (COMMON ANCESTOR)', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppTheme.primaryDark)),
                          SizedBox(height: 4),
                          Text('RA-0102 (Raden)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          SizedBox(height: 4),
                          Text('Terdeteksi pada silsilah generasi ke-3 dari jalur kakek pejantan dan nenek induk.', style: TextStyle(fontSize: 11, color: AppTheme.textGrey)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(color: AppTheme.primaryDark, borderRadius: BorderRadius.circular(8)),
                      child: const Icon(Icons.thumb_up_outlined, size: 20, color: Colors.white),
                    ),
                    const SizedBox(width: 16),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('REKOMENDASI PEMULIAAN', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppTheme.primaryDark)),
                          SizedBox(height: 4),
                          Text('Layak Dipasangkan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          SizedBox(height: 4),
                          Text('Nilai inbreeding terkontrol (≤ 3.125%), risiko depresi inbreeding dan penurunan vitalitas cempe minimal.', style: TextStyle(fontSize: 11, color: AppTheme.textGrey)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPedigreeLinkCard(String title, String subtitle) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5EBE5)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(color: AppTheme.backgroundLight, borderRadius: BorderRadius.circular(8)),
            child: const Icon(Icons.people_outline, size: 16, color: AppTheme.primaryDark),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                const SizedBox(height: 4),
                Text(subtitle, style: const TextStyle(fontSize: 11, color: AppTheme.textGrey)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppTheme.textGrey),
        ],
      ),
    );
  }
}
