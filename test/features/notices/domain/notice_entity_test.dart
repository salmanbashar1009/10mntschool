import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:notice_101/core/errors/failure.dart';
import 'package:notice_101/core/errors/result.dart';
import 'package:notice_101/features/notices/domain/entities/notice_entity.dart';
import 'package:notice_101/features/notices/domain/repositories/notice_repository.dart';
import 'package:notice_101/features/notices/domain/usecases/get_notices_usecase.dart';
import 'package:notice_101/features/notices/domain/usecases/mark_all_read_usecase.dart';
import 'package:notice_101/features/notices/domain/usecases/mark_notice_read_usecase.dart';

class _MockNoticeRepository extends Mock implements NoticeRepository {}

void main() {
  group('NoticeEntity', () {
    const notice = NoticeEntity(
      id: 'n_001',
      category: 'classes',
      titleEn: 'Class rescheduled',
      titleBn: 'ক্লাসের সময় পরিবর্তন',
      bodyEn: 'Math moves to 5 PM.',
      bodyBn: 'গণিত ক্লাস ৫টায় হবে।',
      publishedAt: '09:45:00',
      isRead: false,
    );

    test('returns English title and body when languageCode is en', () {
      expect(notice.localizedTitle('en'), 'Class rescheduled');
      expect(notice.localizedBody('en'), 'Math moves to 5 PM.');
    });

    test('returns Bangla title and body when languageCode is bn', () {
      expect(notice.localizedTitle('bn'), 'ক্লাসের সময় পরিবর্তন');
      expect(notice.localizedBody('bn'), 'গণিত ক্লাস ৫টায় হবে।');
    });
  });

  group('Domain UseCases', () {
    late _MockNoticeRepository repo;

    setUp(() {
      repo = _MockNoticeRepository();
    });

    test('GetNoticesUseCase delegates to repository', () async {
      when(() => repo.getNotices(unreadOnly: false))
          .thenAnswer((_) async => const Success([]));

      final useCase = GetNoticesUseCase(repo);
      final result = await useCase();

      expect(result, isA<Success<List<NoticeEntity>>>());
      verify(() => repo.getNotices(unreadOnly: false)).called(1);
    });

    test('MarkNoticeReadUseCase propagates failure', () async {
      when(() => repo.markAsRead('n_001'))
          .thenAnswer((_) async => const Err(Failure.server()));

      final useCase = MarkNoticeReadUseCase(repo);
      final result = await useCase('n_001');

      expect(result, isA<Err<void>>());
      verify(() => repo.markAsRead('n_001')).called(1);
    });

    test('MarkAllReadUseCase returns updated count', () async {
      when(() => repo.markAllAsRead())
          .thenAnswer((_) async => const Success(4));

      final useCase = MarkAllReadUseCase(repo);
      final result = await useCase();

      expect(result, isA<Success<int>>());
      expect((result as Success<int>).data, 4);
    });
  });
}
