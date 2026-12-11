import 'package:freezed_annotation/freezed_annotation.dart';

part 'notice_entity.freezed.dart';

/// Pure-Dart domain entity representing a school notice.
@freezed
abstract class NoticeEntity with _$NoticeEntity {
  const NoticeEntity._();

  const factory NoticeEntity({
    required String id,
    required String category,
    required String titleEn,
    required String titleBn,
    required String bodyEn,
    required String bodyBn,
    required String publishedAt,
    required bool isRead,
    String? attachmentLabel,
    String? attachmentUrl,
  }) = _NoticeEntity;

  String localizedTitle(String languageCode) =>
      languageCode == 'bn' ? titleBn : titleEn;

  String localizedBody(String languageCode) =>
      languageCode == 'bn' ? bodyBn : bodyEn;
}
