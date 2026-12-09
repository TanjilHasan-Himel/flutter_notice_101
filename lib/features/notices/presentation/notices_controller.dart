import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:notice_101/features/notices/domain/notice_filter.dart';
import 'package:notice_101/features/notices/domain/notices_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notices_controller.g.dart';

enum NoticeFeedbackType {
  saveReadFailed,
  saveUnreadFailed,
  markAllFailed,
  markedReadWithUndo,
  markedUnreadWithUndo,
  markedAllSuccess,
}

class NoticeFeedbackEvent {
  const NoticeFeedbackEvent({
    required this.seq,
    required this.type,
    this.noticeId,
  });

  final int seq;
  final NoticeFeedbackType type;
  final String? noticeId;
}

class NoticesBoardState {
  const NoticesBoardState({
    required this.notices,
    this.filter = const NoticeFilter(),
    this.expandedIds = const <String>{},
    this.inFlightIds = const <String>{},
    this.isMarkingAll = false,
    this.feedback,
  });

  final List<Notice> notices;
  final NoticeFilter filter;
  final Set<String> expandedIds;
  final Set<String> inFlightIds;
  final bool isMarkingAll;
  final NoticeFeedbackEvent? feedback;

  int get unreadCount => notices.where((n) => !n.isRead).length;

  bool get hasUnread => unreadCount > 0;

  List<Notice> get visibleNotices => filter.apply(notices);

  NoticesBoardState copyWith({
    List<Notice>? notices,
    NoticeFilter? filter,
    Set<String>? expandedIds,
    Set<String>? inFlightIds,
    bool? isMarkingAll,
    NoticeFeedbackEvent? Function()? feedback,
  }) {
    return NoticesBoardState(
      notices: notices ?? this.notices,
      filter: filter ?? this.filter,
      expandedIds: expandedIds ?? this.expandedIds,
      inFlightIds: inFlightIds ?? this.inFlightIds,
      isMarkingAll: isMarkingAll ?? this.isMarkingAll,
      feedback: feedback != null ? feedback() : this.feedback,
    );
  }
}

Duration? _noAutoRetry(int retryCount, Object error) => null;

@Riverpod(retry: _noAutoRetry)
class NoticesController extends _$NoticesController {
  int _feedbackSeq = 0;

  @override
  Future<NoticesBoardState> build() async {
    final repo = ref.watch(noticesRepositoryProvider);
    final response = await repo.fetchNotices();
    return NoticesBoardState(notices: response.notices);
  }

  void setStatusFilter(NoticeStatusFilter status) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(
      current.copyWith(filter: current.filter.copyWith(status: status)),
    );
  }

  void setCategoryFilter(NoticeCategory? category) {
    final current = state.value;
    if (current == null) return;
    final nextCategory = current.filter.category == category ? null : category;
    state = AsyncData(
      current.copyWith(
        filter: current.filter.copyWith(category: () => nextCategory),
      ),
    );
  }

  Future<void> refresh() async {
    final previous = state.value;
    if (previous == null) {
      state = const AsyncLoading();
    }

    try {
      final response = await ref.read(noticesRepositoryProvider).fetchNotices();
      if (!ref.mounted) return;
      state = AsyncData(
        (previous ?? const NoticesBoardState(notices: [])).copyWith(
          notices: response.notices,
          inFlightIds: const <String>{},
          isMarkingAll: false,
          feedback: () => null,
        ),
      );
    } catch (error, stackTrace) {
      if (!ref.mounted) return;
      state = AsyncError(error, stackTrace);
    }
  }

  Future<void> openOrToggleNotice(String id) async {
    final current = state.value;
    if (current == null) return;

    final isExpanded = current.expandedIds.contains(id);
    final nextExpanded = Set<String>.from(current.expandedIds);
    if (isExpanded) {
      nextExpanded.remove(id);
      state = AsyncData(current.copyWith(expandedIds: nextExpanded));
      return;
    }

    nextExpanded.add(id);
    state = AsyncData(current.copyWith(expandedIds: nextExpanded));

    final target = current.notices.where((n) => n.id == id).firstOrNull;
    if (target != null && !target.isRead) {
      await _persistReadChange(id, targetRead: true, emitUndoOnSuccess: false);
    }
  }

  Future<void> retryMarkAsRead(String id) =>
      _persistReadChange(id, targetRead: true, emitUndoOnSuccess: false);

  Future<void> retryMarkAsUnread(String id) =>
      _persistReadChange(id, targetRead: false, emitUndoOnSuccess: false);

  Future<void> toggleReadViaSwipe(String id) async {
    final current = state.value;
    if (current == null) return;
    final target = current.notices.where((n) => n.id == id).firstOrNull;
    if (target == null) return;
    await _persistReadChange(
      id,
      targetRead: !target.isRead,
      emitUndoOnSuccess: true,
    );
  }

  Future<void> undoLastReadToggle(String id, {required bool restoreRead}) =>
      _persistReadChange(id, targetRead: restoreRead, emitUndoOnSuccess: false);

  Future<void> markAllAsRead() async {
    final current = state.value;
    if (current == null ||
        current.isMarkingAll ||
        current.inFlightIds.isNotEmpty ||
        !current.hasUnread) {
      return;
    }

    final snapshot = current.notices;
    final optimistic = snapshot
        .map((n) => n.isRead ? n : n.copyWith(isRead: true))
        .toList(growable: false);

    state = AsyncData(
      current.copyWith(
        notices: optimistic,
        isMarkingAll: true,
        feedback: () => null,
      ),
    );

    try {
      await ref.read(noticesRepositoryProvider).markAllAsRead();
      if (!ref.mounted) return;
      final latest = state.value;
      if (latest == null) return;
      state = AsyncData(
        latest.copyWith(
          isMarkingAll: false,
          feedback: () => _nextEvent(NoticeFeedbackType.markedAllSuccess),
        ),
      );
    } catch (_) {
      if (!ref.mounted) return;
      final latest = state.value;
      if (latest == null) return;
      state = AsyncData(
        latest.copyWith(
          notices: snapshot,
          isMarkingAll: false,
          feedback: () => _nextEvent(NoticeFeedbackType.markAllFailed),
        ),
      );
    }
  }

  Future<void> resetReadState() async {
    await ref.read(noticesRepositoryProvider).resetReadState();
    if (!ref.mounted) return;
    state = const AsyncLoading();
    try {
      final response = await ref.read(noticesRepositoryProvider).fetchNotices();
      if (!ref.mounted) return;
      state = AsyncData(NoticesBoardState(notices: response.notices));
    } catch (error, stackTrace) {
      if (!ref.mounted) return;
      state = AsyncError(error, stackTrace);
    }
  }

  Future<void> _persistReadChange(
    String id, {
    required bool targetRead,
    required bool emitUndoOnSuccess,
  }) async {
    final current = state.value;
    if (current == null ||
        current.isMarkingAll ||
        current.inFlightIds.contains(id)) {
      return;
    }

    final index = current.notices.indexWhere((n) => n.id == id);
    if (index == -1 || current.notices[index].isRead == targetRead) {
      return;
    }

    final optimisticList = List<Notice>.from(current.notices);
    optimisticList[index] = optimisticList[index].copyWith(isRead: targetRead);

    final nextInFlight = Set<String>.from(current.inFlightIds)..add(id);
    state = AsyncData(
      current.copyWith(
        notices: optimisticList,
        inFlightIds: nextInFlight,
        feedback: () => null,
      ),
    );

    try {
      final repo = ref.read(noticesRepositoryProvider);
      if (targetRead) {
        await repo.markAsRead(id);
      } else {
        await repo.markAsUnread(id);
      }
      if (!ref.mounted) return;

      final latest = state.value;
      if (latest == null) return;
      final remainingInFlight = Set<String>.from(latest.inFlightIds)
        ..remove(id);
      state = AsyncData(
        latest.copyWith(
          inFlightIds: remainingInFlight,
          feedback: emitUndoOnSuccess
              ? () => _nextEvent(
                  targetRead
                      ? NoticeFeedbackType.markedReadWithUndo
                      : NoticeFeedbackType.markedUnreadWithUndo,
                  noticeId: id,
                )
              : () => null,
        ),
      );
    } catch (_) {
      if (!ref.mounted) return;
      final latest = state.value;
      if (latest == null) return;

      final rolledBack = List<Notice>.from(latest.notices);
      final currentIndex = rolledBack.indexWhere((n) => n.id == id);
      if (currentIndex != -1) {
        rolledBack[currentIndex] = rolledBack[currentIndex].copyWith(
          isRead: !targetRead,
        );
      }

      final remainingInFlight = Set<String>.from(latest.inFlightIds)
        ..remove(id);
      state = AsyncData(
        latest.copyWith(
          notices: rolledBack,
          inFlightIds: remainingInFlight,
          feedback: () => _nextEvent(
            targetRead
                ? NoticeFeedbackType.saveReadFailed
                : NoticeFeedbackType.saveUnreadFailed,
            noticeId: id,
          ),
        ),
      );
    }
  }

  NoticeFeedbackEvent _nextEvent(NoticeFeedbackType type, {String? noticeId}) {
    _feedbackSeq++;
    return NoticeFeedbackEvent(
      seq: _feedbackSeq,
      type: type,
      noticeId: noticeId,
    );
  }
}
