import 'dart:async';

import 'package:flutter/material.dart';

import '../../models/domba_model.dart';
import '../../services/domba_service.dart';
import '../../services/kekerabatan_service.dart';
import '../../theme/app_theme.dart';
import '../domba/domba_detail_screen.dart';

class CekManualScreen extends StatefulWidget {
  final DombaModel? initialSire;
  final DombaModel? initialDam;

  const CekManualScreen({
    super.key,
    this.initialSire,
    this.initialDam,
  });

  @override
  State<CekManualScreen> createState() => _CekManualScreenState();
}

class _CekManualScreenState extends State<CekManualScreen> {
  final KekerabatanService _kekerabatanService = KekerabatanService();
  final DombaService _dombaService = DombaService();

  DombaModel? _selectedSire;
  DombaModel? _selectedDam;
  bool _isCalculating = false;
  Map<String, dynamic>? _checkResult;
  Map<String, dynamic>? _checkMeta;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _selectedSire = widget.initialSire;
    _selectedDam = widget.initialDam;
  }

  String _formatAge(String? birthDateStr) {
    if (birthDateStr == null || birthDateStr.isEmpty) return 'Umur -';
    try {
      final birthDate = DateTime.parse(birthDateStr);
      final now = DateTime.now();
      int months = (now.year - birthDate.year) * 12 + now.month - birthDate.month;
      if (now.day < birthDate.day) months--;
      if (months < 0) return 'Baru lahir';
      final years = months ~/ 12;
      final remMonths = months % 12;
      if (years > 0) {
        return '$years th $remMonths bln';
      }
      return '$remMonths bln';
    } catch (_) {
      return 'Umur -';
    }
  }

  Future<void> _pickDomba({required bool isSire}) async {
    final selected = await showModalBottomSheet<DombaModel>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _SheepPickerModal(
        isSire: isSire,
        currentSelectedId: isSire ? _selectedSire?.id : _selectedDam?.id,
        dombaService: _dombaService,
      ),
    );

    if (selected != null) {
      setState(() {
        if (isSire) {
          _selectedSire = selected;
        } else {
          _selectedDam = selected;
        }
        _checkResult = null;
        _checkMeta = null;
        _errorMessage = null;
      });
    }
  }

  Future<void> _hitungKekerabatan() async {
    if (_selectedSire == null || _selectedDam == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih 1 kandidat pejantan dan 1 kandidat induk terlebih dahulu.')),
      );
      return;
    }

    setState(() {
      _isCalculating = true;
      _errorMessage = null;
      _checkResult = null;
      _checkMeta = null;
    });

    final res = await _kekerabatanService.checkKekerabatan(
      _selectedSire!.id,
      _selectedDam!.id,
    );

    if (!mounted) return;

    setState(() {
      _isCalculating = false;
      if (res['success'] == true) {
        _checkResult = res['data'];
        _checkMeta = res['meta'];
      } else {
        _errorMessage = res['message'] ?? 'Gagal menghitung kekerabatan';
      }
    });
  }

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
            const Text(
              'Pilih 1 kandidat pejantan dan 1 kandidat induk untuk menghitung estimasi koefisien inbreeding (F) berdasarkan metode tabular Wright.',
              style: TextStyle(fontSize: 12, color: AppTheme.textGrey, height: 1.5),
            ),
            const SizedBox(height: 24),

            // Selection Area
            Stack(
              clipBehavior: Clip.none,
              children: [
                Column(
                  children: [
                    _buildCandidateSelector(
                      isSire: true,
                      domba: _selectedSire,
                      onTap: () => _pickDomba(isSire: true),
                    ),
                    const SizedBox(height: 16),
                    _buildCandidateSelector(
                      isSire: false,
                      domba: _selectedDam,
                      onTap: () => _pickDomba(isSire: false),
                    ),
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
              height: 50,
              child: ElevatedButton.icon(
                onPressed: _isCalculating ? null : _hitungKekerabatan,
                icon: _isCalculating
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.calculate_outlined),
                label: Text(
                  _isCalculating ? 'Menghitung Nilai Kekerabatan...' : 'Cek Kekerabatan Sekarang',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
            ),

            if (_errorMessage != null) ...[
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.tagRed,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline, color: Colors.red.shade900),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: TextStyle(fontSize: 13, color: Colors.red.shade900, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            if (_checkResult != null) ...[
              const SizedBox(height: 32),
              _buildResultBox(),
              const SizedBox(height: 24),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Validasi Pohon Silsilah Terpisah', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text('Modul 02', style: TextStyle(fontSize: 12, color: AppTheme.textGrey)),
                ],
              ),
              const SizedBox(height: 12),
              if (_selectedSire != null)
                _buildPedigreeLinkCard(
                  title: 'Silsilah Pejantan: ${_selectedSire!.tagId ?? '#${_selectedSire!.id}'} (${_selectedSire!.nama ?? '-'})',
                  subtitle: 'Lihat silsilah lengkap leluhur pejantan',
                  domba: _selectedSire!,
                ),
              if (_selectedDam != null)
                _buildPedigreeLinkCard(
                  title: 'Silsilah Induk: ${_selectedDam!.tagId ?? '#${_selectedDam!.id}'} (${_selectedDam!.nama ?? '-'})',
                  subtitle: 'Lihat silsilah lengkap leluhur induk',
                  domba: _selectedDam!,
                ),

              const SizedBox(height: 24),
              _buildBatasanSection(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCandidateSelector({
    required bool isSire,
    required DombaModel? domba,
    required VoidCallback onTap,
  }) {
    final title = isSire ? 'KANDIDAT PEJANTAN (SIRE)' : 'KANDIDAT INDUK (DAM)';
    final iconData = isSire ? Icons.male : Icons.female;

    if (domba == null) {
      return Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFD5DBD4), style: BorderStyle.solid),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppTheme.backgroundLight,
                  radius: 24,
                  child: Icon(iconData, color: AppTheme.primaryDark, size: 28),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, letterSpacing: 1.1, color: AppTheme.textGrey)),
                      const SizedBox(height: 4),
                      Text(
                        isSire ? 'Pilih Pejantan dari Database' : 'Pilih Induk dari Database',
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.textDark),
                      ),
                      const SizedBox(height: 2),
                      const Text('Ketuk untuk mencari ternak terverifikasi', style: TextStyle(fontSize: 11, color: AppTheme.textGrey)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppTheme.backgroundLight,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFCFE3CC)),
                  ),
                  child: const Text('Pilih', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppTheme.primaryDark)),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final subtitle = [
      domba.ras ?? 'Lokal',
      _formatAge(domba.tanggalLahir),
      domba.kandang,
    ].where((e) => e != null && e.isNotEmpty).join(' • ');

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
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
                      Icon(iconData, size: 14, color: AppTheme.primaryDark),
                      const SizedBox(width: 6),
                      Text(title, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.1)),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: domba.status == 'non_aktif' ? AppTheme.tagGrey : AppTheme.tagGreen,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      domba.status,
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: domba.status == 'non_aktif' ? AppTheme.textGrey : AppTheme.primaryDark,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      color: const Color(0xFFE8F1E6),
                    ),
                    child: Icon(iconData, color: AppTheme.primaryDark, size: 24),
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
                              TextSpan(text: '${domba.tagId ?? '#${domba.id}'} ', style: const TextStyle(fontWeight: FontWeight.bold)),
                              if (domba.nama != null && domba.nama != domba.tagId)
                                TextSpan(text: '(${domba.nama})', style: const TextStyle(fontSize: 14)),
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
        ),
      ),
    );
  }

  Widget _buildResultBox() {
    final double nilaiF = ((_checkResult!['nilai_f'] ?? 0.0) as num).toDouble();
    final String labelRisiko = (_checkResult!['label_risiko'] ?? 'aman').toString().toLowerCase();
    final String tingkatKepercayaan = (_checkResult!['tingkat_kepercayaan_data'] ?? 'sedang').toString().toLowerCase();
    final String sumber = (_checkMeta?['sumber'] ?? 'hitung_langsung').toString();

    Color riskColor;
    Color riskBg;
    String riskBadgeText;
    String rekomendasiTitle;
    String rekomendasiDesc;
    IconData rekomendasiIcon;

    if (labelRisiko == 'aman') {
      riskColor = Colors.green.shade900;
      riskBg = AppTheme.tagGreen;
      riskBadgeText = 'AMAN (RISIKO RENDAH) | F < 3.125%';
      rekomendasiTitle = 'Layak Dipasangkan (Direkomendasikan)';
      rekomendasiDesc = 'Nilai inbreeding terkontrol (< 3.125%), risiko depresi inbreeding dan penurunan vitalitas cempe sangat minimal.';
      rekomendasiIcon = Icons.thumb_up_outlined;
    } else if (labelRisiko == 'waspada') {
      riskColor = const Color(0xFF856404);
      riskBg = const Color(0xFFFFF3CD);
      riskBadgeText = 'WASPADAI (RISIKO SEDANG) | 3.125% ≤ F ≤ 6.25%';
      rekomendasiTitle = 'Perlu Pertimbangan Khusus';
      rekomendasiDesc = 'Koefisien inbreeding moderat (3.125% – 6.25%). Perhatikan performa dan hindari perkawinan sekerabat berulang pada keturunan berikutnya.';
      rekomendasiIcon = Icons.warning_amber_rounded;
    } else {
      riskColor = Colors.red.shade900;
      riskBg = AppTheme.tagRed;
      riskBadgeText = 'BERISIKO TINGGI | F > 6.25%';
      rekomendasiTitle = 'Tidak Disarankan untuk Breeding';
      rekomendasiDesc = 'Koefisien inbreeding tinggi (> 6.25%). Berisiko tinggi menyebabkan depresi inbreeding, cacat bawaan, serta penurunan daya tahan tubuh.';
      rekomendasiIcon = Icons.error_outline;
    }

    String hubunganText;
    String hubunganDesc;
    if (nilaiF == 0.0) {
      hubunganText = 'Bukan Kerabat Dekat';
      hubunganDesc = 'Tidak terdeteksi tetua bersama pada silsilah tercatat.';
    } else if (nilaiF < 0.03125) {
      hubunganText = 'Sepupu Jauh atau Lebih Jauh';
      hubunganDesc = 'Hubungan kekerabatan minimal, aman untuk program selective mating.';
    } else if (nilaiF <= 0.0625) {
      hubunganText = 'Sepupu Kandung / Kerabat Sedang';
      hubunganDesc = 'Berbagi tetua bersama di generasi kakek/nenek.';
    } else {
      hubunganText = 'Kerabat Sangat Dekat';
      hubunganDesc = 'Setara saudara tiri, paman-keponakan, atau lebih dekat.';
    }

    // Gauge pointer ratio based on max scale 0.125 (12.5%)
    final double gaugeRatio = (nilaiF / 0.125).clamp(0.0, 1.0);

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
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  alignment: WrapAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: riskBg, borderRadius: BorderRadius.circular(12)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.circle, size: 8, color: riskColor),
                          const SizedBox(width: 4),
                          Text(riskBadgeText, style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: riskColor)),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: AppTheme.backgroundLight, borderRadius: BorderRadius.circular(12)),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.verified_outlined, size: 12, color: AppTheme.primaryDark),
                          const SizedBox(width: 4),
                          Text('Kepercayaan: ${tingkatKepercayaan.toUpperCase()}', style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: AppTheme.primaryDark)),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: const Color(0xFFF0F4F0), borderRadius: BorderRadius.circular(12)),
                      child: Text(
                        sumber == 'cache' ? 'Sumber: Cache' : 'Sumber: Real-time',
                        style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppTheme.textGrey),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Text('ESTIMASI KOEFISIEN INBREEDING (F)', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.8)),
                const SizedBox(height: 8),
                Text(
                  'F = ${(nilaiF * 100).toStringAsFixed(2)}%',
                  style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, fontFamily: 'Georgia', color: AppTheme.textDark),
                ),
                Text(
                  '(Desimal: ${nilaiF.toStringAsFixed(5)})',
                  style: const TextStyle(fontSize: 11, color: AppTheme.textGrey),
                ),
                const SizedBox(height: 12),
                RichText(
                  text: TextSpan(
                    style: const TextStyle(color: AppTheme.textDark, fontSize: 13),
                    children: [
                      const TextSpan(text: 'Hubungan Kekerabatan: '),
                      TextSpan(text: hubunganText, style: const TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text('($hubunganDesc)', textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: AppTheme.textGrey)),
                const SizedBox(height: 24),

                // Progress Bar with indicator
                Column(
                  children: [
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final indicatorLeft = (constraints.maxWidth * gaugeRatio) - 8;
                        return Stack(
                          clipBehavior: Clip.none,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: Row(
                                children: [
                                  Expanded(flex: 25, child: Container(height: 8, color: AppTheme.tagGreen)),
                                  Expanded(flex: 25, child: Container(height: 8, color: Colors.orange.shade200)),
                                  Expanded(flex: 50, child: Container(height: 8, color: AppTheme.tagRed)),
                                ],
                              ),
                            ),
                            Positioned(
                              left: indicatorLeft.clamp(0.0, constraints.maxWidth - 16),
                              top: -12,
                              child: const Icon(Icons.arrow_drop_down, size: 20, color: AppTheme.textDark),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(flex: 25, child: Text('Aman\n< 3.125%', textAlign: TextAlign.center, style: TextStyle(fontSize: 9, color: Colors.green.shade900, fontWeight: FontWeight.bold))),
                        Expanded(flex: 25, child: Text('Waspada\n3.13–6.25%', textAlign: TextAlign.center, style: TextStyle(fontSize: 9, color: Colors.orange.shade900, fontWeight: FontWeight.bold))),
                        Expanded(flex: 50, child: Text('Berisiko\n> 6.25%', textAlign: TextAlign.center, style: TextStyle(fontSize: 9, color: Colors.red.shade900, fontWeight: FontWeight.bold))),
                      ],
                    ),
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
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('ANALISIS SILSILAH PASANGAN', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: AppTheme.primaryDark)),
                          const SizedBox(height: 4),
                          Text('${_selectedSire?.tagId ?? "Pejantan"} × ${_selectedDam?.tagId ?? "Induk"}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          const SizedBox(height: 4),
                          Text('Tingkat kepercayaan silsilah: $tingkatKepercayaan. Nilai F dihitung untuk anak hipotetik dari pasangan ini.', style: const TextStyle(fontSize: 11, color: AppTheme.textGrey)),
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
                      child: Icon(rekomendasiIcon, size: 20, color: Colors.white),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('REKOMENDASI PEMULIAAN', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.bold, color: AppTheme.primaryDark)),
                          const SizedBox(height: 4),
                          Text(rekomendasiTitle, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          const SizedBox(height: 4),
                          Text(rekomendasiDesc, style: const TextStyle(fontSize: 11, color: AppTheme.textGrey)),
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

  Widget _buildPedigreeLinkCard({
    required String title,
    required String subtitle,
    required DombaModel domba,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE5EBE5)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => DombaDetailScreen(domba: domba)),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
          ),
        ),
      ),
    );
  }

  Widget _buildBatasanSection() {
    final List<dynamic> batasanRaw = _checkMeta?['batasan'] as List<dynamic>? ?? [];
    final List<String> batasanList = batasanRaw.map((e) => e.toString()).toList();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: const Color(0xFFE8F1E8), borderRadius: BorderRadius.circular(16)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.info_outline, size: 20, color: AppTheme.primaryDark),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Transparansi Kalkulasi & Batasan Metodologi',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppTheme.textDark),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (batasanList.isNotEmpty) ...[
            ...batasanList.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('• ', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.primaryDark)),
                      Expanded(
                        child: Text(
                          item,
                          style: const TextStyle(fontSize: 11.5, color: AppTheme.textDark, height: 1.4),
                        ),
                      ),
                    ],
                  ),
                )),
          ] else ...[
            const Text(
              'Estimasi koefisien inbreeding (F) dihitung otomatis berbasis metode tabular Wright dari silsilah tercatat pada database, bukan hasil uji genetik molekuler laboratorium. Silsilah dangkal atau tetua luar yang tidak lengkap dapat membuat nilai F terhitung lebih rendah dari kemungkinan sebenarnya di lapangan.',
              style: TextStyle(fontSize: 11, color: AppTheme.textGrey, height: 1.4),
            ),
          ],
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
            child: const Row(
              children: [
                Icon(Icons.description_outlined, size: 16, color: AppTheme.primaryDark),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    "Algoritma: Wright's Relationship Matrix (Tabular A-Matrix)",
                    style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: AppTheme.textDark),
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

// ─────────────────────────────────────────────────────────────
// Modal Pemilih Domba (Sire / Dam) dengan Live Search
// ─────────────────────────────────────────────────────────────
class _SheepPickerModal extends StatefulWidget {
  final bool isSire;
  final int? currentSelectedId;
  final DombaService dombaService;

  const _SheepPickerModal({
    required this.isSire,
    required this.currentSelectedId,
    required this.dombaService,
  });

  @override
  State<_SheepPickerModal> createState() => _SheepPickerModalState();
}

class _SheepPickerModalState extends State<_SheepPickerModal> {
  final TextEditingController _searchCtrl = TextEditingController();
  Timer? _debounceTimer;
  List<DombaModel> _items = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetch('');
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSearchChanged(String val) {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      _fetch(val.trim());
    });
  }

  Future<void> _fetch(String query) async {
    if (!mounted) return;
    setState(() => _isLoading = true);

    try {
      final res = await widget.dombaService.getDaftarDomba(
        jenisKelamin: widget.isSire ? 'jantan' : 'betina',
        search: query.isNotEmpty ? query : null,
        limit: 50,
      );

      if (!mounted) return;
      if (res['success'] == true && res['data'] is List<DombaModel>) {
        setState(() {
          _items = res['data'];
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final title = widget.isSire ? 'Pilih Pejantan (Sire)' : 'Pilih Induk (Dam)';

    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: Material(
        color: Colors.white,
        clipBehavior: Clip.antiAlias,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: SizedBox(
          height: media.size.height * 0.75,
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(color: const Color(0xFFD5DBD4), borderRadius: BorderRadius.circular(3)),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 12, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppTheme.textDark),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextField(
                  controller: _searchCtrl,
                  autofocus: false,
                  onChanged: _onSearchChanged,
                  decoration: InputDecoration(
                    hintText: 'Cari ID (mis. DMB-00001) atau nama',
                    prefixIcon: const Icon(Icons.search, color: AppTheme.textGrey),
                    suffixIcon: _isLoading
                        ? const Padding(
                            padding: EdgeInsets.all(12),
                            child: SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          )
                        : _searchCtrl.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 18),
                                onPressed: () {
                                  _searchCtrl.clear();
                                  _fetch('');
                                },
                              )
                            : null,
                    contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 12),
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.fromLTRB(20, 8, 20, 4),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Menampilkan domba dari database sesuai jenis kelamin.',
                    style: TextStyle(fontSize: 11.5, color: AppTheme.textGrey),
                  ),
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: _isLoading && _items.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : _items.isEmpty
                        ? const Center(
                            child: Text(
                              'Tidak ada ternak yang cocok.',
                              style: TextStyle(color: AppTheme.textGrey),
                            ),
                          )
                        : ListView.separated(
                            itemCount: _items.length,
                            separatorBuilder: (_, _) => const Divider(height: 1, indent: 72),
                            itemBuilder: (_, i) {
                              final d = _items[i];
                              final selected = d.id == widget.currentSelectedId;
                              return ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: const Color(0xFFE8F1E6),
                                  child: Icon(
                                    widget.isSire ? Icons.male : Icons.female,
                                    color: AppTheme.primaryDark,
                                  ),
                                ),
                                title: Row(
                                  children: [
                                    Text(
                                      d.tagId ?? '#${d.id}',
                                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                                    ),
                                    if (d.nama != null && d.nama != d.tagId) ...[
                                      const SizedBox(width: 6),
                                      Flexible(
                                        child: Text(
                                          '(${d.nama})',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontSize: 13, color: AppTheme.textGrey),
                                        ),
                                      ),
                                    ],
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: d.status == 'non_aktif' ? AppTheme.tagGrey : AppTheme.tagGreen,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        d.status,
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                          color: d.status == 'non_aktif' ? AppTheme.textGrey : AppTheme.primaryDark,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                subtitle: Text(
                                  [
                                    d.ras,
                                    d.kandang,
                                    if (d.statusVerifikasi == 'pending') 'Pending Verifikasi',
                                  ].where((e) => e != null && e.isNotEmpty).join(' · '),
                                  style: const TextStyle(fontSize: 12, color: AppTheme.textGrey),
                                ),
                                trailing: selected ? const Icon(Icons.check_circle, color: AppTheme.primaryDark) : null,
                                onTap: () => Navigator.pop(context, d),
                              );
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
