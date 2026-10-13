import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class RekomendasiGabunganScreen extends StatelessWidget {
  const RekomendasiGabunganScreen({super.key});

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
            Text('Rekomendasi Gabung...', style: TextStyle(color: AppTheme.textDark, fontSize: 16, fontWeight: FontWeight.bold)),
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
                    Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: AppTheme.tagGreen, borderRadius: BorderRadius.circular(12)), child: const Row(children: [Icon(Icons.balance, size: 12, color: AppTheme.primaryDark), SizedBox(width: 4), Text('MODE 3 - GABUNGAN', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppTheme.primaryDark))])),
                    const Row(children: [Icon(Icons.science_outlined, size: 12, color: AppTheme.textGrey), SizedBox(width: 4), Text('Algoritma Pembobotan', style: TextStyle(fontSize: 10, color: AppTheme.textGrey))]),
                  ],
                ),
                const SizedBox(height: 16),
                
                // Target Induk
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFE5EBE5))),
                  child: Row(
                    children: [
                      Container(width: 48, height: 48, decoration: BoxDecoration(color: const Color(0xFFFFEAEA), borderRadius: BorderRadius.circular(8)), child: Icon(Icons.female, color: Colors.red.shade900)),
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
                          ],
                        ),
                      ),
                      Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: AppTheme.backgroundLight, borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.swap_horiz, size: 20)),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                
                const Text('Pilih Preset Bobot', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildPresetChip('Aman & Seimbang', 'Kekerabatan 50%, Mutu 50%', true),
                      const SizedBox(width: 8),
                      _buildPresetChip('Mutu Cepat', 'Kekerabatan 25%, Mutu 75%', false),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                
                _buildCandidateCard(1, 'RA-0471', 'Bima', '92.5', '0.00% (Aman)', 'Dorper Fullblood • 2.4 Thn', 'Bobot: 78.5 kg • BCS: 4.0'),
                _buildCandidateCard(2, 'RA-0312', 'Arga', '88.4', '0.78% (Aman)', 'Garut Komposit • 2.8 Thn', 'Bobot: 71.2 kg • BCS: 3.8'),
                _buildCandidateCard(3, 'RA-0589', 'Baron', '81.2', '1.56% (Aman)', 'Dorper F2 Cross • 2.1 Thn', 'Bobot: 66.8 kg • BCS: 3.5'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPresetChip(String title, String subtitle, bool isSelected) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFF1E3A2B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: isSelected ? null : Border.all(color: const Color(0xFFE5EBE5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(color: isSelected ? Colors.white : AppTheme.textDark, fontWeight: FontWeight.bold, fontSize: 12)),
          const SizedBox(height: 2),
          Text(subtitle, style: TextStyle(color: isSelected ? Colors.white70 : AppTheme.textGrey, fontSize: 10)),
        ],
      ),
    );
  }

  Widget _buildCandidateCard(int rank, String tagId, String name, String score, String fValue, String subtitle, String desc) {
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
                    Text('$tagId ($name)', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, fontFamily: 'Georgia')),
                    const SizedBox(height: 4),
                    Text(subtitle, style: const TextStyle(fontSize: 11, color: AppTheme.textGrey)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const Text('Skor Mutu', style: TextStyle(fontSize: 9, color: AppTheme.textGrey, fontWeight: FontWeight.bold)),
                  Text(score, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, fontFamily: 'Georgia', color: AppTheme.primaryDark)),
                ],
              ),
            ],
          ),
          const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(color: Color(0xFFE5EBE5))),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(desc, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
              Row(
                children: [
                  const Text('Inbreeding: ', style: TextStyle(fontSize: 11, color: AppTheme.textGrey)),
                  Text(fValue, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.green)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
