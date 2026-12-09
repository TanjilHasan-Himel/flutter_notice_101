import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/features/notices/data/network_checker.dart';
import 'package:notice_101/features/notices/data/notice_mock_interceptor.dart';
import 'package:notice_101/features/notices/data/notices_repository_impl.dart';
import 'package:notice_101/features/notices/domain/notice_debug_state.dart';
import 'package:notice_101/features/notices/domain/notice_failure.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeNetworkChecker implements NetworkChecker {
  _FakeNetworkChecker({this.online = true});
  bool online;

  @override
  Future<bool> hasConnection() async => online;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences prefs;
  late _FakeNetworkChecker networkChecker;
  late NoticeDebugStore debugStore;
  late Dio dio;
  late NoticesRepositoryImpl repository;

  Future<NoticesRepositoryImpl> buildRepo() async {
    dio = Dio();
    dio.interceptors.add(
      NoticeMockInterceptor(
        prefs: prefs,
        networkChecker: networkChecker,
        debugStore: debugStore,
        getDelay: Duration.zero,
        postDelay: Duration.zero,
      ),
    );
    return NoticesRepositoryImpl(dio);
  }

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    networkChecker = _FakeNetworkChecker(online: true);
    debugStore = NoticeDebugStore();
    repository = await buildRepo();
  });

  group('NoticeMockInterceptor & NoticesRepositoryImpl', () {
    test('GET /notices returns all 12 starter notices', () async {
      final response = await repository.fetchNotices();
      expect(response.notices, hasLength(12));
      expect(response.serverTime, isNotEmpty);
      expect(response.notices.where((n) => !n.isRead), hasLength(6));
    });

    test('GET /notices?filter=unread returns only unread notices', () async {
      final response = await repository.fetchNotices(unreadOnly: true);
      expect(response.notices, hasLength(6));
      expect(response.notices.every((n) => !n.isRead), isTrue);
    });

    test(
      'POST /notices/{id}/read persists in memory and across app restarts',
      () async {
        await repository.markAsRead('n_001');

        final afterRead = await repository.fetchNotices();
        expect(
          afterRead.notices.firstWhere((n) => n.id == 'n_001').isRead,
          isTrue,
        );

        // Simulate fresh app restart using same SharedPreferences.
        final restartedRepo = await buildRepo();
        final afterRestart = await restartedRepo.fetchNotices();
        expect(
          afterRestart.notices.firstWhere((n) => n.id == 'n_001').isRead,
          isTrue,
        );
      },
    );

    test(
      'POST /notices/{id}/unread marks a starter-read notice unread and persists',
      () async {
        await repository.markAsUnread('n_002');

        final restartedRepo = await buildRepo();
        final afterRestart = await restartedRepo.fetchNotices();
        expect(
          afterRestart.notices.firstWhere((n) => n.id == 'n_002').isRead,
          isFalse,
        );
      },
    );

    test(
      'POST /notices/read-all marks all unread notices read and returns count',
      () async {
        final updated = await repository.markAllAsRead();
        expect(updated, 6);

        final unreadOnly = await repository.fetchNotices(unreadOnly: true);
        expect(unreadOnly.notices, isEmpty);
      },
    );

    test('debug failNextLoadOnce fails exactly once and recovers', () async {
      debugStore.setFailNextLoadOnce(true);

      await expectLater(
        repository.fetchNotices(),
        throwsA(
          isA<NoticeFailure>().having(
            (e) => e.type,
            'type',
            NoticeFailureType.server,
          ),
        ),
      );

      final secondAttempt = await repository.fetchNotices();
      expect(secondAttempt.notices, hasLength(12));
    });

    test(
      'debug failNextSaveOnce fails once without mutating read state',
      () async {
        debugStore.setFailNextSaveOnce(true);

        await expectLater(
          repository.markAsRead('n_001'),
          throwsA(isA<NoticeFailure>()),
        );

        final current = await repository.fetchNotices();
        expect(
          current.notices.firstWhere((n) => n.id == 'n_001').isRead,
          isFalse,
        );

        await repository.markAsRead('n_001');
        final retried = await repository.fetchNotices();
        expect(
          retried.notices.firstWhere((n) => n.id == 'n_001').isRead,
          isTrue,
        );
      },
    );

    test(
      'debug simulateEmptyOnce returns empty list once then recovers',
      () async {
        debugStore.setSimulateEmptyOnce(true);

        final empty = await repository.fetchNotices();
        expect(empty.notices, isEmpty);

        final restored = await repository.fetchNotices();
        expect(restored.notices, hasLength(12));
      },
    );

    test('offline network checker throws NoticeFailureType.offline', () async {
      networkChecker.online = false;

      await expectLater(
        repository.fetchNotices(),
        throwsA(
          isA<NoticeFailure>().having(
            (e) => e.type,
            'type',
            NoticeFailureType.offline,
          ),
        ),
      );
    });
  });
}
