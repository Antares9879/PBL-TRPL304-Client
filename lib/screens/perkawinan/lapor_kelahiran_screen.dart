import 'package:flutter/material.dart';
import '../../models/domba_model.dart';
import '../../models/perkawinan_model.dart';
import '../../services/domba_service.dart';
import '../../services/perkawinan_service.dart';
import '../../theme/app_theme.dart';

class _AnakFormEntry {
  String jenisKelamin = 'jantan'; // 'jantan' | 'betina'
  String kondisi = 'hidup'; // 'hidup' | 'mati'
  final TextEditingController tagCtrl = TextEditingController();
  final TextEditingController bobotCtrl = TextEditingController();

  void dispose() {
    tagCtrl.dispose();
    bobotCtrl.dispose();
  }
}

class LaporKelahiranScreen extends StatefulWidget {
  final PerkawinanModel? perkawinan;
  final DombaModel? initialSire;
  final DombaModel? initialDam;

  const LaporKelahiranScreen({
    super.key,
    this.perkawinan,
    this.initialSire,
    this.initialDam,
  });

  @override
  State<LaporKelahiranScreen> createState() => _LaporKelahiranScreenState();
}

class _LaporKelahiranScreenState extends State<LaporKelahiranScreen> {
  final PerkawinanService _perkawinanService = PerkawinanService();
  final DombaService _dombaService = DombaService();

  PerkawinanModel? _selectedPerkawinan;
  List<PerkawinanModel> _pendingPerkawinans = [];
  final Map<int, DombaModel> _dombaMap = {};
  bool _isLoadingPerkawinan = false;

  DateTime _tanggalKelahiran = DateTime.now();
  String _kondisiInduk = 'baik'; // 'baik' | 'cukup' | 'lemah'
  final List<_AnakFormEntry> _anakEntries = [_AnakFormEntry()];

  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    if (widget.initialSire != null) {
      _dombaMap[widget.initialSire!.id] = widget.initialSire!;
    }
    if (widget.initialDam != null) {
      _dombaMap[widget.initialDam!.id] = widget.initialDam!;
    }
    _selectedPerkawinan = widget.perkawinan;
    if (_selectedPerkawinan != null) {
      _clampBirthDateToMating();
    } else {
      _loadPendingPerkawinans();
    }
  }

  @override
  void dispose() {
    for (final a in _anakEntries) {
      a.dispose();
    }
    super.dispose();
  }

  void _clampBirthDateToMating() {
    if (_selectedPerkawinan == null) return;
    final kawin = DateTime.tryParse(_selectedPerkawinan!.tanggalKawin);
    if (kawin != null && _tanggalKelahiran.isBefore(kawin)) {
      _tanggalKelahiran = kawin;
    }
  }

  Future<void> _loadPendingPerkawinans() async {
    setState(() => _isLoadingPerkawinan = true);
    final results = await Future.wait([
      _perkawinanService.getRiwayatPerkawinan(
        sudahMelahirkan: false,
        limit: 50,
      ),
      _dombaService.getDaftarDomba(limit: 100),
    ]);

    if (!mounted) return;
    final pRes = results[0];
    final dRes = results[1];

    setState(() {
      _isLoadingPerkawinan = false;
      if (dRes['success'] == true && dRes['data'] is List<DombaModel>) {
        for (final d in dRes['data'] as List<DombaModel>) {
          _dombaMap[d.id] = d;
        }
      }
      if (pRes['success'] == true && pRes['data'] is List<PerkawinanModel>) {
        _pendingPerkawinans = pRes['data'] as List<PerkawinanModel>;
        if (_pendingPerkawinans.isNotEmpty) {
          _selectedPerkawinan = _pendingPerkawinans.first;
          _clampBirthDateToMating();
        }
      }
    });
  }

  String _isoDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _pickTanggalKelahiran() async {
    final now = DateTime.now();
    final maxDate = now.add(const Duration(days: 1));
    final kawinDate = _selectedPerkawinan != null
        ? DateTime.tryParse(_selectedPerkawinan!.tanggalKawin)
        : null;
    final minDate = kawinDate ?? DateTime(2015);
    final initial = _tanggalKelahiran.isBefore(minDate)
        ? minDate
        : (_tanggalKelahiran.isAfter(maxDate) ? now : _tanggalKelahiran);

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: minDate,
      lastDate: maxDate,
    );
    if (picked != null && mounted) {
      setState(() {
        _tanggalKelahiran = picked;
        _errorMessage = null;
      });
    }
  }

  void _addAnak() {
    if (_anakEntries.length >= 8) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Maksimal 8 anak per laporan kelahiran.')),
      );
      return;
    }
    setState(() => _anakEntries.add(_AnakFormEntry()));
  }

  void _removeAnak(int index) {
    if (_anakEntries.length <= 1) return;
    setState(() {
      final removed = _anakEntries.removeAt(index);
      removed.dispose();
    });
  }

  Future<void> _submit() async {
    if (_selectedPerkawinan == null) {
      setState(() {
        _errorMessage = 'Pilih catatan perkawinan terlebih dahulu.';
      });
      return;
    }

    final seenTags = <String>{};
    final anakPayload = <Map<String, dynamic>>[];

    for (int i = 0; i < _anakEntries.length; i++) {
      final entry = _anakEntries[i];
      final item = <String, dynamic>{
        'jenis_kelamin': entry.jenisKelamin,
        'kondisi': entry.kondisi,
      };

      final tag = entry.tagCtrl.text.trim();
      if (tag.isNotEmpty) {
        if (entry.kondisi == 'mati') {
          setState(() {
            _errorMessage =
                'Anak ke-${i + 1}: Tag ID dilarang diisi untuk anak dengan kondisi mati.';
          });
          return;
        }
        if (tag.length > 50) {
          setState(() {
            _errorMessage = 'Anak ke-${i + 1}: Tag ID maksimal 50 karakter.';
          });
          return;
        }
        final lower = tag.toLowerCase();
        if (!seenTags.add(lower)) {
          setState(() {
            _errorMessage =
                'Tag ID "$tag" tidak boleh kembar dalam satu laporan kelahiran.';
          });
          return;
        }
        item['tag_id'] = tag;
      }

      final bobotText = entry.bobotCtrl.text.trim().replaceAll(',', '.');
      if (bobotText.isNotEmpty) {
        final bobot = double.tryParse(bobotText);
        if (bobot == null || bobot < 0.5 || bobot > 10.0) {
          setState(() {
            _errorMessage =
                'Anak ke-${i + 1}: Bobot lahir harus antara 0.5 - 10 kg.';
          });
          return;
        }
        item['bobot_lahir'] = double.parse(bobot.toStringAsFixed(2));
      }

      anakPayload.add(item);
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    final payload = {
      'tanggal_kelahiran': _isoDate(_tanggalKelahiran),
      'kondisi_induk': _kondisiInduk,
      'anak': anakPayload,
    };

    final res = await _perkawinanService.laporkanKelahiran(
      _selectedPerkawinan!.id,
      payload,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (res['success'] == true) {
      final countHidup =
          _anakEntries.where((a) => a.kondisi == 'hidup').length;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            res['is_offline'] == true
                ? res['message'].toString()
                : 'Kelahiran dilaporkan (${_anakEntries.length} anak, $countHidup hidup).',
          ),
          backgroundColor: AppTheme.primaryDark,
        ),
      );
      Navigator.pop(context, true);
    } else {
      String msg = res['message']?.toString() ?? 'Gagal melaporkan kelahiran.';
      if (res['errors'] is Map) {
        final errMap = res['errors'] as Map;
        final details = errMap.entries
            .map((e) => '${e.key}: ${e.value is List ? (e.value as List).join(', ') : e.value}')
            .join('\n');
        if (details.isNotEmpty) msg = '$msg\n$details';
      }
      setState(() => _errorMessage = msg);
    }
  }

  String _parentDisplay(int id, {String? directTag, String? directNama}) {
    final d = _dombaMap[id];
    final tag = directTag ?? d?.tagId ?? 'ID #$id';
    final nama = directNama ?? d?.nama;
    return nama != null && nama.isNotEmpty ? '$tag ($nama)' : tag;
  }

  @override
  Widget build(BuildContext context) {
    final hidupCount = _anakEntries.where((e) => e.kondisi == 'hidup').length;
    final matiCount = _anakEntries.length - hidupCount;
    final p = _selectedPerkawinan;

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppTheme.backgroundLight,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.textDark),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Laporkan Kelahiran',
              style: TextStyle(
                color: AppTheme.textDark,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              p != null ? 'Perkawinan #PRK-${p.id}' : 'Pilih Catatan Perkawinan',
              style: const TextStyle(color: AppTheme.textGrey, fontSize: 11),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (widget.perkawinan == null) ...[
                    const Text(
                      'Pilih Catatan Perkawinan *',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    if (_isLoadingPerkawinan)
                      const LinearProgressIndicator(color: AppTheme.primaryDark)
                    else if (_pendingPerkawinans.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE5EBE5)),
                        ),
                        child: const Text(
                          'Tidak ada perkawinan aktif yang belum dilaporkan kelahirannya.',
                          style: TextStyle(fontSize: 12, color: AppTheme.textGrey),
                        ),
                      )
                    else
                      DropdownButtonFormField<int>(
                        initialValue: _selectedPerkawinan?.id,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        items: _pendingPerkawinans.map((item) {
                          final sire = _parentDisplay(
                            item.sireId,
                            directTag: item.sireTagId,
                            directNama: item.sireNama,
                          );
                          final dam = _parentDisplay(
                            item.damId,
                            directTag: item.damTagId,
                            directNama: item.damNama,
                          );
                          return DropdownMenuItem<int>(
                            value: item.id,
                            child: Text(
                              '#${item.id}: $sire × $dam (${item.tanggalKawin})',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 12.5),
                            ),
                          );
                        }).toList(),
                        onChanged: (id) {
                          if (id == null) return;
                          setState(() {
                            _selectedPerkawinan = _pendingPerkawinans.firstWhere(
                              (e) => e.id == id,
                            );
                            _clampBirthDateToMating();
                          });
                        },
                      ),
                    const SizedBox(height: 18),
                  ],

                  if (p != null) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F1E8),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryDark,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  'Perkawinan #PRK-${p.id}',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              Text(
                                'Kawin: ${p.tanggalKawin}',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textDark,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'PEJANTAN (SIRE)',
                                        style: TextStyle(
                                          fontSize: 9,
                                          fontWeight: FontWeight.bold,
                                          color: AppTheme.textGrey,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        _parentDisplay(
                                          p.sireId,
                                          directTag: p.sireTagId,
                                          directNama: p.sireNama,
                                        ),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12.5,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'INDUK (DAM)',
                                        style: TextStyle(
                                          fontSize: 9,
                                          fontWeight: FontWeight.bold,
                                          color: AppTheme.textGrey,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        _parentDisplay(
                                          p.damId,
                                          directTag: p.damTagId,
                                          directNama: p.damNama,
                                        ),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12.5,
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
                    const SizedBox(height: 20),
                  ],

                  if (_errorMessage != null) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF2F2),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.red.shade200),
                      ),
                      child: Text(
                        _errorMessage!,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.red.shade900,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  RichText(
                    text: const TextSpan(
                      style: TextStyle(
                        color: AppTheme.textDark,
                        fontWeight: FontWeight.bold,
                      ),
                      children: [
                        TextSpan(text: 'Tanggal Kelahiran '),
                        TextSpan(text: '*', style: TextStyle(color: Colors.red)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: _pickTanggalKelahiran,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 15,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _isoDate(_tanggalKelahiran),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Icon(
                            Icons.calendar_today,
                            size: 18,
                            color: AppTheme.primaryDark,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  RichText(
                    text: const TextSpan(
                      style: TextStyle(
                        color: AppTheme.textDark,
                        fontWeight: FontWeight.bold,
                      ),
                      children: [
                        TextSpan(text: 'Kondisi Induk Pasca Melahirkan '),
                        TextSpan(text: '*', style: TextStyle(color: Colors.red)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _buildKondisiIndukOption('Baik', 'baik'),
                      const SizedBox(width: 8),
                      _buildKondisiIndukOption('Cukup', 'cukup'),
                      const SizedBox(width: 8),
                      _buildKondisiIndukOption('Lemah', 'lemah'),
                    ],
                  ),
                  const SizedBox(height: 24),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Daftar Anak Lahir (1–8)',
                        style: TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.tagGreen,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${_anakEntries.length} Cempe',
                          style: const TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.primaryDark,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  for (int i = 0; i < _anakEntries.length; i++)
                    _buildAnakCard(i, _anakEntries[i]),

                  SizedBox(
                    width: double.infinity,
                    child: TextButton.icon(
                      style: TextButton.styleFrom(
                        backgroundColor: const Color(0xFFF9FDF9),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: const BorderSide(color: Color(0xFFE5EBE5)),
                        ),
                      ),
                      onPressed: _anakEntries.length >= 8 ? null : _addAnak,
                      icon: const Icon(
                        Icons.add_circle_outline,
                        color: AppTheme.textDark,
                      ),
                      label: const Text(
                        'Tambah Anak (Kembar / Triplet)',
                        style: TextStyle(
                          color: AppTheme.textDark,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9FDF9),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE5EBE5)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryDark,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.analytics_outlined,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'RINGKASAN KELAHIRAN',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.textDark,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${_anakEntries.length} Anak ($hidupCount Hidup, $matiCount Mati)',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 2),
                              const Text(
                                'Anak hidup otomatis berstatus pending verifikasi; anak mati dicatat non_aktif.',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: AppTheme.textGrey,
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
            ),
          ),

          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppTheme.backgroundLight,
              border: const Border(top: BorderSide(color: Color(0xFFE5EBE5))),
            ),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: AppTheme.primaryDark,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed:
                    (_isSubmitting || _selectedPerkawinan == null) ? null : _submit,
                child: _isSubmitting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.check_circle_outline,
                            color: Colors.white,
                            size: 18,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Kirim Laporan Kelahiran',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKondisiIndukOption(String label, String value) {
    final selected = _kondisiInduk == value;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => setState(() => _kondisiInduk = value),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? AppTheme.primaryDark : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? AppTheme.primaryDark : const Color(0xFFE5EBE5),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12.5,
              color: selected ? Colors.white : AppTheme.textDark,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnakCard(int idx, _AnakFormEntry entry) {
    final isJantan = entry.jenisKelamin == 'jantan';
    final isHidup = entry.kondisi == 'hidup';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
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
                  Text(
                    'Anak ke-${idx + 1}',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.tagGreen,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      'Cempe ${String.fromCharCode(65 + idx)}',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryDark,
                      ),
                    ),
                  ),
                ],
              ),
              if (_anakEntries.length > 1)
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Colors.red,
                    size: 20,
                  ),
                  onPressed: () => _removeAnak(idx),
                ),
            ],
          ),
          const SizedBox(height: 10),
          const Text('Jenis Kelamin', style: TextStyle(fontSize: 11)),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => setState(() => entry.jenisKelamin = 'jantan'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: isJantan
                          ? AppTheme.primaryDark
                          : AppTheme.backgroundLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.male,
                          size: 16,
                          color: isJantan ? Colors.white : AppTheme.textDark,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Jantan',
                          style: TextStyle(
                            color: isJantan ? Colors.white : AppTheme.textDark,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => setState(() => entry.jenisKelamin = 'betina'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: !isJantan
                          ? AppTheme.primaryDark
                          : AppTheme.backgroundLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.female,
                          size: 16,
                          color: !isJantan ? Colors.white : AppTheme.textDark,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Betina',
                          style: TextStyle(
                            color: !isJantan ? Colors.white : AppTheme.textDark,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text('Kondisi Lahir', style: TextStyle(fontSize: 11)),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => setState(() => entry.kondisi = 'hidup'),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: isHidup ? AppTheme.tagGreen : AppTheme.backgroundLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.favorite_border,
                          size: 16,
                          color: isHidup ? AppTheme.primaryDark : AppTheme.textDark,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Hidup',
                          style: TextStyle(
                            color: isHidup ? AppTheme.primaryDark : AppTheme.textDark,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () {
                    setState(() {
                      entry.kondisi = 'mati';
                      entry.tagCtrl.clear();
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    decoration: BoxDecoration(
                      color: !isHidup
                          ? const Color(0xFFFFEAEA)
                          : AppTheme.backgroundLight,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.heart_broken_outlined,
                          size: 16,
                          color: !isHidup ? Colors.red.shade900 : AppTheme.textDark,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Mati',
                          style: TextStyle(
                            color: !isHidup ? Colors.red.shade900 : AppTheme.textDark,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            isHidup
                ? 'Tag ID / Eartag (Opsional)'
                : 'Tag ID (Dilarang untuk anak mati)',
            style: const TextStyle(fontSize: 11),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: entry.tagCtrl,
            enabled: isHidup,
            maxLength: 50,
            decoration: InputDecoration(
              hintText: isHidup
                  ? 'Contoh: LHR-00${idx + 1}'
                  : 'Tidak berlaku untuk kondisi mati',
              counterText: '',
              prefixIcon: const Icon(Icons.local_offer_outlined, size: 18),
              filled: true,
              fillColor: AppTheme.backgroundLight,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Berat Lahir (Opsional, 0.5 – 10 kg)',
            style: TextStyle(fontSize: 11),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: entry.bobotCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              hintText: 'Contoh: 3.2',
              prefixIcon: const Icon(Icons.monitor_weight_outlined, size: 18),
              suffixText: 'KG',
              filled: true,
              fillColor: AppTheme.backgroundLight,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
