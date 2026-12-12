import "package:json_annotation/json_annotation.dart";

import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata.dart";

part "session_metadata_gps.g.dart";

@JsonSerializable()
class SessionMetadataGPS implements SessionMetadata
{
  // Stored metadata
  final String title;
  final String titleLowerCase;
  final Set<String> keywords;
  final String date;
  final String dateISO8601;
  final String filePath;

  SessionMetadataGPS({
    required this.title, 
    required this.titleLowerCase, 
    required this.keywords, 
    required this.date, 
    required this.dateISO8601, 
    required this.filePath
  });
 
  // fromJson/toJson generation
  factory SessionMetadataGPS.fromJson(Map<String, dynamic> json) => _$SessionMetadataGPSFromJson(json);
  Map<String, dynamic> toJson() => _$SessionMetadataGPSToJson(this);

  // setters
  @override
  set keywords(Set<String> keywords){
    this.keywords = keywords;
  }
  @override
  set title(String title){
    this.title = title;
  }

}