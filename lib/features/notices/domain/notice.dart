import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'notice.freezed.dart';
part 'notice.g.dart';

enum NoticeCategory {
  @JsonValue('classes')
  classes,
  @JsonValue('exams')
  exams,
  @JsonValue('general')
  general,
}

@freezed
abstract class Notice with _$Notice {
  const Notice._();

  const factory Notice({
    required String id,
    required NoticeCategory category,
    required String titleEn,
    required String titleBn,
    required String bodyEn,
    required String bodyBn,
    required String publishedAt,
    required bool isRead,
    String? attachmentUrl,
    String? attachmentLabelEn,
    String? attachmentLabelBn,
  }) = _Notice;

  factory Notice.fromJson(Map<String, dynamic> json) => _$NoticeFromJson(json);

  String localizedTitle(Locale locale) =>
      locale.languageCode == 'bn' ? titleBn : titleEn;

  String localizedBody(Locale locale) =>
      locale.languageCode == 'bn' ? bodyBn : bodyEn;

  String? localizedAttachmentLabel(Locale locale) {
    if (attachmentUrl == null || attachmentUrl!.isEmpty) return null;
    if (locale.languageCode == 'bn') {
      return attachmentLabelBn ?? attachmentLabelEn ?? attachmentUrl;
    }
    return attachmentLabelEn ?? attachmentLabelBn ?? attachmentUrl;
  }

  bool get hasAttachment => attachmentUrl != null && attachmentUrl!.isNotEmpty;
}

@freezed
abstract class NoticesResponse with _$NoticesResponse {
  const factory NoticesResponse({
    required String serverTime,
    required List<Notice> notices,
  }) = _NoticesResponse;

  factory NoticesResponse.fromJson(Map<String, dynamic> json) =>
      _$NoticesResponseFromJson(json);
}
