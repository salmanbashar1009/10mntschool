import 'package:notice_101/core/errors/result.dart';
import 'package:notice_101/features/notices/domain/repositories/notice_repository.dart';

/// Marks a single notice as unread via the repository.
class MarkNoticeUnreadUseCase {
  const MarkNoticeUnreadUseCase(this._repository);
  final NoticeRepository _repository;

  Future<Result<void>> call(String id) => _repository.markAsUnread(id);
}
