import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice_101/features/notices/domain/notice.dart';

abstract interface class NoticesRepository {
  Future<NoticesResponse> fetchNotices({bool unreadOnly = false});

  Future<void> markAsRead(String id);

  Future<void> markAsUnread(String id);

  Future<int> markAllAsRead();

  Future<void> resetReadState();
}

/// Overridden at app bootstrap (`main.dart`) or in tests so presentation
/// depends strictly on the domain contract and never imports the data layer.
final noticesRepositoryProvider = Provider<NoticesRepository>(
  (ref) =>
      throw UnimplementedError('noticesRepositoryProvider must be overridden'),
);
