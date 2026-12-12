import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/core/constants/api_constants.dart';
import 'package:notice_101/core/errors/result.dart';
import 'package:notice_101/features/notices/domain/entities/notice_entity.dart';
import 'package:notice_101/core/network/internet_checker.dart';
import 'package:notice_101/features/notices/data/datasources/debug_failure_switch.dart';
import 'package:notice_101/features/notices/data/datasources/mock_notice_adapter.dart';
import 'package:notice_101/features/notices/data/datasources/notice_local_datasource.dart';
import 'package:notice_101/features/notices/data/datasources/notice_remote_datasource.dart';
import 'package:notice_101/features/notices/data/repositories/notice_repository_impl.dart';
import 'package:shared_preferences/shared_preferences.dart';

String _sampleJson() => jsonEncode({
  'notices': [
    {
      'id': 'n_001',
      'category': 'classes',
      'title_en': 'Class rescheduled',
      'title_bn': 'ক্লাসের সময় পরিবর্তন',
      'body_en': 'Moves to 5 PM.',
      'body_bn': '৫টায় হবে।',
      'published_at': '09:45:00',
      'is_read': false,
    },
    {
      'id': 'n_002',
      'category': 'general',
      'title_en': 'Holiday notice',
      'title_bn': 'ছুটির বিজ্ঞপ্তি',
      'body_en': 'Off on Monday.',
      'body_bn': 'সোমবার বন্ধ।',
      'published_at': '11:59:59',
      'is_read': true,
    },
  ],
});

class MockInternetChecker extends InternetChecker {
  const MockInternetChecker();

  @override
  Future<bool> hasConnection() async => true;
}

void main() {
  late SharedPreferences prefs;
  late NoticeLocalDatasource local;
  late DebugFailureSwitch failureSwitch;
  late MockNoticeAdapter adapter;
  late Dio dio;
  late NoticeRepositoryImpl repo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    local = NoticeLocalDatasource(prefs);
    failureSwitch = DebugFailureSwitch();
    adapter = MockNoticeAdapter(
      loadJsonAsset: () async => _sampleJson(),
      localDatasource: local,
      failureSwitch: failureSwitch,
      loadDelay: Duration.zero,
      saveDelay: Duration.zero,
    );
    dio = Dio(BaseOptions(baseUrl: ApiConstants.baseUrl))
      ..httpClientAdapter = adapter;
    repo = NoticeRepositoryImpl(
      remoteDatasource: NoticeRemoteDatasource(dio),
      localDatasource: local,
      mockAdapter: adapter,
      internetChecker: const MockInternetChecker(),
    );
  });

  test(
    'GET /notices and GET /notices?filter=unread return expected shapes',
    () async {
      final all = await dio.get<Map<String, dynamic>>(ApiConstants.noticesPath);
      expect(all.statusCode, 200);
      expect(all.data!['server_time'], isNotNull);
      expect((all.data!['notices'] as List).length, 2);

      final unread = await dio.get<Map<String, dynamic>>(
        ApiConstants.noticesPath,
        queryParameters: {'filter': 'unread'},
      );
      expect(unread.statusCode, 200);
      expect((unread.data!['notices'] as List).length, 1);
    },
  );

  test(
    'POST /notices/{id}/read updates in-memory state and local storage',
    () async {
      final res = await repo.markAsRead('n_001');
      expect(res, isA<Success<void>>());
      expect(local.getReadIds(), contains('n_001'));

      final unread = await dio.get<Map<String, dynamic>>(
        ApiConstants.noticesPath,
        queryParameters: {'filter': 'unread'},
      );
      expect((unread.data!['notices'] as List), isEmpty);
    },
  );

  test('POST /notices/read-all marks all read and persists IDs', () async {
    final res = await repo.markAllAsRead();
    expect(res, isA<Success<int>>());
    expect((res as Success<int>).data, 1);
    expect(local.getReadIds(), containsAll(['n_001', 'n_002']));
  });

  test(
    'DebugFailureSwitch fails next load and next save once then resets',
    () async {
      failureSwitch.armLoadFailure();
      final failedLoad = await repo.getNotices();
      expect(failedLoad, isA<Err>());
      final okLoad = await repo.getNotices();
      expect(okLoad, isA<Success>());

      failureSwitch.armSaveFailure();
      final failedSave = await repo.markAsRead('n_001');
      expect(failedSave, isA<Err>());
      final okSave = await repo.markAsRead('n_001');
      expect(okSave, isA<Success>());
    },
  );

  test('persisted read flags survive adapter/repository recreation', () async {
    await repo.markAsRead('n_001');

    final freshAdapter = MockNoticeAdapter(
      loadJsonAsset: () async => _sampleJson(),
      localDatasource: NoticeLocalDatasource(prefs),
      failureSwitch: DebugFailureSwitch(),
      loadDelay: Duration.zero,
      saveDelay: Duration.zero,
    );
    final freshDio = Dio(BaseOptions(baseUrl: ApiConstants.baseUrl))
      ..httpClientAdapter = freshAdapter;
    final freshRepo = NoticeRepositoryImpl(
      remoteDatasource: NoticeRemoteDatasource(freshDio),
      localDatasource: NoticeLocalDatasource(prefs),
      mockAdapter: freshAdapter,
      internetChecker: const MockInternetChecker(),
    );

    final result = await freshRepo.getNotices();
    final notices = (result as Success<List<NoticeEntity>>).data;
    expect(notices.every((n) => n.isRead), isTrue);
  });
}
