import 'package:dio/dio.dart';
import 'package:notice_101/core/errors/failure.dart';
import 'package:notice_101/core/errors/result.dart';
import 'package:notice_101/core/network/internet_checker.dart';
import 'package:notice_101/features/notices/data/datasources/mock_notice_adapter.dart';
import 'package:notice_101/features/notices/data/datasources/notice_local_datasource.dart';
import 'package:notice_101/features/notices/data/datasources/notice_remote_datasource.dart';
import 'package:notice_101/features/notices/domain/entities/notice_entity.dart';
import 'package:notice_101/features/notices/domain/repositories/notice_repository.dart';

/// Coordinates mock remote API and local SharedPreferences persistence.
class NoticeRepositoryImpl implements NoticeRepository {
  const NoticeRepositoryImpl({
    required NoticeRemoteDatasource remoteDatasource,
    required NoticeLocalDatasource localDatasource,
    required this._mockAdapter,
    this.internetChecker = const InternetChecker(),
  }) : _remote = remoteDatasource,
       _local = localDatasource;

  final NoticeRemoteDatasource _remote;
  final NoticeLocalDatasource _local;
  final MockNoticeAdapter _mockAdapter;
  final InternetChecker internetChecker;

  @override
  Future<Result<List<NoticeEntity>>> getNotices({
    bool unreadOnly = false,
  }) async {
    final hasInternet = await internetChecker.hasConnection();
    if (!hasInternet) {
      return const Err(Failure.network());
    }
    try {
      final models = await _remote.fetchNotices(unreadOnly: unreadOnly);
      final persistedIds = _local.getReadIds();
      final entities = models.map((m) {
        final entity = m.toEntity();
        if (persistedIds.contains(entity.id) && !entity.isRead) {
          return entity.copyWith(isRead: true);
        }
        return entity;
      }).toList();
      return Success(entities);
    } on DioException catch (e) {
      return Err(_mapDioException(e));
    } on FormatException {
      return const Err(Failure.server());
    } catch (_) {
      return const Err(Failure.server());
    }
  }

  @override
  Future<Result<void>> markAsRead(String id) =>
      _setReadStatus(id, isRead: true);

  @override
  Future<Result<void>> markAsUnread(String id) =>
      _setReadStatus(id, isRead: false);

  Future<Result<void>> _setReadStatus(String id, {required bool isRead}) async {
    final hasInternet = await internetChecker.hasConnection();
    if (!hasInternet) {
      return const Err(Failure.network());
    }
    try {
      if (isRead) {
        await _remote.markAsRead(id);
        await _local.addReadId(id);
      } else {
        await _remote.markAsUnread(id);
        await _local.removeReadId(id);
      }
      return const Success(null);
    } on DioException catch (e) {
      return Err(_mapDioException(e));
    } catch (_) {
      return const Err(Failure.cache());
    }
  }

  @override
  Future<Result<int>> markAllAsRead() async {
    final hasInternet = await internetChecker.hasConnection();
    if (!hasInternet) {
      return const Err(Failure.network());
    }
    try {
      final updated = await _remote.markAllAsRead();
      await _local.addReadIds(_mockAdapter.allNoticeIds);
      return Success(updated);
    } on DioException catch (e) {
      return Err(_mapDioException(e));
    } catch (_) {
      return const Err(Failure.cache());
    }
  }

  @override
  Future<Result<void>> resetReadState() async {
    try {
      await _local.clearReadIds();
      _mockAdapter.resetMemoryCache();
      return const Success(null);
    } catch (_) {
      return const Err(Failure.cache());
    }
  }

  Failure _mapDioException(DioException e) {
    if (e.type == DioExceptionType.connectionError ||
        e.type == DioExceptionType.connectionTimeout) {
      return const Failure.network();
    }
    return const Failure.server();
  }
}
