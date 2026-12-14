import 'package:notice_101/core/errors/result.dart';
import 'package:notice_101/features/notices/domain/entities/notice_entity.dart';

/// Domain contract for fetching and updating student notices.
abstract interface class NoticeRepository {
  Future<Result<List<NoticeEntity>>> getNotices({bool unreadOnly = false});
  Future<Result<void>> markAsRead(String id);
  Future<Result<void>> markAsUnread(String id);
  Future<Result<int>> markAllAsRead();
  Future<Result<void>> resetReadState();
}
