import 'package:notice_101/core/constants/app_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Local persistence for notice read states using SharedPreferences.
class NoticeLocalDatasource {
  const NoticeLocalDatasource(this._prefs);
  final SharedPreferences _prefs;

  Set<String> getReadIds() {
    final list = _prefs.getStringList(AppConstants.readNoticeIdsKey);
    return list?.toSet() ?? <String>{};
  }

  Future<void> addReadId(String id) async {
    final ids = getReadIds()..add(id);
    await _prefs.setStringList(AppConstants.readNoticeIdsKey, ids.toList());
  }

  Future<void> addReadIds(Iterable<String> newIds) async {
    final ids = getReadIds()..addAll(newIds);
    await _prefs.setStringList(AppConstants.readNoticeIdsKey, ids.toList());
  }

  Future<void> removeReadId(String id) async {
    final ids = getReadIds()..remove(id);
    await _prefs.setStringList(AppConstants.readNoticeIdsKey, ids.toList());
  }

  Future<void> clearReadIds() async {
    await _prefs.remove(AppConstants.readNoticeIdsKey);
  }
}
