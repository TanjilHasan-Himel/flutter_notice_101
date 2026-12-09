import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:notice_101/features/notices/domain/notice_failure.dart';
import 'package:notice_101/features/notices/domain/notice_filter.dart';
import 'package:notice_101/features/notices/domain/notices_repository.dart';
import 'package:notice_101/features/notices/presentation/notices_controller.dart';

class _MockNoticesRepository extends Mock implements NoticesRepository {}

List<Notice> _sampleNotices() => const [
  Notice(
    id: 'n_001',
    category: NoticeCategory.classes,
    titleEn: 'Class rescheduled',
    titleBn: 'ক্লাসের সময় পরিবর্তন',
    bodyEn: 'Math moves to 5 PM.',
    bodyBn: 'গণিত ৫টায় হবে।',
    publishedAt: '09:45:00',
    isRead: false,
  ),
  Notice(
    id: 'n_002',
    category: NoticeCategory.general,
    titleEn: 'Holiday notice',
    titleBn: 'ছুটির বিজ্ঞপ্তি',
    bodyEn: 'Monday off.',
    bodyBn: 'সোমবার ছুটি।',
    publishedAt: '11:59:59',
    isRead: true,
  ),
  Notice(
    id: 'n_003',
    category: NoticeCategory.exams,
    titleEn: 'Exam reminder',
    titleBn: 'পরীক্ষার অনুস্মারক',
    bodyEn: 'Model Test 2 tomorrow.',
    bodyBn: 'মডেল টেস্ট ২ আগামীকাল।',
    publishedAt: '16:00:01',
    isRead: false,
  ),
];

void main() {
  late _MockNoticesRepository repo;

  setUp(() {
    repo = _MockNoticesRepository();
    when(() => repo.fetchNotices()).thenAnswer(
      (_) async => NoticesResponse(
        serverTime: '2026-12-09T12:00:00Z',
        notices: _sampleNotices(),
      ),
    );
  });

  ProviderContainer makeContainer() {
    final container = ProviderContainer(
      overrides: [noticesRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);
    return container;
  }

  group('NoticesController', () {
    test('loads notices and calculates unreadCount', () async {
      final container = makeContainer();
      final state = await container.read(noticesControllerProvider.future);

      expect(state.notices, hasLength(3));
      expect(state.unreadCount, 2);
    });

    test(
      'openOrToggleNotice expands card, optimistically marks read, and guards double taps',
      () async {
        final completer = Completer<void>();
        when(
          () => repo.markAsRead('n_001'),
        ).thenAnswer((_) => completer.future);

        final container = makeContainer();
        await container.read(noticesControllerProvider.future);

        final controller = container.read(noticesControllerProvider.notifier);

        // Fire two rapid taps on n_001 while first save is still in flight.
        final first = controller.openOrToggleNotice('n_001');
        final second = controller.openOrToggleNotice('n_001');

        final midState = container.read(noticesControllerProvider).requireValue;
        expect(
          midState.notices.firstWhere((n) => n.id == 'n_001').isRead,
          isTrue,
        );
        expect(midState.unreadCount, 1);
        expect(midState.inFlightIds, contains('n_001'));

        completer.complete();
        await Future.wait([first, second]);

        verify(() => repo.markAsRead('n_001')).called(1);
        final endState = container.read(noticesControllerProvider).requireValue;
        expect(endState.inFlightIds, isEmpty);
      },
    );

    test(
      'openOrToggleNotice rolls back read flag and emits retry event when save fails',
      () async {
        when(
          () => repo.markAsRead('n_001'),
        ).thenThrow(const NoticeFailure(NoticeFailureType.server));

        final container = makeContainer();
        await container.read(noticesControllerProvider.future);

        await container
            .read(noticesControllerProvider.notifier)
            .openOrToggleNotice('n_001');

        final state = container.read(noticesControllerProvider).requireValue;
        expect(
          state.notices.firstWhere((n) => n.id == 'n_001').isRead,
          isFalse,
        );
        expect(state.unreadCount, 2);
        expect(state.feedback?.type, NoticeFeedbackType.saveReadFailed);
        expect(state.feedback?.noticeId, 'n_001');
      },
    );

    test(
      'markAllAsRead optimistically marks all and rolls back on failure',
      () async {
        when(
          () => repo.markAllAsRead(),
        ).thenThrow(const NoticeFailure(NoticeFailureType.offline));

        final container = makeContainer();
        await container.read(noticesControllerProvider.future);

        await container
            .read(noticesControllerProvider.notifier)
            .markAllAsRead();

        final state = container.read(noticesControllerProvider).requireValue;
        expect(state.unreadCount, 2);
        expect(state.feedback?.type, NoticeFeedbackType.markAllFailed);
      },
    );

    test('filtering by status and category returns matching subset', () async {
      final container = makeContainer();
      await container.read(noticesControllerProvider.future);

      final controller = container.read(noticesControllerProvider.notifier);
      controller.setStatusFilter(NoticeStatusFilter.unread);
      controller.setCategoryFilter(NoticeCategory.exams);

      final state = container.read(noticesControllerProvider).requireValue;
      expect(state.visibleNotices.map((e) => e.id), ['n_003']);
    });

    test(
      'swipe toggle emits undo feedback and undo restores previous status',
      () async {
        when(() => repo.markAsRead('n_001')).thenAnswer((_) async {});
        when(() => repo.markAsUnread('n_001')).thenAnswer((_) async {});

        final container = makeContainer();
        await container.read(noticesControllerProvider.future);

        final controller = container.read(noticesControllerProvider.notifier);
        await controller.toggleReadViaSwipe('n_001');

        var state = container.read(noticesControllerProvider).requireValue;
        expect(state.notices.firstWhere((n) => n.id == 'n_001').isRead, isTrue);
        expect(state.feedback?.type, NoticeFeedbackType.markedReadWithUndo);

        await controller.undoLastReadToggle('n_001', restoreRead: false);
        state = container.read(noticesControllerProvider).requireValue;
        expect(
          state.notices.firstWhere((n) => n.id == 'n_001').isRead,
          isFalse,
        );
      },
    );
  });
}
