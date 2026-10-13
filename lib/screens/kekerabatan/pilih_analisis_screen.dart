import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import 'cek_manual_screen.dart';
import 'rekomendasi_ranking_screen.dart';
import 'rekomendasi_gabungan_screen.dart';

class PilihAnalisisScreen extends StatelessWidget {
  const PilihAnalisisScreen({super.key});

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
            Text('Pilih Jenis Analisis', style: TextStyle(color: AppTheme.textDark, fontSize: 18, fontWeight: FontWeight.bold)),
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
              decoration: BoxDecoration(
                color: AppTheme.tagGreen,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text('MODUL 07 • ANALISIS PEMULIAAN', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.primaryDark)),
            ),
            const SizedBox(height: 16),
            const Text('Pilih Mode Analisis', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, fontFamily: 'Georgia', color: AppTheme.textDark)),
            const SizedBox(height: 8),
            const Text('Tentukan metode evaluasi kekerabatan atau seleksi pasangan breeding stock sesuai kebutuhan seleksi di kandang saat ini.', style: TextStyle(color: AppTheme.textGrey, height: 1.5)),
            const SizedBox(height: 24),

            _buildModeCard(
              context,
              'MODE 1 • CEK MANUAL',
              'Cek Pasangan Spesifik',
              'Cek nilai kekerabatan antara dua individu tertentu yang sudah kamu tentukan.',
              '1 Pejantan (Sire) + 1 Induk (Dam)',
              'Koefisien Inbreeding (F) & Status Risiko (Aman / Waspada / Berisiko)',
              Icons.group_work_outlined,
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const CekManualScreen()));
              }
            ),
            const SizedBox(height: 16),
            
            _buildModeCard(
              context,
              'MODE 2 • REKOMENDASI TUNGGAL',
              'Rekomendasi Ranking',
              'Dari satu individu, lihat daftar kandidat pasangan diurutkan dari risiko kekerabatan terendah.',
              '1 Individu Domba (Jantan atau Betina)',
              'Ranking seluruh lawan jenis aktif terurut dari F terkecil',
              Icons.format_list_numbered,
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const RekomendasiRankingScreen()));
              }
            ),
            const SizedBox(height: 16),

            _buildModeCard(
              context,
              'MODE 3 • MUTU & SILSILAH',
              'Rekomendasi Gabungan',
              'Ranking kandidat yang menyeimbangkan risiko kekerabatan dengan mutu genetik, bisa atur profil bobot.',
              '1 Individu + Bobot Preferensi (Konservatif / Seimbang / Fokus Mutu)',
              'Indeks Gabungan (F + Skor Performa Bobot Sapih & Fekunditas)',
              Icons.balance,
              badgeText: 'Fitur Lengkap',
              onTap: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const RekomendasiGabunganScreen()));
              }
            ),
            const SizedBox(height: 24),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F1E8),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline, size: 20, color: AppTheme.textDark),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('CATATAN TEKNIS METODE', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.textDark)),
                        SizedBox(height: 4),
                        Text('Metode Kalkulasi: Seluruh mode menggunakan metode tabular Wright berbasis data silsilah hingga 3 generasi tercatat. Hasil berupa estimasi risiko matematis, bukan uji genetik molekuler laboratorium.', style: TextStyle(fontSize: 11, color: AppTheme.textGrey, height: 1.4)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModeCard(BuildContext context, String tag, String title, String desc, String input, String output, IconData icon, {String? badgeText, VoidCallback? onTap}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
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
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: AppTheme.backgroundLight, borderRadius: BorderRadius.circular(8)),
                    child: Text(tag, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppTheme.textDark)),
                  ),
                  if (badgeText != null) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: AppTheme.tagGreen, borderRadius: BorderRadius.circular(8)),
                      child: Row(
                        children: [
                          const Icon(Icons.star, size: 10, color: AppTheme.primaryDark),
                          const SizedBox(width: 4),
                          Text(badgeText, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppTheme.primaryDark)),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: AppTheme.tagGreen.withOpacity(0.5), borderRadius: BorderRadius.circular(12)),
                child: Icon(icon, size: 20, color: AppTheme.primaryDark),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textDark)),
          const SizedBox(height: 8),
          Text(desc, style: const TextStyle(fontSize: 13, color: AppTheme.textGrey, height: 1.4)),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppTheme.backgroundLight, borderRadius: BorderRadius.circular(12)),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.input, size: 16, color: AppTheme.primaryDark),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('PARAMETER MASUKAN', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppTheme.primaryDark)),
                          Text(input, style: const TextStyle(fontSize: 11, color: AppTheme.textDark)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.output, size: 16, color: AppTheme.primaryDark),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('KELUARAN ANALISIS', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppTheme.primaryDark)),
                          Text(output, style: const TextStyle(fontSize: 11, color: AppTheme.textDark)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: TextButton(
              style: TextButton.styleFrom(
                backgroundColor: AppTheme.backgroundLight,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              onPressed: onTap ?? () {},
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Pilih Mode Ini', style: TextStyle(color: AppTheme.textDark, fontWeight: FontWeight.bold)),
                  SizedBox(width: 8),
                  Icon(Icons.arrow_forward, size: 16, color: AppTheme.textDark),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
