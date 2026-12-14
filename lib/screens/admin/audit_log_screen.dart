import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/access_control.dart';
import '../../core/utils/audit_log_date_utils.dart';
import '../../models/audit_log_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/audit_log_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/role_based_widget.dart';

class AuditLogScreen extends ConsumerStatefulWidget {
  const AuditLogScreen({super.key});

  @override
  ConsumerState<AuditLogScreen> createState() => _AuditLogScreenState();
}

class _AuditLogScreenState extends ConsumerState<AuditLogScreen>
    with AccessControlMixin {
  @override
  bool checkAccess(String? userRole) {
    return AccessControl.canViewAuditLog(userRole);
  }

  @override
  String getAccessDeniedMessage() {
    return 'Halaman Audit Log hanya dapat diakses oleh Admin.\n\nLog aktivitas mencatat seluruh perubahan data dan aksi penting dalam sistem.';
  }

  final AuditLogService _auditLogService = AuditLogService();
  final List<AuditLogModel> _logs = [];

  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _errorMessage;
  String? _nextCursor;
  bool _hasMore = false;

  String _selectedAction = '';
  String _selectedTable = '';
  String _selectedResult = '';
  int? _selectedActorUserId;
  String _selectedDatePreset = '';
  String? _tanggalDari;
  String? _tanggalSampai;
  String? _metaTanggalDari;
  String? _metaTanggalSampai;

  int get _activeAttributeFilterCount {
    int count = 0;
    if (_selectedAction.isNotEmpty) count++;
    if (_selectedTable.isNotEmpty) count++;
    if (_selectedResult.isNotEmpty) count++;
    if (_selectedActorUserId != null) count++;
    return count;
  }

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider).user;
    if (user == null || AccessControl.canViewAuditLog(user.role)) {
      _loadLogs(reset: true);
    }
  }

  Future<void> _loadLogs({bool reset = false}) async {
    if (reset) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
        _nextCursor = null;
        _hasMore = false;
        _logs.clear();
      });
    } else {
      if (_isLoadingMore || !_hasMore || _nextCursor == null) return;
      setState(() => _isLoadingMore = true);
    }

    final res = await _auditLogService.getAuditLogs(
      cursor: reset ? null : _nextCursor,
      limit: 20,
      action: _selectedAction.isNotEmpty ? _selectedAction : null,
      objectTable: _selectedTable.isNotEmpty ? _selectedTable : null,
      actorUserId: _selectedActorUserId,
      result: _selectedResult.isNotEmpty ? _selectedResult : null,
      tanggalDari: _tanggalDari,
      tanggalSampai: _tanggalSampai,
    );

    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _isLoadingMore = false;
      if (res['success'] == true) {
        final fetched = res['data'] as List<AuditLogModel>? ?? [];
        if (reset) {
          _logs
            ..clear()
            ..addAll(fetched);
        } else {
          _logs.addAll(fetched);
        }
        final meta = res['meta'];
        _nextCursor = meta is Map ? meta['next_cursor']?.toString() : null;
        _hasMore = meta is Map && meta['has_more'] == true;
        _metaTanggalDari = meta is Map ? meta['tanggal_dari']?.toString() : null;
        _metaTanggalSampai =
            meta is Map ? meta['tanggal_sampai']?.toString() : null;
        _errorMessage = null;
      } else {
        _errorMessage = res['message']?.toString() ?? 'Gagal memuat audit log';
      }
    });
  }

  void _applyDatePreset(String preset) {
    if (preset.isEmpty) {
      setState(() {
        _selectedDatePreset = '';
        _tanggalDari = null;
        _tanggalSampai = null;
      });
    } else {
      final range = rentangPresetAuditLog(preset);
      setState(() {
        _selectedDatePreset = preset;
        _tanggalDari = formatTanggalYmd(range.dari);
        _tanggalSampai = formatTanggalYmd(range.sampai);
      });
    }
    _loadLogs(reset: true);
  }

  Future<void> _pickSingleDate({required bool isStart}) async {
    final today = tanggalWibHariIni();
    final currentRaw = isStart ? _tanggalDari : _tanggalSampai;
    final parsedCurrent =
        currentRaw != null ? DateTime.tryParse(currentRaw) : null;
    final fallbackDate = isStart
        ? (_tanggalSampai != null
            ? (DateTime.tryParse(_tanggalSampai!) ?? today)
                .subtract(const Duration(days: 6))
            : today.subtract(const Duration(days: 6)))
        : (_tanggalDari != null
            ? (DateTime.tryParse(_tanggalDari!) ?? today)
            : today);
    final initialDate = parsedCurrent ??
        (fallbackDate.isAfter(today) ? today : fallbackDate);

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate.isBefore(DateTime(2023))
          ? DateTime(2023)
          : (initialDate.isAfter(today) ? today : initialDate),
      firstDate: DateTime(2023),
      lastDate: today.add(const Duration(days: 1)),
      helpText: isStart ? 'Pilih Tanggal Mulai' : 'Pilih Tanggal Akhir',
    );
    if (picked == null || !mounted) return;

    final candidateDari = isStart
        ? picked
        : (_tanggalDari != null ? DateTime.tryParse(_tanggalDari!) : null);
    final candidateSampai = isStart
        ? (_tanggalSampai != null ? DateTime.tryParse(_tanggalSampai!) : null)
        : picked;

    final error = validasiRentangTanggalAuditLog(candidateDari, candidateSampai);
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
      return;
    }

    setState(() {
      _selectedDatePreset = 'custom';
      if (isStart) {
        _tanggalDari = formatTanggalYmd(picked);
      } else {
        _tanggalSampai = formatTanggalYmd(picked);
      }
    });
    _loadLogs(reset: true);
  }

  Future<void> _pickDateRange() async {
    final today = tanggalWibHariIni();
    final initialStart = _tanggalDari != null
        ? (DateTime.tryParse(_tanggalDari!) ??
            today.subtract(const Duration(days: 6)))
        : today.subtract(const Duration(days: 6));
    final initialEnd = _tanggalSampai != null
        ? (DateTime.tryParse(_tanggalSampai!) ?? today)
        : today;

    final clampedStart =
        initialStart.isAfter(today) ? today : initialStart;
    final clampedEnd = initialEnd.isAfter(today)
        ? today
        : (initialEnd.isBefore(clampedStart) ? clampedStart : initialEnd);

    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2023),
      lastDate: today.add(const Duration(days: 1)),
      helpText: 'Pilih Rentang Tanggal (Maks. 90 Hari)',
      initialDateRange: DateTimeRange(start: clampedStart, end: clampedEnd),
    );
    if (range == null || !mounted) return;

    final error = validasiRentangTanggalAuditLog(range.start, range.end);
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
      return;
    }

    setState(() {
      _selectedDatePreset = 'custom';
      _tanggalDari = formatTanggalYmd(range.start);
      _tanggalSampai = formatTanggalYmd(range.end);
    });
    _loadLogs(reset: true);
  }

  void _clearSingleDate({required bool isStart}) {
    setState(() {
      if (isStart) {
        _tanggalDari = null;
      } else {
        _tanggalSampai = null;
      }
      _selectedDatePreset =
          (_tanggalDari == null && _tanggalSampai == null) ? '' : 'custom';
    });
    _loadLogs(reset: true);
  }

  void _clearDateFilter() {
    setState(() {
      _selectedDatePreset = '';
      _tanggalDari = null;
      _tanggalSampai = null;
    });
    _loadLogs(reset: true);
  }

  void _clearAttributeFilters() {
    setState(() {
      _selectedAction = '';
      _selectedTable = '';
      _selectedResult = '';
      _selectedActorUserId = null;
    });
    _loadLogs(reset: true);
  }

  void _clearFilters() {
    setState(() {
      _selectedAction = '';
      _selectedTable = '';
      _selectedResult = '';
      _selectedActorUserId = null;
      _selectedDatePreset = '';
      _tanggalDari = null;
      _tanggalSampai = null;
    });
    _loadLogs(reset: true);
  }

  Future<void> _showFilterSheet() async {
    final actionCtrl = TextEditingController(text: _selectedAction);
    final tableCtrl = TextEditingController(text: _selectedTable);
    final actorCtrl = TextEditingController(
      text: _selectedActorUserId?.toString() ?? '',
    );
    String tempResult = _selectedResult;
    String? localError;

    const actionOptions = <({String label, String value})>[
      (label: 'Semua', value: ''),
      (label: 'Create', value: 'create'),
      (label: 'Update', value: 'update'),
      (label: 'Verify', value: 'verify'),
      (label: 'Deactivate', value: 'deactivate'),
      (label: 'Kelahiran', value: 'laporkan_kelahiran'),
      (label: 'Login', value: 'login'),
      (label: 'Logout', value: 'logout'),
      (label: 'Import', value: 'import'),
    ];

    const tableOptions = <({String label, String value})>[
      (label: 'Semua', value: ''),
      (label: 'Domba', value: 'domba'),
      (label: 'Perkawinan', value: 'riwayat_perkawinan'),
      (label: 'Performa', value: 'performa_domba'),
      (label: 'Users', value: 'users'),
    ];

    const resultOptions = <({String label, String value})>[
      (label: 'Semua', value: ''),
      (label: 'Success', value: 'success'),
      (label: 'Failed', value: 'failed'),
      (label: 'Denied', value: 'denied'),
    ];

    final applied = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final currentAction = actionCtrl.text.trim();
            final currentTable = tableCtrl.text.trim();

            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 16,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: const Color(0xFFD5DBD4),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Filter Log Aktivitas',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textDark,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(ctx, false),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Pilihan Aksi
                    const Text(
                      'Aksi',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: actionOptions.map((opt) {
                        final selected = currentAction == opt.value;
                        return ChoiceChip(
                          label: Text(
                            opt.label,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: selected
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                              color: selected
                                  ? Colors.white
                                  : const Color(0xFF425441),
                            ),
                          ),
                          selected: selected,
                          selectedColor: const Color(0xFF233923),
                          backgroundColor: const Color(0xFFF4F8F4),
                          showCheckmark: false,
                          onSelected: (_) {
                            setSheetState(() {
                              actionCtrl.text = opt.value;
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: actionCtrl,
                      maxLength: 50,
                      onChanged: (_) => setSheetState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Atau tulis aksi khusus',
                        hintText: 'Contoh: create, verify, change_password',
                        counterText: '',
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Pilihan Tabel Objek
                    const Text(
                      'Tabel Objek',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: tableOptions.map((opt) {
                        final selected = currentTable == opt.value;
                        return ChoiceChip(
                          label: Text(
                            opt.label,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: selected
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                              color: selected
                                  ? Colors.white
                                  : const Color(0xFF425441),
                            ),
                          ),
                          selected: selected,
                          selectedColor: const Color(0xFF233923),
                          backgroundColor: const Color(0xFFF4F8F4),
                          showCheckmark: false,
                          onSelected: (_) {
                            setSheetState(() {
                              tableCtrl.text = opt.value;
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: tableCtrl,
                      maxLength: 50,
                      onChanged: (_) => setSheetState(() {}),
                      decoration: const InputDecoration(
                        labelText: 'Atau tulis nama tabel lain',
                        hintText: 'Contoh: domba, users',
                        counterText: '',
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Pilihan Hasil
                    const Text(
                      'Hasil Aktivitas',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: resultOptions.map((opt) {
                        final selected = tempResult == opt.value;
                        return ChoiceChip(
                          label: Text(
                            opt.label,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: selected
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                              color: selected
                                  ? Colors.white
                                  : const Color(0xFF425441),
                            ),
                          ),
                          selected: selected,
                          selectedColor: const Color(0xFF233923),
                          backgroundColor: const Color(0xFFF4F8F4),
                          showCheckmark: false,
                          onSelected: (_) {
                            setSheetState(() {
                              tempResult = opt.value;
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),

                    // ID Pengguna / Actor (opsional)
                    const Text(
                      'ID Pengguna / Aktor (Opsional)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: actorCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        hintText: 'Contoh: 1 (kosongkan untuk semua aktor)',
                        isDense: true,
                      ),
                    ),
                    if (localError != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        localError!,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: Colors.red.shade800,
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              setSheetState(() {
                                actionCtrl.clear();
                                tableCtrl.clear();
                                actorCtrl.clear();
                                tempResult = '';
                                localError = null;
                              });
                            },
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: const Text('Reset'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton(
                            onPressed: () {
                              final rawActor = actorCtrl.text.trim();
                              if (rawActor.isNotEmpty) {
                                final parsedActor = int.tryParse(rawActor);
                                if (parsedActor == null || parsedActor < 1) {
                                  setSheetState(() {
                                    localError =
                                        'ID pengguna harus berupa angka bulat minimal 1.';
                                  });
                                  return;
                                }
                              }
                              Navigator.pop(ctx, true);
                            },
                            child: const Text('Terapkan Filter'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (applied == true && mounted) {
      final rawActor = actorCtrl.text.trim();
      setState(() {
        _selectedAction = actionCtrl.text.trim();
        _selectedTable = tableCtrl.text.trim();
        _selectedResult = tempResult;
        _selectedActorUserId =
            rawActor.isNotEmpty ? int.tryParse(rawActor) : null;
      });
      _loadLogs(reset: true);
    }

    actionCtrl.dispose();
    tableCtrl.dispose();
    actorCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return buildWithAccessControl(() => _buildContent(context));
  }

  Widget _buildContent(BuildContext context) {
    final hasDateFilter = _tanggalDari != null || _tanggalSampai != null;

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppTheme.backgroundLight,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1B2C1A)),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'KEAMANAN & KEPATUHAN',
              style: TextStyle(
                color: AppTheme.primaryDark,
                fontSize: 10,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              'Audit Log Aktivitas',
              style: TextStyle(
                color: AppTheme.textDark,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Filter Tanggal (maks. 90 hari)',
            icon: Icon(
              Icons.date_range_outlined,
              color: hasDateFilter ? AppTheme.primaryDark : AppTheme.textDark,
            ),
            onPressed: _pickDateRange,
          ),
          IconButton(
            tooltip: 'Segarkan',
            icon: const Icon(Icons.refresh, color: AppTheme.textDark),
            onPressed: () => _loadLogs(reset: true),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => _loadLogs(reset: true),
        color: AppTheme.primaryDark,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFE8F1E8),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.history_edu,
                    size: 18,
                    color: AppTheme.primaryDark,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Menampilkan jejak audit terbaru (urutan terbaru lebih dulu, default 7 hari terakhir). Ketuk kartu log untuk melihat detail perubahan.',
                          style: TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFF4F604E),
                            height: 1.4,
                          ),
                        ),
                        if (_metaTanggalDari != null ||
                            _metaTanggalSampai != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            'Periode aktif (WIB): ${_metaTanggalDari ?? "-"} s/d ${_metaTanggalSampai ?? "-"}',
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryDark,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _buildUnifiedFilterSection(),
            const SizedBox(height: 12),
            _buildDateRangeFilterSection(hasDateFilter),
            const SizedBox(height: 16),

            if (_isLoading && _logs.isEmpty) ...[
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Center(
                  child: CircularProgressIndicator(color: AppTheme.primaryDark),
                ),
              ),
            ] else if (_errorMessage != null && _logs.isEmpty) ...[
              _buildErrorState(),
            ] else if (_logs.isEmpty) ...[
              _buildEmptyState(hasDateFilter),
            ] else ...[
              ..._logs.map(_buildLogCard),
              if (_hasMore) ...[
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: TextButton.icon(
                    style: TextButton.styleFrom(
                      backgroundColor: const Color(0xFFE8F1E8),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed:
                        _isLoadingMore ? null : () => _loadLogs(reset: false),
                    icon: _isLoadingMore
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(
                            Icons.keyboard_arrow_down,
                            color: AppTheme.textDark,
                          ),
                    label: Text(
                      _isLoadingMore ? 'Memuat log...' : 'Muat Log Lebih Lama',
                      style: const TextStyle(
                        color: AppTheme.textDark,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildUnifiedFilterSection() {
    final activeCount = _activeAttributeFilterCount;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFDCE6DC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: _showFilterSheet,
            borderRadius: BorderRadius.circular(8),
            child: Row(
              children: [
                const Icon(
                  Icons.tune,
                  size: 16,
                  color: AppTheme.primaryDark,
                ),
                const SizedBox(width: 6),
                const Text(
                  'Filter Aktivitas',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textDark,
                  ),
                ),
                if (activeCount > 0) ...[
                  const SizedBox(width: 6),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppTheme.tagGreen,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$activeCount aktif',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryDark,
                      ),
                    ),
                  ),
                ],
                const Spacer(),
                if (activeCount > 0) ...[
                  InkWell(
                    onTap: _clearAttributeFilters,
                    borderRadius: BorderRadius.circular(8),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      child: Text(
                        'Reset',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFFBA281C),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                ],
                const Text(
                  'Pilih',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.primaryDark,
                  ),
                ),
                const Icon(
                  Icons.chevron_right,
                  size: 18,
                  color: AppTheme.primaryDark,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          if (activeCount == 0)
            InkWell(
              onTap: _showFilterSheet,
              child: const Text(
                'Semua aksi, tabel objek, hasil & pengguna — ketuk untuk memilih filter.',
                style: TextStyle(fontSize: 11, color: AppTheme.textGrey),
              ),
            )
          else
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                if (_selectedAction.isNotEmpty)
                  _buildActiveFilterChip(
                    'Aksi: $_selectedAction',
                    () {
                      setState(() => _selectedAction = '');
                      _loadLogs(reset: true);
                    },
                  ),
                if (_selectedTable.isNotEmpty)
                  _buildActiveFilterChip(
                    'Tabel: $_selectedTable',
                    () {
                      setState(() => _selectedTable = '');
                      _loadLogs(reset: true);
                    },
                  ),
                if (_selectedResult.isNotEmpty)
                  _buildActiveFilterChip(
                    'Hasil: ${_selectedResult.toUpperCase()}',
                    () {
                      setState(() => _selectedResult = '');
                      _loadLogs(reset: true);
                    },
                  ),
                if (_selectedActorUserId != null)
                  _buildActiveFilterChip(
                    'Actor ID: #$_selectedActorUserId',
                    () {
                      setState(() => _selectedActorUserId = null);
                      _loadLogs(reset: true);
                    },
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildActiveFilterChip(String label, VoidCallback onRemove) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F8F3),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFCDE0CD)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppTheme.textDark,
            ),
          ),
          const SizedBox(width: 4),
          GestureDetector(
            onTap: onRemove,
            child: const Icon(
              Icons.close,
              size: 14,
              color: AppTheme.textGrey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDateRangeFilterSection(bool hasDateFilter) {
    final bool onlyStartSelected = _tanggalDari != null && _tanggalSampai == null;
    final bool onlyEndSelected = _tanggalDari == null && _tanggalSampai != null;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFDCE6DC)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.date_range_outlined,
                    size: 16,
                    color: AppTheme.primaryDark,
                  ),
                  SizedBox(width: 6),
                  Text(
                    'Filter Rentang Tanggal',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textDark,
                    ),
                  ),
                ],
              ),
              if (hasDateFilter)
                InkWell(
                  onTap: _clearDateFilter,
                  borderRadius: BorderRadius.circular(8),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    child: Text(
                      'Reset Tanggal',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFBA281C),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterPill(
                  'Default (7 Hari)',
                  '',
                  _selectedDatePreset,
                  _applyDatePreset,
                ),
                _buildFilterPill(
                  'Hari Ini',
                  'hari_ini',
                  _selectedDatePreset,
                  _applyDatePreset,
                ),
                _buildFilterPill(
                  '7 Hari',
                  '7_hari',
                  _selectedDatePreset,
                  _applyDatePreset,
                ),
                _buildFilterPill(
                  '30 Hari',
                  '30_hari',
                  _selectedDatePreset,
                  _applyDatePreset,
                ),
                _buildFilterPill(
                  '90 Hari',
                  '90_hari',
                  _selectedDatePreset,
                  _applyDatePreset,
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildDateFieldBox(
                  label: 'Dari Tanggal',
                  ymdValue: _tanggalDari,
                  onTap: () => _pickSingleDate(isStart: true),
                  onClear: _tanggalDari != null
                      ? () => _clearSingleDate(isStart: true)
                      : null,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildDateFieldBox(
                  label: 'Sampai Tanggal',
                  ymdValue: _tanggalSampai,
                  onTap: () => _pickSingleDate(isStart: false),
                  onClear: _tanggalSampai != null
                      ? () => _clearSingleDate(isStart: false)
                      : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _pickDateRange,
              icon: const Icon(Icons.calendar_month_outlined, size: 16),
              label: const Text(
                'Pilih Rentang di Kalender (Maks. 90 Hari)',
                style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.primaryDark,
                side: const BorderSide(color: Color(0xFFCDE0CD)),
                padding: const EdgeInsets.symmetric(vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
          if (onlyStartSelected) ...[
            const SizedBox(height: 6),
            const Text(
              'Hanya tanggal mulai dipilih: tanggal akhir otomatis hari ini (WIB).',
              style: TextStyle(fontSize: 10.5, color: AppTheme.textGrey),
            ),
          ] else if (onlyEndSelected) ...[
            const SizedBox(height: 6),
            const Text(
              'Hanya tanggal akhir dipilih: otomatis menampilkan 7 hari hingga tanggal tersebut (WIB).',
              style: TextStyle(fontSize: 10.5, color: AppTheme.textGrey),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildDateFieldBox({
    required String label,
    required String? ymdValue,
    required VoidCallback onTap,
    VoidCallback? onClear,
  }) {
    final hasValue = ymdValue != null && ymdValue.isNotEmpty;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: hasValue ? const Color(0xFFF3F8F3) : const Color(0xFFFAFAFA),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: hasValue ? AppTheme.primaryDark : const Color(0xFFDCE6DC),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textGrey,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    hasValue ? formatTanggalRingkasId(ymdValue) : 'Pilih tanggal',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: hasValue ? FontWeight.bold : FontWeight.w500,
                      color: hasValue ? AppTheme.textDark : AppTheme.textGrey,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (onClear != null)
              GestureDetector(
                onTap: onClear,
                child: const Padding(
                  padding: EdgeInsets.only(left: 4),
                  child: Icon(Icons.close, size: 15, color: AppTheme.textGrey),
                ),
              )
            else
              const Icon(
                Icons.calendar_today_outlined,
                size: 14,
                color: AppTheme.primaryDark,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterPill(
    String label,
    String value,
    String current,
    ValueChanged<String> onSelected,
  ) {
    final selected = current == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          if (!selected) onSelected(value);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF233923) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? const Color(0xFF233923) : const Color(0xFFDCE6DC),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: selected ? FontWeight.bold : FontWeight.w500,
              color: selected ? Colors.white : const Color(0xFF556654),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogCard(AuditLogModel log) {
    final resultNorm = (log.result ?? '').toLowerCase();
    final isFailed = resultNorm == 'failed';
    final isDenied = resultNorm == 'denied';

    final Color badgeColor;
    final Color badgeTextColor;
    final IconData leadingIcon;

    if (isFailed) {
      badgeColor = const Color(0xFFFFECEB);
      badgeTextColor = Colors.red.shade800;
      leadingIcon = Icons.error_outline;
    } else if (isDenied) {
      badgeColor = const Color(0xFFFFF4DC);
      badgeTextColor = const Color(0xFF9A5B00);
      leadingIcon = Icons.block_outlined;
    } else {
      badgeColor = const Color(0xFFE8F1E8);
      badgeTextColor = AppTheme.primaryDark;
      leadingIcon = Icons.receipt_long_outlined;
    }

    final actorSummary = log.actorName != null
        ? (log.actorEmail != null && log.actorEmail != log.actorName
            ? '${log.actorName} (${log.actorEmail})'
            : log.actorName!)
        : (log.actorUserId != null
            ? 'User #${log.actorUserId}'
            : 'Sistem / Tanpa Akun');

    final titleText = log.eventType != null && log.eventType!.isNotEmpty
        ? '${log.eventType} • ${log.action.toUpperCase()}'
        : log.action.toUpperCase();

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE5EDE5)),
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
        leading: CircleAvatar(
          radius: 18,
          backgroundColor: badgeColor,
          child: Icon(
            leadingIcon,
            size: 18,
            color: badgeTextColor,
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                titleText,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textDark,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (log.statusCode != null) ...[
              Container(
                margin: const EdgeInsets.only(left: 6),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0F4F0),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${log.statusCode}',
                  style: const TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textDark,
                  ),
                ),
              ),
            ],
            if (log.result != null) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: badgeColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  log.result!.toUpperCase(),
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: badgeTextColor,
                  ),
                ),
              ),
            ],
          ],
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            '${log.objectTable ?? "-"} #${log.objectId ?? "-"} • $actorSummary\n${log.formattedTimestampWib()}',
            style: const TextStyle(
              fontSize: 11,
              color: AppTheme.textGrey,
              height: 1.35,
            ),
          ),
        ),
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF6FAF6),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Log ID: ${log.id} • Aksi: ${log.action} • Actor ID: ${log.actorUserId ?? "-"}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textDark,
                  ),
                ),
                if (log.route != null || log.method != null) ...[
                  const SizedBox(height: 3),
                  Text(
                    'Endpoint: ${log.method ?? ""} ${log.route ?? ""}'.trim(),
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: AppTheme.textGrey,
                    ),
                  ),
                ],
                if (log.ipAddress != null || log.requestId != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    'IP: ${log.ipAddress ?? "-"}${log.requestId != null ? " • Req: ${log.requestId}" : ""}',
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: AppTheme.textGrey,
                    ),
                  ),
                ],
                if (log.detail != null && log.detail!.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    const JsonEncoder.withIndent('  ').convert(log.detail),
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontFamily: 'monospace',
                      color: Color(0xFF2C432B),
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: 4),
                  const Text(
                    'Tidak ada detail tambahan.',
                    style: TextStyle(fontSize: 10.5, color: AppTheme.textGrey),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF4F4),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Column(
        children: [
          Icon(Icons.error_outline, size: 40, color: Colors.red.shade700),
          const SizedBox(height: 10),
          Text(
            _errorMessage ?? 'Gagal memuat audit log',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.red.shade900,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 14),
          ElevatedButton.icon(
            onPressed: () => _loadLogs(reset: true),
            icon: const Icon(Icons.refresh, size: 16),
            label: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(bool hasDateFilter) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5EDE5)),
      ),
      child: Column(
        children: [
          Icon(Icons.history_toggle_off, size: 46, color: Colors.grey.shade400),
          const SizedBox(height: 10),
          const Text(
            'Belum Ada Log Aktivitas',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: AppTheme.textDark,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Tidak ditemukan entri audit log untuk filter saat ini.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11.5, color: AppTheme.textGrey),
          ),
          if (_selectedAction.isNotEmpty ||
              _selectedTable.isNotEmpty ||
              _selectedResult.isNotEmpty ||
              _selectedActorUserId != null ||
              hasDateFilter) ...[
            const SizedBox(height: 12),
            TextButton(
              onPressed: _clearFilters,
              child: const Text('Reset Semua Filter'),
            ),
          ],
        ],
      ),
    );
  }
}
