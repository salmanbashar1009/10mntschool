import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:notice_101/app/providers/notice_di_providers.dart';
import 'package:notice_101/core/errors/failure.dart';
import 'package:notice_101/core/errors/result.dart';
import 'package:notice_101/features/notices/domain/entities/notice_entity.dart';
import 'package:notice_101/features/notices/domain/entities/notice_filter.dart';
import 'package:notice_101/features/notices/domain/repositories/notice_repository.dart';
import 'package:notice_101/features/notices/presentation/providers/notice_board_notifier.dart';
import 'package:notice_101/features/notices/presentation/state/notice_board_state.dart';

class _MockNoticeRepository extends Mock implements NoticeRepository {}

List<NoticeEntity> _sampleNotices() => const [
  NoticeEntity(
    id: 'n_001',
    category: 'classes',
    titleEn: 'Class 1',
    titleBn: 'ক্লাস ১',
    bodyEn: 'Body 1',
    bodyBn: 'বডি ১',
    publishedAt: '09:00:00',
    isRead: false,
  ),
  NoticeEntity(
    id: 'n_002',
    category: 'exams',
    titleEn: 'Exam 1',
    titleBn: 'পরীক্ষা ১',
    bodyEn: 'Body 2',
    bodyBn: 'বডি ২',
    publishedAt: '10:00:00',
    isRead: false,
  ),
  NoticeEntity(
    id: 'n_003',
    category: 'general',
    titleEn: 'General 1',
    titleBn: 'সাধারণ ১',
    bodyEn: 'Body 3',
    bodyBn: 'বডি ৩',
    publishedAt: '11:00:00',
    isRead: true,
  ),
];

void main() {
  late _MockNoticeRepository repo;
  late ProviderContainer container;

  setUp(() {
    repo = _MockNoticeRepository();
    when(() => repo.getNotices(unreadOnly: false))
        .thenAnswer((_) async => Success(_sampleNotices()));
    container = ProviderContainer(
      overrides: [noticeRepositoryProvider.overrideWithValue(repo)],
    );
  });

  tearDown(() => container.dispose());

  test('loads notices and calculates unreadCount accurately', () async {
    final state = await container.read(noticeBoardProvider.future);
    expect(state.notices.length, 3);
    expect(state.unreadCount, 2);
  });

  test('filters by All, Unread, Exams, Classes, General', () async {
    await container.read(noticeBoardProvider.future);
    final notifier = container.read(noticeBoardProvider.notifier);

    notifier.setFilter(NoticeFilter.unread);
    expect(
      container.read(noticeBoardProvider).value!.filteredNotices.length,
      2,
    );

    notifier.setFilter(NoticeFilter.exams);
    expect(
      container.read(noticeBoardProvider).value!.filteredNotices.single.id,
      'n_002',
    );

    notifier.setFilter(NoticeFilter.classes);
    expect(
      container.read(noticeBoardProvider).value!.filteredNotices.single.id,
      'n_001',
    );

    notifier.setFilter(NoticeFilter.all);
    expect(
      container.read(noticeBoardProvider).value!.filteredNotices.length,
      3,
    );
  });

  test('optimistically marks read on tap and keeps state on success', () async {
    final completer = Completer<Result<void>>();
    when(() => repo.markAsRead('n_001')).thenAnswer((_) => completer.future);

    await container.read(noticeBoardProvider.future);
    final notifier = container.read(noticeBoardProvider.notifier);

    final tapFuture = notifier.tapNotice('n_001');
    final optimistic = container.read(noticeBoardProvider).value!;
    expect(optimistic.expandedNoticeId, 'n_001');
    expect(optimistic.unreadCount, 1);
    expect(optimistic.notices.first.isRead, isTrue);

    completer.complete(const Success(null));
    await tapFuture;

    final settled = container.read(noticeBoardProvider).value!;
    expect(settled.unreadCount, 1);
    expect(settled.snackbarError, isNull);
  });

  test('rolls back to unread and emits error when markAsRead fails', () async {
    when(() => repo.markAsRead('n_001'))
        .thenAnswer((_) async => const Err(Failure.server()));

    await container.read(noticeBoardProvider.future);
    final notifier = container.read(noticeBoardProvider.notifier);

    await notifier.tapNotice('n_001');

    final rolledBack = container.read(noticeBoardProvider).value!;
    expect(rolledBack.unreadCount, 2);
    expect(rolledBack.notices.first.isRead, isFalse);
    expect(
      rolledBack.snackbarError,
      const NoticeActionError.markSingleRead(noticeId: 'n_001'),
    );
  });

  test('guards against duplicate rapid taps while save is in flight', () async {
    final completer = Completer<Result<void>>();
    when(() => repo.markAsRead('n_001')).thenAnswer((_) => completer.future);

    await container.read(noticeBoardProvider.future);
    final notifier = container.read(noticeBoardProvider.notifier);

    final first = notifier.tapNotice('n_001');
    final second = notifier.tapNotice('n_001');

    completer.complete(const Success(null));
    await Future.wait([first, second]);

    verify(() => repo.markAsRead('n_001')).called(1);
  });

  test(
    'markAllAsRead optimistically marks all and rolls back on failure',
    () async {
      when(() => repo.markAllAsRead())
          .thenAnswer((_) async => const Err(Failure.server()));

      await container.read(noticeBoardProvider.future);
      final notifier = container.read(noticeBoardProvider.notifier);

      await notifier.markAllAsRead();

      final state = container.read(noticeBoardProvider).value!;
      expect(state.unreadCount, 2);
      expect(state.notices[0].isRead, isFalse);
      expect(state.notices[1].isRead, isFalse);
      expect(state.notices[2].isRead, isTrue);
      expect(state.snackbarError, const NoticeActionError.markAllRead());
    },
  );

  test('refresh reloads notices from repository', () async {
    await container.read(noticeBoardProvider.future);
    await container.read(noticeBoardProvider.notifier).refresh();
    verify(() => repo.getNotices(unreadOnly: false)).called(2);
  });
}
