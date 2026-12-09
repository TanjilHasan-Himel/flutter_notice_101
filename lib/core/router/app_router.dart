import 'package:go_router/go_router.dart';
import 'package:notice_101/features/notices/presentation/notices_screen.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'app_router.g.dart';

@riverpod
GoRouter appRouter(Ref ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        name: 'notices',
        builder: (context, state) => const NoticesScreen(),
      ),
    ],
  );
}
