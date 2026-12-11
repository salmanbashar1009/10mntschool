import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:notice_101/app/app.dart';
import 'package:notice_101/app/providers/app_providers.dart';
import 'package:notice_101/core/constants/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('end-to-end notice board flow with persistence', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await EasyLocalization.ensureInitialized();
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      EasyLocalization(
        supportedLocales: AppConstants.supportedLocales,
        path: AppConstants.translationsPath,
        fallbackLocale: AppConstants.enLocale,
        startLocale: AppConstants.enLocale,
        child: ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(prefs),
            loadDelayProvider.overrideWithValue(
              const Duration(milliseconds: 50),
            ),
            saveDelayProvider.overrideWithValue(
              const Duration(milliseconds: 20),
            ),
          ],
          child: const Notice101App(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // 12 notices loaded, 6 unread initially
    expect(find.text('Class rescheduled'), findsOneWidget);
    expect(find.text('6'), findsOneWidget);

    // Tap unread notice to expand in place and mark read
    await tester.tap(find.text('Class rescheduled'));
    await tester.pumpAndSettle();

    expect(
      find.text("Tomorrow's Math class moves from 4 PM to 5 PM."),
      findsOneWidget,
    );
    expect(find.text('5'), findsOneWidget);

    // Filter to Unread
    await tester.tap(find.text('Unread (5)'));
    await tester.pumpAndSettle();
    expect(find.text('Class rescheduled'), findsNothing);
  });
}
