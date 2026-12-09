import 'package:flutter_riverpod/flutter_riverpod.dart';

class NoticeDebugState {
  const NoticeDebugState({
    this.failNextLoadOnce = false,
    this.failNextSaveOnce = false,
    this.simulateEmptyOnce = false,
  });

  final bool failNextLoadOnce;
  final bool failNextSaveOnce;
  final bool simulateEmptyOnce;

  NoticeDebugState copyWith({
    bool? failNextLoadOnce,
    bool? failNextSaveOnce,
    bool? simulateEmptyOnce,
  }) {
    return NoticeDebugState(
      failNextLoadOnce: failNextLoadOnce ?? this.failNextLoadOnce,
      failNextSaveOnce: failNextSaveOnce ?? this.failNextSaveOnce,
      simulateEmptyOnce: simulateEmptyOnce ?? this.simulateEmptyOnce,
    );
  }
}

/// Plain mutable store shared between the UI debug controls and the mock API.
class NoticeDebugStore {
  NoticeDebugState _state = const NoticeDebugState();
  void Function(NoticeDebugState)? _onChanged;

  NoticeDebugState get state => _state;

  void attachListener(void Function(NoticeDebugState)? listener) {
    _onChanged = listener;
  }

  void setFailNextLoadOnce(bool value) {
    _update(_state.copyWith(failNextLoadOnce: value));
  }

  void setFailNextSaveOnce(bool value) {
    _update(_state.copyWith(failNextSaveOnce: value));
  }

  void setSimulateEmptyOnce(bool value) {
    _update(_state.copyWith(simulateEmptyOnce: value));
  }

  bool consumeFailNextLoad() {
    if (!_state.failNextLoadOnce) return false;
    _update(_state.copyWith(failNextLoadOnce: false));
    return true;
  }

  bool consumeFailNextSave() {
    if (!_state.failNextSaveOnce) return false;
    _update(_state.copyWith(failNextSaveOnce: false));
    return true;
  }

  bool consumeSimulateEmpty() {
    if (!_state.simulateEmptyOnce) return false;
    _update(_state.copyWith(simulateEmptyOnce: false));
    return true;
  }

  void _update(NoticeDebugState next) {
    _state = next;
    _onChanged?.call(next);
  }
}

final noticeDebugStoreProvider = Provider<NoticeDebugStore>(
  (ref) => NoticeDebugStore(),
);

class NoticeDebugController extends Notifier<NoticeDebugState> {
  @override
  NoticeDebugState build() {
    final store = ref.watch(noticeDebugStoreProvider);
    store.attachListener((next) => state = next);
    ref.onDispose(() => store.attachListener(null));
    return store.state;
  }

  void setFailNextLoadOnce(bool value) =>
      ref.read(noticeDebugStoreProvider).setFailNextLoadOnce(value);

  void setFailNextSaveOnce(bool value) =>
      ref.read(noticeDebugStoreProvider).setFailNextSaveOnce(value);

  void setSimulateEmptyOnce(bool value) =>
      ref.read(noticeDebugStoreProvider).setSimulateEmptyOnce(value);
}

final noticeDebugProvider =
    NotifierProvider<NoticeDebugController, NoticeDebugState>(
      NoticeDebugController.new,
    );
