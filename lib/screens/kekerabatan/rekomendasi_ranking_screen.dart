import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class RekomendasiRankingScreen extends StatelessWidget {
  const RekomendasiRankingScreen({super.key});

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
            Text('RAHAYU AGRO FARM', style: TextStyle(color: AppTheme.primaryDark, fontSize: 10, fontWeight: FontWeight.bold)),
            Text('Rekomendasi Pasangan...', style: TextStyle(color: AppTheme.textDark, fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          CircleAvatar(
            backgroundColor: AppTheme.primaryDark,
            radius: 14,
            child: const Icon(Icons.person, color: Colors.white, size: 18),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20.0),
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: AppTheme.tagGreen, borderRadius: BorderRadius.circular(12)), child: const Row(children: [Icon(Icons.format_list_numbered, size: 12, color: AppTheme.primaryDark), SizedBox(width: 4), Text('MODE 2 - REKOMENDASI RANKING', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppTheme.primaryDark))])),
                    const Row(children: [Icon(Icons.science_outlined, size: 12, color: AppTheme.textGrey), SizedBox(width: 4), Text('Algoritma Wright', style: TextStyle(fontSize: 10, color: AppTheme.textGrey))]),
                  ],
                ),
                const SizedBox(height: 16),
                
                // Selected Target Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFE5EBE5))),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(width: 48, height: 48, decoration: BoxDecoration(color: AppTheme.tagGrey, borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.pets, color: Colors.white)),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('RA-1024 (Laras)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, fontFamily: 'Georgia')),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2), decoration: BoxDecoration(color: AppTheme.tagGreen, borderRadius: BorderRadius.circular(8)), child: const Text('Dorper Cross', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppTheme.primaryDark))),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                const Text('1.9 Thn • 54.2kg • Breeding Aktif', style: TextStyle(fontSize: 11, color: AppTheme.textGrey)),
                              ],
                            ),
                          ),
                          Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: AppTheme.backgroundLight, borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.swap_horiz, size: 20)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: const Color(0xFFF9FDF9), borderRadius: BorderRadius.circular(8)),
                        child: const Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.search, size: 16, color: AppTheme.primaryDark),
                            SizedBox(width: 8),
                            Expanded(child: Text('Mencari seluruh kandidat Pejantan (Sire) aktif lawan jenis, diurutkan dari risiko inbreeding (F) terendah.', style: TextStyle(fontSize: 11, color: AppTheme.textGrey))),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                
                // Search & Filter
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Cari eartag/nama pejantan...',
                    prefixIcon: const Icon(Icons.search, color: AppTheme.textGrey),
                    suffixIcon: const Icon(Icons.tune, color: AppTheme.textGrey),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterChip('Semua Kandidat', '48', true),
                      const SizedBox(width: 8),
                      _buildFilterChip('Aman (F ≤ 3.125%)', '38', false, color: Colors.green),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(children: [Icon(Icons.sort, size: 14, color: AppTheme.textGrey), SizedBox(width: 4), Text('Urutan: F Terendah → Tertinggi', style: TextStyle(fontSize: 10, color: AppTheme.textGrey, fontWeight: FontWeight.bold))]),
                    const Text('Matriks Wright 100% Cocok', style: TextStyle(fontSize: 10, color: AppTheme.textGrey)),
                  ],
                ),
                const SizedBox(height: 16),
                
                // Candidates
                _buildCandidateCard(1, 'RA-0471', 'Bima', 'Dorper Fullblood • 2.4 Thn', 'Bobot: 78.5 kg • Skor BCS: 4.0', '0.00%', 'Tanpa Garis Kerabat', 'Tidak Sekeluarga', 'AMAN (BEBAS INBREEDING)', Colors.green),
                _buildCandidateCard(2, 'RA-0312', 'Arga', 'Garut Komposit • 2.8 Thn', 'Bobot: 71.2 kg • Skor BCS: 3.8', '0.78%', 'Sangat Rendah', 'Sepupu Tingkat 2', 'AMAN (RISIKO MINIMAL)', Colors.green),
                _buildCandidateCard(3, 'RA-0589', 'Baron', 'Dorper F2 Cross • 2.1 Thn', 'Bobot: 66.8 kg • Skor BCS: 3.5', '1.56%', '≤ 3.125%', 'Sepupu Jauh', 'AMAN', Colors.green),
                _buildCandidateCard(4, 'RA-0205', 'Pramono', 'Merino Cross • 3.2 Thn', 'Bobot: 82.0 kg • Skor BCS: 4.1', '3.91%', 'Batas Kritis', 'Paman Jauh', 'WASPADA (F > 3.125%)', Colors.orange),
                _buildCandidateCard(5, 'RA-0118', 'Halilintar', 'Garut Murni • 3.7 Thn', 'Bobot: 69.4 kg • Skor BCS: 3.7', '6.25%', 'Risiko Depresi', 'Keturunan Segaris', 'BERISIKO TINGGI', Colors.red),
                
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: AppTheme.backgroundLight, borderRadius: BorderRadius.circular(16)),
                  child: Column(
                    children: [
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.circle, size: 6, color: AppTheme.primaryDark),
                          SizedBox(width: 8),
                          Text('Menampilkan 5 dari 48 pejantan breeding stock terverifikasi', style: TextStyle(fontSize: 10, color: AppTheme.textGrey)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(width: double.infinity, child: TextButton.icon(style: TextButton.styleFrom(backgroundColor: const Color(0xFFE8F1E8), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))), onPressed: () {}, icon: const Icon(Icons.keyboard_arrow_down, size: 16, color: AppTheme.textDark), label: const Text('Muat 10 Pejantan Berikutnya', style: TextStyle(color: AppTheme.textDark, fontSize: 12)))),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: const Color(0xFFF9FDF9), borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFE5EBE5))),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.info_outline, size: 16, color: AppTheme.primaryDark),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Metodologi Pemuliaan Wright', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                            SizedBox(height: 4),
                            Text('Kalkulasi ranking berbasis algoritma matriks tabular Sewall Wright dari basis data lokal Rahayu Agro Farm. Silsilah dangkal (< 3 generasi) dapat memengaruhi akurasi estimasi nilai koefisien F.', style: TextStyle(fontSize: 10, color: AppTheme.textGrey, height: 1.4)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String count, bool isSelected, {Color? color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFF1E3A2B) : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: isSelected ? null : Border.all(color: const Color(0xFFE5EBE5)),
      ),
      child: Row(
        children: [
          if (color != null) ...[Icon(Icons.circle, size: 8, color: color), const SizedBox(width: 6)],
          Text(label, style: TextStyle(color: isSelected ? Colors.white : AppTheme.textDark, fontSize: 11, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(color: isSelected ? Colors.white.withOpacity(0.2) : Colors.black.withOpacity(0.05), borderRadius: BorderRadius.circular(10)),
            child: Text(count, style: TextStyle(fontSize: 9, color: isSelected ? Colors.white : AppTheme.textDark, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildCandidateCard(int rank, String tagId, String name, String subtitle, String desc, String fValue, String fDesc, String relation, String status, Color statusColor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFE5EBE5))),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: const Color(0xFFE8F1E8), borderRadius: BorderRadius.circular(12)), child: Text('$rank', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.primaryDark))),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('$tagId\n($name)', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, fontFamily: 'Georgia', height: 1.2)),
                  ],
                ),
              ),
              Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6), decoration: BoxDecoration(color: statusColor.withOpacity(0.2), borderRadius: BorderRadius.circular(12)), child: Row(children: [Icon(statusColor == Colors.green ? Icons.shield_outlined : Icons.warning_amber_outlined, size: 12, color: statusColor.withOpacity(0.8)), const SizedBox(width: 4), Text(status, style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: statusColor.withOpacity(0.8)))])),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(width: 48, height: 48, decoration: BoxDecoration(color: AppTheme.tagGrey, borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.pets, color: Colors.white)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(subtitle, style: const TextStyle(fontSize: 11, color: AppTheme.textDark)),
                    const SizedBox(height: 2),
                    Text(desc, style: const TextStyle(fontSize: 11, color: AppTheme.textDark, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    const Row(children: [Icon(Icons.verified_outlined, size: 10, color: AppTheme.textGrey), SizedBox(width: 4), Text('Kepercayaan Tinggi (Silsilah 3-Gen Lengkap)', style: TextStyle(fontSize: 9, color: AppTheme.textGrey))]),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFFF9FDF9), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE5EBE5))),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('KOEFISIEN INBREEDING (F)', style: TextStyle(fontSize: 9, color: AppTheme.textGrey, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(fValue, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, fontFamily: 'Georgia', color: statusColor.withOpacity(0.8))),
                        const SizedBox(width: 4),
                        Text('($fDesc)', style: const TextStyle(fontSize: 9, color: AppTheme.textGrey)),
                      ],
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    const Text('Hubungan Genetik', style: TextStyle(fontSize: 9, color: AppTheme.textGrey)),
                    const SizedBox(height: 4),
                    Text(relation.split(' ').first, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                    if (relation.split(' ').length > 1) Text(relation.split(' ').skip(1).join(' '), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              style: TextButton.styleFrom(backgroundColor: const Color(0xFFE8F1E8), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)), padding: const EdgeInsets.symmetric(vertical: 12)),
              onPressed: () {},
              child: const Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text('Cek Simulasi Pasangan Lengkap', style: TextStyle(color: AppTheme.textDark, fontSize: 12)), Icon(Icons.arrow_forward, size: 16, color: AppTheme.textDark)]),
            ),
          ),
        ],
      ),
    );
  }
}
