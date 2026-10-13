import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class LaporKelahiranScreen extends StatefulWidget {
  const LaporKelahiranScreen({super.key});

  @override
  State<LaporKelahiranScreen> createState() => _LaporKelahiranScreenState();
}

class _LaporKelahiranScreenState extends State<LaporKelahiranScreen> {
  int _jumlahAnak = 2; // For demo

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
            Text('Laporkan Kelahiran', style: TextStyle(color: AppTheme.textDark, fontSize: 18, fontWeight: FontWeight.bold)),
            Text('Pairing: #DK-204 (Bima) × #BT-10...', style: TextStyle(color: AppTheme.textGrey, fontSize: 11)),
          ],
        ),
        actions: [
          const Icon(Icons.help_outline, color: AppTheme.textDark),
          const SizedBox(width: 16),
          const Icon(Icons.close, color: AppTheme.textDark),
          const SizedBox(width: 16),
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
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: const Color(0xFFE8F1E8), borderRadius: BorderRadius.circular(16)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: AppTheme.primaryDark, borderRadius: BorderRadius.circular(12)), child: const Text('Perkawinan #MAT-202504-019', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white))),
                            const Row(children: [Icon(Icons.hourglass_empty, size: 12, color: Colors.red), SizedBox(width: 4), Text('Belum Lapor', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.red))]),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(child: Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(children: [Icon(Icons.male, size: 14, color: AppTheme.textGrey), SizedBox(width: 4), Text('PEJANTAN (SIRE)', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.textGrey))]), SizedBox(height: 4), Text('RA-0471', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)), Text('Bima • Garut Komposit', style: TextStyle(fontSize: 10, color: AppTheme.textGrey))]))),
                            const SizedBox(width: 12),
                            Expanded(child: Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(children: [Icon(Icons.female, size: 14, color: AppTheme.textGrey), SizedBox(width: 4), Text('INDUK (DAM)', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.textGrey))]), SizedBox(height: 4), Text('RA-1024', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)), Text('Laras • Dorper Cross', style: TextStyle(fontSize: 10, color: AppTheme.textGrey))]))),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(children: [Icon(Icons.calendar_today, size: 14, color: AppTheme.textGrey), SizedBox(width: 8), Text('Kawin Terdaftar:', style: TextStyle(fontSize: 11, color: AppTheme.textGrey))]),
                            Text('14 Feb 2025', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  RichText(text: const TextSpan(style: TextStyle(color: AppTheme.textDark, fontWeight: FontWeight.bold), children: [TextSpan(text: 'Tanggal Kelahiran '), TextSpan(text: '*', style: TextStyle(color: Colors.red))])),
                  const SizedBox(height: 8),
                  TextField(
                    decoration: InputDecoration(
                      hintText: '07/03/2025',
                      prefixIcon: const Icon(Icons.calendar_today, color: AppTheme.textDark),
                      suffixIcon: const Icon(Icons.calendar_month, color: AppTheme.textDark),
                      contentPadding: const EdgeInsets.symmetric(vertical: 16),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 32),
                  
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Daftar Anak Lahir', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: AppTheme.tagGreen, borderRadius: BorderRadius.circular(12)), child: const Text('2 Cempe Terdaftar', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.primaryDark))),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text('Catat setiap cempe yang dilahirkan dari perkawinan ini secara rinci.', style: TextStyle(fontSize: 11, color: AppTheme.textGrey)),
                  const SizedBox(height: 16),
                  
                  for (int i = 1; i <= _jumlahAnak; i++) _buildAnakCard(i),
                  
                  SizedBox(
                    width: double.infinity,
                    child: TextButton.icon(
                      style: TextButton.styleFrom(
                        backgroundColor: const Color(0xFFF9FDF9),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: Color(0xFFE5EBE5))),
                      ),
                      onPressed: () => setState(() => _jumlahAnak++),
                      icon: const Icon(Icons.add_circle_outline, color: AppTheme.textDark),
                      label: const Text('+ Tambah Anak (Kembar / Triplet)', style: TextStyle(color: AppTheme.textDark, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: const Color(0xFFF9FDF9), borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFE5EBE5))),
                    child: Row(
                      children: [
                        Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: AppTheme.primaryDark, borderRadius: BorderRadius.circular(12)), child: const Icon(Icons.analytics_outlined, color: Colors.white)),
                        const SizedBox(width: 16),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('RINGKASAN KELAHIRAN', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.textDark)),
                              SizedBox(height: 4),
                              Text('2 Anak Lahir (2 Hidup, 0 Mati)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                              SizedBox(height: 4),
                              Text('2 baris data domba baru akan otomatis dibuat dalam sistem.', style: TextStyle(fontSize: 11, color: AppTheme.textGrey, height: 1.4)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: AppTheme.tagGreen.withOpacity(0.5), borderRadius: BorderRadius.circular(16)),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.verified_user_outlined, size: 20, color: AppTheme.primaryDark),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Verifikasi Silsilah Otomatis', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.textDark)),
                              SizedBox(height: 4),
                              Text('Data cempe lahir hidup akan langsung masuk sebagai entri domba baru dengan status PENDING dan tertaut ke sire RA-0471 & dam RA-1024. Status perkawinan akan otomatis berubah menjadi "Menunggu Verifikasi Admin".', style: TextStyle(fontSize: 11, color: AppTheme.textGrey, height: 1.4)),
                            ],
                          ),
                        ),
                      ],
                    ),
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
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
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
                        Icon(Icons.check_circle_outline, color: Colors.white, size: 18),
                        SizedBox(width: 8),
                        Text('Kirim Laporan Kelahiran', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Text('Batal / Kembali', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.textDark)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnakCard(int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFE5EBE5))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text('Anak ke-$index', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(width: 8),
                  Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4), decoration: BoxDecoration(color: AppTheme.tagGreen, borderRadius: BorderRadius.circular(12)), child: Text('Cempe ${String.fromCharCode(64 + index)}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.primaryDark))),
                ],
              ),
              IconButton(icon: const Icon(Icons.delete_outline, color: AppTheme.textGrey, size: 20), onPressed: () {}),
            ],
          ),
          const SizedBox(height: 12),
          const Text('Jenis Kelamin', style: TextStyle(fontSize: 11, color: AppTheme.textDark)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: Container(padding: const EdgeInsets.symmetric(vertical: 12), decoration: BoxDecoration(color: index == 1 ? AppTheme.primaryDark : AppTheme.backgroundLight, borderRadius: BorderRadius.circular(8)), child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.male, size: 16, color: index == 1 ? Colors.white : AppTheme.textDark), const SizedBox(width: 8), Text('Jantan', style: TextStyle(color: index == 1 ? Colors.white : AppTheme.textDark, fontWeight: FontWeight.bold))]))),
              const SizedBox(width: 8),
              Expanded(child: Container(padding: const EdgeInsets.symmetric(vertical: 12), decoration: BoxDecoration(color: index == 2 ? AppTheme.primaryDark : AppTheme.backgroundLight, borderRadius: BorderRadius.circular(8)), child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.female, size: 16, color: index == 2 ? Colors.white : AppTheme.textDark), const SizedBox(width: 8), Text('Betina', style: TextStyle(color: index == 2 ? Colors.white : AppTheme.textDark, fontWeight: FontWeight.bold))]))),
            ],
          ),
          const SizedBox(height: 16),
          const Text('Kondisi Lahir', style: TextStyle(fontSize: 11, color: AppTheme.textDark)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: Container(padding: const EdgeInsets.symmetric(vertical: 12), decoration: BoxDecoration(color: AppTheme.tagGreen, borderRadius: BorderRadius.circular(8)), child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.favorite_border, size: 16, color: AppTheme.primaryDark), SizedBox(width: 8), Text('Hidup', style: TextStyle(color: AppTheme.primaryDark, fontWeight: FontWeight.bold))]))),
              const SizedBox(width: 8),
              Expanded(child: Container(padding: const EdgeInsets.symmetric(vertical: 12), decoration: BoxDecoration(color: AppTheme.backgroundLight, borderRadius: BorderRadius.circular(8)), child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.heart_broken_outlined, size: 16, color: AppTheme.textDark), SizedBox(width: 8), Text('Mati', style: TextStyle(color: AppTheme.textDark, fontWeight: FontWeight.bold))]))),
            ],
          ),
          const SizedBox(height: 16),
          const Text('Tag ID / Eartag (Opsional)', style: TextStyle(fontSize: 11, color: AppTheme.textDark)),
          const SizedBox(height: 8),
          TextField(
            decoration: InputDecoration(
              hintText: 'cth: RA-120${3 + index}',
              hintStyle: const TextStyle(color: AppTheme.textGrey, fontSize: 14),
              prefixIcon: const Icon(Icons.local_offer_outlined, color: AppTheme.textGrey, size: 18),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
              filled: true,
              fillColor: AppTheme.backgroundLight,
            ),
          ),
          const SizedBox(height: 4),
          const Text('Kosongkan jika belum diberi tag, admin akan melengkapi saat verifikasi.', style: TextStyle(fontSize: 10, color: AppTheme.textGrey)),
          const SizedBox(height: 16),
          const Text('Berat Lahir (kg)', style: TextStyle(fontSize: 11, color: AppTheme.textDark)),
          const SizedBox(height: 8),
          TextField(
            decoration: InputDecoration(
              hintText: index == 1 ? '3.6' : '3.2',
              hintStyle: const TextStyle(color: AppTheme.textDark, fontSize: 16, fontWeight: FontWeight.bold),
              prefixIcon: const Icon(Icons.monitor_weight_outlined, color: AppTheme.textDark, size: 18),
              suffixText: 'KG',
              suffixStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.textDark),
              contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
              filled: true,
              fillColor: AppTheme.backgroundLight,
            ),
          ),
        ],
      ),
    );
  }
}
