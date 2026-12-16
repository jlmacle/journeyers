import 'dart:collection';

/// The contract allowing to use different session metadata types (CA and GPS).
abstract class SessionMetadata {
  // --------------------------------------------------------------------
  // 1. Immutable Fields (Good practice: if it doesn't change, don't allow setters)
  // --------------------------------------------------------------------

  // Assuming these are set during object construction and shouldn't change.
  String get date; 
  String get dateISO8601;
  String get filePath;
  
  // --------------------------------------------------------------------
  // 2. Mutable Fields (Properties that are allowed to change)
  // --------------------------------------------------------------------

  String get title;
  
  // Keywords are mutable, but we manage the Set internally.
  Set<String> get keywords; 

  // --------------------------------------------------------------------
  // 3. Derived Properties (The calculation layer)
  // --------------------------------------------------------------------
  
  /// This is calculated based on the current title and should not be set directly.
  String get titleLowerCase => title.toLowerCase(); 
  
  // --------------------------------------------------------------------
  // 4. Setters (Must exist for mutable properties)
  // --------------------------------------------------------------------
  
  void setTitle(String value);
  void setKeywords(Set<String> value); // Use a clear method name instead of 'set' syntax
  
  // Note: We removed the setter for titleLowerCase

  // --------------------------------------------------------------------
  // 5. Utility Methods
  // --------------------------------------------------------------------
  Map<String, dynamic> toJson();

  // toString
  @override
  String toString();
}
