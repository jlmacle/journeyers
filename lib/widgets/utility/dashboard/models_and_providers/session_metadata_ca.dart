import "package:json_annotation/json_annotation.dart";

import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata.dart";

part "session_metadata_ca.g.dart";

@JsonSerializable()
class SessionMetadataCA implements SessionMetadata
{
  // Stored metadata
  String title;
  String titleLowerCase;
  Set<String> keywords;
  final String date;
  final String dateISO8601;
  final String? linkToExternalNotes;
  final String filePath;

  SessionMetadataCA({
    required this.title, 
    required this.titleLowerCase, 
    required this.keywords, 
    required this.date, 
    required this.dateISO8601, 
    required this.linkToExternalNotes, 
    required this.filePath
  });
 
  // fromJson/toJson generation
  factory SessionMetadataCA.fromJson(Map<String, dynamic> json) => _$SessionMetadataCAFromJson(json);
  Map<String, dynamic> toJson() => _$SessionMetadataCAToJson(this);

  // setters
  @override
  void setKeywords(Set<String> value){
    keywords = value;
  }
  @override
  void setTitle(String value){
    title = value;
    titleLowerCase = value.toLowerCase();
  }

  // toString
  @override
  String toString(){
    return
    "\n"
    "toString\n"
    "title: $title\n"
    "titleLowerCase: $titleLowerCase\n"
    "keywords: $keywords\n"
    "date: $date\n"
    "linkToExternalNotes: $linkToExternalNotes\n"
    "filePath: $filePath"
    ;
  }
}