import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import '../core/database/local_database.dart';
import 'api_service.dart';

class OfflineSyncService {
  final ApiService _apiService = ApiService();
  static bool _isProcessing = false;

  /// Menambahkan request ke dalam antrean (Queue) saat offline
  Future<bool> enqueueRequest(
    String endpoint,
    String method,
    Map<String, dynamic> payload,
  ) async {
    if (kIsWeb) return false;

    final db = await LocalDatabase.instance.database;
    await db.insert('sync_queue', {
      'endpoint': endpoint,
      'method': method,
      'payload': jsonEncode(payload),
      'status': 'pending',
      'created_at': DateTime.now().toIso8601String(),
    });
    return true;
  }

  /// Menjalankan antrean (Queue) saat internet tersedia.
  ///
  /// Jika server mengembalikan 401 (token kedaluwarsa/nonaktif) atau jaringan putus,
  /// proses dihentikan tanpa menghapus item antrean lokal (`client_uuid` mencegah
  /// duplikasi saat disinkronkan kembali setelah login ulang).
  Future<void> processQueue() async {
    if (kIsWeb || _isProcessing) return;
    _isProcessing = true;

    try {
      final db = await LocalDatabase.instance.database;
      final List<Map<String, dynamic>> queue = await db.query(
        'sync_queue',
        where: 'status = ?',
        whereArgs: ['pending'],
        orderBy: 'created_at ASC',
      );

      if (queue.isEmpty) return;

<<<<<<< HEAD
    for (var item in queue) {
      try {
        final endpoint = item['endpoint'] as String;
        final method = item['method'] as String;
        final payload = jsonDecode(item['payload'] as String) as Map<String, dynamic>;
        final id = item['id'] as int;
=======
      for (final item in queue) {
        try {
          final endpoint = item['endpoint'] as String;
          final method = item['method'] as String;
          final payload = jsonDecode(item['payload'] as String);
          final id = item['id'] as int;
>>>>>>> 161f72f (ada update baru)

          if (method.toUpperCase() == 'POST') {
            await _apiService.dio.post(endpoint, data: payload);
          } else if (method.toUpperCase() == 'PUT') {
            await _apiService.dio.put(endpoint, data: payload);
          }

          // Jika berhasil (200 idempoten atau 201 baru), hapus dari antrean.
          await db.delete('sync_queue', where: 'id = ?', whereArgs: [id]);
        } catch (e) {
          debugPrint('Gagal memproses item antrean: $e');
          if (e is DioException) {
            final statusCode = e.response?.statusCode;
            if (statusCode == 401 ||
                statusCode == 403 ||
                e.type == DioExceptionType.connectionTimeout ||
                e.type == DioExceptionType.sendTimeout ||
                e.type == DioExceptionType.receiveTimeout ||
                e.type == DioExceptionType.connectionError ||
                e.type == DioExceptionType.unknown) {
              // Tahan seluruh antrean agar tidak hilang saat 401 atau putus koneksi.
              break;
            }
          }
        }
      }
    } finally {
      _isProcessing = false;
    }
  }

  /// Menjalankan antrean dan mengembalikan jumlah item yang berhasil disinkronkan
  Future<int> processQueueWithCount() async {
    if (kIsWeb) return 0;

    final db = await LocalDatabase.instance.database;
    final List<Map<String, dynamic>> queue = await db.query(
      'sync_queue',
      where: 'status = ?',
      whereArgs: ['pending'],
      orderBy: 'created_at ASC',
    );

    if (queue.isEmpty) return 0;

    int syncedCount = 0;

    for (var item in queue) {
      try {
        final endpoint = item['endpoint'] as String;
        final method = item['method'] as String;
        final payload = jsonDecode(item['payload'] as String) as Map<String, dynamic>;
        final id = item['id'] as int;

        if (method.toUpperCase() == 'POST') {
          await _apiService.dio.post(endpoint, data: payload);
        } else if (method.toUpperCase() == 'PUT') {
          await _apiService.dio.put(endpoint, data: payload);
        }

        // Jika berhasil, hapus dari antrean
        await db.delete('sync_queue', where: 'id = ?', whereArgs: [id]);
        syncedCount++;
      } catch (e) {
        debugPrint('Gagal memproses item antrean: $e');
        if (e is DioException &&
            (e.type == DioExceptionType.connectionTimeout ||
                e.type == DioExceptionType.unknown)) {
          break;
        }
      }
    }

    return syncedCount;
  }

  /// Mendapatkan jumlah item pending di queue
  Future<int> getPendingCount() async {
    if (kIsWeb) return 0;

    try {
      final db = await LocalDatabase.instance.database;
      final result = await db.rawQuery(
        'SELECT COUNT(*) as count FROM sync_queue WHERE status = ?',
        ['pending'],
      );
      return Sqflite.firstIntValue(result) ?? 0;
    } catch (e) {
      debugPrint('Error getting pending count: $e');
      return 0;
    }
  }

  /// Mendapatkan detail pending items (untuk debugging/UI)
  Future<List<Map<String, dynamic>>> getPendingItems() async {
    if (kIsWeb) return [];

    try {
      final db = await LocalDatabase.instance.database;
      return await db.query(
        'sync_queue',
        where: 'status = ?',
        whereArgs: ['pending'],
        orderBy: 'created_at ASC',
      );
    } catch (e) {
      debugPrint('Error getting pending items: $e');
      return [];
    }
  }

  /// Menyimpan cache data Domba dari API ke lokal
  Future<void> cacheDombaList(List<dynamic> dombaList) async {
    if (kIsWeb) return;

    final db = await LocalDatabase.instance.database;
    await db.transaction((txn) async {
      final batch = txn.batch();
      await txn.delete('domba_cache');

      for (final domba in dombaList) {
        batch.insert('domba_cache', {
          'id': domba['id'],
          'tag_id': domba['tag_id'],
          'nama': domba['nama'],
          'jenis_kelamin': domba['jenis_kelamin'],
          'status': domba['status'],
          'rumpun': domba['rumpun'],
          'sire_id': domba['sire_id'],
          'dam_id': domba['dam_id'],
          'raw_json': jsonEncode(domba),
        });
      }

      await batch.commit(noResult: true);
    });
  }

  /// Membaca cache Domba saat offline
  Future<List<dynamic>> getCachedDombaList() async {
    if (kIsWeb) return [];

    final db = await LocalDatabase.instance.database;
    final result = await db.query('domba_cache');
    return result.map((e) => jsonDecode(e['raw_json'] as String)).toList();
  }

  /// Menyimpan cache Perkawinan
  Future<void> cachePerkawinanList(List<dynamic> perkawinanList) async {
    if (kIsWeb) return;

    final db = await LocalDatabase.instance.database;
    Batch batch = db.batch();

    await db.delete('perkawinan_cache');

    for (var p in perkawinanList) {
      batch.insert('perkawinan_cache', {
        'id': p['id'],
        'pejantan_id': p['sire_id'] ?? p['pejantan_id'] ?? 0,
        'induk_id': p['dam_id'] ?? p['induk_id'] ?? 0,
        'tanggal_kawin': p['tanggal_kawin'],
        'status': p['tanggal_kelahiran'] != null
            ? 'sudah_melahirkan'
            : (p['status'] ?? 'belum_melahirkan'),
        'petugas_id': p['dilaporkan_oleh'] ?? p['petugas_id'] ?? 0,
        'created_at': p['created_at'],
        'updated_at': p['updated_at'],
        'raw_json': jsonEncode(p),
      });
    }

    await batch.commit(noResult: true);
  }

  /// Membaca cache Perkawinan saat offline
  Future<List<dynamic>> getCachedPerkawinanList() async {
    if (kIsWeb) return [];

    final db = await LocalDatabase.instance.database;
    final result = await db.query('perkawinan_cache');
    return result.map((e) => jsonDecode(e['raw_json'] as String)).toList();
  }
}
