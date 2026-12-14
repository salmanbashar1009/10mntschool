import 'package:dio/dio.dart';
import 'package:notice_101/core/constants/api_constants.dart';
import 'package:notice_101/features/notices/data/models/notice_model.dart';

/// Remote data source communicating with the mock Dio API.
class NoticeRemoteDatasource {
  const NoticeRemoteDatasource(this._dio);
  final Dio _dio;

  Future<List<NoticeModel>> fetchNotices({bool unreadOnly = false}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      ApiConstants.noticesPath,
      queryParameters: unreadOnly ? {'filter': 'unread'} : null,
    );
    final data = response.data ?? const <String, dynamic>{};
    final list = (data['notices'] as List<dynamic>? ?? const <dynamic>[])
        .cast<Map<String, dynamic>>();
    return list.map(NoticeModel.fromJson).toList();
  }

  Future<void> markAsRead(String id) async {
    await _dio.post<Map<String, dynamic>>(ApiConstants.markReadPath(id));
  }

  Future<void> markAsUnread(String id) async {
    await _dio.post<Map<String, dynamic>>(ApiConstants.markUnreadPath(id));
  }

  Future<int> markAllAsRead() async {
    final response = await _dio.post<Map<String, dynamic>>(
      ApiConstants.readAllPath,
    );
    final data = response.data ?? const <String, dynamic>{};
    return (data['updated'] as num?)?.toInt() ?? 0;
  }
}
