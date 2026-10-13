import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class CatatPerkawinanScreen extends StatefulWidget {
  const CatatPerkawinanScreen({super.key});

  @override
  State<CatatPerkawinanScreen> createState() => _CatatPerkawinanScreenState();
}

class _CatatPerkawinanScreenState extends State<CatatPerkawinanScreen> {
  final TextEditingController _tanggalController = TextEditingController(text: '04/14/2025');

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
            Text('Catat Perkawinan Ba...', style: TextStyle(color: AppTheme.textDark, fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          const Icon(Icons.help_outline, color: AppTheme.textDark),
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
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: AppTheme.tagGreen, borderRadius: BorderRadius.circular(12)), child: const Row(children: [Icon(Icons.grid_4x4, size: 12, color: AppTheme.primaryDark), SizedBox(width: 4), Text('Kandang Pemuliaan A', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.primaryDark))])),
                      const SizedBox(width: 8),
                      Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: AppTheme.tagGrey, borderRadius: BorderRadius.circular(12)), child: const Row(children: [Icon(Icons.calendar_today, size: 12, color: AppTheme.textDark), SizedBox(width: 4), Text('Musim 2024/2025', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.textDark))])),
                    ],
                  ),
                  const SizedBox(height: 16),
                  
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: const Color(0xFFF9FDF9), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE5EBE5))),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.info_outline, size: 20, color: AppTheme.textDark),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'Deklarasi perkawinan aktual di kandang. Entri baru akan otomatis tercatat dengan status "Belum Lapor Kelahiran" pada log riwayat pemuliaan.',
                            style: TextStyle(fontSize: 12, color: AppTheme.textGrey, height: 1.4),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Pejantan Card
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      RichText(text: const TextSpan(style: TextStyle(color: AppTheme.textDark, fontWeight: FontWeight.bold), children: [TextSpan(text: 'Pejantan (Sire) '), TextSpan(text: '*', style: TextStyle(color: Colors.red))])),
                      Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: AppTheme.tagGrey, borderRadius: BorderRadius.circular(12)), child: const Row(children: [Icon(Icons.check_circle_outline, size: 10, color: AppTheme.textDark), SizedBox(width: 4), Text('Jantan • Stock Terverifikasi', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppTheme.textDark))])),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFE5EBE5))),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: AppTheme.tagGreen, borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.male, color: AppTheme.primaryDark, size: 24)),
                            const SizedBox(width: 16),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('RA-0471 (Bima)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                  SizedBox(height: 4),
                                  Text('Garut Komposit • 2 Thn 4 Bln', style: TextStyle(fontSize: 12, color: AppTheme.textGrey)),
                                ],
                              ),
                            ),
                            OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: AppTheme.textGrey),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                backgroundColor: AppTheme.tagGrey,
                              ),
                              onPressed: () {},
                              icon: const Icon(Icons.swap_horiz, size: 16, color: AppTheme.textDark),
                              label: const Text('Ganti', style: TextStyle(color: AppTheme.textDark, fontSize: 12)),
                            ),
                          ],
                        ),
                        const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(color: AppTheme.tagGrey)),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Row(children: [Icon(Icons.circle, size: 8, color: AppTheme.primaryDark), SizedBox(width: 8), Text('Breeding Stock Aktif', style: TextStyle(fontSize: 11, color: AppTheme.textGrey))]),
                            const Text('Bobot: 78.4 kg', style: TextStyle(fontSize: 11, color: AppTheme.textGrey)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text('Hanya menampilkan pejantan dengan status breeding stock aktif & terverifikasi.', style: TextStyle(fontSize: 10, color: AppTheme.textGrey)),
                  const SizedBox(height: 24),
                  
                  // Induk Card
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      RichText(text: const TextSpan(style: TextStyle(color: AppTheme.textDark, fontWeight: FontWeight.bold), children: [TextSpan(text: 'Induk (Dam) '), TextSpan(text: '*', style: TextStyle(color: Colors.red))])),
                      Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: AppTheme.tagGrey, borderRadius: BorderRadius.circular(12)), child: const Row(children: [Icon(Icons.check_circle_outline, size: 10, color: AppTheme.textDark), SizedBox(width: 4), Text('Betina • Stock Terverifikasi', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppTheme.textDark))])),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFE5EBE5))),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: const Color(0xFFFFEAEA), borderRadius: BorderRadius.circular(12)), child: Icon(Icons.female, color: Colors.red.shade900, size: 24)),
                            const SizedBox(width: 16),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('RA-1024 (Laras)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                                  SizedBox(height: 4),
                                  Text('Dorper Cross • 1 Thn 9 Bln', style: TextStyle(fontSize: 12, color: AppTheme.textGrey)),
                                ],
                              ),
                            ),
                            OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: AppTheme.textGrey),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                backgroundColor: AppTheme.tagGrey,
                              ),
                              onPressed: () {},
                              icon: const Icon(Icons.swap_horiz, size: 16, color: AppTheme.textDark),
                              label: const Text('Ganti', style: TextStyle(color: AppTheme.textDark, fontSize: 12)),
                            ),
                          ],
                        ),
                        const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(color: AppTheme.tagGrey)),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Row(children: [Icon(Icons.circle, size: 8, color: AppTheme.primaryDark), SizedBox(width: 8), Text('Breeding Stock Aktif', style: TextStyle(fontSize: 11, color: AppTheme.textGrey))]),
                            const Text('Bobot: 54.2 kg', style: TextStyle(fontSize: 11, color: AppTheme.textGrey)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text('Hanya menampilkan induk betina dengan status breeding stock aktif & terverifikasi.', style: TextStyle(fontSize: 10, color: AppTheme.textGrey)),
                  const SizedBox(height: 24),
                  
                  // Pratinjau Kekerabatan Card
                  Container(
                    decoration: BoxDecoration(color: const Color(0xFFF9FDF9), borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFE5EBE5))),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Container(padding: const EdgeInsets.all(6), decoration: BoxDecoration(color: AppTheme.primaryDark, borderRadius: BorderRadius.circular(8)), child: const Icon(Icons.account_tree_outlined, color: Colors.white, size: 20)),
                                  const SizedBox(width: 12),
                                  const Text('Pratinjau\nKekerabatan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, height: 1.2)),
                                ],
                              ),
                              Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8), decoration: BoxDecoration(color: AppTheme.tagGreen, borderRadius: BorderRadius.circular(16)), child: const Row(children: [Icon(Icons.shield_outlined, size: 14, color: AppTheme.primaryDark), SizedBox(width: 4), Text('Aman (Risiko\nRendah)', style: TextStyle(fontSize: 10, color: AppTheme.primaryDark, fontWeight: FontWeight.bold))])),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.all(16),
                          margin: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE5EBE5))),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Koefisien Inbreeding (F)', style: TextStyle(fontSize: 11, color: AppTheme.textGrey)),
                                  const SizedBox(height: 4),
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.baseline,
                                    textBaseline: TextBaseline.alphabetic,
                                    children: [
                                      const Text('1.56%', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, fontFamily: 'Georgia')),
                                      const SizedBox(width: 8),
                                      Text('(F <\n6.25%)', style: TextStyle(fontSize: 10, color: Colors.green.shade700)),
                                    ],
                                  ),
                                ],
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  const Row(children: [Icon(Icons.check_circle_outline, size: 14, color: AppTheme.primaryDark), SizedBox(width: 4), Text('Ideal Dipasangkan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))]),
                                  const SizedBox(height: 8),
                                  const Text('Jarak Hubungan: Sepupu', style: TextStyle(fontSize: 11, color: AppTheme.textGrey)),
                                  const Text('Jauh', style: TextStyle(fontSize: 11, color: AppTheme.textGrey)),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(Icons.verified_outlined, size: 16, color: AppTheme.primaryDark),
                                  const SizedBox(width: 8),
                                  Expanded(child: RichText(text: const TextSpan(style: TextStyle(color: AppTheme.textDark, fontSize: 12), children: [TextSpan(text: 'Tingkat Kepercayaan Data: '), TextSpan(text: 'Tinggi ', style: TextStyle(fontWeight: FontWeight.bold)), TextSpan(text: '(Silsilah 3 generasi lengkap)')]))),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(color: const Color(0xFFE8F1E8), borderRadius: BorderRadius.circular(8)),
                                child: const Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(Icons.info_outline, size: 14, color: AppTheme.textGrey),
                                    SizedBox(width: 8),
                                    Expanded(child: Text('Kalkulasi otomatis berbasis metode tabular Wright dari silsilah 3 generasi tercatat pada database peternakan. Bukan uji genetik molekuler laboratorium.', style: TextStyle(fontSize: 10, color: AppTheme.textGrey))),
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
                  
                  // Tanggal
                  RichText(text: const TextSpan(style: TextStyle(color: AppTheme.textDark, fontWeight: FontWeight.bold), children: [TextSpan(text: 'Tanggal Perkawinan '), TextSpan(text: '*', style: TextStyle(color: Colors.red))])),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _tanggalController,
                    decoration: InputDecoration(
                      suffixIcon: const Icon(Icons.calendar_today, color: AppTheme.textDark),
                      contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text('Tanggal aktual perkawinan pejantan dan induk berlangsung di kandang.', style: TextStyle(fontSize: 10, color: AppTheme.textGrey)),
                  const SizedBox(height: 24),
                  
                  // Petugas
                  const Text('Petugas Lapangan / Inseminator', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                    decoration: BoxDecoration(color: const Color(0xFFF9FDF9), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE5EBE5))),
                    child: const Row(
                      children: [
                        Icon(Icons.badge_outlined, color: AppTheme.textDark),
                        SizedBox(width: 12),
                        Text('Ahmad Kurniawan (Pawang A)', style: TextStyle(fontSize: 14)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.shield_outlined, size: 16, color: AppTheme.primaryDark),
                      const SizedBox(width: 8),
                      Expanded(child: RichText(text: const TextSpan(style: TextStyle(color: AppTheme.textGrey, fontSize: 10), children: [TextSpan(text: 'Filter Otomatis Sistem: ', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.textDark)), TextSpan(text: 'Hanya domba dengan atribut silsilah aktif yang dapat dipasangkan. Domba afkir atau non-breeding tidak akan muncul dalam opsi pemuliaan.')]))),
                    ],
                  ),
                ],
              ),
            ),
          ),
          
          // Bottom Bar
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.backgroundLight,
              border: const Border(top: BorderSide(color: Color(0xFFE5EBE5))),
            ),
            child: Row(
              children: [
                Expanded(
                  flex: 1,
                  child: TextButton(
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: AppTheme.tagGrey,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Batal', style: TextStyle(color: AppTheme.textDark, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: AppTheme.primaryDark,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () {},
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.person_add_alt_1_outlined, color: Colors.white, size: 18),
                        SizedBox(width: 8),
                        Text('Simpan Perkawinan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ],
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
