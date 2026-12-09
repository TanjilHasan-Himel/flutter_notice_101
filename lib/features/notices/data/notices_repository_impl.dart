import 'package:dio/dio.dart';
import 'package:notice_101/features/notices/domain/notice.dart';
import 'package:notice_101/features/notices/domain/notice_failure.dart';
import 'package:notice_101/features/notices/domain/notices_repository.dart';

class NoticesRepositoryImpl implements NoticesRepository {
  NoticesRepositoryImpl(this._dio);

  final Dio _dio;

  @override
  Future<NoticesResponse> fetchNotices({bool unreadOnly = false}) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/notices',
        queryParameters: unreadOnly ? {'filter': 'unread'} : null,
      );
      final data = response.data;
      if (data == null) {
        throw const NoticeFailure(NoticeFailureType.unexpected);
      }
      return NoticesResponse.fromJson(data);
    } on DioException catch (e) {
      throw _mapDioError(e);
    } on NoticeFailure {
      rethrow;
    } catch (_) {
      throw const NoticeFailure(NoticeFailureType.unexpected);
    }
  }

  @override
  Future<void> markAsRead(String id) async {
    try {
      await _dio.post<Map<String, dynamic>>('/notices/$id/read');
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  @override
  Future<void> markAsUnread(String id) async {
    try {
      await _dio.post<Map<String, dynamic>>('/notices/$id/unread');
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  @override
  Future<int> markAllAsRead() async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/notices/read-all',
      );
      return (response.data?['updated'] as num?)?.toInt() ?? 0;
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  @override
  Future<void> resetReadState() async {
    try {
      await _dio.post<Map<String, dynamic>>('/notices/reset');
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
  }

  NoticeFailure _mapDioError(DioException error) {
    final inner = error.error;
    if (inner is NoticeFailure) return inner;
    if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout) {
      return const NoticeFailure(NoticeFailureType.offline);
    }
    return const NoticeFailure(NoticeFailureType.server);
  }
}
