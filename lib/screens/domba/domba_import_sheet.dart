import 'dart:async';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/access_control.dart';
import '../../providers/auth_provider.dart';
import '../../providers/domba_provider.dart';
import '../../services/domba_service.dart';
import '../../theme/app_theme.dart';

class DombaImportSheet extends ConsumerStatefulWidget {
  const DombaImportSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const DombaImportSheet(),
    );
  }

  @override
  ConsumerState<DombaImportSheet> createState() => _DombaImportSheetState();
}

class _DombaImportSheetState extends ConsumerState<DombaImportSheet> {
  final DombaService _dombaService = DombaService();

  PlatformFile? _selectedFile;
  bool _isUploading = false;
  bool _isPolling = false;
  String? _jobId;
  String _jobStatus = '';
  int _totalBaris = 0;
  int _berhasil = 0;
  int _gagal = 0;
  String? _errorMessage;
  List<dynamic> _rowErrors = [];
  Timer? _pollTimer;

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final picked = await FilePicker.pickFile(
      dialogTitle: 'Pilih File CSV Data Domba',
      type: FileType.custom,
      allowedExtensions: ['csv'],
    );
    if (picked == null || !mounted) return;
    setState(() {
      _selectedFile = picked;
      _errorMessage = null;
      _jobId = null;
      _jobStatus = '';
      _rowErrors = [];
    });
  }

  Future<void> _startImport() async {
    if (_selectedFile == null) return;

    setState(() {
      _isUploading = true;
      _errorMessage = null;
      _rowErrors = [];
    });

    Uint8List? bytes;
    if (kIsWeb || _selectedFile!.path == null) {
      bytes = await _selectedFile!.readAsBytes();
    }

    final res = await _dombaService.importDombaCsv(
      filePath: _selectedFile!.path,
      bytes: bytes,
      fileName: _selectedFile!.name,
    );

    if (!mounted) return;

    if (res['success'] == true && res['data'] is Map) {
      final data = res['data'] as Map;
      final jobId = data['job_id']?.toString() ?? '';
      final status = data['status']?.toString() ?? 'queued';
      setState(() {
        _isUploading = false;
        _isPolling = true;
        _jobId = jobId;
        _jobStatus = status;
      });
      if (jobId.isNotEmpty) {
        _startPolling(jobId);
      } else {
        setState(() => _isPolling = false);
      }
    } else {
      setState(() {
        _isUploading = false;
        _errorMessage =
            res['message']?.toString() ?? 'Gagal memulai proses import CSV.';
      });
    }
  }

  void _startPolling(String jobId) {
    _pollTimer?.cancel();
    _checkStatusOnce(jobId);
    _pollTimer = Timer.periodic(const Duration(milliseconds: 1500), (_) {
      _checkStatusOnce(jobId);
    });
  }

  Future<void> _checkStatusOnce(String jobId) async {
    final statusRes = await _dombaService.getImportStatus(jobId);
    if (!mounted) return;

    if (statusRes['success'] != true || statusRes['data'] is! Map) {
      _pollTimer?.cancel();
      setState(() {
        _isPolling = false;
        _errorMessage =
            statusRes['message']?.toString() ?? 'Gagal memantau status import.';
      });
      return;
    }

    final data = statusRes['data'] as Map;
    final status = (data['status'] ?? '').toString().toLowerCase();
    final total = _parseInt(data['total_baris']);
    final berhasil = _parseInt(data['berhasil']);
    final gagal = _parseInt(data['gagal']);

    setState(() {
      _jobStatus = status;
      _totalBaris = total;
      _berhasil = berhasil;
      _gagal = gagal;
    });

    if (status == 'completed' || status == 'failed' || status == 'done') {
      _pollTimer?.cancel();
      setState(() => _isPolling = false);

      if (berhasil > 0) {
        ref.read(dombaListProvider.notifier).fetchInitial();
      }

      if (gagal > 0) {
        final errRes = await _dombaService.getImportErrors(jobId);
        if (mounted && errRes['success'] == true) {
          final raw = errRes['data'];
          setState(() {
            _rowErrors = raw is List ? raw : [];
          });
        }
      }
    }
  }

  int _parseInt(dynamic val) {
    if (val is int) return val;
    return int.tryParse(val?.toString() ?? '0') ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    final userRole = ref.watch(authProvider).user?.role;
    final canImport = AccessControl.canImportDomba(userRole);

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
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
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Import Data Domba (CSV)',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textDark,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              'Unggah file CSV standar untuk mengimpor populasi domba secara massal (diproses asinkron di server).',
              style: TextStyle(fontSize: 12.5, color: AppTheme.textGrey),
            ),
            const SizedBox(height: 18),

            if (!canImport)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF4F4),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.lock_outline, color: Colors.red),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Fitur Import CSV hanya dapat diakses oleh Admin.',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                          color: Colors.red,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else ...[
              InkWell(
                onTap: (_isUploading || _isPolling) ? null : _pickFile,
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF6FAF6),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFD3E3D3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.description_outlined,
                        color: AppTheme.primaryDark,
                        size: 28,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _selectedFile?.name ?? 'Belum ada file dipilih',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                                color: AppTheme.textDark,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _selectedFile != null
                                  ? 'Ketuk untuk mengganti file CSV'
                                  : 'Ketuk untuk memilih file .csv',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppTheme.textGrey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.folder_open, color: AppTheme.primaryDark),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              if (_errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF2F2),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Text(
                    _errorMessage!,
                    style: TextStyle(fontSize: 12, color: Colors.red.shade900),
                  ),
                ),
                const SizedBox(height: 14),
              ],

              if (_jobId != null) ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE5EDE5)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Job ID: $_jobId',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppTheme.textGrey,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.tagGreen,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              _jobStatus.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (_isPolling) ...[
                        const SizedBox(height: 10),
                        const LinearProgressIndicator(color: AppTheme.primaryDark),
                        const SizedBox(height: 6),
                        const Text(
                          'Memproses baris CSV di server...',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppTheme.textGrey,
                          ),
                        ),
                      ] else ...[
                        const SizedBox(height: 10),
                        Text(
                          'Total: $_totalBaris • Berhasil: $_berhasil • Gagal: $_gagal',
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textDark,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 12),
              ],

              if (_rowErrors.isNotEmpty) ...[
                const Text(
                  'Detail Baris Gagal Impor:',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  constraints: const BoxConstraints(maxHeight: 180),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF8F8),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.red.shade100),
                  ),
                  child: ListView.separated(
                    shrinkWrap: true,
                    padding: const EdgeInsets.all(10),
                    itemCount: _rowErrors.length,
                    separatorBuilder: (_, _) => const Divider(height: 10),
                    itemBuilder: (_, idx) {
                      final item = _rowErrors[idx];
                      final text = item is Map
                          ? 'Baris ${item['baris'] ?? item['row'] ?? idx + 1}: ${item['alasan'] ?? item['error'] ?? item['message'] ?? item.toString()}'
                          : item.toString();
                      return Text(
                        text,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.red.shade900,
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 14),
              ],

              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: (_selectedFile == null || _isUploading || _isPolling)
                      ? null
                      : _startImport,
                  icon: _isUploading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.file_upload_outlined),
                  label: Text(
                    _isUploading
                        ? 'Mengunggah CSV...'
                        : (_isPolling ? 'Memproses...' : 'Mulai Import CSV'),
                  ),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
