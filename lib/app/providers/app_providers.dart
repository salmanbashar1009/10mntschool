import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:notice_101/core/constants/api_constants.dart';
import 'package:notice_101/core/constants/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Must be overridden in ProviderScope at app startup.
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('sharedPreferencesProvider must be overridden');
});

/// Configurable mock GET delay (defaults to 5s per assessment brief).
final loadDelayProvider = Provider<Duration>(
  (ref) => ApiConstants.defaultLoadDelay,
);

/// Configurable mock POST delay.
final saveDelayProvider = Provider<Duration>(
  (ref) => ApiConstants.defaultSaveDelay,
);

/// Persisted light/dark theme mode controller.
final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final saved = prefs.getString(AppConstants.themeModeKey);
    return switch (saved) {
      'dark' => ThemeMode.dark,
      'light' => ThemeMode.light,
      _ => ThemeMode.system,
    };
  }

  Future<void> toggle(Brightness currentBrightness) async {
    final next = currentBrightness == Brightness.dark
        ? ThemeMode.light
        : ThemeMode.dark;
    state = next;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(
      AppConstants.themeModeKey,
      next == ThemeMode.dark ? 'dark' : 'light',
    );
  }
}
