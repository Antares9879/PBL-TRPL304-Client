import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/access_control.dart';
import '../../core/utils/import_utils.dart';
import '../../providers/auth_provider.dart';
import '../../providers/domba_provider.dart';
import '../../services/domba_service.dart';
import '../../theme/app_theme.dart';

/// Bottom sheet impor massal data domba (XLSX/CSV) khusus Admin.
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
  static const String _templateMimeType =
      'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';
  static const Duration _pollInterval = Duration(milliseconds: 1500);
  static const Duration _maxPollingDuration = Duration(minutes: 10);
  static const Duration _queuedHintThreshold = Duration(seconds: 30);
  static const int _maxConsecutivePollErrors = 3;

  final DombaService _dombaService = DombaService();

  bool _isDownloadingTemplate = false;
  PlatformFile? _selectedFile;
  int? _selectedFileSize;
  String? _localValidationError;

  bool _isUploading = false;
  bool _isPolling = false;
  bool _isCheckingStatus = false;
  bool _hasJob = false;
  String? _jobId;
  String _jobStatus = '';
  int _totalBaris = 0;
  int _berhasil = 0;
  int _gagal = 0;
  int _barisDiproses = 0;

  String? _errorMessage;
  List<String> _validationErrors = const [];
  List<Map<String, dynamic>> _rowErrors = const [];

  Timer? _pollTimer;
  DateTime? _pollStartedAt;
  DateTime? _lastQueuedProgressAt;
  bool _showWorkerHint = false;
  int _consecutivePollErrors = 0;
  bool _isMonitoringStopped = false;

  bool get _isBusy =>
      _isDownloadingTemplate || _isUploading || _isPolling;

  bool get _isTerminalStatus =>
      _jobStatus == 'completed' || _jobStatus == 'failed';

  bool get _isFinished =>
      _isTerminalStatus || _isMonitoringStopped;

  @override
  void dispose() {
    _pollTimer?.cancel();
    super.dispose();
  }

  bool _isAdmin() {
    final userRole = ref.read(authProvider).user?.role;
    return AccessControl.canImportDomba(userRole);
  }

  void _resetForNewImport() {
    _pollTimer?.cancel();
    setState(() {
      _selectedFile = null;
      _selectedFileSize = null;
      _localValidationError = null;
      _isUploading = false;
      _isPolling = false;
      _isCheckingStatus = false;
      _hasJob = false;
      _jobId = null;
      _jobStatus = '';
      _totalBaris = 0;
      _berhasil = 0;
      _gagal = 0;
      _barisDiproses = 0;
      _errorMessage = null;
      _validationErrors = const [];
      _rowErrors = const [];
      _pollStartedAt = null;
      _lastQueuedProgressAt = null;
      _showWorkerHint = false;
      _consecutivePollErrors = 0;
      _isMonitoringStopped = false;
    });
  }

  Future<void> _downloadTemplate() async {
    if (!_isAdmin() || _isBusy) return;

    setState(() {
      _isDownloadingTemplate = true;
      _errorMessage = null;
      _validationErrors = const [];
    });

    final res = await _dombaService.downloadImportTemplate();
    if (!mounted) return;

    if (res['success'] != true || res['bytes'] is! Uint8List) {
      setState(() {
        _isDownloadingTemplate = false;
        _errorMessage = res['message']?.toString() ??
            'Gagal mengunduh template impor dari server.';
      });
      return;
    }

    final bytes = res['bytes'] as Uint8List;
    final rawName = res['fileName']?.toString().trim();
    final fileName = (rawName != null && rawName.isNotEmpty)
        ? rawName
        : 'template-import-domba.xlsx';

    try {
      final savedUri = await FilePicker.saveFile(
        fileName: fileName,
        bytes: bytes,
        mimeType: _templateMimeType,
        dialogTitle: 'Simpan Template Impor Domba',
      );
      if (!mounted) return;

      setState(() => _isDownloadingTemplate = false);

      // Pada web, FilePickerWeb memicu unduhan browser dan selalu mengembalikan null.
      if (kIsWeb || savedUri != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Template disimpan')),
        );
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isDownloadingTemplate = false;
        _errorMessage =
            'Gagal menyimpan file template ke perangkat. Coba ulangi.';
      });
    }
  }

  Future<void> _pickFile() async {
    if (!_isAdmin() || _isBusy) return;

    try {
      final picked = await FilePicker.pickFile(
        dialogTitle: 'Pilih File Data Domba (XLSX atau CSV)',
        type: FileType.custom,
        allowedExtensions: const ['xlsx', 'csv'],
      );
      if (picked == null || !mounted) return;

      final fileSize = picked.lengthSync() ?? await picked.length();
      if (!mounted) return;

      String? localError;
      if (!ekstensiDiizinkan(picked.name)) {
        localError =
            'Format file tidak didukung. Gunakan file .xlsx atau .csv (.xls tidak didukung).';
      } else if (fileSize != null && fileSize > batasUkuranBytes) {
        localError =
            'Ukuran file (${formatBytes(fileSize)}) melebihi batas maksimal 10 MB.';
      }

      setState(() {
        _selectedFile = picked;
        _selectedFileSize = fileSize;
        _localValidationError = localError;
        _errorMessage = null;
        _validationErrors = const [];
        _rowErrors = const [];
        _hasJob = false;
        _jobId = null;
        _jobStatus = '';
        _totalBaris = 0;
        _berhasil = 0;
        _gagal = 0;
        _barisDiproses = 0;
        _isMonitoringStopped = false;
        _showWorkerHint = false;
        _consecutivePollErrors = 0;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _errorMessage = 'Tidak dapat membuka pemilih file di perangkat.';
      });
    }
  }

  Future<void> _startImport() async {
    if (!_isAdmin() || _selectedFile == null || _localValidationError != null) {
      return;
    }

    setState(() {
      _isUploading = true;
      _errorMessage = null;
      _validationErrors = const [];
      _rowErrors = const [];
      _isMonitoringStopped = false;
      _showWorkerHint = false;
      _consecutivePollErrors = 0;
    });

    Uint8List? bytes;
    try {
      if (kIsWeb || _selectedFile!.path == null || _selectedFile!.path!.isEmpty) {
        bytes = await _selectedFile!.readAsBytes();
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isUploading = false;
        _errorMessage = 'File tidak dapat dibaca. Pilih ulang file Anda.';
      });
      return;
    }

    if (!mounted) return;

    final effectiveSize = _selectedFileSize ?? bytes?.length;
    if (effectiveSize != null && effectiveSize > batasUkuranBytes) {
      setState(() {
        _isUploading = false;
        _selectedFileSize = effectiveSize;
        _localValidationError =
            'Ukuran file (${formatBytes(effectiveSize)}) melebihi batas maksimal 10 MB.';
      });
      return;
    }

    final res = await _dombaService.importDombaFile(
      filePath: _selectedFile!.path,
      bytes: bytes,
      fileName: _selectedFile!.name,
    );
    if (!mounted) return;

    if (res['success'] == true && res['data'] is Map) {
      final data = res['data'] as Map;
      final jobId = data['job_id']?.toString() ?? '';
      final status = (data['status'] ?? 'queued').toString().toLowerCase();
      final totalBaris = _parseInt(data['total_baris']);
      final now = DateTime.now();

      setState(() {
        _isUploading = false;
        _isPolling = jobId.isNotEmpty;
        _hasJob = jobId.isNotEmpty;
        _jobId = jobId.isNotEmpty ? jobId : null;
        _jobStatus = status;
        _totalBaris = totalBaris;
        _berhasil = 0;
        _gagal = 0;
        _barisDiproses = 0;
        _pollStartedAt = now;
        _lastQueuedProgressAt = now;
        _showWorkerHint = false;
        _consecutivePollErrors = 0;
        _isMonitoringStopped = false;
      });

      if (jobId.isNotEmpty) {
        _startPolling(jobId);
      } else {
        setState(() {
          _errorMessage = 'Respons server tidak menyertakan ID proses impor.';
        });
      }
      return;
    }

    final rawErrors = res['errors'];
    final errorsMap = rawErrors is Map<String, dynamic>
        ? rawErrors
        : (rawErrors is Map ? Map<String, dynamic>.from(rawErrors) : null);

    setState(() {
      _isUploading = false;
      _errorMessage =
          res['message']?.toString() ?? 'Gagal memulai proses impor data domba.';
      _validationErrors = ratakanGalat(errorsMap);
    });
  }

  void _startPolling(String jobId) {
    _pollTimer?.cancel();
    _checkStatusOnce(jobId);
    _pollTimer = Timer.periodic(_pollInterval, (_) {
      _checkStatusOnce(jobId);
    });
  }

  Future<void> _checkStatusOnce(String jobId) async {
    if (!_isAdmin() || !mounted || _isCheckingStatus || !_isPolling) return;

    final startedAt = _pollStartedAt ?? DateTime.now();
    if (DateTime.now().difference(startedAt) >= _maxPollingDuration) {
      _pollTimer?.cancel();
      setState(() {
        _isPolling = false;
        _isMonitoringStopped = true;
        _errorMessage = 'Pemantauan dihentikan. Cek kembali nanti.';
      });
      return;
    }

    _isCheckingStatus = true;
    final statusRes = await _dombaService.getImportStatus(jobId);
    _isCheckingStatus = false;

    if (!mounted || !_isPolling) return;

    if (statusRes['success'] != true || statusRes['data'] is! Map) {
      _consecutivePollErrors += 1;
      if (_consecutivePollErrors >= _maxConsecutivePollErrors) {
        _pollTimer?.cancel();
        setState(() {
          _isPolling = false;
          _isMonitoringStopped = true;
          _errorMessage = statusRes['message']?.toString() ??
              'Gagal memantau status impor setelah beberapa percobaan.';
        });
      }
      return;
    }

    _consecutivePollErrors = 0;
    final data = statusRes['data'] as Map;
    final status = (data['status'] ?? '').toString().toLowerCase();
    final total = _parseInt(data['total_baris']);
    final berhasil = _parseInt(data['berhasil']);
    final gagal = _parseInt(data['gagal']);
    final barisDiproses = data['baris_diproses'] != null
        ? _parseInt(data['baris_diproses'])
        : (berhasil + gagal);

    final now = DateTime.now();
    if (status != _jobStatus ||
        barisDiproses != _barisDiproses ||
        total != _totalBaris) {
      _lastQueuedProgressAt = now;
      _showWorkerHint = false;
    } else if (status == 'queued' &&
        _lastQueuedProgressAt != null &&
        now.difference(_lastQueuedProgressAt!) >= _queuedHintThreshold) {
      _showWorkerHint = true;
    }

    setState(() {
      _jobStatus = status;
      _totalBaris = total;
      _berhasil = berhasil;
      _gagal = gagal;
      _barisDiproses = barisDiproses;
    });

    if (status == 'completed' || status == 'failed') {
      _pollTimer?.cancel();
      setState(() => _isPolling = false);

      if (status == 'completed' && berhasil > 0) {
        ref.read(dombaListProvider.notifier).fetchInitial();
      }

      if (status == 'failed') {
        setState(() {
          _errorMessage = 'Import gagal diproses di server';
          _validationErrors = const [];
        });
      }

      if (gagal > 0 || status == 'failed') {
        final errRes = await _dombaService.getImportErrors(jobId);
        if (!mounted) return;
        if (errRes['success'] == true && errRes['data'] is List) {
          final parsedList = (errRes['data'] as List)
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList();
          setState(() {
            _rowErrors = parsedList;
          });
        }
      }
    }
  }

  int _parseInt(dynamic val) {
    if (val is int) return val;
    return int.tryParse(val?.toString() ?? '0') ?? 0;
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'queued':
        return 'ANTREAN';
      case 'processing':
        return 'MEMPROSES';
      case 'completed':
        return 'SELESAI';
      case 'failed':
        return 'GAGAL';
      default:
        return status.isEmpty ? 'PROSES' : status.toUpperCase();
    }
  }

  Color _statusBgColor(String status) {
    switch (status) {
      case 'failed':
        return AppTheme.tagRed;
      case 'queued':
        return const Color(0xFFFFF4DC);
      default:
        return AppTheme.tagGreen;
    }
  }

  Color _statusTextColor(String status) {
    switch (status) {
      case 'failed':
        return Colors.red.shade900;
      case 'queued':
        return const Color(0xFF8A5A00);
      default:
        return AppTheme.primaryDark;
    }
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
                const Expanded(
                  child: Text(
                    'Import Data Domba (XLSX / CSV)',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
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
            const SizedBox(height: 4),
            const Text(
              'Unggah file XLSX atau CSV sesuai template resmi untuk mengimpor populasi domba secara massal.',
              style: TextStyle(fontSize: 12.5, color: AppTheme.textGrey),
            ),
            const SizedBox(height: 16),
            if (!canImport)
              _buildAccessDeniedBox()
            else ...[
              _buildStepOneCard(),
              const SizedBox(height: 14),
              _buildStepTwoSection(),
              const SizedBox(height: 14),
              _buildErrorSection(),
              _buildJobProgressSection(),
              _buildRowErrorsSection(),
              _buildPrimaryActionButton(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAccessDeniedBox() {
    return Container(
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
              'Fitur impor data domba hanya dapat diakses oleh Admin.',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepOneCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF6FAF6),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFD3E3D3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Langkah 1 · Unduh Template',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.bold,
              color: AppTheme.textDark,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Isi sheet Data mengikuti sheet Panduan. Jangan mengubah nama kolom.',
            style: TextStyle(fontSize: 11.5, color: AppTheme.textGrey),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _isBusy ? null : _downloadTemplate,
              icon: _isDownloadingTemplate
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.download_outlined, size: 18),
              label: Text(
                _isDownloadingTemplate
                    ? 'Mengunduh Template...'
                    : 'Unduh Template (XLSX)',
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.primaryDark,
                side: const BorderSide(color: AppTheme.primaryDark),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepTwoSection() {
    final file = _selectedFile;
    final sizeLabel =
        _selectedFileSize != null ? formatBytes(_selectedFileSize!) : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Langkah 2 · Pilih File',
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.bold,
            color: AppTheme.textDark,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: _isBusy ? null : _pickFile,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: _localValidationError != null
                    ? Colors.red.shade300
                    : const Color(0xFFD3E3D3),
              ),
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
                        file?.name ?? 'Belum ada file dipilih',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: AppTheme.textDark,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        file != null
                            ? '${sizeLabel != null ? '$sizeLabel · ' : ''}Ketuk untuk mengganti file'
                            : 'Ketuk untuk memilih file .xlsx atau .csv',
                        style: const TextStyle(
                          fontSize: 11.5,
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
        const SizedBox(height: 6),
        const Text(
          'Maks. 10 MB · maks. 5.000 baris · format XLSX atau CSV',
          style: TextStyle(fontSize: 11, color: AppTheme.textGrey),
        ),
      ],
    );
  }

  Widget _buildErrorSection() {
    final activeMessage = _localValidationError ?? _errorMessage;
    if (activeMessage == null && _validationErrors.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF2F2),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.red.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (activeMessage != null)
              Text(
                activeMessage,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Colors.red.shade900,
                ),
              ),
            if (_validationErrors.isNotEmpty) ...[
              if (activeMessage != null) const SizedBox(height: 6),
              for (final msg in _validationErrors)
                Padding(
                  padding: const EdgeInsets.only(bottom: 3),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '• ',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: Colors.red.shade900,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          msg,
                          style: TextStyle(
                            fontSize: 11.5,
                            color: Colors.red.shade900,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildJobProgressSection() {
    if (!_hasJob && _jobId == null) {
      return const SizedBox.shrink();
    }

    final progressValue = (_isPolling &&
            _jobStatus != 'queued' &&
            _totalBaris > 0)
        ? (_barisDiproses / _totalBaris).clamp(0.0, 1.0)
        : null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Container(
        width: double.infinity,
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
                const Text(
                  'Langkah 3 · Status Impor',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textDark,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: _statusBgColor(_jobStatus),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _statusLabel(_jobStatus),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: _statusTextColor(_jobStatus),
                    ),
                  ),
                ),
              ],
            ),
            if (_isPolling) ...[
              const SizedBox(height: 10),
              LinearProgressIndicator(
                value: progressValue,
                color: AppTheme.primaryDark,
                backgroundColor: const Color(0xFFE5EDE5),
              ),
              const SizedBox(height: 8),
              Text(
                _jobStatus == 'queued'
                    ? 'Menunggu antrean server'
                    : (_totalBaris > 0
                        ? 'Diproses $_barisDiproses dari $_totalBaris · Berhasil $_berhasil · Gagal $_gagal'
                        : 'Diproses $_barisDiproses · Berhasil $_berhasil · Gagal $_gagal'),
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppTheme.textGrey,
                ),
              ),
              if (_jobStatus == 'queued' && _showWorkerHint) ...[
                const SizedBox(height: 4),
                const Text(
                  'Antrean belum bergerak. Pastikan worker server sedang aktif.',
                  style: TextStyle(
                    fontSize: 11,
                    color: Color(0xFF8A5A00),
                  ),
                ),
              ],
            ] else if (_jobStatus == 'completed') ...[
              const SizedBox(height: 10),
              Text(
                'Total $_totalBaris · Berhasil $_berhasil · Gagal $_gagal',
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
    );
  }

  Widget _buildRowErrorsSection() {
    if (_rowErrors.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _jobStatus == 'failed'
                ? 'Detail Kegagalan Impor:'
                : 'Detail Baris Gagal Impor:',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.red,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            constraints: const BoxConstraints(maxHeight: 200),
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
                final text = teksBarisGagal(_rowErrors[idx]);
                return Text(
                  text,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: Colors.red.shade900,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrimaryActionButton() {
    final bool canStart = _selectedFile != null &&
        _localValidationError == null &&
        !_isUploading &&
        !_isPolling &&
        !_isDownloadingTemplate;

    if (_isFinished) {
      return SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: _resetForNewImport,
          icon: const Icon(Icons.refresh),
          label: const Text('Impor File Lain'),
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(double.infinity, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: canStart ? _startImport : null,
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
              ? 'Mengunggah...'
              : (_isPolling ? 'Memproses...' : 'Mulai Import'),
        ),
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(double.infinity, 48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
