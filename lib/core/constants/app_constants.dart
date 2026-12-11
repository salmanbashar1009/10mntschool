import 'dart:ui';

/// Application-wide constants for storage keys, assets, and supported locales.
abstract final class AppConstants {
  static const String noticesAssetPath = 'assets/data/notices.json';
  static const String translationsPath = 'assets/translations';

  static const String readNoticeIdsKey = 'notice_101_read_ids';
  static const String unreadOverrideIdsKey = 'notice_101_unread_override_ids';
  static const String themeModeKey = 'notice_101_theme_mode';

  static const Locale enLocale = Locale('en', 'US');
  static const Locale bnLocale = Locale('bn', 'BD');
  static const List<Locale> supportedLocales = [enLocale, bnLocale];
}
