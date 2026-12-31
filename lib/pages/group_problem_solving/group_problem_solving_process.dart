import "dart:convert";
import "dart:io";
import "dart:typed_data";

import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata.dart";
import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata_gps.dart";
import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata_provider.dart";
import "package:material_ui/material_ui.dart" hide DateUtils;

import "package:file_picker/file_picker.dart";
import "package:intl/intl.dart";
import "package:path/path.dart" as path;
import "package:shared_preferences/shared_preferences.dart";

import "package:journeyers/app_themes.dart";
import "package:journeyers/debug_constants.dart";
import "package:journeyers/l10n/app_localizations.dart";
import "package:journeyers/l10n/localized_dashboard_strings.dart";
import "package:journeyers/l10n/localized_gps_strings.dart";
import "package:journeyers/l10n/localized_testing_strings.dart";
import "package:journeyers/pages/group_problem_solving/group_problem_solving_process_widgets/1_group_problem_solving_problem_to_solve_declaration.dart";
import "package:journeyers/pages/group_problem_solving/group_problem_solving_process_widgets/2_group_problem_solving_group_moods.dart";
import "package:journeyers/pages/group_problem_solving/group_problem_solving_process_widgets/3_group_problem_solving_checklist.dart";
import "package:journeyers/pages/group_problem_solving/group_problem_solving_process_widgets/4_group_problem_solving_keywords_declaration.dart";
import "package:journeyers/pages/group_problem_solving/group_problem_solving_process_widgets/5_group_problem_solving_ideas_list.dart";
import "package:journeyers/pages/group_problem_solving/group_problem_solving_process_widgets/6_group_problem_solving_new_idea.dart";
import "package:journeyers/pages/group_problem_solving/group_problem_solving_process_widgets/_group_problem_solving_externalized_variables.dart";
import "package:journeyers/pages/group_problem_solving/group_problem_solving_process_widgets/dto_gps_form.dart";
import "package:journeyers/utils/generic/accessibility/accessibility_utils.dart";
import "package:journeyers/utils/generic/dashboard/dashboard_utils.dart";
import "package:journeyers/utils/generic/date/date_utils.dart";
import "package:journeyers/utils/generic/testing/test_utils.dart";
import "package:journeyers/utils/generic/dev/utility_classes_import.dart";
import "package:journeyers/utils/generic/text_fields/text_field_utils.dart";
import "package:journeyers/widgets/utility/lists/new_participants_list_or_loading_page.dart";
import "package:journeyers/widgets/utility/process/session_file_name_on_desktop_platforms.dart";
import "package:journeyers/widgets/utility/process/session_file_name_on_mobile_platforms.dart";

/// {@category Group problem-solving}
/// The process for a group problem-solving.
class GPSProcess extends StatefulWidget {
  /// The [SessionMetadataProvider] instance.
  final SessionMetadataProvider<SessionMetadata>? provider;
  
  /// A boolean used to state if an edition is in progress.
  final bool isSessionDataBeingEdited;

  /// The title value at edition time.
  final String titleWhenEdition;

  /// The keywords value at edition time.
  final Set<String> keywordsWhenEdition;

  /// A DTOGPSForm instance used at edition time.
  final DTOGPSForm? dtoGPSFormWhenEdition;

  /// The file name value (without extension) at edition time.
  final String fileNameWithoutExtensionWhenEdition;

  /// The file path at edition time.
  final String filePathWhenEdition;

  /// A callback function called after the end of the process, and used to pass from new session process to dashboard.
  final VoidCallback parentCallbackFunctionToRefreshTheGPSPage;

  const GPSProcess({
    super.key,
    required this.provider,
    this.isSessionDataBeingEdited = false,
    this.titleWhenEdition = "",
    this.keywordsWhenEdition = const {},
    required this.dtoGPSFormWhenEdition,
    this.fileNameWithoutExtensionWhenEdition = "",
    this.filePathWhenEdition = "",
    required this.parentCallbackFunctionToRefreshTheGPSPage,
  });

  @override
  State<GPSProcess> createState() => GPSProcessState();
}

class GPSProcessState extends State<GPSProcess> {
  // ─── PREFERENCES related data and methods ───────────────────────────────────────
  bool _isApplicationFolderPathLoading = true;

  // method used to get the set preferences
  void _getApplicationFolderPath() async {
    var prefs = await SharedPreferences.getInstance();
    await prefs
        .reload(); // necessary to have access to the newly set preference

    // Application folder path called from the Kotlin code
    setState(() {
      _isApplicationFolderPathLoading = false;
    });
  }

  // ─── TITLE related data ───────────────────────────────────────

  // TITLE for the group problem-solving process
  // TextEditingController for entering a new title
  final TextEditingController _titleTec = .new();
  var titleValueAtStart = "";
  List<Map<String, dynamic>> _previousCAMetadata = [];
  var _isTitleTextFieldUnfocused = true;

  // ─── PARTICIPANTS IDENTIFIERS related data ───────────────────────────────────────
  final GlobalKey<GPSGroupMoodsState> _groupMoods1Key = GlobalKey(
    debugLabel: "group-moods-1",
  );
  final GlobalKey<GPSGroupMoodsState> _groupMoods2Key = GlobalKey(
    debugLabel: "group-moods-2",
  );

  // Mode for modifying a participant identifier
  bool _isModificationMode = false;

  // Mode for editing a participant identifier
  bool _isEditMode = false;

  // Mode for deleting a participant identifier
  bool _isDeleteMode = false;

  // The list of participants identifiers for the first column
  final List<String> _identifiersCol1 = [];

  // The list of participants identifiers for the second column
  final List<String> _identifiersCol2 = [];

  // The list of participants identifiers' colors for the first column
  final List<Color> _identifiersColors1 = [];

  // The list of participants identifiers' colors for the second column
  final List<Color> _identifiersColors2 = [];

  // ─── KEYWORDS related data ───────────────────────────────────────
  // List to store the keywords entered by the user
  Set<String> _currentKeywords = {};

  // ─── SOLUTIONS related data ───────────────────────────────────────
  // List to store the ideas entered by the user
  List<String> _currentIdeas = [];

  // ─── FILE SAVING related data ───────────────────────────────────────
  String _fileName = "";
  final String _fileExtension = TextFieldUtils.extensionTXT;

  // Method used to update the file name value
  void _setFileNameValue(String value) {
    _fileName = value;
  }

  // Method used to save data and metadata
  Future<void> _saveGPSDataAndMetadata({required BuildContext context}) async {
    // Accessing the localized data
    LocalizedGPSStrings lgps = .new(context);
    LocalizedDashboardStrings lds = .new(context);
    LocalizedTestingStrings lts = .new(context);

    if (_currentIdeas.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(lgps.ideasListEmptyListSnackbarMessage),
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    String sessionTitle = _titleTec.text.trim().isNotEmpty
        ? _titleTec.text.trim()
        : widget.titleWhenEdition.isNotEmpty
        ? widget.titleWhenEdition
        : lgps.gpsDefaultSavedSessionTitle;

    logd("GPSProcess: _saveGPSDataAndMetadata: sessionTitle", sessionTitle);
    logd("GPSProcess: _saveGPSDataAndMetadata: _currentIdeas", _currentIdeas);

    // Format ideas for the text file
    var now = DateTime.now();
    //.add_jm() to add this hour:minutes format: 5:08 PM
    var formatter = DateFormat("MMMM dd, yyyy").add_jm();
    var formattedDate = formatter.format(now);
    if (isInTestEnvironment)
    {
      formattedDate = lts.datesForTestingList[dateForTestingIndex];
      // index increased for next date
      dateForTestingIndex++;
      // resetting for the integration test with 20 entries
      if (dateForTestingIndex == 5) dateForTestingIndex = 0;
    }

    String fileContent = "Group Problem Solving Ideas\n";
    fileContent += "$sessionTitle\n";
    fileContent += "Date: $formattedDate\n";
    fileContent += "----------------------------\n";
    for (var i = 0; i < _currentIdeas.length; i++) {
      fileContent += "${i + 1}. ${_currentIdeas[i]}\n";
    }

    Uint8List dataBytes = Uint8List.fromList(utf8.encode(fileContent));
    String? filePath;

    try {
      // Platform-specific file saving
      if (Platform.isAndroid) {
        // Outside of testing: using SAF to save the file
        if (!isInTestEnvironment) {
          filePath = await fu.saveFileOnAndroid(
            _fileName,
            _fileExtension,
            dataBytes,
          );
          // Updating the file names list: saveFileOnAndroid
          await du.getStoredFileNamesOnMobile();
          logd(
            "currentListOfStoredFileNames (after retrieval)",
            du.currentListOfStoredFileNames,
          );
        } else {
          // otherwise: using tmp files for testing
          var applicationFolderPath = await rtdu.getApplicationFolderPath();
          filePath = path.join(
            applicationFolderPath!,
            "${_fileName}.${_fileExtension}",
          );
          await fu.saveFileUsingWriteAsBytes(
            filePathWithExtension: filePath,
            dataBytes: dataBytes,
          );
        }

        logd(
          "currentListOfStoredFileNames (after retrieval)",
          du.currentListOfStoredFileNames,
        );
      } else if (Platform.isIOS) {
        // Outside of testing
        if (!isInTestEnvironment) {
          filePath = await fu.saveFileOniOS(
            _fileName,
            _fileExtension,
            dataBytes,
          );
          // Updating the file names list: saveFileOniOS
          await du.getStoredFileNamesOnMobile();

          logd(
            "currentListOfStoredFileNames (after retrieval)",
            du.currentListOfStoredFileNames,
          );
        } else {
          // otherwise: using tmp files for testing
          var applicationFolderPath = await rtdu.getApplicationFolderPath();
          filePath = path.join(
            applicationFolderPath!,
            "${_fileName}.${_fileExtension}",
          );
          await fu.saveFileUsingWriteAsBytes(
            filePathWithExtension: filePath,
            dataBytes: dataBytes,
          );
        }
      }
      // Desktop implementation using FilePicker
      else {
        filePath = await FilePicker.saveFile(
          dialogTitle: "Please enter a file name.",
          fileName: "${_fileName}.${_fileExtension}",
          bytes: dataBytes,
          type: FileType.custom,
          allowedExtensions: ["txt"],
        );
      }

      // Removing the previous metadata from the stored metadata
      await du.deleteSpecificSessionMetadata(
        typeOfDashboardContext: DashboardUtils.gpsContext,
        filePathRelatedToDataToDelete: widget.filePathWhenEdition,
      );

      // Save Metadata to Dashboard if file was saved successfully
      if (filePath != null) {
        // // Date
        // var now = DateTime.now();
        // //.add_jm() to add this hour:minutes format: 5:08 PM
        // var formatter = DateFormat("MMMM dd, yyyy").add_jm();
        // var formattedDate = formatter.format(now);
        // await du.saveDashboardMetadata(
        //   context: context,
        //   typeOfDashboardContext: DashboardUtils.gpsContext,
        //   title: sessionTitle,
        //   keywords: _currentKeywords.toList(),
        //   formattedDate: formattedDate,
        //   filePath: filePath,
        // );

        var sessionMetadata = SessionMetadataGPS
    (
      title: sessionTitle, 
      titleLowerCase: sessionTitle.toLowerCase(), 
      keywords: _currentKeywords, 
      // sanitizeDate to fix non-space characters issues
      date: DateUtils.sanitizeDate(formattedDate), 
      dateISO8601: DateUtils.toIso8601(DateUtils.sanitizeDate(formattedDate)), 
      filePath: filePath      
    );

    // 2. Previous file removal if edition
    if (widget.isSessionDataBeingEdited){
      widget.provider!.removeSessionMetadataWithFilePath(filePath);  
    }

    // 3. Adding the metadata and storage
    await widget.provider!.addOrUpdateSessionMetadata(sessionMetadata);

        await rtdu.saveWasSessionDataSaved(
          wasDataSaved: true,
          context: DashboardUtils.gpsContext,
        );

        widget.parentCallbackFunctionToRefreshTheGPSPage();

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(lds.snackbarMessageSessionSavedSuccessfully),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      pu.printd("Save Error: $e");
    }
  }

  // Method used to load the context analyses metadata
  Future<void> _loadAllCAMetadata() async {
    final allCAMetadata = await du.retrieveAllDashboardMetadata(
      typeOfDashboardContext: DashboardUtils.caContext,
    );
    setState(() {
      _previousCAMetadata = List<Map<String, dynamic>>.from(allCAMetadata);
    });
  }

  // Method used to import a context analysis metadata
  void _handleCAMetadataSelection(Map<String, dynamic> session) {
    setState(() {
      _titleTec.text = "${session[DashboardUtils.keyTitle]}";

      if (session["keywords"] != null) {
        _currentKeywords = Set<String>.from(
          session[DashboardUtils.keyKeywords],
        );
      } else {
        _currentKeywords = {};
      }
    });
  }

  // Method used to add an idea to the list of ideas
  void _ideaAddToList(String value) {
    _currentIdeas.add(value);
    setState(() {});
  }

  @override
  void didUpdateWidget(covariant GPSProcess oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widgetSequenceDebug) pu.printdLine();
    if (widgetSequenceDebug) pu.printd("GPSProcess: didUpdateWidget");

    if (widget.dtoGPSFormWhenEdition != null)
      _currentIdeas = widget.dtoGPSFormWhenEdition!.ideas;
  }

  @override
  void initState() {
    super.initState();

    if (widgetSequenceDebug) pu.printdLine();
    if (widgetSequenceDebug) pu.printd("GPSProcess");

    _loadAllCAMetadata();
    _getApplicationFolderPath();
    titleValueAtStart = widget.titleWhenEdition;

    if (widget.isSessionDataBeingEdited && widget.dtoGPSFormWhenEdition != null)
      _currentIdeas = widget.dtoGPSFormWhenEdition!.ideas;
  }

  @override
  void dispose() {
    _titleTec.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Localized strings
    LocalizedGPSStrings lgps = LocalizedGPSStrings(context);

    final Size size = MediaQuery.sizeOf(context);
    final double screenWidthInInches = size.width / 160;

    return Column(
      children: [
        // 1. TOP: The problem to be solved (Full Width)
        _isTitleTextFieldUnfocused
            ? GPSProblemToSolveDeclaration(
                key: const Key(
                  "gps-process-gpsproblemtosolvedeclaration-widget",
                ),
                titleWhenEdition: titleValueAtStart,
                onTitleModified: () {
                  titleValueAtStart = _titleTec.text.trim();
                },
                sessionTitleTec: _titleTec,
                caPreviousSessions: _previousCAMetadata,
                onSessionSelected: _handleCAMetadataSelection,
                onTitleTapped: () => setState(() {
                  _isTitleTextFieldUnfocused = false;
                }),
                onTextFieldLosingFocus: () => setState(() {
                  _isTitleTextFieldUnfocused = true;
                }),
              )
            :
              // Title editing mode: all other widgets removed, except for GPSProblemToSolveDeclaration
              Expanded(
                child: GPSProblemToSolveDeclaration(
                  key: const Key(
                    "gps-process-gpsproblemtosolvedeclaration-widget",
                  ),
                  titleWhenEdition: widget.titleWhenEdition,
                  onTitleModified: () {
                    titleValueAtStart = _titleTec.text.trim();
                  },
                  sessionTitleTec: _titleTec,
                  isEditMode: true,
                  caPreviousSessions: _previousCAMetadata,
                  onSessionSelected: _handleCAMetadataSelection,
                  onTitleTapped: () => setState(() {
                    _isTitleTextFieldUnfocused = false;
                  }),
                  onTextFieldLosingFocus: () => setState(() {
                    _isTitleTextFieldUnfocused = true;
                  }),
                ),
              ),

        // 2. CENTER: The row with identifiers and scrollable content
        if (_isTitleTextFieldUnfocused) ...[
          const Divider(),

          Expanded(
            child: Row(
              children: [
                // LEFT COLUMN: Add/"Clear One" buttons, identifiers widgets
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      _buildHeaderButton(
                        tooltipMessage:
                            AppLocalizations.of(
                              context,
                            )?.gps_process_add_participants_tooltip ??
                            "Issue with the l10n for the 'Please click to add participants to the problem-solving session' tooltip",
                        text: addEmoji,
                        color: Colors.white,
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => NewParticipantsListOrLoadingPage(
                              onParticipantsLoadedCallbackFunction:
                                  (participants) {
                                    // Re-setting previous data
                                    _identifiersCol1.clear();
                                    _identifiersColors1.clear();
                                    _identifiersCol2.clear();
                                    _identifiersColors2.clear();

                                    setState(() {
                                      for (
                                        var index = 0;
                                        index < participants.length;
                                        index++
                                      ) {
                                        if (index % 2 == 0) {
                                          _identifiersCol1.add(
                                            participants[index],
                                          );
                                          _identifiersColors1.add(
                                            greenShade900,
                                          );
                                        } else {
                                          _identifiersCol2.add(
                                            participants[index],
                                          );
                                          _identifiersColors2.add(
                                            greenShade900,
                                          );
                                        }
                                      }
                                    });
                                  },
                            ),
                          ),
                        ),
                        screenWidthInInches: screenWidthInInches,
                      ),

                      if (_isModificationMode)
                        if (_isTitleTextFieldUnfocused) ...[
                          _buildHeaderButton(
                            tooltipMessage: _isEditMode
                                ? lgps.participantIdentifiersSingleDeletionTooltipLabel
                                : lgps.participantIdentifiersEditTooltipLabel,
                            text: lgps.participantIdentifiersEditLabel,
                            semanticsLabel: removeNewLines(lgps.participantIdentifiersEditLabel),
                            color: _isEditMode
                                ? Colors.green.shade900
                                : const Color(
                                    0xFFE65100,
                                  ), // : const Color(0xFFB71C1C),
                            onPressed: () {
                              setState(() {
                                _isDeleteMode = !_isDeleteMode;
                                _isEditMode = !_isEditMode;
                              });
                            },
                            screenWidthInInches: screenWidthInInches,
                          ),
                        ] else
                          const SizedBox(height: 0, width: 0),
                      // GPSGroupMoods widget (column 1)
                      Expanded(
                        child: GPSGroupMoods(
                          key: _groupMoods1Key,
                          groupMoodsKey1: _groupMoods1Key,
                          groupMoodsKey2: _groupMoods2Key,
                          columnNumber: 1,
                          identifiersCol1: _identifiersCol1,
                          identifiersCol2: _identifiersCol2,
                          identifiersColors1: _identifiersColors1,
                          identifiersColors2: _identifiersColors2,
                          isEditMode: _isEditMode,
                          isDeleteMode: _isDeleteMode,
                          gpsProcessCallbackFunctionToRefreshThePage: () async {
                            setState(() {});
                          },
                        ),
                      ),
                    ],
                  ),
                ),

                // CENTER CONTENT (Checklist, keywords, list of ideas)
                Expanded(
                  flex: 2,
                  child: CustomScrollView(
                    key: const Key("gps-process-scrollview"),
                    slivers: [
                      const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.only(top: 10, bottom: 10),
                          child: GPSChecklist(),
                        ),
                      ),
                      const SliverToBoxAdapter(child: Divider()),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.only(top: 0, bottom: 0),
                          child: GPSKeywordsDeclaration(
                            key: const Key(
                              "gps-process-gpskeywordsdeclaration-widget",
                            ),
                            keywordsWhenEdition: widget.keywordsWhenEdition,
                            currentKeywords: _currentKeywords,
                            onKeywordsUpdatedCallbackFunction: (newKeywords) {
                              setState(() {
                                _currentKeywords.clear();
                                _currentKeywords.addAll(newKeywords);
                              });
                            },
                          ),
                        ),
                      ),
                      const SliverToBoxAdapter(child: Divider()),
                      // Ideas List component
                      SliverToBoxAdapter(
                        child: GPSIdeasList(ideas: _currentIdeas),
                      ),
                    ],
                  ),
                ),

                // RIGHT COLUMN: "Edit"/"Done"/"Clear All" buttons, identifiers widgets
                Expanded(
                  child: Column(
                    children: [
                      _buildHeaderButton(
                        tooltipMessage: _isModificationMode
                            ? AppLocalizations.of(
                                    context,
                                  )?.gps_process_edit_group_end_tooltip ??
                                  "Issue with the l10n for the 'Please click to stop editing the participants identifiers' tooltip"
                            : AppLocalizations.of(
                                    context,
                                  )?.gps_process_edit_group_start_tooltip ??
                                  "Issue with the l10n for the 'Please click to edit the participants identifiers' tooltip",
                        text: _isModificationMode
                            ? AppLocalizations.of(context)?.l10n_done ??
                                  "Issue with the l10n for 'Done'"
                            : editEmoji,
                        color: _isModificationMode
                            ? greenShade900
                            : Colors.white,
                        onPressed: _isModificationMode
                            ? () => setState(() {
                                _isEditMode = false;
                                _isDeleteMode = false;
                                _isModificationMode = !_isModificationMode;
                              })
                            : () => setState(() {
                                _isEditMode = true;
                                _isModificationMode = !_isModificationMode;
                              }),
                        screenWidthInInches: screenWidthInInches,
                      ),

                      if (_isModificationMode)
                        _buildHeaderButton(
                          tooltipMessage: _isDeleteMode
                              ? lgps.participantIdentifiersEditTooltipLabel
                              : lgps.participantIdentifiersSingleDeletionTooltipLabel,
                          text: lgps.participantIdentifiersSingleDeletionLabel,
                          // color:  const Color(0xFFB71C1C),
                          color: _isDeleteMode
                              ? Colors.green.shade900
                              : const Color(
                                  0xFFE65100,
                                ), // : const Color(0xFFB71C1C),
                          onPressed: () {
                            setState(() {
                              _isDeleteMode = !_isDeleteMode;
                              _isEditMode = !_isEditMode;
                            });
                          },
                          screenWidthInInches: screenWidthInInches,
                        ),
                      // GPSGroupMoods widget (column 2)
                      Expanded(
                        child: GPSGroupMoods(
                          key: _groupMoods2Key,
                          groupMoodsKey1: _groupMoods1Key,
                          groupMoodsKey2: _groupMoods2Key,
                          columnNumber: 2,
                          identifiersCol1: _identifiersCol1,
                          identifiersCol2: _identifiersCol2,
                          identifiersColors1: _identifiersColors1,
                          identifiersColors2: _identifiersColors2,
                          isEditMode: _isEditMode,
                          isDeleteMode: _isDeleteMode,
                          gpsProcessCallbackFunctionToRefreshThePage: () async {
                            setState(() {});
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ] else
          const SizedBox(height: 0, width: 0),

        // 3. BOTTOM: Full Width Idea Input Field and Data Saving
        if (_isTitleTextFieldUnfocused) ...[
          const Divider(height: 1),
          GPSNewIdea(newIdeaOnAddedCallbackFunction: _ideaAddToList),

          //********** Data saving ************//
          Center(
            child:
                // Button to start the data saving process
                _isApplicationFolderPathLoading
                ? const Center(
                    child: RepaintBoundary(child: CircularProgressIndicator()),
                  )
                : (Platform.isAndroid ||
                      Platform.isIOS) // Unified logic for mobile
                // Defining file name and saving file for mobile platforms
                ? SessionFileNameOnMobilePlatforms(
                    key: const Key(
                      "gps-process-sessionfilenameonmobileplatforms-widget",
                    ),
                    // to finish
                    // provider: widget.provider,
                    isBlacklistingToBeOverridenTemporarily:
                        widget.isSessionDataBeingEdited,
                    isExistentFileNamePreLoaded:
                        widget.isSessionDataBeingEdited,
                    fileExtension: _fileExtension,
                    fileNameWithoutExtensionWhenEdition:
                        widget.fileNameWithoutExtensionWhenEdition,
                    onFileNameSubmittedProcessCallbackFunction: (value) =>
                        _setFileNameValue(value.trim()),
                    // todo edition bool to add
                    parentCallbackFunctionToSaveDataAndMetadata: (_) async {
                      await _saveGPSDataAndMetadata(context: context);
                    },
                    versatileParameter: widget.filePathWhenEdition,
                    textFieldContext: DashboardUtils.gpsContext,
                  )
                // Saving file for desktop platforms
                : SessionFileNameOnDesktopPlatforms(
                    savebuttonText: "Click to save your data in TXT format",
                    // todo edition bool to add
                    parentCallbackFunctionToSaveDataAndMetadata: (_) async {
                      await _saveGPSDataAndMetadata(context: context);
                    },
                  ),
          ),
        ] else
          const SizedBox(height: 0, width: 0),
      ],
    );
  }

  // Method used to build the header buttons
  Widget _buildHeaderButton({
    required String text,
    String? semanticsLabel = "",
    String? tooltipMessage,
    required Color color,
    required VoidCallback onPressed,
    required double screenWidthInInches,
  }) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: appBarWhite,
          padding: (screenWidthInInches < 2.7)
              ? EdgeInsets.zero
              : const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        ),
        onPressed: onPressed,
        child: Tooltip(
          message: tooltipMessage,
          child: Center(
            child: Text(
              text,
              semanticsLabel: semanticsLabel,
              style: const TextStyle(fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
