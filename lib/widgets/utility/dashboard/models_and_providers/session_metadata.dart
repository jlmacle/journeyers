/// The contract allowing to use different session metadata types (CA and GPS).
abstract class SessionMetadata {
  // getters
  String get title;
  String get titleLowerCase;
  Set<String> get keywords;
  String get date;
  String get dateISO8601;
  String get filePath;
  
  // setters
  set keywords(Set<String> keywords);
  set title(String title);
  
  // other methods
  Map<String, dynamic> toJson();
}