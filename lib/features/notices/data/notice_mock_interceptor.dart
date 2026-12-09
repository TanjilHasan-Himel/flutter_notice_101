import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:notice_101/features/notices/data/network_checker.dart';
import 'package:notice_101/features/notices/domain/notice_debug_state.dart';
import 'package:notice_101/features/notices/domain/notice_failure.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Intercepts notice API calls in-memory, keeping read flags synchronized with
/// [SharedPreferences] so read state persists across app restarts.
class NoticeMockInterceptor extends Interceptor {
  NoticeMockInterceptor({
    required SharedPreferences prefs,
    required NetworkChecker networkChecker,
    required NoticeDebugStore debugStore,
    AssetBundle? assetBundle,
    this.getDelay = const Duration(seconds: 5),
    this.postDelay = const Duration(milliseconds: 500),
  }) : _prefs = prefs,
       _networkChecker = networkChecker,
       _debugStore = debugStore,
       _assetBundle = assetBundle ?? rootBundle;

  static const _prefsKey = 'notice_read_overrides_v1';
  static const _assetPath = 'assets/mock/notices.json';

  final SharedPreferences _prefs;
  final NetworkChecker _networkChecker;
  final NoticeDebugStore _debugStore;
  final AssetBundle _assetBundle;
  final Duration getDelay;
  final Duration postDelay;

  List<Map<String, dynamic>>? _memoryNotices;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final path = options.path;
    final method = options.method.toUpperCase();

    try {
      if (method == 'GET' && path == '/notices') {
        await _delay(getDelay);
        await _ensureOnline();
        if (_debugStore.consumeFailNextLoad()) {
          return _rejectFailure(options, handler, NoticeFailureType.server);
        }
        final response = await _handleGetNotices(options.queryParameters);
        return handler.resolve(
          Response<Map<String, dynamic>>(
            requestOptions: options,
            statusCode: 200,
            data: response,
          ),
        );
      }

      if (method == 'POST' && path == '/notices/read-all') {
        await _delay(postDelay);
        await _ensureOnline();
        if (_debugStore.consumeFailNextSave()) {
          return _rejectFailure(options, handler, NoticeFailureType.server);
        }
        final updated = await _markAllRead();
        return handler.resolve(
          Response<Map<String, dynamic>>(
            requestOptions: options,
            statusCode: 200,
            data: {'updated': updated},
          ),
        );
      }

      final readMatch = RegExp(
        r'^/notices/([^/]+)/(read|unread)$',
      ).firstMatch(path);
      if (method == 'POST' && readMatch != null) {
        await _delay(postDelay);
        await _ensureOnline();
        if (_debugStore.consumeFailNextSave()) {
          return _rejectFailure(options, handler, NoticeFailureType.server);
        }
        final id = readMatch.group(1)!;
        final isRead = readMatch.group(2) == 'read';
        final found = await _setReadStatus(id, isRead);
        if (!found) {
          return _rejectFailure(options, handler, NoticeFailureType.server);
        }
        return handler.resolve(
          Response<Map<String, dynamic>>(
            requestOptions: options,
            statusCode: 200,
            data: {'id': id, 'is_read': isRead},
          ),
        );
      }

      if (method == 'POST' && path == '/notices/reset') {
        await _prefs.remove(_prefsKey);
        _memoryNotices = null;
        return handler.resolve(
          Response<Map<String, dynamic>>(
            requestOptions: options,
            statusCode: 200,
            data: {'reset': true},
          ),
        );
      }

      return _rejectFailure(options, handler, NoticeFailureType.unexpected);
    } on NoticeFailure catch (failure) {
      return _rejectFailure(options, handler, failure.type);
    } catch (_) {
      return _rejectFailure(options, handler, NoticeFailureType.unexpected);
    }
  }

  Future<void> _delay(Duration duration) async {
    if (duration > Duration.zero) {
      await Future<void>.delayed(duration);
    }
  }

  Future<void> _ensureOnline() async {
    final online = await _networkChecker.hasConnection();
    if (!online) {
      throw const NoticeFailure(NoticeFailureType.offline);
    }
  }

  void _rejectFailure(
    RequestOptions options,
    RequestInterceptorHandler handler,
    NoticeFailureType type,
  ) {
    handler.reject(
      DioException(
        requestOptions: options,
        type: type == NoticeFailureType.offline
            ? DioExceptionType.connectionError
            : DioExceptionType.badResponse,
        error: NoticeFailure(type),
      ),
    );
  }

  Future<List<Map<String, dynamic>>> _loadNotices() async {
    if (_memoryNotices != null) return _memoryNotices!;

    final raw = await _assetBundle.loadString(_assetPath);
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final list = (decoded['notices'] as List<dynamic>)
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();

    final overrides = _readOverrides();
    for (final item in list) {
      final id = item['id'] as String;
      if (overrides.containsKey(id)) {
        item['is_read'] = overrides[id];
      }
    }

    _memoryNotices = list;
    return list;
  }

  Future<Map<String, dynamic>> _handleGetNotices(
    Map<String, dynamic> queryParameters,
  ) async {
    final now = DateTime.now().toIso8601String();

    if (_debugStore.consumeSimulateEmpty()) {
      return {'server_time': now, 'notices': <Map<String, dynamic>>[]};
    }

    // To test the empty state by editing code directly (per brief), return [] below:
    final all = await _loadNotices();
    final filter = queryParameters['filter'];
    final filtered = filter == 'unread'
        ? all.where((item) => item['is_read'] == false).toList()
        : all;

    return {
      'server_time': now,
      'notices': filtered.map((e) => Map<String, dynamic>.from(e)).toList(),
    };
  }

  Future<bool> _setReadStatus(String id, bool isRead) async {
    final list = await _loadNotices();
    final index = list.indexWhere((item) => item['id'] == id);
    if (index == -1) return false;

    list[index]['is_read'] = isRead;
    final overrides = _readOverrides()..[id] = isRead;
    await _saveOverrides(overrides);
    return true;
  }

  Future<int> _markAllRead() async {
    final list = await _loadNotices();
    final overrides = _readOverrides();
    var updated = 0;

    for (final item in list) {
      if (item['is_read'] == false) {
        item['is_read'] = true;
        overrides[item['id'] as String] = true;
        updated++;
      }
    }

    await _saveOverrides(overrides);
    return updated;
  }

  Map<String, bool> _readOverrides() {
    final raw = _prefs.getString(_prefsKey);
    if (raw == null || raw.isEmpty) return <String, bool>{};
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map((key, value) => MapEntry(key, value as bool));
  }

  Future<void> _saveOverrides(Map<String, bool> overrides) async {
    await _prefs.setString(_prefsKey, jsonEncode(overrides));
  }
}
