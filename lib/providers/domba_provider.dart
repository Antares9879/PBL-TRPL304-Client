import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../models/domba_model.dart';
import '../services/domba_service.dart';

final dombaServiceProvider = Provider((ref) => DombaService());

final dombaListProvider =
    StateNotifierProvider<DombaListNotifier, AsyncValue<List<DombaModel>>>((
      ref,
    ) {
      final service = ref.watch(dombaServiceProvider);
      return DombaListNotifier(service);
    });

class DombaListNotifier extends StateNotifier<AsyncValue<List<DombaModel>>> {
  final DombaService _service;
  String? _nextCursor;
  bool _hasMore = true;
  bool _isFetchingMore = false;
  int _requestGeneration = 0;
  String _search = '';
  String? _jenisKelamin;
  String? _status;
  String? _statusVerifikasi;
  String? _ras;

  DombaListNotifier(this._service) : super(const AsyncValue.loading()) {
    fetchInitial();
  }

  Future<void> setSearch(String search) async {
    final normalizedSearch = search.trim();
    if (_search == normalizedSearch) return;
    _search = normalizedSearch;
    await fetchInitial();
  }

  Future<void> setJenisKelamin(String? jenisKelamin) async {
    if (_jenisKelamin == jenisKelamin) return;
    _jenisKelamin = jenisKelamin;
    await fetchInitial();
  }

  Future<void> setFilters({
    String? jenisKelamin,
    String? status,
    String? statusVerifikasi,
    String? ras,
  }) async {
    if (_jenisKelamin == jenisKelamin &&
        _status == status &&
        _statusVerifikasi == statusVerifikasi &&
        _ras == ras) {
      return;
    }
    _jenisKelamin = jenisKelamin;
    _status = status;
    _statusVerifikasi = statusVerifikasi;
    _ras = ras;
    await fetchInitial();
  }

  Future<void> fetchInitial() async {
    final requestGeneration = ++_requestGeneration;
    state = const AsyncValue.loading();
    _nextCursor = null;
    _hasMore = true;
    _isFetchingMore = false;

    try {
      final result = await _service.getDaftarDomba(
        search: _search,
        jenisKelamin: _jenisKelamin,
        status: _status,
        statusVerifikasi: _statusVerifikasi,
        ras: _ras,
      );
      if (requestGeneration != _requestGeneration) return;

      if (result['success'] == true) {
        final data = result['data'] as List<DombaModel>;
        _nextCursor = result['meta']['next_cursor'];
        _hasMore = result['meta']['has_more'] ?? false;
        state = AsyncValue.data(data);
      } else {
        state = AsyncValue.error(result['message'], StackTrace.current);
      }
    } catch (error, stackTrace) {
      if (requestGeneration != _requestGeneration) return;
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> fetchMore() async {
    if (!_hasMore || state.isLoading || _isFetchingMore) return;

    // We retain current data while loading more
    final requestGeneration = _requestGeneration;
    final currentData = state.value ?? [];
    _isFetchingMore = true;

    try {
      final result = await _service.getDaftarDomba(
        cursor: _nextCursor,
        search: _search,
        jenisKelamin: _jenisKelamin,
        status: _status,
        statusVerifikasi: _statusVerifikasi,
        ras: _ras,
      );
      if (requestGeneration != _requestGeneration) return;

      if (result['success'] == true) {
        final newData = result['data'] as List<DombaModel>;
        _nextCursor = result['meta']['next_cursor'];
        _hasMore = result['meta']['has_more'] ?? false;
        state = AsyncValue.data([...currentData, ...newData]);
      } else {
        // Could handle error better, but for now just keep old data
        state = AsyncValue.data(currentData);
      }
    } finally {
      if (requestGeneration == _requestGeneration) {
        _isFetchingMore = false;
      }
    }
  }
}
