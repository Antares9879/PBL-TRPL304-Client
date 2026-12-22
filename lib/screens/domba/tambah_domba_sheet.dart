import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/domba_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/domba_provider.dart';
import '../../services/domba_service.dart';
import '../../theme/app_theme.dart';

/// Bottom sheet "Tambah Domba Baru" (Modul 1).
///
/// Peternak hanya mengirim biodata dasar. Admin dapat menetapkan
/// sire/dam/foundation stock saat pembuatan sesuai kontrak `POST /domba`.
class TambahDombaSheet extends ConsumerStatefulWidget {
  const TambahDombaSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const TambahDombaSheet(),
    );
  }

  @override
  ConsumerState<TambahDombaSheet> createState() => _TambahDombaSheetState();
}

class _TambahDombaSheetState extends ConsumerState<TambahDombaSheet> {
  static const _draftKey = 'tambah_domba_draft';
  static const _usulanPrefix = 'usulan_silsilah_';

  static const Color _softGreen = Color(0xFFE8F1E6);
  static const Color _softGreenBorder = Color(0xFFCFE3CC);
  static const Color _accentGreen = Color(0xFF4F7A48);
  static const List<String> _rasOptions = [
    'Garut',
    'Dorper',
    'Texel',
    'Cross',
    'Lokal',
  ];
  static const List<String> _bulan = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  final _formKey = GlobalKey<FormState>();
  final _tagCtrl = TextEditingController();
  final _namaCtrl = TextEditingController();
  final _kandangCtrl = TextEditingController();

  String _suggestedTag = '';
  String? _jenisKelamin;
  DateTime? _tanggalLahir;
  String? _ras;
  DombaModel? _usulanSire;
  DombaModel? _usulanDam;
  bool _isFoundationStock = false;

  bool _submitting = false;
  bool _draftLoaded = false;
  bool _showGenderError = false;
  bool _showDateError = false;
  String? _tagServerError;

  @override
  void initState() {
    super.initState();
    _suggestedTag = _computeSuggestedTag();
    _tagCtrl.text = _suggestedTag;
    _tagCtrl.addListener(() => setState(() => _tagServerError = null));
    _namaCtrl.addListener(() => setState(() {}));
    _loadDraft();
  }

  @override
  void dispose() {
    _tagCtrl.dispose();
    _namaCtrl.dispose();
    _kandangCtrl.dispose();
    super.dispose();
  }

  // ───────────────────────── Helpers ─────────────────────────

  List<DombaModel> get _loadedDomba =>
      ref.read(dombaListProvider).asData?.value ?? const <DombaModel>[];

  bool get _isAdmin =>
      ref.read(authProvider).user?.role.toLowerCase() == 'admin';

  /// Usulan tag berikutnya berdasar pola `PREFIX-ANGKA` yang paling sering
  /// muncul di data yang sudah dimuat. Tetap bisa diubah pengguna; keunikan
  /// final divalidasi server (409 "tag_id sudah digunakan").
  String _computeSuggestedTag() {
    final pattern = RegExp(r'^([A-Za-z]+)-(\d+)$');
    final prefixCount = <String, int>{};
    final prefixMax = <String, int>{};
    final prefixWidth = <String, int>{};
    for (final d in _loadedDomba) {
      final m = pattern.firstMatch(d.tagId ?? '');
      if (m == null) continue;
      final prefix = m.group(1)!.toUpperCase();
      final digits = m.group(2)!;
      final n = int.parse(digits);
      prefixCount[prefix] = (prefixCount[prefix] ?? 0) + 1;
      if (n > (prefixMax[prefix] ?? -1)) {
        prefixMax[prefix] = n;
      }
      if (digits.length > (prefixWidth[prefix] ?? 0)) {
        prefixWidth[prefix] = digits.length;
      }
    }
    if (prefixCount.isEmpty) return 'RA-${1001 + _loadedDomba.length}';
    final prefix = prefixCount.entries
        .reduce((a, b) => a.value >= b.value ? a : b)
        .key;
    final next = (prefixMax[prefix] ?? 0) + 1;
    return '$prefix-${next.toString().padLeft(prefixWidth[prefix] ?? 4, '0')}';
  }

  String _formatTanggal(DateTime d) =>
      '${d.day} ${_bulan[d.month - 1]} ${d.year}';

  String _isoDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  void _autoGenerateTag() {
    final suggestedTag = _computeSuggestedTag();
    setState(() {
      _suggestedTag = suggestedTag;
      _tagCtrl.text = suggestedTag;
      _tagCtrl.selection = TextSelection.collapsed(offset: suggestedTag.length);
      _tagServerError = null;
    });
  }

  Map<String, dynamic>? _dombaRef(DombaModel? d) => d == null
      ? null
      : {
          'id': d.id,
          'tag_id': d.tagId,
          'nama': d.nama,
          'jenis_kelamin': d.jenisKelamin,
          'ras': d.ras,
          'kandang': d.kandang,
        };

  DombaModel? _dombaFromRef(dynamic json) {
    if (json is! Map<String, dynamic>) return null;
    return DombaModel(
      id: json['id'] ?? 0,
      tagId: json['tag_id'],
      nama: json['nama'],
      jenisKelamin: json['jenis_kelamin'] ?? 'jantan',
      ras: json['ras'],
      kandang: json['kandang'],
      status: 'breeding_stock',
      statusVerifikasi: 'terverifikasi',
      isFoundationStock: false,
    );
  }

  // ───────────────────────── Draf lokal ─────────────────────────

  Future<void> _loadDraft() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_draftKey);
    if (raw == null || !mounted) return;
    try {
      final j = jsonDecode(raw) as Map<String, dynamic>;
      setState(() {
        _tagCtrl.text = (j['tag_id'] as String?)?.isNotEmpty == true
            ? j['tag_id']
            : _suggestedTag;
        _namaCtrl.text = j['nama'] ?? '';
        _kandangCtrl.text = j['kandang'] ?? '';
        _jenisKelamin = j['jenis_kelamin'];
        _tanggalLahir = j['tanggal_lahir'] != null
            ? DateTime.tryParse(j['tanggal_lahir'])
            : null;
        _ras = j['ras'];
        _usulanSire = _dombaFromRef(j['usulan_sire']);
        _usulanDam = _dombaFromRef(j['usulan_dam']);
        _isFoundationStock = j['is_foundation_stock'] == true;
        _draftLoaded = true;
      });
    } catch (_) {
      await prefs.remove(_draftKey);
    }
  }

  Future<void> _saveDraft() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _draftKey,
      jsonEncode({
        'tag_id': _tagCtrl.text.trim(),
        'nama': _namaCtrl.text.trim(),
        'jenis_kelamin': _jenisKelamin,
        'tanggal_lahir': _tanggalLahir != null
            ? _isoDate(_tanggalLahir!)
            : null,
        'ras': _ras,
        'kandang': _kandangCtrl.text.trim(),
        'usulan_sire': _dombaRef(_usulanSire),
        'usulan_dam': _dombaRef(_usulanDam),
        'is_foundation_stock': _isFoundationStock,
        'disimpan_pada': DateTime.now().toIso8601String(),
      }),
    );
    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Draf disimpan di perangkat. Buka "Tambah domba" untuk melanjutkan.',
        ),
      ),
    );
  }

  Future<void> _discardDraft() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_draftKey);
    if (!mounted) return;
    setState(() {
      _draftLoaded = false;
      _tagCtrl.text = _suggestedTag;
      _namaCtrl.clear();
      _kandangCtrl.clear();
      _jenisKelamin = null;
      _tanggalLahir = null;
      _ras = null;
      _usulanSire = null;
      _usulanDam = null;
      _isFoundationStock = false;
    });
  }

  // ───────────────────────── Submit ─────────────────────────

  Future<void> _submit() async {
    final formOk = _formKey.currentState?.validate() ?? false;
    setState(() {
      _showGenderError = _jenisKelamin == null;
      _showDateError = _tanggalLahir == null;
    });
    if (!formOk || _jenisKelamin == null || _tanggalLahir == null) return;

    setState(() => _submitting = true);

    late final Map<String, dynamic> payload;
    try {
      payload = buildDombaCreatePayload(
        isAdmin: _isAdmin,
        tagId: _tagCtrl.text.trim(),
        nama: _namaCtrl.text.trim(),
        jenisKelamin: _jenisKelamin!,
        tanggalLahir: _isoDate(_tanggalLahir!),
        ras: _ras,
        kandang: _kandangCtrl.text.trim(),
        sireId: _isFoundationStock ? null : _usulanSire?.id,
        damId: _isFoundationStock ? null : _usulanDam?.id,
        isFoundationStock: _isFoundationStock,
        sireGender: _usulanSire?.jenisKelamin,
        damGender: _usulanDam?.jenisKelamin,
      );
    } on ArgumentError catch (error) {
      setState(() => _submitting = false);
      final message = error.message?.toString() ?? 'Tetua tidak sesuai jenis kelamin.';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
      return;
    }

    final result = await ref.read(dombaServiceProvider).tambahDomba(payload);
    if (!mounted) return;
    setState(() => _submitting = false);

    if (result['success'] != true) {
      final msg = (result['message'] ?? 'Gagal menyimpan data domba')
          .toString();
      if (msg.toLowerCase().contains('tag_id')) {
        setState(
          () => _tagServerError = 'Tag ID sudah digunakan, pakai tag lain.',
        );
        _formKey.currentState?.validate();
      }
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_draftKey);
    final newId = (result['data'] is Map) ? result['data']['id'] : null;
    if (!_isAdmin &&
        newId != null &&
        (_usulanSire != null || _usulanDam != null)) {
      await prefs.setString(
        '$_usulanPrefix$newId',
        jsonEncode({
          'usulan_sire': _dombaRef(_usulanSire),
          'usulan_dam': _dombaRef(_usulanDam),
        }),
      );
    }

    ref.read(dombaListProvider.notifier).fetchInitial();
    if (!mounted) return;
    Navigator.pop(context);
    final offline = result['is_offline'] == true;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          offline
              ? (result['message'] ??
                    'Data tersimpan offline dan akan dikirim saat online')
              : _isAdmin
              ? 'Domba ${payload['tag_id']} berhasil ditambahkan.'
              : 'Domba ${payload['tag_id']} diajukan. Menunggu verifikasi Admin.',
        ),
      ),
    );
  }

  // ───────────────────────── Pickers ─────────────────────────

  Future<void> _pickTanggal() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _tanggalLahir ?? now,
      firstDate: DateTime(now.year - 15),
      lastDate: now,
      helpText: 'Tanggal lahir domba',
    );
    if (picked != null) {
      setState(() {
        _tanggalLahir = picked;
        _showDateError = false;
      });
    }
  }

  Future<void> _pickParent({required bool isSire}) async {
    final kelamin = isSire ? 'jantan' : 'betina';
    final candidates = _loadedDomba
        .where((d) => d.jenisKelamin.toLowerCase() == kelamin)
        .toList();

    final result = await showModalBottomSheet<_ParentPick>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ParentPickerSheet(
        title: _isAdmin
            ? (isSire ? 'Pilih Pejantan (Sire)' : 'Pilih Indukan (Dam)')
            : (isSire ? 'Usulan Pejantan (Sire)' : 'Usulan Induk (Dam)'),
        isSire: isSire,
        initialCandidates: candidates,
        selectedId: (isSire ? _usulanSire : _usulanDam)?.id,
        dombaService: ref.read(dombaServiceProvider),
      ),
    );
    if (result == null) return;
    setState(() {
      if (isSire) {
        _usulanSire = result.domba;
      } else {
        _usulanDam = result.domba;
      }
    });
  }

  // ───────────────────────── UI ─────────────────────────

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
      child: Material(
        color: Colors.white,
        clipBehavior: Clip.antiAlias,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: media.size.height * 0.92),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildHeader(),
              Flexible(
                child: Form(
                  key: _formKey,
                  child: ListView(
                    shrinkWrap: true,
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                    children: [
                      if (_draftLoaded) ...[
                        _buildDraftNotice(),
                        const SizedBox(height: 12),
                      ],
                      _buildInfoBanner(),
                      const SizedBox(height: 20),
                      _buildTagField(),
                      const SizedBox(height: 18),
                      _buildNamaField(),
                      const SizedBox(height: 18),
                      _buildGenderSelector(),
                      const SizedBox(height: 18),
                      _buildTanggalField(),
                      const SizedBox(height: 22),
                      _buildSilsilahSection(),
                      const SizedBox(height: 22),
                      _buildDetailSection(),
                    ],
                  ),
                ),
              ),
              _buildFooter(media.padding.bottom),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 12, 8),
      child: Column(
        children: [
          Container(
            width: 44,
            height: 5,
            decoration: BoxDecoration(
              color: const Color(0xFFD5DBD4),
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tambah Domba Baru',
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _isAdmin
                          ? 'Isi biodata dan tetapkan tetua resmi jika diperlukan.'
                          : 'Isi biodata ternak. Data silsilah akan diverifikasi oleh Admin.',
                      style: const TextStyle(
                        fontSize: 13.5,
                        color: AppTheme.textGrey,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                key: const Key('tambah_domba_close'),
                tooltip: 'Tutup',
                icon: const Icon(Icons.close, color: AppTheme.textDark),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDraftNotice() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF6E0),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          const Icon(Icons.history, size: 18, color: Color(0xFF9A6B00)),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'Melanjutkan draf tersimpan.',
              style: TextStyle(fontSize: 12, color: Color(0xFF7A5500)),
            ),
          ),
          TextButton(
            onPressed: _discardDraft,
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size(0, 28),
              visualDensity: VisualDensity.compact,
            ),
            child: const Text(
              'Hapus draf',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Color(0xFF9A6B00),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoBanner() {
    final isAdmin = _isAdmin;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _softGreen,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _softGreenBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: _softGreenBorder),
            ),
            child: const Icon(
              Icons.verified_outlined,
              size: 18,
              color: AppTheme.primaryDark,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isAdmin
                      ? 'REGISTRASI TERNAK ADMIN'
                      : 'REGISTRASI TERNAK MANDIRI',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                    color: AppTheme.primaryDark,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isAdmin
                      ? 'Isi biodata dan tetapkan tetua resmi saat domba dibuat.'
                      : 'Isi biodata dasar. Silsilah akan diverifikasi sebelum masuk breeding aktif.',
                  style: const TextStyle(
                    fontSize: 12,
                    color: _accentGreen,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _label(String text, {bool required = false, Widget? trailing}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Text(
            required ? '${text.toUpperCase()} *' : text.toUpperCase(),
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.7,
              color: AppTheme.textDark,
            ),
          ),
          if (trailing != null) ...[const Spacer(), trailing],
        ],
      ),
    );
  }

  InputDecoration _decoration({String? hint, Widget? suffix}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFFA3AAA2)),
      suffixIcon: suffix,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.red.shade300),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.red.shade400),
      ),
    );
  }

  Widget _buildTagField() {
    final isAuto = _tagCtrl.text.trim() == _suggestedTag;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label('Tag ID / Eartag', required: true),
        TextFormField(
          key: const Key('tambah_domba_tag'),
          controller: _tagCtrl,
          textCapitalization: TextCapitalization.characters,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 15,
            color: AppTheme.textDark,
          ),
          decoration:
              _decoration(
                hint: 'Contoh: RA-1203',
                suffix: Padding(
                  padding: const EdgeInsets.only(right: 10),
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: isAuto
                        ? Container(
                            key: const ValueKey('auto'),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: _softGreen,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.auto_awesome,
                                  size: 13,
                                  color: _accentGreen,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'Auto-generated',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: _accentGreen,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : IconButton(
                            key: const ValueKey('reset'),
                            tooltip: 'Pakai tag otomatis ($_suggestedTag)',
                            icon: const Icon(
                              Icons.auto_awesome,
                              size: 18,
                              color: AppTheme.textGrey,
                            ),
                            onPressed: _autoGenerateTag,
                          ),
                  ),
                ),
              ).copyWith(
                suffixIconConstraints: const BoxConstraints(minHeight: 32),
              ),
          validator: (v) {
            if (v == null || v.trim().isEmpty) return 'Tag ID wajib diisi';
            return _tagServerError;
          },
        ),
        const SizedBox(height: 6),
        const Text(
          'ID unik terenkripsi untuk identitas fisik domba di kandang.',
          style: TextStyle(fontSize: 11.5, color: AppTheme.textGrey),
        ),
      ],
    );
  }

  Widget _buildNamaField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label('Nama Domba'),
        TextFormField(
          key: const Key('tambah_domba_nama'),
          controller: _namaCtrl,
          textCapitalization: TextCapitalization.words,
          style: const TextStyle(fontSize: 15, color: AppTheme.textDark),
          decoration: _decoration(
            hint: 'Contoh: Kirana',
            suffix: _namaCtrl.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Kosongkan',
                    icon: const Icon(
                      Icons.cancel_outlined,
                      size: 20,
                      color: AppTheme.textGrey,
                    ),
                    onPressed: _namaCtrl.clear,
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildGenderSelector() {
    Widget option(String value, String text, IconData icon) {
      final selected = _jenisKelamin == value;
      return Expanded(
        child: GestureDetector(
          key: Key('tambah_domba_jk_$value'),
          onTap: () => setState(() {
            _jenisKelamin = value;
            _showGenderError = false;
          }),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            padding: const EdgeInsets.symmetric(vertical: 13),
            decoration: BoxDecoration(
              color: selected ? AppTheme.primaryDark : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: AppTheme.primaryDark.withValues(alpha: 0.25),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: selected ? Colors.white : AppTheme.textDark,
                ),
                const SizedBox(width: 6),
                Text(
                  text,
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    color: selected ? Colors.white : AppTheme.textDark,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label('Jenis Kelamin', required: true),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: _softGreen,
            borderRadius: BorderRadius.circular(13),
            border: _showGenderError
                ? Border.all(color: Colors.red.shade300)
                : null,
          ),
          child: Row(
            children: [
              option('jantan', 'Jantan', Icons.male),
              const SizedBox(width: 4),
              option('betina', 'Betina', Icons.female),
            ],
          ),
        ),
        if (_showGenderError)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 12),
            child: Text(
              'Pilih jenis kelamin',
              style: TextStyle(fontSize: 12, color: Colors.red.shade700),
            ),
          ),
      ],
    );
  }

  Widget _buildTanggalField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label('Tanggal Lahir', required: true),
        InkWell(
          key: const Key('tambah_domba_tanggal'),
          borderRadius: BorderRadius.circular(12),
          onTap: _pickTanggal,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _showDateError
                    ? Colors.red.shade300
                    : const Color(0xFFE5EBE5),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _tanggalLahir != null
                        ? _formatTanggal(_tanggalLahir!)
                        : 'Pilih tanggal lahir',
                    style: TextStyle(
                      fontSize: 15,
                      color: _tanggalLahir != null
                          ? AppTheme.textDark
                          : const Color(0xFFA3AAA2),
                    ),
                  ),
                ),
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 20,
                  color: AppTheme.textDark,
                ),
              ],
            ),
          ),
        ),
        if (_showDateError)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 12),
            child: Text(
              'Tanggal lahir wajib diisi',
              style: TextStyle(fontSize: 12, color: Colors.red.shade700),
            ),
          ),
      ],
    );
  }

  Widget _buildSilsilahSection() {
    final isAdmin = _isAdmin;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(height: 1, color: const Color(0xFFEDF1EC)),
        const SizedBox(height: 16),
        _label(
          isAdmin ? 'Silsilah & Tetua' : 'Silsilah Awal',
          trailing: Text(
            isAdmin ? 'Penetapan Admin' : 'Verifikasi Tahap Awal',
            style: const TextStyle(fontSize: 11.5, color: AppTheme.textGrey),
          ),
        ),
        if (isAdmin)
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'Foundation Stock (Ternak Luar)',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
            ),
            subtitle: const Text(
              'Ternak dari luar tanpa sire/dam.',
              style: TextStyle(fontSize: 11.5, color: AppTheme.textGrey),
            ),
            value: _isFoundationStock,
            activeColor: AppTheme.primaryDark,
            onChanged: (value) {
              setState(() {
                _isFoundationStock = value ?? false;
                if (_isFoundationStock) {
                  _usulanSire = null;
                  _usulanDam = null;
                }
              });
            },
          ),
        if (!_isFoundationStock || !isAdmin) ...[
          _ParentCard(
            key: const Key('tambah_domba_sire'),
            roleLabel: 'PEJANTAN (SIRE)',
            icon: Icons.male,
            domba: _usulanSire,
            onTap: () => _pickParent(isSire: true),
            onClear: _usulanSire == null
                ? null
                : () => setState(() => _usulanSire = null),
          ),
          const SizedBox(height: 10),
          _ParentCard(
            key: const Key('tambah_domba_dam'),
            roleLabel: 'INDUK (DAM)',
            icon: Icons.female,
            domba: _usulanDam,
            onTap: () => _pickParent(isSire: false),
            onClear: _usulanDam == null
                ? null
                : () => setState(() => _usulanDam = null),
          ),
        ],
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.info_outline, size: 14, color: AppTheme.textGrey),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                isAdmin
                    ? 'Tetua dipilih berdasarkan jenis kelamin dan dapat ditetapkan langsung saat domba dibuat.'
                    : 'Opsional. Usulan ini hanya disimpan di perangkat sebagai catatan — tetua resmi ditetapkan Admin saat verifikasi.',
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppTheme.textGrey,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDetailSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label('Ras'),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _rasOptions.map((r) {
            final selected = _ras == r;
            return ChoiceChip(
              label: Text(r),
              selected: selected,
              showCheckmark: false,
              onSelected: (v) => setState(() => _ras = v ? r : null),
              labelStyle: TextStyle(
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? Colors.white : AppTheme.textDark,
              ),
              selectedColor: AppTheme.primaryDark,
              backgroundColor: _softGreen,
              side: BorderSide(
                color: selected ? AppTheme.primaryDark : _softGreenBorder,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 18),
        _label('Kandang'),
        TextFormField(
          key: const Key('tambah_domba_kandang'),
          controller: _kandangCtrl,
          textCapitalization: TextCapitalization.words,
          decoration: _decoration(hint: 'Contoh: Kandang A'),
        ),
      ],
    );
  }

  Widget _buildFooter(double bottomInset) {
    return Container(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 12 + bottomInset),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton.icon(
              key: const Key('tambah_domba_submit'),
              onPressed: _submitting ? null : _submit,
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 0,
                disabledBackgroundColor: AppTheme.primaryDark.withValues(
                  alpha: 0.6,
                ),
              ),
              icon: _submitting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.check_circle_outline, size: 20),
              label: Text(
                _submitting
                    ? 'Menyimpan...'
                    : (_isAdmin
                          ? 'Simpan Domba'
                          : 'Simpan & Ajukan Verifikasi'),
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 46,
                  child: OutlinedButton.icon(
                    key: const Key('tambah_domba_draft'),
                    onPressed: _submitting ? null : _saveDraft,
                    style: OutlinedButton.styleFrom(
                      backgroundColor: _softGreen,
                      side: const BorderSide(color: _softGreenBorder),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      foregroundColor: AppTheme.textDark,
                    ),
                    icon: const Icon(Icons.save_outlined, size: 18),
                    label: const Text(
                      'Simpan Draf',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 46,
                  child: TextButton(
                    key: const Key('tambah_domba_batal'),
                    onPressed: _submitting
                        ? null
                        : () => Navigator.pop(context),
                    style: TextButton.styleFrom(
                      foregroundColor: AppTheme.textDark,
                    ),
                    child: const Text(
                      'Batal',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ───────────────────────── Sub-widgets ─────────────────────────

class _ParentCard extends StatelessWidget {
  final String roleLabel;
  final IconData icon;
  final DombaModel? domba;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  const _ParentCard({
    super.key,
    required this.roleLabel,
    required this.icon,
    required this.domba,
    required this.onTap,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final d = domba;
    final subtitle = d == null
        ? 'Ketuk untuk memilih (opsional)'
        : [
            d.ras,
            d.kandang,
          ].where((e) => e != null && e.isNotEmpty).join(' · ');
    return Material(
      color: const Color(0xFFE8F1E6),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFCFE3CC)),
                ),
                child: Icon(icon, size: 20, color: AppTheme.primaryDark),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      roleLabel,
                      style: const TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                        color: AppTheme.textGrey,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      d == null
                          ? 'Belum dipilih'
                          : '${d.tagId ?? '#${d.id}'}${d.nama != null && d.nama != d.tagId ? ' (${d.nama})' : ''}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: d == null
                            ? AppTheme.textGrey
                            : AppTheme.textDark,
                      ),
                    ),
                    if (subtitle.isNotEmpty)
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: AppTheme.textGrey,
                        ),
                      ),
                  ],
                ),
              ),
              if (onClear != null)
                IconButton(
                  tooltip: 'Hapus usulan',
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(
                    Icons.close,
                    size: 18,
                    color: AppTheme.textGrey,
                  ),
                  onPressed: onClear,
                ),
              Container(
                width: 34,
                height: 34,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  d == null ? Icons.add : Icons.sync,
                  size: 18,
                  color: AppTheme.textDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ParentPick {
  final DombaModel? domba;
  const _ParentPick(this.domba);
}

class _ParentPickerSheet extends StatefulWidget {
  final String title;
  final bool isSire;
  final List<DombaModel> initialCandidates;
  final int? selectedId;
  final DombaService dombaService;

  const _ParentPickerSheet({
    required this.title,
    required this.isSire,
    required this.initialCandidates,
    this.selectedId,
    required this.dombaService,
  });

  @override
  State<_ParentPickerSheet> createState() => _ParentPickerSheetState();
}

class _ParentPickerSheetState extends State<_ParentPickerSheet> {
  final TextEditingController _searchCtrl = TextEditingController();
  Timer? _debounceTimer;
  List<DombaModel> _items = [];
  bool _isLoading = false;
  String _currentQuery = '';

  @override
  void initState() {
    super.initState();
    _items = List.from(widget.initialCandidates);
    _fetchCandidates('');
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onSearchChanged(String val) {
    _currentQuery = val.trim();
    _debounceTimer?.cancel();

    // Instant local filter across initial candidates
    setState(() {
      _filterLocalAndShow();
    });

    // Debounce database-wide API search
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      _fetchCandidates(_currentQuery);
    });
  }

  void _filterLocalAndShow() {
    if (_currentQuery.isEmpty) {
      _items = List.from(widget.initialCandidates);
    } else {
      final q = _currentQuery.toLowerCase();
      _items = widget.initialCandidates.where((d) {
        final tag = (d.tagId ?? '').toLowerCase();
        final nama = (d.nama ?? '').toLowerCase();
        return tag.contains(q) || nama.contains(q);
      }).toList();
    }
  }

  Future<void> _fetchCandidates(String query) async {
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
        final List<DombaModel> apiData = res['data'];

        final Map<int, DombaModel> map = {};
        for (final d in apiData) {
          map[d.id] = d;
        }

        if (query.isEmpty) {
          for (final d in widget.initialCandidates) {
            map.putIfAbsent(d.id, () => d);
          }
        } else {
          final q = query.toLowerCase();
          for (final d in widget.initialCandidates) {
            final tag = (d.tagId ?? '').toLowerCase();
            final nama = (d.nama ?? '').toLowerCase();
            if (tag.contains(q) || nama.contains(q)) {
              map.putIfAbsent(d.id, () => d);
            }
          }
        }

        setState(() {
          _items = map.values.toList();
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
                decoration: BoxDecoration(
                  color: const Color(0xFFD5DBD4),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 12, 4),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.title,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textDark,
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
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextField(
                  controller: _searchCtrl,
                  autofocus: false,
                  onChanged: _onSearchChanged,
                  decoration: InputDecoration(
                    hintText: 'Cari ID (mis. DMB-00001) atau nama',
                    prefixIcon: const Icon(
                      Icons.search,
                      color: AppTheme.textGrey,
                    ),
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
                              _onSearchChanged('');
                            },
                          )
                        : null,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 0,
                      horizontal: 12,
                    ),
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
              ListTile(
                leading: const Icon(
                  Icons.help_outline,
                  color: AppTheme.textGrey,
                ),
                title: const Text('Tidak diketahui / kosongkan'),
                onTap: () => Navigator.pop(context, const _ParentPick(null)),
              ),
              const Divider(height: 1),
              Expanded(
                child: _isLoading && _items.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : _items.isEmpty
                    ? const Center(
                        child: Text(
                          'Tidak ada kandidat yang cocok.',
                          style: TextStyle(color: AppTheme.textGrey),
                        ),
                      )
                    : ListView.separated(
                        itemCount: _items.length,
                        separatorBuilder: (_, _) =>
                            const Divider(height: 1, indent: 72),
                        itemBuilder: (_, i) {
                          final d = _items[i];
                          final selected = d.id == widget.selectedId;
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
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                                if (d.nama != null && d.nama != d.tagId) ...[
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      '(${d.nama})',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: AppTheme.textGrey,
                                      ),
                                    ),
                                  ),
                                ],
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: d.status == 'non_aktif'
                                        ? AppTheme.tagGrey
                                        : AppTheme.tagGreen,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                  child: Text(
                                    d.status,
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      color: d.status == 'non_aktif'
                                          ? AppTheme.textGrey
                                          : AppTheme.primaryDark,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            subtitle: Text(
                              [
                                    d.ras,
                                    d.kandang,
                                    if (d.statusVerifikasi == 'pending')
                                      'Pending Verifikasi',
                                  ]
                                  .where((e) => e != null && e.isNotEmpty)
                                  .join(' · '),
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppTheme.textGrey,
                              ),
                            ),
                            trailing: selected
                                ? const Icon(
                                    Icons.check_circle,
                                    color: AppTheme.primaryDark,
                                  )
                                : null,
                            onTap: () => Navigator.pop(context, _ParentPick(d)),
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
