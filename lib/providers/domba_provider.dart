import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../models/domba_model.dart';
import '../services/domba_service.dart';

final dombaServiceProvider = Provider((ref) => DombaService());

final dombaListProvider = StateNotifierProvider<DombaListNotifier, AsyncValue<List<DombaModel>>>((ref) {
  final service = ref.watch(dombaServiceProvider);
  return DombaListNotifier(service);
});

class DombaListNotifier extends StateNotifier<AsyncValue<List<DombaModel>>> {
  final DombaService _service;
  String? _nextCursor;
  bool _hasMore = true;

  DombaListNotifier(this._service) : super(const AsyncValue.loading()) {
    fetchInitial();
  }

  Future<void> fetchInitial() async {
    state = const AsyncValue.loading();
    _nextCursor = null;
    _hasMore = true;
    
    final result = await _service.getDaftarDomba();
    if (result['success'] == true) {
      final data = result['data'] as List<DombaModel>;
      _nextCursor = result['meta']['next_cursor'];
      _hasMore = result['meta']['has_more'] ?? false;
      state = AsyncValue.data(data);
    } else {
      state = AsyncValue.error(result['message'], StackTrace.current);
    }
  }

  Future<void> fetchMore() async {
    if (!_hasMore || state.isLoading) return;

    // We retain current data while loading more
    final currentData = state.value ?? [];
    
    final result = await _service.getDaftarDomba(cursor: _nextCursor);
    if (result['success'] == true) {
      final newData = result['data'] as List<DombaModel>;
      _nextCursor = result['meta']['next_cursor'];
      _hasMore = result['meta']['has_more'] ?? false;
      state = AsyncValue.data([...currentData, ...newData]);
    } else {
      // Could handle error better, but for now just keep old data
      state = AsyncValue.data(currentData); 
    }
  }
}
