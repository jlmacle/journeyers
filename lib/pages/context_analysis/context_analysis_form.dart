import "dart:io";

import "package:flutter/foundation.dart";
import "package:flutter/services.dart";
import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata.dart";
import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata_provider.dart";
import "package:material_ui/material_ui.dart";

import "package:gap/gap.dart";
import "package:shared_preferences/shared_preferences.dart";

import "package:journeyers/app_themes.dart";
import "package:journeyers/debug_constants.dart";
import "package:journeyers/l10n/app_localizations.dart";
import "package:journeyers/l10n/localized_ca_other_strings.dart";
import "package:journeyers/pages/context_analysis/context_analysis_process_widgets/1_context_analysis_title_declaration.dart";
import "package:journeyers/pages/context_analysis/context_analysis_process_widgets/2_context_analysis_keywords_declaration.dart";
import "package:journeyers/pages/context_analysis/context_analysis_process_widgets/3_context_analysis_questions.dart";
import "package:journeyers/pages/context_analysis/context_analysis_process_widgets/4_context_analysis_external_link.dart";
import "package:journeyers/pages/context_analysis/context_analysis_process_widgets/dto_ca_form.dart";
import "package:journeyers/utils/generic/dashboard/dashboard_utils.dart";
import "package:journeyers/utils/generic/dev/utility_classes_import.dart";
import "package:journeyers/utils/generic/testing/test_utils.dart";
import "package:journeyers/utils/generic/text_fields/text_field_utils.dart";
import "package:journeyers/utils/project_specific/global_keys/global_keys.dart";
import "package:journeyers/widgets/custom/text/custom_heading.dart";
import "package:journeyers/widgets/utility/process/session_file_name_on_desktop_platforms.dart";
import "package:journeyers/widgets/utility/process/session_file_name_on_mobile_platforms.dart";

/// {@category Context analysis}
/// The process for the context analyses.

// Scrolling down the questions while tab navigating is an issue if the bottom bar items are not excluded from focus.
// When an expansion tile is expanded, the bottom bar items are excluded from focus.
// If the user reaches the "save data" button, the bottom bar items are restored as accessible to focus.
// If the user tab navigates from the "save data" button toward the analysis title with a "shift+tab", the bottom bar items are excluded again from focus.
class CAForm extends StatefulWidget {
  /// The [SessionMetadataProvider] instance for the dashboard.
  final SessionMetadataProvider<SessionMetadata>? provider;
  
  /// A boolean used to state if an edition is in progress.
  final bool isSessionDataBeingEdited;

  /// The title value at edition time.
  final String titleWhenEdition;

  /// The keywords value at edition time.
  final Set<String> keywordsWhenEdition;

  /// A DTOCAForm instance used at edition time.
  final DTOCAForm? dtoCAFormWhenEdition;

  /// Value for the link to the external notes at edition time.
  final String? linkToExternalNotesWhenEdition;

  /// The file name value (without extension) at edition time.
  final String fileNameWithoutExtensionWhenEdition;

  /// The file path at edition time.
  final String filePathWhenEdition;

  /// A callback function called to refresh the context analysis page after the process.
  final VoidCallback caPageCallbackFunctionToRefreshThePage;

  /// An "expansion tile folded/unfolded"-related callback function for the parent widget, to enhance the tab navigation.
  final ValueChanged<bool>
  caPageCallbackFunctionToSetFocusabilityOfBottomBarItems;

  const CAForm({
    super.key,
    required this.provider,
    this.isSessionDataBeingEdited = false,
    this.titleWhenEdition = "",
    this.keywordsWhenEdition = const {},
    this.dtoCAFormWhenEdition,
    this.linkToExternalNotesWhenEdition = "",
    this.fileNameWithoutExtensionWhenEdition = "",
    this.filePathWhenEdition = "",
    required this.caPageCallbackFunctionToRefreshThePage,
    required this.caPageCallbackFunctionToSetFocusabilityOfBottomBarItems,
  });

  @override
  State<CAForm> createState() => CAFormState();
}

class CAFormState extends State<CAForm> {
  // ─── DTO related data ───────────────────────────────────────
  // The DTO for the CA form
  DTOCAForm? _dtoCAForm;
  // Boolean to wait on the data loading
  bool _dtoAssetLoading = true;

  // Method used to load the DTO's data using a json file
  Future<void> _loadDTO({required String dtoAssetPathToJson}) async {
    // Loading from DTO
    if (dtoAssetPathToJson == "") {
      // widget.dtoWhenEdition is nullable
      _dtoCAForm = widget.dtoCAFormWhenEdition ?? DTOCAForm();
      // To switch from circular indicator to process widgets
      setState(() {
        _dtoAssetLoading = false;
      });
    }
    // Loading from Json
    else {
      // Getting a data map from a Json file (Todo: to keep or to clean)
      final jsonMap = await DTOCAForm.jsonDataMapFromAsset(dtoAssetPathToJson);
      setState(() {
        // Loading the DTO data from the data map
        _dtoCAForm = DTOCAForm.fromJson(jsonMap);
        // To switch from circular indicator to process widgets
        _dtoAssetLoading = false;
      });
    }
  }

  // ─── TEXT FIELD related data, methods and text editing controllers ───────────────────────────────────────
  // Used in CAForm.
  // SESSION TITLE
  String analysisTitle = "";
  void _analysisTitleUpdate(String titleValue) {
    analysisTitle = titleValue;
    logd("CAProcess: _analysisTitleUpdate: analysisTitle", analysisTitle);
  }

  // KEYWORDS
  // Used in CAForm.
  Set<String> analysisKeywords = {};
  void _analysisKeywordsUpdate(Set<String> kws) {
    analysisKeywords = kws;
    logd(
      "CAProcess: _analysisKeywordsUpdate: analysisKeywords",
      analysisKeywords,
    );
  }

  // LINK TO EXTERNAL NOTES
  String analysisLinkToExternalNotes = "";
  void _analysisLinkToExternalNotesUpdate(String linkToExternalNotesValue) {
    // removing potential " from copying file paths
    analysisLinkToExternalNotes = linkToExternalNotesValue.replaceAll('"', "");
    logm("CAProcess: _analysisLinkToExternalNotesUpdate: analysisLinkToExternalNotes", analysisLinkToExternalNotes);
  }


  // FILE NAME
  // Used in CAForm.
  String analysisFileName = "";
  final String _fileExtension = TextFieldUtils.extensionCSV;

  void _analysisFileNameUpdate(String value) {
    analysisFileName = value;
    logd(
      "CAProcess: _analysisFileNameUpdate: analysisFileName",
      analysisFileName,
    );
  }

  // Method used to print the form data to CSV
  Future<void> _saveDataAndMetadata(bool isSessionDataBeingEdited) async {
    await formKeyCA.currentState?.saveDataAndMetadata(isSessionDataBeingEdited);
  }

  // ─── FOCUS NODE related data and methods ───────────────────────────────────────
  // Focus nodes and data related to reaching nodes
  final FocusNode _saveDataButtonFocusNode = .new();
  bool _movingThroughButton = false;

  @override
  void dispose() {
    _saveDataButtonFocusNode.dispose();
    super.dispose();
  }

  // ─── PREFERENCES related data and methods ───────────────────────────────────────
  bool _isApplicationFolderPathLoading = true;

  // method used to get the set preferences
  void _getApplicationFolderPath() async {
    var prefs = await SharedPreferences.getInstance();
    await prefs
        .reload(); // necessary to have access to the newly set preference

    // Updating _isApplicationFolderPathLoading and re-build
    setState(() {
      _isApplicationFolderPathLoading = false;
    });
  }

  // ─── SCROLLCONTROLLER related data ───────────────────────────────────────
  final ScrollController _scrollController = ScrollController();
  double _scrollbarThickness = 0;

  @override
  void didUpdateWidget(covariant CAForm oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widgetSequenceDebug) pu.printdLine();
    if (widgetSequenceDebug) pu.printd("CAProcess: didUpdateWidget");
  }

  @override
  void initState() {
    super.initState();

    if (widgetSequenceDebug) pu.printdLine();
    if (widgetSequenceDebug) pu.printd("CAProcess");

    // Retrieving the application folder
    _getApplicationFolderPath();

    // Todo: code to clean
    _loadDTO(dtoAssetPathToJson: "");
    //_loadDTO(dtoAssetPathToJson: "assets/caFormLoading/context_analysis_form_data_for_preloading.json");
    analysisKeywords = widget.keywordsWhenEdition.toSet();
    
    loge("CAProcess: initState: analysisKeywords: $analysisKeywords");

    // Listeners to know when some elements receive focus
    _saveDataButtonFocusNode.addListener(() {
      loga("Button used to save data reached");
      // restoring focus capability to the bottom items
      widget.caPageCallbackFunctionToSetFocusabilityOfBottomBarItems(true);
      // data helping to know if the user tab navigates back up
      _movingThroughButton = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Accessing the localized data
    LocalizedCAOtherStrings los = .new(context);

    // TODO: to modify for tablets
    if (defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.linux ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      _scrollbarThickness = 15;
    }

    return _dtoAssetLoading
        // Circular indicator if asset is loading
        ? const RepaintBoundary(child: CircularProgressIndicator())
        // else loading process widgets
        : Scrollbar(
            thumbVisibility: true, // to keep the scrollbar visible
            thickness: _scrollbarThickness,
            controller: _scrollController,
            child: SingleChildScrollView(
              key: const Key("context-analysis-process-scrollview"),
              controller: _scrollController,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  // ─── Process widgets ───────────────────────────────────────
                  Center(
                    child: CustomHeading(
                      headingText:
                          AppLocalizations.of(context)?.ca_process_page_title ??
                          "Issue with the context analysis process page title",
                      headingLevel: 1,
                    ),
                  ),

                  // Text field for the analysis title
                  CATitleDeclaration(
                    key: const Key("ca-process-catitledeclaration-widget"),
                    analysisTitleAutofocused: widget.isSessionDataBeingEdited,
                    analysisTitleWhenEdition: widget.titleWhenEdition,
                    onAnalysisTitleUpdatedProcessCallbackFunction: (value) =>
                        _analysisTitleUpdate(value),
                  ),

                  // Keywords
                  CAKeywordsDeclaration(
                    key: const Key("ca-process-cakeywordsdeclaration-widget"),
                    keywordsWhenEdition: widget.keywordsWhenEdition,
                    onKeywordsUpdatedProcessCallbackFunction: (values) =>
                        _analysisKeywordsUpdate(values),
                  ),

                  const Gap(preAndPostLevel2DividerGap),
                  const Divider(thickness: betweenLevel2DividerThickness),
                  const Gap(preAndPostLevel2DividerGap),

                  // CA Form
                  CAQuestions.fromDTO(
                    key: formKeyCA,
                    provider: widget.provider!,
                    dtoCAForm: _dtoCAForm!,
                    parentCallbackFunctionToRefreshTheCAPage:
                        widget.caPageCallbackFunctionToRefreshThePage,
                    parentCallbackFunctionToSetFocusabilityOfBottomBarItems: widget
                        .caPageCallbackFunctionToSetFocusabilityOfBottomBarItems,
                  ),

                  CALinkToExternalNotes
                  (
                    linkToExternalNotesWhenEdition: widget.linkToExternalNotesWhenEdition,
                    onLinkToExternalNotesUpdatedProcessCallbackFunction: 
                    (value) => _analysisLinkToExternalNotesUpdate(value)
                  ),

                  const Gap(preAndPostLevel2DividerGap),
                  const Divider(thickness: betweenLevel2DividerThickness),
                  const Gap(preAndPostLevel2DividerGap),

                  // ─── DATA SAVING ───────────────────────────────────────
                  Center(
                    child: Column(
                      children: [
                        // Button to start the data saving process
                        Focus(
                          // to detect a shift-tab navigation toward the questions
                          onKeyEvent: (FocusNode node, KeyEvent event) {
                            if (event.logicalKey == LogicalKeyboardKey.tab &&
                                HardwareKeyboard.instance.isShiftPressed) {
                              loga("Shift-tab detected");

                              widget
                                  .caPageCallbackFunctionToSetFocusabilityOfBottomBarItems(
                                    false,
                                  );

                              loga("_areBottomNavigationItemsFocusable: false");

                              return KeyEventResult.ignored;
                            } else {
                              widget
                                  .caPageCallbackFunctionToSetFocusabilityOfBottomBarItems(
                                    true,
                                  );

                              loga("_areBottomNavigationItemsFocusable: true");
                            }

                            return KeyEventResult.ignored;
                          },
                          child: _isApplicationFolderPathLoading
                              ? const Center(
                                  child: RepaintBoundary(
                                    child: CircularProgressIndicator(),
                                  ),
                                )
                              : (Platform.isAndroid ||
                                    Platform.isIOS) // Unified logic for mobile
                              // Defining file name and saving file for mobile platforms
                              ? SessionFileNameOnMobilePlatforms(
                                  key: const Key(
                                    "ca-process-sessionfilenameonmobileplatforms-widget",
                                  ),
                                  provider: widget.provider,
                                  isBlacklistingToBeOverridenTemporarily:
                                      widget.isSessionDataBeingEdited,
                                  isExistentFileNamePreLoaded:
                                      widget.isSessionDataBeingEdited,
                                  fileNameWithoutExtensionWhenEdition: widget
                                      .fileNameWithoutExtensionWhenEdition,
                                  fileExtension: _fileExtension,
                                  onFileNameSubmittedProcessCallbackFunction:
                                      (value) =>
                                          _analysisFileNameUpdate(value.trim()),
                                  parentCallbackFunctionToSaveDataAndMetadata:
                                      _saveDataAndMetadata,
                                  versatileParameter:
                                      widget.filePathWhenEdition,
                                  textFieldContext: DashboardUtils.caContext,
                                )
                              // Saving file for desktop platforms
                              : SessionFileNameOnDesktopPlatforms(
                                  savebuttonText: los.caSubmitButtonLabel,                                      
                                  parentCallbackFunctionToSaveDataAndMetadata:
                                      _saveDataAndMetadata,
                                ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
  }
}
