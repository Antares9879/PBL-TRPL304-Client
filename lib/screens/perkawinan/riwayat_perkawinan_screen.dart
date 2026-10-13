import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import 'lapor_kelahiran_screen.dart';

class RiwayatPerkawinanScreen extends StatefulWidget {
  const RiwayatPerkawinanScreen({super.key});

  @override
  State<RiwayatPerkawinanScreen> createState() => _RiwayatPerkawinanScreenState();
}

class _RiwayatPerkawinanScreenState extends State<RiwayatPerkawinanScreen> {
  String _selectedFilter = 'Semua';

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
        title: const Text('Riwayat Perkawinan', style: TextStyle(color: AppTheme.textDark, fontWeight: FontWeight.bold)),
        actions: [
          const Icon(Icons.search, color: AppTheme.textDark),
          const SizedBox(width: 16),
          const Icon(Icons.tune, color: AppTheme.textDark),
          const SizedBox(width: 16),
          CircleAvatar(
            backgroundColor: AppTheme.primaryDark,
            radius: 16,
            child: const Icon(Icons.person, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                RichText(
                  text: const TextSpan(
                    style: TextStyle(color: AppTheme.textGrey, fontSize: 12),
                    children: [
                      TextSpan(text: 'Total '),
                      TextSpan(text: '28', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textDark)),
                      TextSpan(text: ' Catatan Aktif & Arsip'),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: AppTheme.tagGrey, borderRadius: BorderRadius.circular(12)),
                  child: const Text('Musim 2024/2025', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.textGrey)),
                ),
              ],
            ),
          ),
          
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Cari tag pejantan/induk (cth: RA-0471)...',
                prefixIcon: const Icon(Icons.search, color: AppTheme.textGrey),
                suffixIcon: const Icon(Icons.close, color: AppTheme.textGrey),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                filled: true,
                fillColor: Colors.white,
              ),
            ),
          ),
          const SizedBox(height: 16),
          
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Row(
              children: [
                _buildFilterChip('Semua', '28'),
                const SizedBox(width: 8),
                _buildFilterChip('Belum Lapor Kelahiran', '4'),
                const SizedBox(width: 8),
                _buildFilterChip('Menunggu Verifikasi', '2'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE8F1E8),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.verified_user_outlined, color: AppTheme.primaryDark, size: 20),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Verifikasi Silsilah Otomatis', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                            SizedBox(height: 4),
                            Text('Kelahiran yang dilaporkan mandiri akan otomatis membentuk draf pohon silsilah sebelum diverifikasi oleh Admin Breeding.', style: TextStyle(fontSize: 11, color: AppTheme.textGrey, height: 1.4)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                
                _buildCardBelumLapor(context, 'RA-0471', 'Bima', 'RA-1024', 'Laras', 'Ahmad K.', 'MAT-202504-019'),
                const SizedBox(height: 16),
                
                _buildCardMenungguVerifikasi('RA-0312', 'Arga', 'RA-0988', 'Sari', '04 Feb 2025', '03 Jul 2025'),
                const SizedBox(height: 16),
                
                _buildCardTerverifikasi('RA-0199', 'Gatot', 'RA-0881', 'Mega', '02 Okt 2024', '28 Feb 2025'),
                const SizedBox(height: 80), // Padding for FAB
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppTheme.primaryDark,
        onPressed: () {},
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildFilterChip(String label, String count) {
    final isSelected = _selectedFilter == label;
    return GestureDetector(
      onTap: () => setState(() => _selectedFilter = label),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryDark : AppTheme.tagGrey,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : AppTheme.textDark,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                fontSize: 12,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: isSelected ? Colors.white.withOpacity(0.2) : Colors.black.withOpacity(0.05),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(count, style: TextStyle(fontSize: 10, color: isSelected ? Colors.white : AppTheme.textDark, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCardBelumLapor(BuildContext context, String sireId, String sireName, String damId, String damName, String peternak, String id) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFE5EBE5))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(text: TextSpan(style: const TextStyle(color: AppTheme.textDark, fontSize: 16), children: [TextSpan(text: sireId, style: const TextStyle(fontWeight: FontWeight.bold)), TextSpan(text: ' ($sireName ♂) ×')])),
                  RichText(text: TextSpan(style: const TextStyle(color: AppTheme.textDark, fontSize: 16), children: [TextSpan(text: damId, style: const TextStyle(fontWeight: FontWeight.bold)), TextSpan(text: ' ($damName ♀)')])),
                ],
              ),
              Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: AppTheme.tagGrey, borderRadius: BorderRadius.circular(12)), child: const Row(children: [Icon(Icons.hourglass_empty, size: 10, color: AppTheme.textDark), SizedBox(width: 4), Text('BELUM LAPOR', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppTheme.textDark))])),
            ],
          ),
          const SizedBox(height: 16),
          Container(height: 48, decoration: BoxDecoration(color: AppTheme.backgroundLight, borderRadius: BorderRadius.circular(12))), // Placeholder
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(children: [const Icon(Icons.assignment_ind_outlined, size: 14, color: AppTheme.textGrey), const SizedBox(width: 4), Text('Peternak: $peternak', style: const TextStyle(fontSize: 11, color: AppTheme.textGrey))]),
              Text('ID: $id', style: const TextStyle(fontSize: 10, color: AppTheme.tagGrey, fontWeight: FontWeight.bold)), // Tag grey is a bit light, let's use textGrey
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (context) => const LaporKelahiranScreen()));
              },
              icon: const Icon(Icons.child_friendly_outlined, size: 16),
              label: const Text('Laporkan Kelahiran Anak', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardMenungguVerifikasi(String sireId, String sireName, String damId, String damName, String kawin, String lahir) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFE5EBE5))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.calendar_month, size: 14, color: AppTheme.textGrey), const SizedBox(width: 4),
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(kawin.split(' ')[0], style: const TextStyle(fontSize: 11, color: AppTheme.textGrey)), Text('${kawin.split(' ')[1]} ${kawin.split(' ')[2]}', style: const TextStyle(fontSize: 11, color: AppTheme.textGrey))]),
                  const Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Icon(Icons.circle, size: 4, color: AppTheme.textGrey)),
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Lahir 03', style: TextStyle(fontSize: 11, color: AppTheme.textGrey)), const Text('Jul 2025', style: TextStyle(fontSize: 11, color: AppTheme.textGrey))]),
                ],
              ),
              Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: AppTheme.tagGreen, borderRadius: BorderRadius.circular(12)), child: const Row(children: [Icon(Icons.hourglass_bottom, size: 10, color: AppTheme.primaryDark), SizedBox(width: 4), Text('MENUNGGU VERIFIKASI', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppTheme.primaryDark))])),
            ],
          ),
          const SizedBox(height: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RichText(text: TextSpan(style: const TextStyle(color: AppTheme.textDark, fontSize: 16), children: [TextSpan(text: sireId, style: const TextStyle(fontWeight: FontWeight.bold)), TextSpan(text: ' ($sireName ♂) ×')])),
              RichText(text: TextSpan(style: const TextStyle(color: AppTheme.textDark, fontSize: 16), children: [TextSpan(text: damId, style: const TextStyle(fontWeight: FontWeight.bold)), TextSpan(text: ' ($damName ♀)')])),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppTheme.backgroundLight, borderRadius: BorderRadius.circular(12)),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(children: [Icon(Icons.people, size: 16, color: AppTheme.primaryDark), SizedBox(width: 8), Text('Hasil: 2 Anak Lahir (Kembar)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11))]),
                    Text('Draf Siap', style: TextStyle(fontSize: 10, color: AppTheme.textGrey, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('RA-1204', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)), const Icon(Icons.male, size: 12)]), const SizedBox(height: 4), const Text('Jantan • 3.8 kg', style: TextStyle(fontSize: 10, color: AppTheme.textGrey))]))),
                    const SizedBox(width: 8),
                    Expanded(child: Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('RA-1205', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)), const Icon(Icons.female, size: 12)]), const SizedBox(height: 4), const Text('Betina • 3.4 kg', style: TextStyle(fontSize: 10, color: AppTheme.textGrey))]))),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(children: [Icon(Icons.hourglass_empty, size: 14, color: AppTheme.textGrey), SizedBox(width: 4), Text('Ditelaah Admin Breeding', style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: AppTheme.textGrey))]),
              const Text('Lihat Detail Draf >', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.primaryDark)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCardTerverifikasi(String sireId, String sireName, String damId, String damName, String kawin, String lahir) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFE5EBE5))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  const Icon(Icons.check, size: 14, color: AppTheme.textGrey), const SizedBox(width: 4),
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(kawin.split(' ')[0], style: const TextStyle(fontSize: 11, color: AppTheme.textGrey)), Text('${kawin.split(' ')[1]} ${kawin.split(' ')[2]}', style: const TextStyle(fontSize: 11, color: AppTheme.textGrey))]),
                  const Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Icon(Icons.circle, size: 4, color: AppTheme.textGrey)),
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Lahir 28', style: TextStyle(fontSize: 11, color: AppTheme.textGrey)), const Text('Feb 2025', style: TextStyle(fontSize: 11, color: AppTheme.textGrey))]),
                ],
              ),
              Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: AppTheme.primaryDark, borderRadius: BorderRadius.circular(12)), child: const Row(children: [Icon(Icons.verified, size: 10, color: Colors.white), SizedBox(width: 4), Text('TERVERIFIKASI', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white))])),
            ],
          ),
          const SizedBox(height: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RichText(text: TextSpan(style: const TextStyle(color: AppTheme.textDark, fontSize: 16), children: [TextSpan(text: sireId, style: const TextStyle(fontWeight: FontWeight.bold)), TextSpan(text: ' ($sireName ♂) ×')])),
              RichText(text: TextSpan(style: const TextStyle(color: AppTheme.textDark, fontSize: 16), children: [TextSpan(text: damId, style: const TextStyle(fontWeight: FontWeight.bold)), TextSpan(text: ' ($damName ♀)')])),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppTheme.backgroundLight, borderRadius: BorderRadius.circular(12)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: AppTheme.tagGreen, shape: BoxShape.circle), child: const Text('1x', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.primaryDark))),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('1 Anak Lahir (Tunggal)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11)),
                      SizedBox(height: 2),
                      Text('Tag: RA-1201 ♂ • 4.1 kg • Kondisi Prima', style: TextStyle(fontSize: 10, color: AppTheme.textGrey)),
                      SizedBox(height: 8),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.account_tree_outlined, size: 12, color: AppTheme.textGrey),
                          SizedBox(width: 4),
                          Expanded(child: Text('Telah terdaftar resmi di Pohon Silsilah & Registri Ternak', style: TextStyle(fontSize: 10, color: AppTheme.textGrey))),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(children: [Icon(Icons.circle, size: 8, color: AppTheme.primaryDark), SizedBox(width: 4), Text('Silsilah Aktif ID-884', style: TextStyle(fontSize: 11, color: AppTheme.textDark))]),
              const Text('Lihat Rekam Silsilah >', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.textDark)),
            ],
          ),
        ],
      ),
    );
  }
}
