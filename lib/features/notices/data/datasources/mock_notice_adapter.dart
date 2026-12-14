import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:notice_101/core/constants/api_constants.dart';
import 'package:notice_101/features/notices/data/datasources/debug_failure_switch.dart';
import 'package:notice_101/features/notices/data/datasources/notice_local_datasource.dart';

/// Dio HttpClientAdapter serving mock notice endpoints from local JSON.
class MockNoticeAdapter implements HttpClientAdapter {
  MockNoticeAdapter({
    required this._loadJsonAsset,
    required this._localDatasource,
    required this._failureSwitch,
    this.loadDelay = ApiConstants.defaultLoadDelay,
    this.saveDelay = ApiConstants.defaultSaveDelay,
  });

  final Future<String> Function() _loadJsonAsset;
  final NoticeLocalDatasource _localDatasource;
  final DebugFailureSwitch _failureSwitch;
  final Duration loadDelay;
  final Duration saveDelay;

  List<Map<String, dynamic>>? _memoryNotices;

  Future<void> _ensureInitialized() async {
    if (_memoryNotices != null) return;
    final raw = await _loadJsonAsset();
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final items = (decoded['notices'] as List<dynamic>)
        .cast<Map<String, dynamic>>();
    final persistedReadIds = _localDatasource.getReadIds();
    _memoryNotices = items.map((item) {
      final copy = Map<String, dynamic>.from(item);
      if (persistedReadIds.contains(copy['id'])) {
        copy['is_read'] = true;
      }
      return copy;
    }).toList();
  }

  /// Resets in-memory read flags back to the base JSON state.
  void resetMemoryCache() => _memoryNotices = null;

  /// Returns all notice IDs currently loaded in memory.
  List<String> get allNoticeIds =>
      (_memoryNotices ?? const []).map((e) => e['id'] as String).toList();

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final path = options.path;
    final method = options.method.toUpperCase();

    if (method == 'GET' && path == ApiConstants.noticesPath) {
      return _handleGetNotices(options);
    }
    if (method == 'POST' && path == ApiConstants.readAllPath) {
      return _handleMarkAllRead();
    }
    if (method == 'POST' &&
        path.startsWith('/notices/') &&
        (path.endsWith('/read') || path.endsWith('/unread'))) {
      final id = path.split('/')[2];
      return _handleSetRead(id, isRead: path.endsWith('/read'));
    }
    return _jsonResponse(404, {'error': 'Not found'});
  }

  Future<ResponseBody> _handleGetNotices(RequestOptions options) async {
    if (loadDelay > Duration.zero) await Future<void>.delayed(loadDelay);
    if (_failureSwitch.consumeLoadFailure()) {
      return _jsonResponse(503, {'error': 'Simulated network failure'});
    }
    await _ensureInitialized();
    final unreadOnly = options.queryParameters['filter'] == 'unread';
    final notices = _memoryNotices!.where((n) {
      if (!unreadOnly) return true;
      return n['is_read'] == false;
    }).toList();
    return _jsonResponse(200, {
      'server_time': DateTime.now().toIso8601String(),
      'notices': notices,
    });
  }

  Future<ResponseBody> _handleSetRead(String id, {required bool isRead}) async {
    if (saveDelay > Duration.zero) await Future<void>.delayed(saveDelay);
    if (_failureSwitch.consumeSaveFailure()) {
      return _jsonResponse(503, {'error': 'Simulated save failure'});
    }
    await _ensureInitialized();
    for (final notice in _memoryNotices!) {
      if (notice['id'] == id) {
        notice['is_read'] = isRead;
        return _jsonResponse(200, {'id': id, 'is_read': isRead});
      }
    }
    return _jsonResponse(404, {'error': 'Notice not found'});
  }

  Future<ResponseBody> _handleMarkAllRead() async {
    if (saveDelay > Duration.zero) await Future<void>.delayed(saveDelay);
    if (_failureSwitch.consumeSaveFailure()) {
      return _jsonResponse(503, {'error': 'Simulated save-all failure'});
    }
    await _ensureInitialized();
    var updated = 0;
    for (final notice in _memoryNotices!) {
      if (notice['is_read'] == false) {
        notice['is_read'] = true;
        updated++;
      }
    }
    return _jsonResponse(200, {'updated': updated});
  }

  ResponseBody _jsonResponse(int statusCode, Map<String, dynamic> body) {
    return ResponseBody.fromString(
      jsonEncode(body),
      statusCode,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
