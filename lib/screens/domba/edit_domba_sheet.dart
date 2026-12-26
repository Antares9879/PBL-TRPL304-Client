import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/domba_model.dart';
import '../../services/domba_service.dart';
import '../../theme/app_theme.dart';
import '../../core/access_control.dart';
import '../../providers/auth_provider.dart';
import '../../providers/domba_provider.dart';

/// Bottom sheet "Edit Data Domba" (Modul 1).
///
/// Memungkinkan Admin memperbarui seluruh data domba sesuai kontrak API:
/// `PUT /domba/{id}`
/// Payload: tag_id, nama, jenis_kelamin, tanggal_lahir, ras, kandang,
/// status, sire_id, dam_id, is_foundation_stock.
class EditDombaSheet extends ConsumerStatefulWidget {
  final DombaModel domba;
  final DombaModel? initialSire;
  final DombaModel? initialDam;

  const EditDombaSheet({
    super.key,
    required this.domba,
    this.initialSire,
    this.initialDam,
  });

  static Future<DombaModel?> show(
    BuildContext context, {
    required DombaModel domba,
    DombaModel? initialSire,
    DombaModel? initialDam,
  }) {
    return showModalBottomSheet<DombaModel>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => EditDombaSheet(
        domba: domba,
        initialSire: initialSire,
        initialDam: initialDam,
      ),
    );
  }

  @override
  ConsumerState<EditDombaSheet> createState() => _EditDombaSheetState();
}

class _EditDombaSheetState extends ConsumerState<EditDombaSheet> {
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
  final _dombaService = DombaService();

  late TextEditingController _tagCtrl;
  late TextEditingController _namaCtrl;
  late TextEditingController _kandangCtrl;

  late String _jenisKelamin;
  DateTime? _tanggalLahir;
  String? _ras;
  late String _status;
  late bool _isFoundationStock;

  DombaModel? _sire;
  DombaModel? _dam;

  bool _submitting = false;
  String? _serverError;
  String? _tagServerError;

  @override
  void initState() {
    super.initState();
    final d = widget.domba;
    _tagCtrl = TextEditingController(text: d.tagId ?? '');
    _namaCtrl = TextEditingController(text: d.nama ?? '');
    _kandangCtrl = TextEditingController(text: d.kandang ?? '');
    _jenisKelamin = d.jenisKelamin.toLowerCase() == 'betina'
        ? 'betina'
        : 'jantan';
    _status = d.status;
    _isFoundationStock = canEditDombaParents(d) ? d.isFoundationStock : false;
    _ras = d.ras;

    if (d.tanggalLahir != null && d.tanggalLahir!.isNotEmpty) {
      _tanggalLahir = DateTime.tryParse(d.tanggalLahir!);
    }

    _sire = widget.initialSire;
    _dam = widget.initialDam;

    _tagCtrl.addListener(() {
      setState(() {
        _serverError = null;
        _tagServerError = null;
      });
    });
    _namaCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tagCtrl.dispose();
    _namaCtrl.dispose();
    _kandangCtrl.dispose();
    super.dispose();
  }

  String _formatTanggal(DateTime d) =>
      '${d.day} ${_bulan[d.month - 1]} ${d.year}';

  String _isoDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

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
      setState(() => _tanggalLahir = picked);
    }
  }

  Future<void> _pickParent({required bool isSire}) async {
    if (!canEditDombaParents(widget.domba)) return;

    final picked = await showModalBottomSheet<DombaModel>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _EditParentPickerModal(
        title: isSire ? 'Pilih Pejantan (Sire)' : 'Pilih Indukan (Dam)',
        isSire: isSire,
        excludeId: widget.domba.id,
        currentSelectedId: isSire ? _sire?.id : _dam?.id,
        dombaService: _dombaService,
      ),
    );

    if (picked != null) {
      setState(() {
        if (isSire) {
          _sire = picked;
        } else {
          _dam = picked;
        }
      });
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() {
      _submitting = true;
      _serverError = null;
      _tagServerError = null;
    });

    final orig = widget.domba;
    final newTag = _tagCtrl.text.trim();
    final newNama = _namaCtrl.text.trim();
    final newKandang = _kandangCtrl.text.trim();
    final newTanggal = _tanggalLahir != null ? _isoDate(_tanggalLahir!) : null;
    final payload = buildDombaUpdatePayload(
      original: orig,
      tagId: newTag,
      nama: newNama,
      jenisKelamin: _jenisKelamin,
      status: _status,
      isFoundationStock: _isFoundationStock,
      tanggalLahir: newTanggal,
      ras: _ras,
      kandang: newKandang,
      sireId: _isFoundationStock ? null : _sire?.id,
      damId: _isFoundationStock ? null : _dam?.id,
    );

    if (payload.isEmpty) {
      setState(() => _submitting = false);
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tidak ada perubahan data untuk disimpan.'),
        ),
      );
      return;
    }

    final result = await _dombaService.updateDomba(widget.domba.id, payload);

    if (!mounted) return;
    setState(() => _submitting = false);

    if (result['success'] == true) {
      DombaModel updatedDomba;
      if (result['data'] is Map<String, dynamic>) {
        updatedDomba = DombaModel.fromJson(result['data']);
      } else {
        updatedDomba = mergeDombaUpdatePayload(widget.domba, payload);
      }

      Navigator.pop(context, updatedDomba);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Data domba ${updatedDomba.tagId ?? ""} berhasil diperbarui.',
          ),
        ),
      );
    } else {
      final msg = (result['message'] ?? 'Gagal memperbarui data domba')
          .toString();
      final isTagError = isDombaTagIdDuplicate(result);
      setState(() {
        _serverError = isTagError ? null : msg;
        _tagServerError = isTagError
            ? 'Tag ID sudah digunakan, pakai tag lain.'
            : null;
      });
      if (isTagError) {
        _formKey.currentState?.validate();
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
    }
  }

  Widget _buildAccessDenied() {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Material(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF5F5),
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFFFCCCC), width: 2),
                ),
                child: const Icon(
                  Icons.lock_outline,
                  size: 48,
                  color: Color(0xFFBA281C),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Akses Ditolak',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1B2C1A),
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Hanya Admin yang dapat mengedit data domba.\n\nPeternak hanya dapat menambah domba baru dengan status pending yang perlu diverifikasi admin.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF70806F),
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2C432B),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Tutup'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Check access control - only admin can edit
    final user = ref.watch(authProvider).user;
    final userRole = user?.role;

    if (!AccessControl.canEditDomba(userRole)) {
      return _buildAccessDenied();
    }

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
                      _buildInfoBanner(),
                      if (_serverError != null) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.tagRed,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Colors.red.shade200),
                          ),
                          child: Text(
                            _serverError!,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.red.shade900,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 20),
                      _buildTagField(),
                      const SizedBox(height: 18),
                      _buildNamaField(),
                      const SizedBox(height: 18),
                      _buildStatusSelector(),
                      const SizedBox(height: 18),
                      _buildGenderSelector(),
                      const SizedBox(height: 18),
                      _buildTanggalField(),
                      const SizedBox(height: 18),
                      _buildRasField(),
                      const SizedBox(height: 18),
                      _buildKandangField(),
                      const SizedBox(height: 22),
                      _buildSilsilahSection(),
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
                    const Text(
                      'Edit Data Domba',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Perbarui biodata, status pemuliaan, dan silsilah domba #${widget.domba.id}.',
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.textGrey,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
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

  Widget _buildInfoBanner() {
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
              Icons.edit_note,
              size: 20,
              color: AppTheme.primaryDark,
            ),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'PEMBARUAN INDUK TERNAK (ADMIN)',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                    color: AppTheme.primaryDark,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Perubahan data akan langsung disimpan ke server dan dicatat pada riwayat audit log sistem.',
                  style: TextStyle(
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label('Tag ID / Eartag', required: true),
        TextFormField(
          controller: _tagCtrl,
          textCapitalization: TextCapitalization.characters,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 15,
            color: AppTheme.textDark,
          ),
          decoration: _decoration(hint: 'Contoh: RA-1203'),
          validator: (v) {
            final validationError = validateDombaTagId(v);
            if (validationError != null) return validationError;
            if (isDombaTagIdInUse(
              ref.read(dombaListProvider).asData?.value ?? const <DombaModel>[],
              v,
              excludeId: widget.domba.id,
            )) {
              return 'Tag ID sudah digunakan, pakai tag lain.';
            }
            return _tagServerError;
          },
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

  Widget _buildStatusSelector() {
    const statuses = [
      {'val': 'aktif', 'label': 'Aktif'},
      {'val': 'breeding_stock', 'label': 'Breeding Stock'},
      {'val': 'non_aktif', 'label': 'Non-Aktif'},
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label('Status Populasi', required: true),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: statuses.map((s) {
            final val = s['val']!;
            final selected = _status == val;
            return ChoiceChip(
              label: Text(s['label']!),
              selected: selected,
              showCheckmark: false,
              onSelected: (v) {
                if (v) setState(() => _status = val);
              },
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
      ],
    );
  }

  Widget _buildGenderSelector() {
    Widget option(String value, String text, IconData icon) {
      final selected = _jenisKelamin == value;
      return Expanded(
        child: GestureDetector(
          onTap: () => setState(() => _jenisKelamin = value),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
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
          ),
          child: Row(
            children: [
              option('jantan', 'Jantan', Icons.male),
              const SizedBox(width: 4),
              option('betina', 'Betina', Icons.female),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTanggalField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label('Tanggal Lahir'),
        InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: _pickTanggal,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE5EBE5)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _tanggalLahir != null
                        ? _formatTanggal(_tanggalLahir!)
                        : 'Belum diatur',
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
      ],
    );
  }

  Widget _buildRasField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label('Ras Ternak'),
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
      ],
    );
  }

  Widget _buildKandangField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _label('Kandang'),
        TextFormField(
          controller: _kandangCtrl,
          textCapitalization: TextCapitalization.words,
          decoration: _decoration(hint: 'Contoh: Kandang A'),
        ),
      ],
    );
  }

  Widget _buildSilsilahSection() {
    final canEditParents = canEditDombaParents(widget.domba);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(height: 1, color: const Color(0xFFEDF1EC)),
        const SizedBox(height: 16),
        _label('Silsilah & Tetua (Pedigree)'),

        // Checkbox Foundation Stock
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text(
            'Foundation Stock (Ternak Luar)',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
          ),
          subtitle: Text(
            canEditParents
                ? 'Centang jika ternak ini didatangkan dari luar tanpa silsilah tetua (F=0, tanpa sire/dam).'
                : 'Tetua domba kelahiran tercatat tidak dapat diubah.',
            style: TextStyle(fontSize: 11.5, color: AppTheme.textGrey),
          ),
          value: _isFoundationStock,
          activeColor: AppTheme.primaryDark,
          onChanged: canEditParents
              ? (val) {
                  setState(() {
                    _isFoundationStock = val ?? false;
                    if (_isFoundationStock) {
                      _sire = null;
                      _dam = null;
                    }
                  });
                }
              : null,
        ),

        if (!_isFoundationStock) ...[
          const SizedBox(height: 8),
          _buildParentCard(
            roleLabel: 'PEJANTAN (SIRE)',
            icon: Icons.male,
            domba: _sire,
            fallbackId: widget.domba.sireId,
            onTap: canEditParents ? () => _pickParent(isSire: true) : () {},
            onClear:
                !canEditParents ||
                    (_sire == null && widget.domba.sireId == null)
                ? null
                : () => setState(() {
                    _sire = null;
                  }),
          ),
          const SizedBox(height: 10),
          _buildParentCard(
            roleLabel: 'INDUKAN (DAM)',
            icon: Icons.female,
            domba: _dam,
            fallbackId: widget.domba.damId,
            onTap: canEditParents ? () => _pickParent(isSire: false) : () {},
            onClear:
                !canEditParents || (_dam == null && widget.domba.damId == null)
                ? null
                : () => setState(() {
                    _dam = null;
                  }),
          ),
        ],
      ],
    );
  }

  Widget _buildParentCard({
    required String roleLabel,
    required IconData icon,
    required DombaModel? domba,
    required int? fallbackId,
    required VoidCallback onTap,
    required VoidCallback? onClear,
  }) {
    String displayTag;
    String displaySubtitle = '';

    if (domba != null) {
      displayTag =
          '${domba.tagId ?? "#${domba.id}"}${domba.nama != null && domba.nama != domba.tagId ? " (${domba.nama})" : ""}';
      displaySubtitle = [
        domba.ras,
        domba.kandang,
      ].where((e) => e != null && e.isNotEmpty).join(' • ');
    } else if (fallbackId != null) {
      displayTag = 'ID #$fallbackId (Tersimpan)';
      displaySubtitle = 'Ketuk untuk mengganti tetua';
    } else {
      displayTag = 'Belum dipilih / Kosong';
      displaySubtitle = 'Ketuk untuk mencari dari database';
    }

    return Material(
      color: _softGreen,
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
                  border: Border.all(color: _softGreenBorder),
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
                      displayTag,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: (domba != null || fallbackId != null)
                            ? AppTheme.textDark
                            : AppTheme.textGrey,
                      ),
                    ),
                    if (displaySubtitle.isNotEmpty)
                      Text(
                        displaySubtitle,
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
                  tooltip: 'Hapus tetua',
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
                child: const Icon(
                  Icons.sync,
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
            height: 52,
            child: ElevatedButton.icon(
              onPressed: _submitting ? null : _submit,
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: 0,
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
                    ? 'Menyimpan Perubahan...'
                    : 'Simpan Perubahan Domba',
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: TextButton(
              onPressed: _submitting ? null : () => Navigator.pop(context),
              child: const Text(
                'Batal',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textDark,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────
// Modal Pemilih Tetua untuk Edit Domba
// ─────────────────────────────────────────────────────────────
class _EditParentPickerModal extends StatefulWidget {
  final String title;
  final bool isSire;
  final int excludeId;
  final int? currentSelectedId;
  final DombaService dombaService;

  const _EditParentPickerModal({
    required this.title,
    required this.isSire,
    required this.excludeId,
    required this.currentSelectedId,
    required this.dombaService,
  });

  @override
  State<_EditParentPickerModal> createState() => _EditParentPickerModalState();
}

class _EditParentPickerModalState extends State<_EditParentPickerModal> {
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
        final List<DombaModel> list = res['data'];
        setState(() {
          // Tidak boleh memilih domba itu sendiri sebagai tetuanya
          _items = list.where((d) => d.id != widget.excludeId).toList();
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
                              _fetch('');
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
                        separatorBuilder: (_, _) =>
                            const Divider(height: 1, indent: 72),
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
