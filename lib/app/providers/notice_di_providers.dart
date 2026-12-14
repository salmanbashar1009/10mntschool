import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice_101/app/providers/app_providers.dart';
import 'package:notice_101/core/constants/api_constants.dart';
import 'package:notice_101/core/constants/app_constants.dart';
import 'package:notice_101/features/notices/data/datasources/debug_failure_switch.dart';
import 'package:notice_101/features/notices/data/datasources/mock_notice_adapter.dart';
import 'package:notice_101/features/notices/data/datasources/notice_local_datasource.dart';
import 'package:notice_101/features/notices/data/datasources/notice_remote_datasource.dart';
import 'package:notice_101/features/notices/data/repositories/notice_repository_impl.dart';
import 'package:notice_101/features/notices/domain/repositories/notice_repository.dart';
import 'package:notice_101/features/notices/domain/usecases/get_notices_usecase.dart';
import 'package:notice_101/features/notices/domain/usecases/mark_all_read_usecase.dart';
import 'package:notice_101/features/notices/domain/usecases/mark_notice_read_usecase.dart';
import 'package:notice_101/features/notices/domain/usecases/mark_notice_unread_usecase.dart';

final debugFailureSwitchProvider = Provider<DebugFailureSwitch>(
  (ref) => DebugFailureSwitch(),
);

final noticeLocalDatasourceProvider = Provider<NoticeLocalDatasource>(
  (ref) => NoticeLocalDatasource(ref.watch(sharedPreferencesProvider)),
);

final mockNoticeAdapterProvider = Provider<MockNoticeAdapter>((ref) {
  return MockNoticeAdapter(
    loadJsonAsset: () => rootBundle.loadString(AppConstants.noticesAssetPath),
    localDatasource: ref.watch(noticeLocalDatasourceProvider),
    failureSwitch: ref.watch(debugFailureSwitchProvider),
    loadDelay: ref.watch(loadDelayProvider),
    saveDelay: ref.watch(saveDelayProvider),
  );
});

final noticeDioProvider = Provider<Dio>((ref) {
  final dio = Dio(BaseOptions(baseUrl: ApiConstants.baseUrl));
  dio.httpClientAdapter = ref.watch(mockNoticeAdapterProvider);
  return dio;
});

final noticeRemoteDatasourceProvider = Provider<NoticeRemoteDatasource>(
  (ref) => NoticeRemoteDatasource(ref.watch(noticeDioProvider)),
);

final noticeRepositoryProvider = Provider<NoticeRepository>((ref) {
  return NoticeRepositoryImpl(
    remoteDatasource: ref.watch(noticeRemoteDatasourceProvider),
    localDatasource: ref.watch(noticeLocalDatasourceProvider),
    mockAdapter: ref.watch(mockNoticeAdapterProvider),
  );
});

final getNoticesUseCaseProvider = Provider<GetNoticesUseCase>(
  (ref) => GetNoticesUseCase(ref.watch(noticeRepositoryProvider)),
);

final markNoticeReadUseCaseProvider = Provider<MarkNoticeReadUseCase>(
  (ref) => MarkNoticeReadUseCase(ref.watch(noticeRepositoryProvider)),
);

final markNoticeUnreadUseCaseProvider = Provider<MarkNoticeUnreadUseCase>(
  (ref) => MarkNoticeUnreadUseCase(ref.watch(noticeRepositoryProvider)),
);

final markAllReadUseCaseProvider = Provider<MarkAllReadUseCase>(
  (ref) => MarkAllReadUseCase(ref.watch(noticeRepositoryProvider)),
);
