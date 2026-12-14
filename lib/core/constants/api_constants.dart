/// API endpoint paths and configurable mock delay constants.
abstract final class ApiConstants {
  static const String baseUrl = 'https://mock.notice101.local';
  static const String noticesPath = '/notices';
  static const String readAllPath = '/notices/read-all';
  static String markReadPath(String id) => '/notices/$id/read';
  static String markUnreadPath(String id) => '/notices/$id/unread';

  /// Default 5-second delay for verifying the skeleton loading state.
  static const Duration defaultLoadDelay = Duration(seconds: 5);

  /// Short delay for save mutations so optimistic UI is clearly observable.
  static const Duration defaultSaveDelay = Duration(milliseconds: 350);
}
