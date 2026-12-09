import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:notice_101/core/theme/app_theme.dart';
import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:notice_101/features/notices/domain/notice_failure.dart';
import 'package:notice_101/features/notices/domain/notices_repository.dart';
import 'package:notice_101/features/notices/presentation/notices_screen.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_states.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockNoticesRepository extends Mock implements NoticesRepository {}

class _LocalFileAssetLoader extends AssetLoader {
  const _LocalFileAssetLoader();

  @override
  Future<Map<String, dynamic>?> load(String path, Locale locale) async {
    final file = File('$path/${locale.languageCode}.json');
    return jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  }
}

List<Notice> _testNotices() => const [
  Notice(
    id: 'n_001',
    category: NoticeCategory.classes,
    titleEn: 'Class rescheduled',
    titleBn: 'ক্লাসের সময় পরিবর্তন',
    bodyEn: 'Math class moves from 4 PM to 5 PM.',
    bodyBn: 'গণিত ক্লাস ৫টায় হবে।',
    publishedAt: '09:45:00',
    isRead: false,
  ),
  Notice(
    id: 'n_002',
    category: NoticeCategory.general,
    titleEn: 'Holiday notice',
    titleBn: 'ছুটির বিজ্ঞপ্তি',
    bodyEn: 'Monday is off.',
    bodyBn: 'সোমবার ছুটি।',
    publishedAt: '11:59:59',
    isRead: true,
  ),
];

Future<void> _pumpBoard(
  WidgetTester tester,
  NoticesRepository repo, {
  Key? scopeKey,
  Locale startLocale = const Locale('en'),
}) async {
  SharedPreferences.setMockInitialValues({});
  await EasyLocalization.ensureInitialized();

  await tester.pumpWidget(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('bn')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      startLocale: startLocale,
      saveLocale: false,
      assetLoader: const _LocalFileAssetLoader(),
      child: Builder(
        builder: (context) => ProviderScope(
          key: scopeKey,
          overrides: [noticesRepositoryProvider.overrideWithValue(repo)],
          child: MaterialApp(
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            localizationsDelegates: context.localizationDelegates,
            supportedLocales: context.supportedLocales,
            locale: context.locale,
            home: const NoticesScreen(),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _MockNoticesRepository repo;

  setUp(() {
    repo = _MockNoticesRepository();
  });

  group('NoticesScreen states & interactions', () {
    testWidgets('shows skeleton loading then renders notices', (tester) async {
      final completer = Completer<NoticesResponse>();
      when(() => repo.fetchNotices()).thenAnswer((_) => completer.future);

      await _pumpBoard(tester, repo);
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.byType(NoticesSkeletonList), findsOneWidget);

      completer.complete(
        NoticesResponse(
          serverTime: '2026-12-09T12:00:00Z',
          notices: _testNotices(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(NoticesSkeletonList), findsNothing);
      expect(find.text('Class rescheduled'), findsOneWidget);
      expect(find.text('Holiday notice'), findsOneWidget);
      expect(find.text('New'), findsOneWidget);
    });

    testWidgets('shows error view and retries on tap', (tester) async {
      var calls = 0;
      when(() => repo.fetchNotices()).thenAnswer((_) async {
        calls++;
        if (calls == 1) {
          throw const NoticeFailure(NoticeFailureType.offline);
        }
        return NoticesResponse(
          serverTime: '2026-12-09T12:00:00Z',
          notices: _testNotices(),
        );
      });

      await _pumpBoard(tester, repo);
      await tester.pumpAndSettle();

      expect(find.text("Couldn't load notices"), findsOneWidget);

      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();

      expect(find.text('Class rescheduled'), findsOneWidget);
    });

    testWidgets('shows empty state when repository returns no notices', (
      tester,
    ) async {
      when(() => repo.fetchNotices()).thenAnswer(
        (_) async => const NoticesResponse(
          serverTime: '2026-12-09T12:00:00Z',
          notices: [],
        ),
      );

      await _pumpBoard(tester, repo, scopeKey: UniqueKey());
      await tester.pumpAndSettle();

      expect(find.text('No notices yet'), findsOneWidget);
    });

    testWidgets('shows all-caught-up view on Unread filter when all are read', (
      tester,
    ) async {
      when(() => repo.fetchNotices()).thenAnswer(
        (_) async => NoticesResponse(
          serverTime: '2026-12-09T12:00:00Z',
          notices: [_testNotices()[1]],
        ),
      );

      await _pumpBoard(tester, repo, scopeKey: UniqueKey());
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Unread'));
      await tester.pumpAndSettle();

      expect(find.text("You're all caught up"), findsOneWidget);
    });

    testWidgets(
      'tapping unread notice expands in place and rolls back with Retry snackbar on failure',
      (tester) async {
        when(() => repo.fetchNotices()).thenAnswer(
          (_) async => NoticesResponse(
            serverTime: '2026-12-09T12:00:00Z',
            notices: _testNotices(),
          ),
        );
        when(
          () => repo.markAsRead('n_001'),
        ).thenThrow(const NoticeFailure(NoticeFailureType.server));

        await _pumpBoard(tester, repo);
        await tester.pumpAndSettle();

        expect(find.text('New'), findsOneWidget);

        await tester.tap(find.text('Class rescheduled'));
        await tester.pumpAndSettle();

        // Body is visible in place, New badge rolled back, and Retry snackbar shown.
        expect(
          find.text('Math class moves from 4 PM to 5 PM.'),
          findsOneWidget,
        );
        expect(find.text('New'), findsOneWidget);
        expect(find.text("Couldn't mark as read"), findsOneWidget);
        expect(find.text('RETRY'), findsOneWidget);
      },
    );

    testWidgets(
      'debug options bottom sheet renders without overflow in Bangla on compact screen',
      (tester) async {
        tester.view.physicalSize = const Size(360, 640);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        when(() => repo.fetchNotices()).thenAnswer(
          (_) async => NoticesResponse(
            serverTime: '2026-12-09T12:00:00Z',
            notices: _testNotices(),
          ),
        );

        await _pumpBoard(
          tester,
          repo,
          scopeKey: UniqueKey(),
          startLocale: const Locale('bn'),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.more_vert));
        await tester.pumpAndSettle();

        await tester.tap(find.text('ডিবাগ অপশন'));
        await tester.pumpAndSettle();

        expect(find.text('ডিবাগ কন্ট্রোল'), findsOneWidget);
        expect(find.text('পড়ার অবস্থা রিসেট করুন'), findsOneWidget);
      },
    );

    testWidgets('filter pills stay as icons and expand text on tap', (
      tester,
    ) async {
      when(() => repo.fetchNotices()).thenAnswer(
        (_) async => NoticesResponse(
          serverTime: '2026-12-09T12:00:00Z',
          notices: _testNotices(),
        ),
      );

      await _pumpBoard(tester, repo, scopeKey: UniqueKey());
      await tester.pumpAndSettle();

      // Default: All is selected/expanded; Unread & category pills show icons only.
      expect(find.text('All'), findsOneWidget);
      expect(find.text('Unread'), findsNothing);
      expect(find.text('Exams'), findsNothing);

      // Tap Exams icon pill -> expands to show "Exams" label and shrinks "All".
      await tester.tap(find.byTooltip('Exams'));
      await tester.pumpAndSettle();

      expect(find.text('Exams'), findsOneWidget);
      expect(find.text('All'), findsNothing);

      // Tap Exams again -> deselects and restores "All".
      await tester.tap(find.byTooltip('Exams'));
      await tester.pumpAndSettle();

      expect(find.text('Exams'), findsNothing);
      expect(find.text('All'), findsOneWidget);
    });
  });
}
