import 'package:notice_101/features/notices/domain/entities/notice_entity.dart';

/// Pure list transformation helpers for [NoticeBoardNotifier].
extension NoticeListX on List<NoticeEntity> {
  List<NoticeEntity> withReadStatus(String id, bool isRead) => [
    for (final n in this)
      if (n.id == id) n.copyWith(isRead: isRead) else n,
  ];

  List<NoticeEntity> allMarkedRead() => [
    for (final n in this) n.isRead ? n : n.copyWith(isRead: true),
  ];

  List<NoticeEntity> allMarkedUnread() => [
    for (final n in this) n.copyWith(isRead: false),
  ];

  List<NoticeEntity> rolledBackFrom(List<NoticeEntity> previous) {
    final previousMap = {for (final n in previous) n.id: n.isRead};
    return [
      for (final n in this) n.copyWith(isRead: previousMap[n.id] ?? n.isRead),
    ];
  }
}
