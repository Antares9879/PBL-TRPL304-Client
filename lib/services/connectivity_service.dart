import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'offline_sync_service.dart';

/// Service untuk mendeteksi perubahan konektivitas dan trigger auto-sync
class ConnectivityService {
  static final ConnectivityService instance = ConnectivityService._init();
  
  final Connectivity _connectivity = Connectivity();
  final OfflineSyncService _syncService = OfflineSyncService();
  
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;
  bool _wasOffline = false;
  Timer? _syncDebounceTimer;
  
  // Callback untuk notifikasi sync success
  Function(int syncedCount)? onSyncSuccess;
  
  ConnectivityService._init();

  /// Mulai mendengarkan perubahan konektivitas
  void startListening() {
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      (List<ConnectivityResult> results) {
        _handleConnectivityChange(results);
      },
    );
    
    // Check initial connectivity
    _checkInitialConnectivity();
  }

  /// Hentikan listener
  void stopListening() {
    _connectivitySubscription?.cancel();
    _syncDebounceTimer?.cancel();
  }

  /// Cek konektivitas awal saat service dimulai
  Future<void> _checkInitialConnectivity() async {
    try {
      final results = await _connectivity.checkConnectivity();
      _handleConnectivityChange(results);
    } catch (e) {
      if (kDebugMode) debugPrint('Error checking initial connectivity: $e');
    }
  }

  /// Handle perubahan konektivitas
  void _handleConnectivityChange(List<ConnectivityResult> results) {
    final isOnline = results.isNotEmpty && 
                     !results.every((r) => r == ConnectivityResult.none);
    
    if (isOnline && _wasOffline) {
      // Baru saja kembali online setelah offline
      if (kDebugMode) debugPrint('📡 Koneksi kembali online, memulai sync...');
      _triggerSync();
    }
    
    _wasOffline = !isOnline;
  }

  /// Trigger sync dengan debounce (untuk menghindari multiple sync bersamaan)
  void _triggerSync() {
    _syncDebounceTimer?.cancel();
    _syncDebounceTimer = Timer(const Duration(seconds: 2), () async {
      await _performSync();
    });
  }

  /// Eksekusi proses sync
  Future<void> _performSync() async {
    try {
      final syncedCount = await _syncService.processQueueWithCount();
      
      if (syncedCount > 0) {
        if (kDebugMode) debugPrint('✅ $syncedCount data berhasil disinkronkan');
        onSyncSuccess?.call(syncedCount);
      }
    } catch (e) {
      if (kDebugMode) debugPrint('❌ Error saat auto-sync: $e');
    }
  }

  /// Cek apakah sedang online
  Future<bool> isOnline() async {
    try {
      final results = await _connectivity.checkConnectivity();
      return results.isNotEmpty && 
             !results.every((r) => r == ConnectivityResult.none);
    } catch (e) {
      if (kDebugMode) debugPrint('Error checking connectivity: $e');
      return false;
    }
  }

  /// Manual trigger sync (untuk dipanggil dari UI)
  Future<int> triggerManualSync() async {
    try {
      return await _syncService.processQueueWithCount();
    } catch (e) {
      if (kDebugMode) debugPrint('Error manual sync: $e');
      return 0;
    }
  }
}
