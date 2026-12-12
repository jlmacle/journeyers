// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'session_metadata_ca.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

SessionMetadataCA _$SessionMetadataCAFromJson(Map<String, dynamic> json) =>
    SessionMetadataCA(
      title: json['title'] as String,
      titleLowerCase: json['titleLowerCase'] as String,
      keywords: (json['keywords'] as List<dynamic>)
          .map((e) => e as String)
          .toSet(),
      date: json['date'] as String,
      dateISO8601: json['dateISO8601'] as String,
      linkToExternalNotes: json['linkToExternalNotes'] as String?,
      filePath: json['filePath'] as String,
    );

Map<String, dynamic> _$SessionMetadataCAToJson(SessionMetadataCA instance) =>
    <String, dynamic>{
      'title': instance.title,
      'titleLowerCase': instance.titleLowerCase,
      'keywords': instance.keywords.toList(),
      'date': instance.date,
      'dateISO8601': instance.dateISO8601,
      'linkToExternalNotes': instance.linkToExternalNotes,
      'filePath': instance.filePath,
    };
