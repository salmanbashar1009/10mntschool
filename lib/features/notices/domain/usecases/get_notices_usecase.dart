import 'package:notice_101/core/errors/result.dart';
import 'package:notice_101/features/notices/domain/entities/notice_entity.dart';
import 'package:notice_101/features/notices/domain/repositories/notice_repository.dart';

/// Fetches notices from the repository.
class GetNoticesUseCase {
  const GetNoticesUseCase(this._repository);
  final NoticeRepository _repository;

  Future<Result<List<NoticeEntity>>> call({bool unreadOnly = false}) {
    return _repository.getNotices(unreadOnly: unreadOnly);
  }
}
