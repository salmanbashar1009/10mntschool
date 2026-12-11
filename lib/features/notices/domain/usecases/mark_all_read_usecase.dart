import 'package:notice_101/core/errors/result.dart';
import 'package:notice_101/features/notices/domain/repositories/notice_repository.dart';

/// Marks all unread notices as read.
class MarkAllReadUseCase {
  const MarkAllReadUseCase(this._repository);
  final NoticeRepository _repository;

  Future<Result<int>> call() => _repository.markAllAsRead();
}
