import 'package:notice_101/core/errors/result.dart';
import 'package:notice_101/features/notices/domain/repositories/notice_repository.dart';

/// Marks a single notice as read.
class MarkNoticeReadUseCase {
  const MarkNoticeReadUseCase(this._repository);
  final NoticeRepository _repository;

  Future<Result<void>> call(String id) => _repository.markAsRead(id);
}
