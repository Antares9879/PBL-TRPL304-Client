import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/access_control.dart';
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
  String? _tanggalDari;
  String? _tanggalSampai;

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
        _errorMessage = null;
      } else {
        _errorMessage = res['message']?.toString() ?? 'Gagal memuat audit log';
      }
    });
  }

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final initialStart = _tanggalDari != null
        ? (DateTime.tryParse(_tanggalDari!) ??
            now.subtract(const Duration(days: 7)))
        : now.subtract(const Duration(days: 7));
    final initialEnd = _tanggalSampai != null
        ? (DateTime.tryParse(_tanggalSampai!) ?? now)
        : now;

    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2023),
      lastDate: now.add(const Duration(days: 1)),
      initialDateRange: DateTimeRange(start: initialStart, end: initialEnd),
    );
    if (range == null) return;

    setState(() {
      _tanggalDari = range.start.toIso8601String().substring(0, 10);
      _tanggalSampai = range.end.toIso8601String().substring(0, 10);
    });
    _loadLogs(reset: true);
  }

  void _clearFilters() {
    setState(() {
      _selectedAction = '';
      _selectedTable = '';
      _tanggalDari = null;
      _tanggalSampai = null;
    });
    _loadLogs(reset: true);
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
            tooltip: 'Filter Tanggal',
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
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.history_edu, size: 18, color: AppTheme.primaryDark),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Menampilkan jejak audit terbaru (urutan terbaru lebih dulu). Ketuk kartu log untuk melihat detail perubahan.',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFF4F604E),
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),

            // Filter Action
            const Text(
              'Filter Aksi',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: AppTheme.textGrey,
              ),
            ),
            const SizedBox(height: 6),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterPill('Semua', '', _selectedAction, (val) {
                    setState(() => _selectedAction = val);
                    _loadLogs(reset: true);
                  }),
                  _buildFilterPill('Create', 'create', _selectedAction, (val) {
                    setState(() => _selectedAction = val);
                    _loadLogs(reset: true);
                  }),
                  _buildFilterPill('Update', 'update', _selectedAction, (val) {
                    setState(() => _selectedAction = val);
                    _loadLogs(reset: true);
                  }),
                  _buildFilterPill('Verify', 'verify', _selectedAction, (val) {
                    setState(() => _selectedAction = val);
                    _loadLogs(reset: true);
                  }),
                  _buildFilterPill('Deactivate', 'deactivate', _selectedAction,
                      (val) {
                    setState(() => _selectedAction = val);
                    _loadLogs(reset: true);
                  }),
                  _buildFilterPill(
                    'Kelahiran',
                    'laporkan_kelahiran',
                    _selectedAction,
                    (val) {
                      setState(() => _selectedAction = val);
                      _loadLogs(reset: true);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Filter Object Table
            const Text(
              'Filter Tabel Objek',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: AppTheme.textGrey,
              ),
            ),
            const SizedBox(height: 6),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterPill('Semua', '', _selectedTable, (val) {
                    setState(() => _selectedTable = val);
                    _loadLogs(reset: true);
                  }),
                  _buildFilterPill('Domba', 'domba', _selectedTable, (val) {
                    setState(() => _selectedTable = val);
                    _loadLogs(reset: true);
                  }),
                  _buildFilterPill(
                    'Perkawinan',
                    'riwayat_perkawinan',
                    _selectedTable,
                    (val) {
                      setState(() => _selectedTable = val);
                      _loadLogs(reset: true);
                    },
                  ),
                  _buildFilterPill(
                    'Performa',
                    'performa_domba',
                    _selectedTable,
                    (val) {
                      setState(() => _selectedTable = val);
                      _loadLogs(reset: true);
                    },
                  ),
                  _buildFilterPill('Users', 'users', _selectedTable, (val) {
                    setState(() => _selectedTable = val);
                    _loadLogs(reset: true);
                  }),
                ],
              ),
            ),

            if (hasDateFilter) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Chip(
                    avatar: const Icon(
                      Icons.calendar_today,
                      size: 14,
                      color: AppTheme.primaryDark,
                    ),
                    label: Text(
                      '${_tanggalDari ?? "-"} s/d ${_tanggalSampai ?? "-"}',
                      style: const TextStyle(fontSize: 11),
                    ),
                    onDeleted: () {
                      setState(() {
                        _tanggalDari = null;
                        _tanggalSampai = null;
                      });
                      _loadLogs(reset: true);
                    },
                  ),
                ],
              ),
            ],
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
    final isFailed = (log.result ?? '').toLowerCase() == 'failed';
    final badgeColor =
        isFailed ? const Color(0xFFFFECEB) : const Color(0xFFE8F1E8);
    final badgeTextColor =
        isFailed ? Colors.red.shade800 : AppTheme.primaryDark;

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
            isFailed ? Icons.error_outline : Icons.receipt_long_outlined,
            size: 18,
            color: badgeTextColor,
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                log.action.toUpperCase(),
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textDark,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (log.result != null)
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
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            '${log.objectTable ?? "-"} #${log.objectId ?? "-"} • ${log.actorName ?? "User #${log.actorUserId ?? "-"}"}\n${log.createdAt ?? "-"}',
            style: const TextStyle(fontSize: 11, color: AppTheme.textGrey, height: 1.35),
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
                  'Log ID: ${log.id} • Actor ID: ${log.actorUserId ?? "-"}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textDark,
                  ),
                ),
                if (log.metadata != null && log.metadata!.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    const JsonEncoder.withIndent('  ').convert(log.metadata),
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontFamily: 'monospace',
                      color: Color(0xFF2C432B),
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: 4),
                  const Text(
                    'Tidak ada detail metadata tambahan.',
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
