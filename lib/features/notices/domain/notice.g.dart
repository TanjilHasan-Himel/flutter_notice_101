// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Notice _$NoticeFromJson(Map<String, dynamic> json) => _Notice(
  id: json['id'] as String,
  category: $enumDecode(_$NoticeCategoryEnumMap, json['category']),
  titleEn: json['title_en'] as String,
  titleBn: json['title_bn'] as String,
  bodyEn: json['body_en'] as String,
  bodyBn: json['body_bn'] as String,
  publishedAt: json['published_at'] as String,
  isRead: json['is_read'] as bool,
  attachmentUrl: json['attachment_url'] as String?,
  attachmentLabelEn: json['attachment_label_en'] as String?,
  attachmentLabelBn: json['attachment_label_bn'] as String?,
);

Map<String, dynamic> _$NoticeToJson(_Notice instance) => <String, dynamic>{
  'id': instance.id,
  'category': _$NoticeCategoryEnumMap[instance.category]!,
  'title_en': instance.titleEn,
  'title_bn': instance.titleBn,
  'body_en': instance.bodyEn,
  'body_bn': instance.bodyBn,
  'published_at': instance.publishedAt,
  'is_read': instance.isRead,
  'attachment_url': instance.attachmentUrl,
  'attachment_label_en': instance.attachmentLabelEn,
  'attachment_label_bn': instance.attachmentLabelBn,
};

const _$NoticeCategoryEnumMap = {
  NoticeCategory.classes: 'classes',
  NoticeCategory.exams: 'exams',
  NoticeCategory.general: 'general',
};

_NoticesResponse _$NoticesResponseFromJson(Map<String, dynamic> json) =>
    _NoticesResponse(
      serverTime: json['server_time'] as String,
      notices: (json['notices'] as List<dynamic>)
          .map((e) => Notice.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$NoticesResponseToJson(_NoticesResponse instance) =>
    <String, dynamic>{
      'server_time': instance.serverTime,
      'notices': instance.notices,
    };
