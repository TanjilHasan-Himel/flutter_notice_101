import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice_101/core/router/app_router.dart';
import 'package:notice_101/core/theme/app_theme.dart';
import 'package:notice_101/core/theme/theme_mode_provider.dart';
import 'package:notice_101/features/notices/data/network_checker.dart';
import 'package:notice_101/features/notices/data/notice_mock_interceptor.dart';
import 'package:notice_101/features/notices/data/notices_repository_impl.dart';
import 'package:notice_101/features/notices/domain/notice_debug_state.dart';
import 'package:notice_101/features/notices/domain/notices_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('bn')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      child: ProviderScope(
        overrides: [
          noticesRepositoryProvider.overrideWith((ref) {
            final dio = Dio();
            dio.interceptors.add(
              NoticeMockInterceptor(
                prefs: prefs,
                networkChecker: const IoNetworkChecker(),
                debugStore: ref.read(noticeDebugStoreProvider),
              ),
            );
            return NoticesRepositoryImpl(dio);
          }),
        ],
        child: const Notice101App(),
      ),
    ),
  );
}

class Notice101App extends ConsumerWidget {
  const Notice101App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(appThemeModeProvider);

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Notice 101',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      routerConfig: router,
    );
  }
}
