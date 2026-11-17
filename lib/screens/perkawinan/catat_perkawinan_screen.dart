import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/domba_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/domba_service.dart';
import '../../services/kekerabatan_service.dart';
import '../../services/perkawinan_service.dart';
import '../../theme/app_theme.dart';

class CatatPerkawinanScreen extends ConsumerStatefulWidget {
  final DombaModel? initialSire;
  final DombaModel? initialDam;

  const CatatPerkawinanScreen({
    super.key,
    this.initialSire,
    this.initialDam,
  });

  @override
  ConsumerState<CatatPerkawinanScreen> createState() =>
      _CatatPerkawinanScreenState();
}

class _CatatPerkawinanScreenState extends ConsumerState<CatatPerkawinanScreen> {
  final PerkawinanService _perkawinanService = PerkawinanService();
  final KekerabatanService _kekerabatanService = KekerabatanService();
  final DombaService _dombaService = DombaService();

  final TextEditingController _blokCtrl = TextEditingController();
  DateTime _tanggalKawin = DateTime.now();

  DombaModel? _selectedSire;
  DombaModel? _selectedDam;

  bool _isCheckingKinship = false;
  Map<String, dynamic>? _kinshipData;
  Map<String, dynamic>? _kinshipMeta;
  String? _kinshipError;

  bool _isSubmitting = false;
  String? _submitError;

  @override
  void initState() {
    super.initState();
    _selectedSire = widget.initialSire;
    _selectedDam = widget.initialDam;
    if (_selectedSire != null && _selectedDam != null) {
      _checkKekerabatan();
    }
  }

  @override
  void dispose() {
    _blokCtrl.dispose();
    super.dispose();
  }

  String _isoDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<void> _pickDomba({required bool isSire}) async {
    final picked = await showModalBottomSheet<DombaModel>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EligibleSheepPickerModal(
        isSire: isSire,
        currentSelectedId: isSire ? _selectedSire?.id : _selectedDam?.id,
        dombaService: _dombaService,
      ),
    );

    if (picked == null || !mounted) return;
    setState(() {
      if (isSire) {
        _selectedSire = picked;
      } else {
        _selectedDam = picked;
      }
      _submitError = null;
    });

    if (_selectedSire != null && _selectedDam != null) {
      _checkKekerabatan();
    }
  }

  Future<void> _checkKekerabatan() async {
    if (_selectedSire == null || _selectedDam == null) return;
    setState(() {
      _isCheckingKinship = true;
      _kinshipData = null;
      _kinshipMeta = null;
      _kinshipError = null;
    });

    final res = await _kekerabatanService.checkKekerabatan(
      _selectedSire!.id,
      _selectedDam!.id,
    );

    if (!mounted) return;
    setState(() {
      _isCheckingKinship = false;
      if (res['success'] == true) {
        _kinshipData = res['data'] is Map
            ? Map<String, dynamic>.from(res['data'] as Map)
            : null;
        _kinshipMeta = res['meta'] is Map
            ? Map<String, dynamic>.from(res['meta'] as Map)
            : null;
      } else {
        _kinshipError = res['message']?.toString();
      }
    });
  }

  Future<void> _pickTanggalKawin() async {
    final now = DateTime.now();
    final maxDate = now.add(const Duration(days: 1));
    DateTime minDate = DateTime(2015);
    for (final d in [_selectedSire?.tanggalLahir, _selectedDam?.tanggalLahir]) {
      if (d != null && d.isNotEmpty) {
        final parsed = DateTime.tryParse(d);
        if (parsed != null && parsed.isAfter(minDate)) {
          minDate = parsed;
        }
      }
    }
    final initial = _tanggalKawin.isBefore(minDate)
        ? minDate
        : (_tanggalKawin.isAfter(maxDate) ? now : _tanggalKawin);

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: minDate,
      lastDate: maxDate,
    );
    if (picked != null && mounted) {
      setState(() {
        _tanggalKawin = picked;
        _submitError = null;
      });
    }
  }

  Future<void> _submit() async {
    if (_selectedSire == null || _selectedDam == null) {
      setState(() {
        _submitError = 'Pilih Pejantan (Sire) dan Induk (Dam) terlebih dahulu.';
      });
      return;
    }

    setState(() {
      _isSubmitting = true;
      _submitError = null;
    });

    final blok = _blokCtrl.text.trim();
    final payload = <String, dynamic>{
      'sire_id': _selectedSire!.id,
      'dam_id': _selectedDam!.id,
      'tanggal_kawin': _isoDate(_tanggalKawin),
      if (blok.isNotEmpty) 'blok_kandang': blok,
    };

    final res = await _perkawinanService.deklarasiPerkawinan(payload);
    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (res['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            res['is_offline'] == true
                ? res['message'].toString()
                : 'Deklarasi perkawinan berhasil dicatat.',
          ),
          backgroundColor: AppTheme.primaryDark,
        ),
      );
      Navigator.pop(context, true);
    } else {
      String msg = res['message']?.toString() ?? 'Gagal mencatat perkawinan.';
      if (res['errors'] is Map) {
        final errMap = res['errors'] as Map;
        final details = errMap.entries
            .map((e) => e.value is List ? (e.value as List).join(', ') : '${e.value}')
            .join('\n');
        if (details.isNotEmpty) msg = '$msg\n$details';
      }
      setState(() => _submitError = msg);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;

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
            Text(
              'SMART BREEDING',
              style: TextStyle(
                color: AppTheme.primaryDark,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Catat Perkawinan Baru',
              style: TextStyle(
                color: AppTheme.textDark,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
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
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9FDF9),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE5EBE5)),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(Icons.info_outline, size: 18, color: AppTheme.textDark),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Pilih Pejantan (jantan terverifikasi aktif) dan Induk (betina terverifikasi aktif). Deklarasi ganda pada pasangan dan tanggal yang sama ditolak server (409).',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: AppTheme.textGrey,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  if (_submitError != null) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF2F2),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.red.shade200),
                      ),
                      child: Text(
                        _submitError!,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.red.shade900,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  _buildParentSelector(
                    title: 'Pejantan (Sire) *',
                    badge: 'Jantan • Terverifikasi • Aktif',
                    domba: _selectedSire,
                    isSire: true,
                    onTap: () => _pickDomba(isSire: true),
                  ),
                  const SizedBox(height: 18),

                  _buildParentSelector(
                    title: 'Induk (Dam) *',
                    badge: 'Betina • Terverifikasi • Aktif',
                    domba: _selectedDam,
                    isSire: false,
                    onTap: () => _pickDomba(isSire: false),
                  ),
                  const SizedBox(height: 20),

                  if (_selectedSire != null && _selectedDam != null) ...[
                    _buildKinshipPreviewCard(),
                    const SizedBox(height: 20),
                  ],

                  RichText(
                    text: const TextSpan(
                      style: TextStyle(
                        color: AppTheme.textDark,
                        fontWeight: FontWeight.bold,
                      ),
                      children: [
                        TextSpan(text: 'Tanggal Perkawinan '),
                        TextSpan(text: '*', style: TextStyle(color: Colors.red)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: _pickTanggalKawin,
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
                            _isoDate(_tanggalKawin),
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textDark,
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

                  const Text(
                    'Blok Kandang (Opsional)',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13.5,
                      color: AppTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _blokCtrl,
                    maxLength: 100,
                    decoration: InputDecoration(
                      hintText: 'Contoh: Blok 2 / Kandang Pemuliaan A',
                      counterText: '',
                      prefixIcon: const Icon(
                        Icons.grid_view_outlined,
                        color: AppTheme.primaryDark,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  const Text(
                    'Dicatat Oleh',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13.5,
                      color: AppTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF9FDF9),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE5EBE5)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.badge_outlined, color: AppTheme.textDark),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            user != null
                                ? '${user.nama} (${user.role})'
                                : 'Pengguna aktif (diambil dari token)',
                            style: const TextStyle(fontSize: 13.5),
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
            child: Row(
              children: [
                Expanded(
                  flex: 1,
                  child: TextButton(
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: AppTheme.tagGrey,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _isSubmitting ? null : () => Navigator.pop(context),
                    child: const Text(
                      'Batal',
                      style: TextStyle(
                        color: AppTheme.textDark,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  flex: 2,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: AppTheme.primaryDark,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: _isSubmitting ? null : _submit,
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
                              Icon(Icons.save_outlined, color: Colors.white, size: 18),
                              SizedBox(width: 8),
                              Text(
                                'Simpan Perkawinan',
                                style: TextStyle(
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
          ),
        ],
      ),
    );
  }

  Widget _buildParentSelector({
    required String title,
    required String badge,
    required DombaModel? domba,
    required bool isSire,
    required VoidCallback onTap,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: AppTheme.textDark,
                fontWeight: FontWeight.bold,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: BoxDecoration(
                color: AppTheme.tagGrey,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                badge,
                style: const TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textDark,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE5EBE5)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isSire ? AppTheme.tagGreen : const Color(0xFFFFEAEA),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    isSire ? Icons.male : Icons.female,
                    color: isSire ? AppTheme.primaryDark : Colors.red.shade900,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: domba == null
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isSire ? 'Pilih Pejantan' : 'Pilih Induk',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 2),
                            const Text(
                              'Ketuk untuk memilih dari daftar domba aktif terverifikasi',
                              style: TextStyle(fontSize: 11, color: AppTheme.textGrey),
                            ),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${domba.tagId ?? "#${domba.id}"} (${domba.nama ?? "-"})',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${domba.ras ?? "Lokal"} • ${domba.status} • ${domba.kandang ?? "-"}',
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AppTheme.textGrey,
                              ),
                            ),
                          ],
                        ),
                ),
                const Icon(Icons.swap_horiz, color: AppTheme.primaryDark),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildKinshipPreviewCard() {
    if (_isCheckingKinship) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFF9FDF9),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE5EBE5)),
        ),
        child: const Row(
          children: [
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            SizedBox(width: 12),
            Text(
              'Memeriksa estimasi koefisien inbreeding (F)...',
              style: TextStyle(fontSize: 12, color: AppTheme.textGrey),
            ),
          ],
        ),
      );
    }

    if (_kinshipError != null) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF8E8),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.orange.shade200),
        ),
        child: Text(
          'Pratinjau kekerabatan tidak tersedia: $_kinshipError',
          style: TextStyle(fontSize: 11.5, color: Colors.orange.shade900),
        ),
      );
    }

    if (_kinshipData == null) return const SizedBox.shrink();

    final double f = ((_kinshipData!['nilai_f'] ?? 0.0) as num).toDouble();
    final String label =
        (_kinshipData!['label_risiko'] ?? 'aman').toString().toLowerCase();
    final String kepercayaan =
        (_kinshipData!['tingkat_kepercayaan_data'] ?? 'sedang')
            .toString()
            .toUpperCase();
    final List<dynamic> batasan =
        _kinshipMeta?['batasan'] as List<dynamic>? ?? const [];

    Color badgeBg = AppTheme.tagGreen;
    Color badgeColor = AppTheme.primaryDark;
    if (label == 'waspada') {
      badgeBg = const Color(0xFFFFF3CD);
      badgeColor = const Color(0xFF856404);
    } else if (label == 'berisiko') {
      badgeBg = AppTheme.tagRed;
      badgeColor = Colors.red.shade900;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF9FDF9),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5EBE5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Pratinjau Kekerabatan',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: badgeBg,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  label.toUpperCase(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: badgeColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'F = ${(f * 100).toStringAsFixed(2)}%',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Georgia',
                  color: badgeColor,
                ),
              ),
              Text(
                'Kepercayaan: $kepercayaan',
                style: const TextStyle(fontSize: 11, color: AppTheme.textGrey),
              ),
            ],
          ),
          if (batasan.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              batasan.first.toString(),
              style: const TextStyle(fontSize: 10.5, color: AppTheme.textGrey),
            ),
          ],
        ],
      ),
    );
  }
}

class _EligibleSheepPickerModal extends StatefulWidget {
  final bool isSire;
  final int? currentSelectedId;
  final DombaService dombaService;

  const _EligibleSheepPickerModal({
    required this.isSire,
    required this.currentSelectedId,
    required this.dombaService,
  });

  @override
  State<_EligibleSheepPickerModal> createState() =>
      _EligibleSheepPickerModalState();
}

class _EligibleSheepPickerModalState extends State<_EligibleSheepPickerModal> {
  final TextEditingController _searchCtrl = TextEditingController();
  Timer? _debounce;
  List<DombaModel> _items = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetch('');
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _fetch(String query) async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    final res = await widget.dombaService.getDaftarDomba(
      jenisKelamin: widget.isSire ? 'jantan' : 'betina',
      statusVerifikasi: 'terverifikasi',
      search: query.isNotEmpty ? query : null,
      limit: 50,
    );
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      if (res['success'] == true && res['data'] is List<DombaModel>) {
        _items = (res['data'] as List<DombaModel>)
            .where((d) => d.status.toLowerCase() != 'non_aktif')
            .toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: Material(
        color: Colors.white,
        clipBehavior: Clip.antiAlias,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: SizedBox(
          height: media.size.height * 0.76,
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 44,
                height: 5,
                decoration: BoxDecoration(
                  color: const Color(0xFFD5DBD4),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 12, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.isSire
                            ? 'Pilih Pejantan (Jantan Aktif)'
                            : 'Pilih Induk (Betina Aktif)',
                        style: const TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.bold,
                        ),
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
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: (val) {
                    _debounce?.cancel();
                    _debounce = Timer(
                      const Duration(milliseconds: 300),
                      () => _fetch(val.trim()),
                    );
                  },
                  decoration: InputDecoration(
                    hintText: 'Cari tag_id atau nama...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: AppTheme.backgroundLight,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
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
                              'Tidak ada domba terverifikasi aktif yang tersedia.',
                              style: TextStyle(color: AppTheme.textGrey),
                            ),
                          )
                        : ListView.separated(
                            itemCount: _items.length,
                            separatorBuilder: (_, _) => const Divider(height: 1),
                            itemBuilder: (_, idx) {
                              final d = _items[idx];
                              final selected = d.id == widget.currentSelectedId;
                              return ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: widget.isSire
                                      ? AppTheme.tagGreen
                                      : const Color(0xFFFFEAEA),
                                  child: Icon(
                                    widget.isSire ? Icons.male : Icons.female,
                                    color: widget.isSire
                                        ? AppTheme.primaryDark
                                        : Colors.red.shade800,
                                  ),
                                ),
                                title: Text(
                                  '${d.tagId ?? "#${d.id}"} (${d.nama ?? "-"})',
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                subtitle: Text(
                                  '${d.ras ?? "Lokal"} • ${d.status} • ${d.kandang ?? "-"}',
                                  style: const TextStyle(fontSize: 11.5),
                                ),
                                trailing: selected
                                    ? const Icon(
                                        Icons.check_circle,
                                        color: AppTheme.primaryDark,
                                      )
                                    : const Icon(Icons.chevron_right),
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
