import "dart:convert";

import "package:material_ui/material_ui.dart";

import "package:localstorage/localstorage.dart";

import "package:journeyers/utils/generic/dev/utility_classes_import.dart";
import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata.dart";

class SessionMetadataProvider<T extends SessionMetadata> with ChangeNotifier {
  final LocalStorage storage;
  final String storageKey;
  final T Function(Map<String, dynamic> json) fromJson;

  // 1. MAIN METADATA

  // Complete list of metadata
  List<T> _completeMetadataList = [];
  // Filtered/sorted list of metadata
  List<T> _displayedMetadataList = [];  

  // 2. FILTERING-RELATED PROPERTIES

  // Complete set of keywords
  Set<String> _completeKeywordsSet = {};
  // Selected set of keywords
  Set<String> _selectedKeywordsSet = {};
  // Mapping data related to keywords
  Map<String, int> _keywordsOccurences = {};
  Map<String, Set<String>> _pathKwsSetBeforeNextOccurenceUpdate = {};


  // 3. SORTING-RELATED PROPERTIES
  bool? _isSortedAtoZ; // sorting not kept as user preference, last edited first neither (todo)
  bool _isSortedNewestFirst = true; // sorting not kept as user preference, newest first at loading time
  String? _lastSortUsed;
  static const String sortedAtoZ = "SortedAtoZ";
  static const String sortedNewestFirst = "SortedNewestFirst";

  // Getters
  List<T> get completeMetadataList => _completeMetadataList; // used in testing
  List<T> get displayedMetadataList => _displayedMetadataList;
  Set<String> get completeKeywordsSet => _completeKeywordsSet;
  Map<String, int> get keywordsOccurences => _keywordsOccurences;
  Map<String, Set<String>> get pathKwsListBeforeNextUpdate => _pathKwsSetBeforeNextOccurenceUpdate;
  Set<String> get selectedKeywordsSet => _selectedKeywordsSet;
  bool? get isSortedAtoZ => _isSortedAtoZ;
  bool get isSortedNewestFirst => _isSortedNewestFirst;

  // Setters
  set isSortedAtoZ(bool? isSortedAtoZ)
    { _isSortedAtoZ = isSortedAtoZ;}
  set isSortedNewestFirst(bool isSortedNewestFirst)
    { _isSortedNewestFirst = isSortedNewestFirst;}

  // Constructor
  SessionMetadataProvider
  ({
    required this.storage, 
    required this.storageKey, 
    required this.fromJson
  });

  // LOADING/SAVING
  Future<void> loadStoredMetadataListAndBuildKeywordSet() async {
    logProperties("loadStoredMetadataListAndBuildKeywordSet", "in");
    var storedSessionMetadataList = storage.getItem(storageKey);
    if (storedSessionMetadataList != null) {
      final List<dynamic> decoded = jsonDecode(storedSessionMetadataList);
      // complete metadata list building
      _completeMetadataList = decoded.map((item) => fromJson(item)).toList();
      // _displayedMetadataList initialisation
      _displayedMetadataList = _completeMetadataList;
      // complete keyword set building
      await buildKeywordsSet();
      logProperties("loadStoredMetadataListAndBuildKeywordSet", "out");
    }

    notifyListeners();
  }
  // keyword set at start-up
  Future<void> buildKeywordsSet() async
  {
    for(var metadata in _completeMetadataList)
    {
        for (var kw in metadata.keywords)
        {
          _completeKeywordsSet.add(kw);
          //building the occurences
          if (!_keywordsOccurences.containsKey(kw)) {_keywordsOccurences[kw] = 1;}
          else {_keywordsOccurences[kw] = _keywordsOccurences[kw]! + 1;}
        }      
    }
  }

  Future<void> syncCurrentMetadataListStoredMetadataList() async {
    // sorting for newest first
    await _sortCompleteListNewestFirst();
    // storing
    storage.setItem
    (
      storageKey, 
      jsonEncode(_completeMetadataList.map((e)=>e.toJson()).toList())
    );
  }

  // 1. CRUD CURRENT METADATA LIST
  Future<void> addSessionMetadata(T sessionMetadata) async {
    // current metadata list update
    _completeMetadataList.add(sessionMetadata);
    await syncCurrentMetadataListStoredMetadataList();

    // occurences and complete keywords list update for filter chips impact
    Set<String> keywordsCp = sessionMetadata.keywords.toSet();
    await updateKeywordsOccurencesAndCompleteKeywordsSet(previousKwsSet: {}, newKwsSet: keywordsCp);
    // storing kws for updateKeywordsOccurencesAndCompleteKeywordsSet previousKwsList param (if metadata edition)
    _pathKwsSetBeforeNextOccurenceUpdate[sessionMetadata.filePath] = keywordsCp;    

    // filtered/sorted list update
    await updateDisplayedMetadataListFilteringAndApplyLastSort();

    notifyListeners();
  }

  Future<void> addOrUpdateSessionMetadata(T sessionMetadata) async {
    logProperties("addOrUpdateSessionMetadata", "in");
    int index = completeMetadataList.indexWhere((md)=> md.filePath == sessionMetadata.filePath);

    // update
    if (index != -1){
      // current metadata list update
      _completeMetadataList[index] = sessionMetadata;
      await syncCurrentMetadataListStoredMetadataList();

      var previousKwsCp = _pathKwsSetBeforeNextOccurenceUpdate[sessionMetadata.filePath]?.toSet();
      var keywordsCp = sessionMetadata.keywords.toSet();
      // occurences and complete keywords list update for filter chips impact
      await updateKeywordsOccurencesAndCompleteKeywordsSet(previousKwsSet: previousKwsCp ?? {}, newKwsSet: keywordsCp);
      // storing kws for updateKeywordsOccurencesAndCompleteKeywordsSet previousKwsList param (if metadata edition)    
      _pathKwsSetBeforeNextOccurenceUpdate[sessionMetadata.filePath] = keywordsCp;

      // filtered/sorted list update
      await updateDisplayedMetadataListFilteringAndApplyLastSort();

      notifyListeners();   

      logProperties("addOrUpdateSessionMetadata", "out"); 
    }
    // addition
    else {
      await addSessionMetadata(sessionMetadata);
    }  

    logProperties("addOrUpdateSessionMetadata", "out");  
  }

  Future<T> getSpecificSessionMetadata({required String filePath}) async{
    return _completeMetadataList.where((metadata) => metadata.filePath == filePath).toList()[0];
  }

  Future<List<T>> getSpecificSessionsMetadata({required List<String> metadataFilePathsForDeletion}) async{
    return _completeMetadataList.where((metadata) => metadataFilePathsForDeletion.contains(metadata.filePath)).toList();
  }

  Future<void> removeSessionMetadata(T sessionMetadata) async {
    logProperties("removeSessionMetadata", "in");
    // current metadata list update
    completeMetadataList.removeWhere((md)=> md.filePath == sessionMetadata.filePath);
    await syncCurrentMetadataListStoredMetadataList();

    // occurences and complete keywords list update for filter chips impact
    var keywordsCp = sessionMetadata.keywords.toSet();
    await updateKeywordsOccurencesAndCompleteKeywordsSet(previousKwsSet: keywordsCp, newKwsSet: {});
    // pathKwsListBeforeNextOccurenceUpdate[sessionMetadata.filePath]
    _pathKwsSetBeforeNextOccurenceUpdate.remove(sessionMetadata.filePath);

    // data file deletion todo
    await fu.deleteFile(sessionMetadata.filePath);

    // filtered/sorted list update
    await updateDisplayedMetadataListFilteringAndApplyLastSort();

    notifyListeners();
  }

  Future<void> removeSessionMetadataWithFilePath(String filePath) async {
    // logProperties("removeSessionMetadataWithFilePath","in");
    
    var sessionMetadata = await getSpecificSessionMetadata(filePath: filePath);
    await removeSessionMetadata(sessionMetadata);
  }

  Future<void> removeSessionMetadataBulk(List<String> metadataFilePathsForDeletion) async {
    var sessionMetadataList = await getSpecificSessionsMetadata(metadataFilePathsForDeletion: metadataFilePathsForDeletion);
    for (var sessionMetadata in sessionMetadataList){
      await removeSessionMetadata(sessionMetadata);
    }
  }

  // 2. CRUD DASHBOARD FILTERED/SORTED METADATA LIST
  Future<void> updateDisplayedMetadataListFilteringAndApplyLastSort() async {
    // filtering from the complete list of metadata
    var selectedMetadata = _completeMetadataList.where(
                            (metadata) {
                              int hasKws = 1; // for true
                              for(var kw in selectedKeywordsSet)
                                {
                                  int hasThisKw = 1;
                                  if (!metadata.keywords.contains(kw)) hasThisKw = 0;
                                  hasKws = hasKws * hasThisKw;
                                }

                              return hasKws == 1;
                            } )
                            .toList();
    _displayedMetadataList = selectedMetadata;
    print("updateDisplayedMetadataListFilteringAndApplyLastSort: _displayedMetadataList: $_displayedMetadataList");
    
    // applying last sort
    switch (_lastSortUsed) {
      case null:
        // no sort used
        break;
      case sortedAtoZ:
        await _sortFilteredListByTitle(isSortedAtoZ: isSortedAtoZ!);
      case sortedNewestFirst:
        await _sortFilteredListByDate(isSortedNewestFirst: isSortedNewestFirst);
      default:
    }  
  }

  // 3. CRUD KEYWORDS

  Future<void> updateKeywordsOccurencesAndCompleteKeywordsSet({required Set<String> previousKwsSet, required Set<String> newKwsSet}) async{
    // logProperties("updateKeywordsOccurencesAndSets", "in");
    await removeCommonKeywordsWithoutOccurencesImpact(previousKwsSet: previousKwsSet, newKwsSet:newKwsSet);

    await remainingPreviousKwsUpdateOccurenceDataAndSets(previousKwsSet: previousKwsSet);

    await remainingNewKwsUpdateOccurenceDataAndSets(newKwsSet: newKwsSet);


    // Updating the filepaths/keywords mapping

    logProperties("updateKeywordsOccurencesAndCompleteKeywordsSet", "out");
  }

  Future<void> removeCommonKeywordsWithoutOccurencesImpact({required Set<String> previousKwsSet, required Set<String> newKwsSet}) async{
    previousKwsSet.toSet().forEach(
      (kw) 
      {
        if (newKwsSet.contains(kw))
        {
          previousKwsSet.remove(kw);
          newKwsSet.remove(kw);
        }
        
      } 
    );
  }

  Future<void> remainingPreviousKwsUpdateOccurenceDataAndSets({required Set<String> previousKwsSet}) async {
    logProperties("remainingPreviousKwsUpdateOccurenceDataAndSets", "in");
    previousKwsSet.forEach(
      (kw) {
        _keywordsOccurences[kw] = _keywordsOccurences[kw]! - 1;
        if (_keywordsOccurences[kw] == 0){
          // updating set
          _completeKeywordsSet.remove(kw);
          // updating subset
          _selectedKeywordsSet.remove(kw);
          // updating occurences
          _keywordsOccurences.remove(kw);
        }
      }
    );
    logProperties("remainingPreviousKwsUpdateOccurenceDataAndSets", "out");
  }

  Future<void> remainingNewKwsUpdateOccurenceDataAndSets({required Set<String> newKwsSet}) async {
    newKwsSet.forEach(
      (kw){
        if (!_keywordsOccurences.containsKey(kw)){
          // filtering chip to add
          _completeKeywordsSet.add(kw);
          _keywordsOccurences[kw] = 1;
        }
        else{
        _keywordsOccurences[kw] = _keywordsOccurences[kw]! + 1 ;
        }
        
      }
    );
  }

  // 4. CRUD SORTS
  Future<void> updateSortAtoZAndNotifyListeners ({required bool isSortedAtoZ}) async
  {
    // logProperties("updateSortAtoZAndNotifyListeners", "in");
    // sorting
    await _sortFilteredListByTitle(isSortedAtoZ: isSortedAtoZ);
    // updating lastSortUsed
    _lastSortUsed = sortedAtoZ;

    notifyListeners();
  }

  Future<void> updateSortNewestFirstAndNotifyListeners ({required bool isSortedNewestFirst}) async
  {
    // logProperties("updateSortAtoZAndNotifyListeners", "in");
    // sorting
    await _sortFilteredListByDate(isSortedNewestFirst: isSortedNewestFirst);
    // updating lastSortUsed
    _lastSortUsed = sortedNewestFirst;
    notifyListeners();
  }

  // 5. CRUD FILTERING
  Future<void> updateKeywordSelection(String kw) async{
    print("toggleKeywordsSelection: kw: $kw");
    if (selectedKeywordsSet.contains(kw)) 
    {
      print("$kw removed");
      selectedKeywordsSet.remove(kw);
    }
    else {
      print("$kw added");
      selectedKeywordsSet.add(kw);
    }
    print("selectedKeywordsSet: $selectedKeywordsSet");

    // re-applying filtering
    await updateDisplayedMetadataListFilteringAndApplyLastSort();

    // notifyListeners();
  }

  // 5. SORTING AND FILTERING UTILS
  Future<void> _sortFilteredListByTitle ({required bool isSortedAtoZ}) async 
  {
    if (isSortedAtoZ) 
    {
      _displayedMetadataList.sort(
        (sessionItemA, sessionItemB)
        {
          // The goal is to compare the titles, not the sessions 
          var titleA = sessionItemA.titleLowerCase;
          var titleB = sessionItemB.titleLowerCase;      
          return titleA.compareTo(titleB);
        }
      );
    }

    else 
    {
      _displayedMetadataList.sort(
        // (b,a) => a.compareTo(b) to reverse the alphabetical order
        (sessionItemB, sessionItemA)
        {
          // The goal is to compare the titles, not the sessions 
          var titleA = sessionItemA.titleLowerCase;
          var titleB = sessionItemB.titleLowerCase;
          return titleA.compareTo(titleB);
        }
      );
    }

  }

  Future<void> _sortFilteredListByDate ({required bool isSortedNewestFirst}) async 
  {  
    _displayedMetadataList.sort((a, b) 
      {
        try
        {
          
          String dateA = a.dateISO8601;
          String dateB = b.dateISO8601;

          return isSortedNewestFirst ? dateB.compareTo(dateA) : dateA.compareTo(dateB);
        }
        catch(e, s)
        {
          print("_sortFilteredListByDate: exception: $e: $s");      
        }  
        return 0;    
      });

    if (_displayedMetadataList.isNotEmpty) print("Sorted by date:");
    for (var item in _displayedMetadataList)
    {
      print(item.dateISO8601);
    }
  }

  Future<void> _sortCompleteListNewestFirst() async {
    _completeMetadataList.sort((a, b) 
      {
        try
        {          
          String dateA = a.dateISO8601;
          String dateB = b.dateISO8601;

          return dateB.compareTo(dateA);
        }
        catch(e, s)
        {
          print("_sortCompleteListNewestFirst: exception: $e: $s");      
        }  
        return 0;    
      });
  }


  // MISC.
  void logProperties(String label, String inOrOut)
  {
    print("-----> $label");
    print("--- $inOrOut");
    print("_currentMetadataList:");
    for (SessionMetadata item in _completeMetadataList){
      print(item.toString());
    }
    print("_displayedMetadataList:");
    for (SessionMetadata item in _displayedMetadataList){
      print(item.toString());
    }
    print("_currentKeywordsSet: $_completeKeywordsSet");
    print("_selectedKeywordsSet: $_selectedKeywordsSet");
    print("_keywordsOccurences: $_keywordsOccurences");
    print("_pathKwsSetBeforeNextOccurenceUpdate: $_pathKwsSetBeforeNextOccurenceUpdate");
    print("_isSortedAtoZ: $_isSortedAtoZ");
    print("_isSortedNewestFirst: $_isSortedNewestFirst");
    print("_lastSortUsed: $_lastSortUsed");
  }
}