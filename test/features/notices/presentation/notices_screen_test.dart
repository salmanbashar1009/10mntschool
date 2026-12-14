import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:notice_101/app/app.dart';
import 'package:notice_101/app/providers/app_providers.dart';
import 'package:notice_101/app/providers/notice_di_providers.dart';
import 'package:notice_101/core/constants/app_constants.dart';
import 'package:notice_101/core/errors/failure.dart';
import 'package:notice_101/core/errors/result.dart';
import 'package:notice_101/features/notices/domain/entities/notice_entity.dart';
import 'package:notice_101/features/notices/domain/repositories/notice_repository.dart';
import 'package:notice_101/features/notices/presentation/widgets/notice_skeleton_list.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _MockNoticeRepository extends Mock implements NoticeRepository {}

List<NoticeEntity> _sampleNotices() => const [
  NoticeEntity(
    id: 'n_001',
    category: 'classes',
    titleEn: 'Class rescheduled',
    titleBn: 'ক্লাসের সময় পরিবর্তন',
    bodyEn: 'Math moves to 5 PM.',
    bodyBn: 'গণিত ক্লাস ৫টায় হবে।',
    publishedAt: '09:45:00',
    isRead: false,
  ),
  NoticeEntity(
    id: 'n_002',
    category: 'general',
    titleEn: 'Holiday notice',
    titleBn: 'ছুটির বিজ্ঞপ্তি',
    bodyEn: 'Off on Monday.',
    bodyBn: 'সোমবার বন্ধ।',
    publishedAt: '11:59:59',
    isRead: true,
  ),
];

class _FileAssetLoader extends AssetLoader {
  const _FileAssetLoader();

  @override
  Future<Map<String, dynamic>> load(String path, Locale locale) async {
    final file = File(
      '$path/${locale.languageCode}-${locale.countryCode}.json',
    );
    return jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  }
}

Future<void> _pumpApp(
  WidgetTester tester, {
  required NoticeRepository repo,
  required SharedPreferences prefs,
}) async {
  await tester.pumpWidget(
    EasyLocalization(
      key: UniqueKey(),
      supportedLocales: AppConstants.supportedLocales,
      path: AppConstants.translationsPath,
      assetLoader: const _FileAssetLoader(),
      fallbackLocale: AppConstants.enLocale,
      startLocale: AppConstants.enLocale,
      child: ProviderScope(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          noticeRepositoryProvider.overrideWithValue(repo),
        ],
        child: const Notice101App(),
      ),
    ),
  );
  await tester.pump();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences prefs;
  late _MockNoticeRepository repo;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    repo = _MockNoticeRepository();
  });

  testWidgets(
    'shows skeleton loading during 5-second delay then renders list',
    (tester) async {
      final completer = Completer<Result<List<NoticeEntity>>>();
      when(() => repo.getNotices(unreadOnly: false))
          .thenAnswer((_) => completer.future);

      await _pumpApp(tester, repo: repo, prefs: prefs);
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));

      expect(find.byType(NoticeSkeletonList), findsOneWidget);

      completer.complete(Success(_sampleNotices()));
      await tester.pumpAndSettle();

      expect(find.byType(NoticeSkeletonList), findsNothing);
      expect(find.text('Class rescheduled'), findsOneWidget);
      expect(find.text('New'), findsOneWidget);
    },
  );

  testWidgets('shows empty state when no notices exist', (tester) async {
    when(() => repo.getNotices(unreadOnly: false))
        .thenAnswer((_) async => const Success([]));

    await _pumpApp(tester, repo: repo, prefs: prefs);
    await tester.pumpAndSettle();

    expect(find.text('No notices yet'), findsOneWidget);
    expect(
      find.text('New notices from your school show up here'),
      findsOneWidget,
    );
  });

  testWidgets('shows caught up empty state when Unread filter is empty', (
    tester,
  ) async {
    when(() => repo.getNotices(unreadOnly: false))
        .thenAnswer((_) async => Success([_sampleNotices()[1]]));

    await _pumpApp(tester, repo: repo, prefs: prefs);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Unread'));
    await tester.pumpAndSettle();
    expect(find.text("You're all caught up"), findsOneWidget);
  });

  testWidgets('shows friendly error state and Retry reloads notices', (
    tester,
  ) async {
    var calls = 0;
    when(() => repo.getNotices(unreadOnly: false)).thenAnswer((_) async {
      calls++;
      return calls == 1
          ? const Err(Failure.network())
          : Success(_sampleNotices());
    });

    await _pumpApp(tester, repo: repo, prefs: prefs);
    await tester.pumpAndSettle();

    expect(find.text("Couldn't load notices"), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Class rescheduled'), findsOneWidget);
  });

  testWidgets('tapping notice expands in place and rolls back on save error', (
    tester,
  ) async {
    when(() => repo.getNotices(unreadOnly: false))
        .thenAnswer((_) async => Success(_sampleNotices()));
    when(() => repo.markAsRead('n_001'))
        .thenAnswer((_) async => const Err(Failure.server()));

    await _pumpApp(tester, repo: repo, prefs: prefs);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Class rescheduled'));
    await tester.pumpAndSettle();

    expect(find.text('Math moves to 5 PM.'), findsOneWidget);
    expect(find.text("Couldn't mark as read"), findsOneWidget);
    expect(find.text('RETRY'), findsOneWidget);
    expect(find.text('New'), findsOneWidget);
  });

  testWidgets('switches language between English and Bangla at runtime', (
    tester,
  ) async {
    when(() => repo.getNotices(unreadOnly: false))
        .thenAnswer((_) async => Success(_sampleNotices()));

    await _pumpApp(tester, repo: repo, prefs: prefs);
    await tester.pumpAndSettle();

    expect(find.text('Class rescheduled'), findsOneWidget);

    await tester.tap(find.text('বাংলা'));
    await tester.pumpAndSettle();

    expect(find.text('ক্লাসের সময় পরিবর্তন'), findsOneWidget);
    expect(find.text('নোটিশ বোর্ড'), findsOneWidget);
  });

  testWidgets('swipe toggles read state and supports undo', (tester) async {
    when(() => repo.getNotices(unreadOnly: false))
        .thenAnswer((_) async => Success(_sampleNotices()));
    when(() => repo.markAsRead('n_001'))
        .thenAnswer((_) async => const Success(null));
    when(() => repo.markAsUnread('n_001'))
        .thenAnswer((_) async => const Success(null));

    await _pumpApp(tester, repo: repo, prefs: prefs);
    await tester.pumpAndSettle();

    expect(find.text('New'), findsOneWidget);

    await tester.drag(find.text('Class rescheduled'), const Offset(400, 0));
    await tester.pumpAndSettle();

    expect(find.text('New'), findsNothing);
    expect(find.text('Marked as read'), findsOneWidget);
    expect(find.text('UNDO'), findsOneWidget);

    await tester.tap(find.text('UNDO'));
    await tester.pumpAndSettle();

    expect(find.text('New'), findsOneWidget);
    verify(() => repo.markAsRead('n_001')).called(1);
    verify(() => repo.markAsUnread('n_001')).called(1);
  });
}
