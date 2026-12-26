import "dart:collection";
import "dart:core";
import "dart:io";

import "package:journeyers/l10n/localized_testing_strings.dart";
import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata.dart";
import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata_ca.dart";
import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata_provider.dart";
import "package:material_ui/material_ui.dart" hide DateUtils;

import "package:gap/gap.dart";
import "package:intl/intl.dart";

import "package:journeyers/app_themes.dart";
import "package:journeyers/debug_constants.dart";
import "package:journeyers/l10n/app_localizations.dart";
import "package:journeyers/l10n/localized_ca_form_questions.dart";
import "package:journeyers/l10n/localized_ca_other_strings.dart";
import "package:journeyers/pages/context_analysis/context_analysis_process_widgets/_context_analysis_form_misc_constants.dart";
import "package:journeyers/pages/context_analysis/context_analysis_process_widgets/3a_context_analysis_custom_checkbox_with_text_field_sanitized_and_padded.dart";
import "package:journeyers/pages/context_analysis/context_analysis_process_widgets/3b_context_analysis_custom_segmented_button_with_text_field_sanitized_and_padded.dart";
import "package:journeyers/pages/context_analysis/context_analysis_process_widgets/3c_context_analysis_custom_text_field_sanitized_and_padded.dart";
import "package:journeyers/pages/context_analysis/context_analysis_process_widgets/dto_ca_form.dart";
import "package:journeyers/pages/context_analysis/context_analysis_process_widgets/dto_custom_checkbox_with_text_field.dart";
import "package:journeyers/pages/context_analysis/context_analysis_process_widgets/dto_custom_segmented_button_with_text_field.dart";
import "package:journeyers/utils/generic/dashboard/dashboard_utils.dart";
import "package:journeyers/utils/generic/date/date_utils.dart";
import "package:journeyers/utils/generic/dev/utility_classes_import.dart";
import "package:journeyers/utils/generic/testing/test_utils.dart";
import "package:journeyers/utils/generic/text_fields/text_field_utils.dart";
import "package:journeyers/utils/project_specific/global_keys/global_keys.dart";
import "package:journeyers/utils/project_specific/text_fields/text_field_utils.dart"
    as tfu_proj;
import "package:journeyers/widgets/custom/text/custom_heading.dart";
import "package:path/path.dart" as path;
import "package:provider/provider.dart";

/// {@category Context analysis}
/// Form used in the context analysis.
class CAQuestions extends StatefulWidget {

  /// The [SessionMetadataProvider] instance.
  final SessionMetadataProvider<SessionMetadata>? provider;

  /// The DTO object related to the form.
  final DTOCAForm dtoCAForm;

  /// Callback function used to refresh the page from the context analysis process to the dashboard.
  final VoidCallback parentCallbackFunctionToRefreshTheCAPage;

  /// Callback function used to switch the focusability of the bottom bar items.
  final ValueChanged<bool>
  parentCallbackFunctionToSetFocusabilityOfBottomBarItems;

  const CAQuestions.fromDTO({
    super.key,
    required this.provider,
    required this.dtoCAForm,
    required this.parentCallbackFunctionToRefreshTheCAPage,
    required this.parentCallbackFunctionToSetFocusabilityOfBottomBarItems,
  });

  @override
  State<CAQuestions> createState() => CAQuestionsState();
}

class CAQuestionsState extends State<CAQuestions> {
  // ─── DTO related data ───────────────────────────────────────
  DTOCAForm? _dtoCAForm;

  // ─── Items-checked related data ───────────────────────────────────────
  List<String> checkedBalanceItems = [];
  List<String> checkedWorkplaceItems = [];
  List<String> checkedLegacyItems = [];

  @override
  void initState() {
    super.initState();

    if (widgetSequenceDebug) pu.printdLine();
    if (widgetSequenceDebug) pu.printd("CAForm");

    // _dtoCAForm assigned only from the widget if null
    _dtoCAForm ??= widget.dtoCAForm;
  }

  // ─── ACCESSIBILITY related data ───────────────────────────────────────
  // Data related to the folding/unfolding of the expansion tiles
  bool _isPerspectiveAreaExpandedIndividual = false;
  bool _isPerspectiveAreaExpandedGroup = false;

  // ─── SESSION METADATA ───────────────────────────────────────
  // Placeholder data for what is entered in addition to the form data
  String _fileName = "";
  Set<String> _keywords = {};
  String _analysisTitle = "";
  String _analysisLinkToExternalNotes = "";

  // Method used to update a DTOCheckboxWithTextField text
  Future<void> _onDTOCheckboxWithTextFieldUpdate(
    DTOCheckboxWithTextField data,
    String text,
  ) async => data.text = text;

  // Method used to update a DTOSegmentedButtonWithTextField text
  Future<void> _onDTOSegmentedButtonWithTextFieldUpdate(
    DTOSegmentedButtonWithTextField data,
    String text,
  ) async => data.text = text;

  // ─── Methods related to updating DTO and item/heading styling ──────────────────────────────────────────────────
  // Method used to update the DTO, and the item and heading styling (balance issue)
  Future<void> _onBalanceItemChecked({
    required DTOCheckboxWithTextField data,
    required bool? value,
    required String itemText,
    required List<String> checkedBalanceItems,
  }) async {
    // Updating the DTO
    data.checked = value!;
    // Updating the checkedBalanceItems list
    if (value) {
      checkedBalanceItems.add(itemText);
    } else {
      checkedBalanceItems.remove(itemText);
    }
    // Switching decoration if relevant
    balanceIssueHeadingKey.currentState
        ?.switchCustomHeadingDecorationIfRelevant(
          isOneItemChecked: checkedBalanceItems.isNotEmpty,
        );
  }

  // Method used to update the DTO, and the item and heading styling (workplace issue)
  Future<void> _onWorkplaceItemChecked({
    required DTOCheckboxWithTextField data,
    required bool? value,
    required String itemText,
    required List<String> checkedWorkplaceItems,
  }) async {
    // Updating the DTO
    data.checked = value!;
    // Updating the checkedWorkplaceItems list
    if (value) {
      checkedWorkplaceItems.add(itemText);
    } else {
      checkedWorkplaceItems.remove(itemText);
    }
    // Switching decoration if relevant
    workplaceIssueHeadingKey.currentState
        ?.switchCustomHeadingDecorationIfRelevant(
          isOneItemChecked: checkedWorkplaceItems.isNotEmpty,
        );
  }

  // Method used to update the DTO, and the item and heading styling (legacy issue)
  Future<void> _onLegacyItemChecked({
    required DTOCheckboxWithTextField data,
    required bool? value,
    required String itemText,
    required List<String> checkedLegacyItems,
  }) async {
    // Updating the DTO
    data.checked = value!;
    // Updating the checkedLegacyItems list
    if (value) {
      checkedLegacyItems.add(itemText);
    } else {
      checkedLegacyItems.remove(itemText);
    }
    // Switching decoration if relevant
    legacyIssueHeadingKey.currentState?.switchCustomHeadingDecorationIfRelevant(
      isOneItemChecked: checkedLegacyItems.isNotEmpty,
    );
  }

  // Method used to update the DTO (segmented buttons)
  Future<void> _onSegmentedButtonSelected(
    DTOSegmentedButtonWithTextField data,
    Set<String>? values,
  ) async => data.selection = values ?? {};

  // Method used to update the DTO, and the item styling (another issue)
  Future<void> _onAnotherIssueFilled(String value) async {
    _dtoCAForm!.indivAnotherIssueStr = value;
    anotherIssueHeadingKey.currentState
        ?.switchCustomHeadingDecorationIfTextFieldUsed(value);
  }

  // Method used to update the DTO ( group problems to solve)
  Future<void> _onGroupProblemsToSolveFilled(String value) async {
    _dtoCAForm!.groupProblemsToSolveStr = value;
  }

  // Used in CAProcess.
  // Method used to store the form data to CSV, and the session metadata in a file.
  Future<void> saveDataAndMetadata(bool isSessionDataBeingEdited) async {

    // Updating analysis title, keywords, and file name
    _analysisTitle = (caProcessKey.currentState!.analysisTitle.trim() == "")
        ? AppLocalizations.of(context)?.ca_unfilled_analysis_title ??
              "Issue with the default title value for a context analysis"
        : caProcessKey.currentState!.analysisTitle.trim();
    _keywords = caProcessKey.currentState!.analysisKeywords;
    _analysisLinkToExternalNotes = caProcessKey.currentState!.analysisLinkToExternalNotes;
    _fileName = caProcessKey.currentState!.analysisFileName;

    // 1. Session metadata building
    // Date
    var now = DateTime.now();
    var languageCode = (Localizations.localeOf(context)).languageCode;
    //.add_jm() to add this hour:minutes format: 5:08 PM
    var formatter = DateFormat.yMMMMd(languageCode).add_jm();
    var formattedDate = formatter.format(now);

    if (isInTestEnvironment) {
      print("\n");
      print("\n");
      print("isInTestEnvironment");
      // Unit testing
      // Getting the localized strings
        LocalizedTestingStrings lts = .new(context);
        formattedDate = lts.datesForTestingList[dateForTestingIndex];
        print("formattedDate: $formattedDate");
        print("\n");
        print("\n");
        // index increased for next date
        dateForTestingIndex++;
      // if (dateForTestingIndex == 5) dateForTestingIndex = 0;
    }
    else {
      print("");
      print("");
      print("not in isInTestEnvironment");
      print("");
      print("");
    }


    var applicationFolderPath = await rtdu.getApplicationFolderPath();
    var filePathWithExtension = path.join(
          applicationFolderPath!,
          "${_fileName}.${TextFieldUtils.extensionCSV}",
        );

    
    // 2. Previous file removal if edition // todo: to review and clean
    if (isSessionDataBeingEdited){
      widget.provider!.removeSessionMetadataWithFilePath(filePathWithExtension);  
    }

    // Saving the dashboard metadata if _fileName.isNotEmpty
    if (_fileName.isNotEmpty) {
      print("formattedDate: $formattedDate");
      var sessionMetadata = SessionMetadataCA
      (
        title: _analysisTitle, 
        titleLowerCase: _analysisTitle.toLowerCase(), 
        keywords: _keywords, 
        // sanitizeDate to fix non-space characters issues
        date: DateUtils.sanitizeDate(formattedDate), 
        dateISO8601: DateUtils.toIso8601(DateUtils.sanitizeDate(formattedDate)), 
        linkToExternalNotes: _analysisLinkToExternalNotes, 
        filePath: filePathWithExtension      
      );
      print("after var sessionMetadata = SessionMetadataCA(: ${sessionMetadata.date}");

      // 3. Adding the metadata and storage
      await widget.provider!.addOrUpdateSessionMetadata(sessionMetadata);
    }

    // Building the data structure
    final LinkedHashMap<String, Object> enteredData = await _dtoCAForm!
        .dataStructureBuilding(context);

    // Transforming the data into a CSV-friendly form
    List<List<String?>> preCSVDataIndividualPerspective = await _dtoCAForm!
        .dataToPreCSV(
          context: context,
          perspectiveData:
              enteredData["individualPerspective"]
                  as LinkedHashMap<String, Object>,
        );
    List<List<String?>> preCSVDataGroupPerspective = await _dtoCAForm!
        .dataToPreCSV(
          context: context,
          perspectiveData:
              enteredData["groupPerspective"] as LinkedHashMap<String, Object>,
        );

    logc("preCSVDataIndividualPerspective");
    logc("$preCSVDataIndividualPerspective");

    logc("");
    logc("preCSVDataGroupPerspective");
    logc("$preCSVDataGroupPerspective");
    logc("");

    List<List<String?>> csvDataIndividualPerspective = await _dtoCAForm!
        .preCSVToCSVData(
          context: context,
          preCSVData: preCSVDataIndividualPerspective,
        );
    List<List<String?>> csvDataGroupPerspective = await _dtoCAForm!
        .preCSVToCSVData(
          context: context,
          preCSVData: preCSVDataGroupPerspective,
        );
    // Printing to CSV
    String? pathToCSVFile = await _dtoCAForm!.printToCSV(
      csvDataIndividualPerspective: csvDataIndividualPerspective,
      csvDataGroupPerspective: csvDataGroupPerspective,
      fileName: _fileName,
    );
    // Updating the file names list: after printToCSV
    if (Platform.isAndroid || Platform.isIOS) {
      await du.getStoredFileNamesOnMobile();
      logd(
        "currentListOfStoredFileNames (after retrieval)",
        du.currentListOfStoredFileNames,
      );

      logd("pathToCSVFile", pathToCSVFile);
    }

    // Saving the dashboard metadata if filePath not null
    // if (pathToCSVFile != null) {
    //   // Date
    //   var now = DateTime.now();
    //   var languageCode = (Localizations.localeOf(context)).languageCode;
    //   //.add_jm() to add this hour:minutes format: 5:08 PM
    //   var formatter = DateFormat.yMMMMd(languageCode).add_jm();
    //   var formattedDate = formatter.format(now);

    //   SessionMetadataCA sessionMetadata
    //       = SessionMetadataCA(
    //         title: _analysisTitle, 
    //         titleLowerCase: _analysisTitle.toLowerCase(), 
    //         keywords: _keywords, 
    //         date: formattedDate, 
    //         dateISO8601: DateUtils.toIso8601(DateUtils.sanitizeDate(formattedDate)), 
    //         linkToExternalNotes: _analysisLinkToExternalNotes, 
    //         filePath: pathToCSVFile
    //       );
    //   await widget.provider!.addOrUpdateSessionMetadata(sessionMetadata);

    //   // await du.saveDashboardMetadata(
    //   //   context: context,
    //   //   typeOfDashboardContext: DashboardUtils.caContext,
    //   //   title: _analysisTitle,
    //   //   keywords: _keywords.toList(),
    //   //   formattedDate: formattedDate,
    //   //   linkToExternalNotes: _analysisLinkToExternalNotes,
    //   //   filePath: pathToCSVFile,
    //   // );
    //   await rtdu.saveWasSessionDataSaved(
    //     wasDataSaved: true,
    //     context: DashboardUtils.caContext,
    //   );
    // }

    // Page refreshing for dashboard display
    widget.parentCallbackFunctionToRefreshTheCAPage();
  }

  @override
  Widget build(BuildContext context) {
    // Accessing the localized data
    LocalizedCAOtherStrings los= .new(context);
    LocalizedCAFormQuestions lfq = .new(context);

    return Column(
      children: [
        // ─── EXPANSION TILE DIPLAYING THE INDIVIDUAL PERSPECTIVE: beginning ───────────────────────────────────────
        Semantics(
          toggled:
              false, // seems necessary (as of 26/01/11) to have "button" voiced on Android
          button: true, // with tooltip, useful for NVDA
          // tooltip: "Zone to click to expand data", // both label and tooltip were voiced with Narrator
          label: "Zone to click to expand data", // for Orca
          expanded:
              _isPerspectiveAreaExpandedIndividual, // useful for NVDA, not voiced by Narrator at the time of coding (26/01/11)
          child: ExpansionTile(
            // No trailing icon on display
            showTrailingIcon: false,
            tilePadding: const EdgeInsets.only(top: 0),
            expandedCrossAxisAlignment: CrossAxisAlignment.center,
            internalAddSemanticForOnTap: true,
            onExpansionChanged: (value) {
              setState(() {
                _isPerspectiveAreaExpandedIndividual = value;
              });
              widget.parentCallbackFunctionToSetFocusabilityOfBottomBarItems(
                !(_isPerspectiveAreaExpandedIndividual ||
                    _isPerspectiveAreaExpandedGroup),
              );
            },
            // on Windows, for Narrator: was necessary (as of 26/01/11) to have "button" voiced after the title was voiced
            maintainState: true, // to keep the state of the children widget
            title: Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: Column(
                children: [
                  CustomHeading(
                    headingText: lfq.level2TitleIndividual,                       
                    headingLevel: 2,
                  ),
                  CustomHeading(
                    headingText: los.invitationToUnfoldExpansionTile,
                    headingLevel: 5,
                  ),
                ],
              ),
            ),
            children: <Widget>[
              /**** ➡️ Sub-point  ****/
              // Balance issue questions
              CustomHeading(
                key: balanceIssueHeadingKey,
                headingText:
                    AppLocalizations.of(
                      context,
                    )?.ca_process_individual_perspective_balance_issue_section_question ??
                    "Issue with the section question for the balance issue, in the individual perspective",
                headingLevel: 3,
              ),
              CACheckboxWithSanitizedAndPaddedTextField(
                checkboxText:
                    AppLocalizations.of(
                      context,
                    )?.ca_process_individual_perspective_balance_studies_household ??
                    "Issue with the studies-household life balance question, in the individual perspective",
                // Initializing the checkbox value with the DTO's value
                checkboxStartValue:
                    _dtoCAForm!.indivBalanceStudiesHousehold.checked,
                // Initializing the text field value with the DTO's value
                textFieldStartValue:
                    _dtoCAForm!.indivBalanceStudiesHousehold.text,
                textFieldHint: los.pastOutcomesHouseholdTextFieldHint,
                // Updating DTO and UI (heading and item styling)
                onCheckboxValueChangedCallbackFunction: (v) async =>
                    await _onBalanceItemChecked(
                      data: _dtoCAForm!.indivBalanceStudiesHousehold,
                      value: v,
                      itemText:
                          AppLocalizations.of(
                            context,
                          )?.ca_process_individual_perspective_balance_studies_household ??
                          "Issue with the studies-household life balance question, in the individual perspective",
                      checkedBalanceItems: checkedBalanceItems,
                    ),
                // Updating DTO
                onTextFieldValueChangedCallbackFunction: (v) async =>
                    await _onDTOCheckboxWithTextFieldUpdate(
                      _dtoCAForm!.indivBalanceStudiesHousehold,
                      v,
                    ),
              ),
              CACheckboxWithSanitizedAndPaddedTextField(
                checkboxText:
                    AppLocalizations.of(
                      context,
                    )?.ca_process_individual_perspective_balance_accessing_income_household ??
                    "Issue with the accessing income-household life balance question, in the individual perspective",
                checkboxStartValue:
                    _dtoCAForm!.indivBalanceAccessingIncomeHousehold.checked,
                textFieldStartValue:
                    _dtoCAForm!.indivBalanceAccessingIncomeHousehold.text,
                textFieldHint: los.pastOutcomesHouseholdTextFieldHint,
                onCheckboxValueChangedCallbackFunction: (v) async =>
                    await _onBalanceItemChecked(
                      data: _dtoCAForm!.indivBalanceAccessingIncomeHousehold,
                      value: v,
                      itemText:
                          AppLocalizations.of(
                            context,
                          )?.ca_process_individual_perspective_balance_accessing_income_household ??
                          "Issue with the accessing income-household life balance question, in the individual perspective",
                      checkedBalanceItems: checkedBalanceItems,
                    ),
                onTextFieldValueChangedCallbackFunction: (v) async =>
                    await _onDTOCheckboxWithTextFieldUpdate(
                      _dtoCAForm!.indivBalanceAccessingIncomeHousehold,
                      v,
                    ),
              ),
              CACheckboxWithSanitizedAndPaddedTextField(
                checkboxText:
                    AppLocalizations.of(
                      context,
                    )?.ca_process_individual_perspective_balance_earning_income_household ??
                    "Issue with the earning income-household life balance question, in the individual perspective",
                checkboxStartValue:
                    _dtoCAForm!.indivBalanceEarningIncomeHousehold.checked,
                textFieldStartValue:
                    _dtoCAForm!.indivBalanceEarningIncomeHousehold.text,
                textFieldHint: los.pastOutcomesHouseholdTextFieldHint,
                onCheckboxValueChangedCallbackFunction: (v) async =>
                    await _onBalanceItemChecked(
                      data: _dtoCAForm!.indivBalanceEarningIncomeHousehold,
                      value: v,
                      itemText:
                          AppLocalizations.of(
                            context,
                          )?.ca_process_individual_perspective_balance_earning_income_household ??
                          "Issue with the earning income-household life balance question, in the individual perspective",
                      checkedBalanceItems: checkedBalanceItems,
                    ),
                onTextFieldValueChangedCallbackFunction: (v) async =>
                    await _onDTOCheckboxWithTextFieldUpdate(
                      _dtoCAForm!.indivBalanceEarningIncomeHousehold,
                      v,
                    ),
              ),
              CACheckboxWithSanitizedAndPaddedTextField(
                checkboxText:
                    AppLocalizations.of(
                      context,
                    )?.ca_process_individual_perspective_balance_helping_others_household ??
                    "Issue with the helping others-household life balance question, in the individual perspective",
                checkboxStartValue:
                    _dtoCAForm!.indivBalanceHelpingOthersHousehold.checked,
                textFieldStartValue:
                    _dtoCAForm!.indivBalanceHelpingOthersHousehold.text,
                textFieldHint: los.helpingAndHouseholdTextFieldHint,
                onCheckboxValueChangedCallbackFunction: (v) async =>
                    await _onBalanceItemChecked(
                      data: _dtoCAForm!.indivBalanceHelpingOthersHousehold,
                      value: v,
                      itemText:
                          AppLocalizations.of(
                            context,
                          )?.ca_process_individual_perspective_balance_helping_others_household ??
                          "Issue with the helping others-household life balance question, in the individual perspective",
                      checkedBalanceItems: checkedBalanceItems,
                    ),
                onTextFieldValueChangedCallbackFunction: (v) async =>
                    await _onDTOCheckboxWithTextFieldUpdate(
                      _dtoCAForm!.indivBalanceHelpingOthersHousehold,
                      v,
                    ),
              ),
              const Gap(preAndPostLevel3DividerGap),
              const Divider(thickness: betweenLevel3DividerThickness),
              const Gap(preAndPostLevel3DividerGap),

              /**** ➡️ Sub-point  ****/
              // Workplace issue questions
              CustomHeading(
                key: workplaceIssueHeadingKey,
                headingText:
                    AppLocalizations.of(
                      context,
                    )?.ca_process_individual_perspective_workplace_issue_section_question ??
                    "Issue with the section question for the workplace issue, in the individual perspective",
                headingLevel: 3,
              ),
              CACheckboxWithSanitizedAndPaddedTextField(
                checkboxText:
                    AppLocalizations.of(
                      context,
                    )?.ca_process_individual_perspective_workplace_more_appreciated ??
                    "Issue with the more-appreciated-at-work question, in the individual perspective",
                checkboxStartValue:
                    _dtoCAForm!.indivAtWorkMoreAppreciated.checked,
                textFieldStartValue:
                    _dtoCAForm!.indivAtWorkMoreAppreciated.text,
                textFieldHint: los.pastOutcomesWorkplaceTextFieldHint,
                onCheckboxValueChangedCallbackFunction: (v) async =>
                    await _onWorkplaceItemChecked(
                      data: _dtoCAForm!.indivAtWorkMoreAppreciated,
                      value: v,
                      itemText:
                          AppLocalizations.of(
                            context,
                          )?.ca_process_individual_perspective_workplace_more_appreciated ??
                          "Issue with the more-appreciated-at-work question, in the individual perspective",
                      checkedWorkplaceItems: checkedWorkplaceItems,
                    ),
                onTextFieldValueChangedCallbackFunction: (v) async =>
                    await _onDTOCheckboxWithTextFieldUpdate(
                      _dtoCAForm!.indivAtWorkMoreAppreciated,
                      v,
                    ),
              ),
              CACheckboxWithSanitizedAndPaddedTextField(
                checkboxText:
                    AppLocalizations.of(
                      context,
                    )?.ca_process_individual_perspective_workplace_to_remain_appreciated ??
                    "Issue with the to-remain-appreciated-at-work question, in the individual perspective",
                checkboxStartValue:
                    _dtoCAForm!.indivAtWorkRemainingAppreciated.checked,
                textFieldStartValue:
                    _dtoCAForm!.indivAtWorkRemainingAppreciated.text,
                textFieldHint: los.pastOutcomesWorkplaceTextFieldHint,
                onCheckboxValueChangedCallbackFunction: (v) async =>
                    await _onWorkplaceItemChecked(
                      data: _dtoCAForm!.indivAtWorkRemainingAppreciated,
                      value: v,
                      itemText:
                          AppLocalizations.of(
                            context,
                          )?.ca_process_individual_perspective_workplace_to_remain_appreciated ??
                          "Issue with the to-remain-appreciated-at-work question, in the individual perspective",
                      checkedWorkplaceItems: checkedWorkplaceItems,
                    ),
                onTextFieldValueChangedCallbackFunction: (v) async =>
                    await _onDTOCheckboxWithTextFieldUpdate(
                      _dtoCAForm!.indivAtWorkRemainingAppreciated,
                      v,
                    ),
              ),
              const Gap(preAndPostLevel3DividerGap),
              const Divider(thickness: betweenLevel3DividerThickness),
              const Gap(preAndPostLevel3DividerGap),

              /**** ➡️ Sub-point  ****/
              // Legacy issue question
              CustomHeading(
                key: legacyIssueHeadingKey,
                headingText:
                    AppLocalizations.of(
                      context,
                    )?.ca_process_individual_perspective_legacy_issue_section_question ??
                    "Issue with the section question for the legacy issue, in the individual perspective",
                headingLevel: 3,
              ),
              CACheckboxWithSanitizedAndPaddedTextField(
                checkboxText:
                    AppLocalizations.of(
                      context,
                    )?.ca_process_individual_perspective_legacy_better_legacy ??
                    "Issue with the better legacy question, in the individual perspective",
                checkboxStartValue: _dtoCAForm!.indivBetterLegacies.checked,
                textFieldStartValue: _dtoCAForm!.indivBetterLegacies.text,
                textFieldHint: los.caFormPleaseDevelopTextFieldHint,
                onCheckboxValueChangedCallbackFunction: (v) async =>
                    await _onLegacyItemChecked(
                      data: _dtoCAForm!.indivBetterLegacies,
                      value: v,
                      itemText:
                          AppLocalizations.of(
                            context,
                          )?.ca_process_individual_perspective_legacy_better_legacy ??
                          "Issue with the better legacy question, in the individual perspective",
                      checkedLegacyItems: checkedLegacyItems,
                    ),
                onTextFieldValueChangedCallbackFunction: (v) async =>
                    await _onDTOCheckboxWithTextFieldUpdate(
                      _dtoCAForm!.indivBetterLegacies,
                      v,
                    ),
              ),
              const Gap(preAndPostLevel3DividerGap),
              const Divider(thickness: betweenLevel3DividerThickness),
              const Gap(preAndPostLevel3DividerGap),

              /**** ➡️ Sub-point  ****/
              // Another issue question
              CustomHeading(
                key: anotherIssueHeadingKey,
                headingText: lfq.level3TitleAnotherIssue,
                headingLevel: 3,
              ),
              CATextFieldSanitizedAndPadded(
                key: const Key("ca-process-another-issue-widget"),
                stringSanitizerBundlesErrorsMap: tfu_proj
                    .TextFieldStringSanitizerBundlesErrorsMappings
                    .stringSanitizerBundlesErrorsMappingForCA,
                textFieldStyle: analysisTextFieldStyle,
                textFieldStartValue: _dtoCAForm!.indivAnotherIssueStr,
                textFieldHint: los.caFormPleaseDevelopTextFieldHint,
                textFieldHintStyle: analysisTextFieldHintStyle,
                errorMessageStyle: analysisTextFieldErrorMessageStyle,
                textFieldMaxLength: CAFormMiscConstants.chars1Page,
                textFieldCounter: TextFieldUtils.counterAbsent,
                onTextFieldValueChangedCallbackFunction: (v) async =>
                    await _onAnotherIssueFilled(v),
              ),
            ],
          ),
        ),
        // ─── EXPANSION TILE DIPLAYING THE INDIVIDUAL PERSPECTIVE: end ───────────────────────────────────────

        const Gap(preAndPostLevel2DividerGap),
        const Divider(thickness: betweenLevel2DividerThickness),
        const Gap(preAndPostLevel2DividerGap),

        // ─── BEGINNING OF THE TEAM-RELATED ANALYSIS ───────────────────────────────────────
        // ─── EXPANSION TILE DIPLAYING THE GROUP PERSPECTIVE : beginning ───────────────────────────────────────
        Semantics(
          toggled:
              false, // seems necessary (as of 26/01/11) to have "button" voiced on Android
          button: true, // with tooltip, useful for NVDA
          // tooltip: "Zone to click to expand data", // both label and tooltip were voiced with Narrator
          label: "Zone to click to expand data", // for Orca
          expanded:
              _isPerspectiveAreaExpandedGroup, // useful for NVDA, not voiced by Narrator at the time of coding (26/01/11)
          child: ExpansionTile(
            showTrailingIcon: false,
            expandedCrossAxisAlignment: CrossAxisAlignment.center,
            expandedAlignment: Alignment.center,
            internalAddSemanticForOnTap: true,
            onExpansionChanged: (value) {
              setState(() {
                _isPerspectiveAreaExpandedGroup = value;
                widget.parentCallbackFunctionToSetFocusabilityOfBottomBarItems(
                  !(_isPerspectiveAreaExpandedIndividual ||
                      _isPerspectiveAreaExpandedGroup),
                );
              });
            },
            // on Windows, for Narrator: was necessary (as of 26/01/11) to have "button" voiced after the title was voiced
            maintainState: true, // to keep the state of the children widget
            title: Padding(
              padding: const EdgeInsets.only(bottom: 12.0),
              child: Column(
                children: [
                  CustomHeading(
                    headingText:
                        AppLocalizations.of(
                          context,
                        )?.ca_process_group_perspective_title_question ??
                        "Issue with the title question for the groups/teams perspective",
                    headingLevel: 2,
                  ),
                  CustomHeading(
                    headingText: los.invitationToUnfoldExpansionTile,
                    headingLevel: 5,
                  ),
                ],
              ),
            ),
            children: <Widget>[
              /**** ➡️ Sub-point  ****/
              // Question about the group problems
              CustomHeading(
                headingText: lfq.level3TitleGroupsProblematics,
                headingLevel: 3,
              ),
              CATextFieldSanitizedAndPadded(
                key: const Key("ca-process-group-problems-to-solve-widget"),
                textFieldStartValue: _dtoCAForm!.groupProblemsToSolveStr,
                textFieldHint:
                    AppLocalizations.of(
                      context,
                    )?.ca_process_please_describe_problems_text_field_hint ??
                    "Issue with the text field hint inviting to describe the problem(s) that the groups/teams are trying to solve",
                stringSanitizerBundlesErrorsMap: tfu_proj
                    .TextFieldStringSanitizerBundlesErrorsMappings
                    .stringSanitizerBundlesErrorsMappingForCA,
                textFieldStyle: analysisTextFieldStyle,
                textFieldHintStyle: analysisTextFieldHintStyle,
                errorMessageStyle: analysisTextFieldErrorMessageStyle,
                textFieldMaxLength: CAFormMiscConstants.chars1Page,
                textFieldCounter: TextFieldUtils.counterAbsent,
                onTextFieldValueChangedCallbackFunction: (v) async =>
                    await _onGroupProblemsToSolveFilled(v),
              ),

              /**** ➡️ Sub-point  ****/
              // Question about the same problems
              CustomHeading(
                headingText:
                    AppLocalizations.of(
                      context,
                    )?.ca_process_group_perspective_solving_same_problems ??
                    "Issue with the question related to solving the same problem(s) as the groups/teams",
                headingLevel: 3,
              ),
              const Gap(level3AndSegmentedButtonGap),
              CASegmentedButtonWithSanitizedAndPaddedTextField(
                key: const Key(
                  "ca-process-group-same-problems-to-solve-widget",
                ),
                segButtonTextOption1:
                    AppLocalizations.of(context)?.l10n_yes ??
                    "Issue with the l10n for 'Yes'",
                segButtonTextOption2:
                    AppLocalizations.of(context)?.l10n_no ??
                    "Issue with the l10n for 'No'",
                segButtonTextOption3:
                    AppLocalizations.of(context)?.l10n_I_don_t_know ??
                    "Issue with the l10n for 'I don't know'",
                segButtonTextOptionsfontSize: 16,
                segButtonStartValue:
                    _dtoCAForm!.groupSameProblemsToSolve.selection,
                textFieldStartValue: _dtoCAForm!.groupSameProblemsToSolve.text,
                textFieldHint: los.caFormPleaseDevelopTextFieldHint,
                onSegmentedButtonOptionsSelectedCallbackFunction: (v) async =>
                    await _onSegmentedButtonSelected(
                      _dtoCAForm!.groupSameProblemsToSolve,
                      v,
                    ),
                onTextFieldValueSubmittedCallbackFunction: (v) async =>
                    await _onDTOSegmentedButtonWithTextFieldUpdate(
                      _dtoCAForm!.groupSameProblemsToSolve,
                      v,
                    ),
              ),

              const Gap(preAndPostLevel3DividerGap),
              const Divider(thickness: betweenLevel3DividerThickness),
              const Gap(preAndPostLevel3DividerGap),

              /**** ➡️ Sub-point  ****/
              // Question about harmony at home
              CustomHeading(
                headingText:
                    AppLocalizations.of(
                      context,
                    )?.ca_process_group_perspective_harmony_home ??
                    "Issue with the question related to harmony at home",
                headingLevel: 3,
              ),
              const Gap(level3AndSegmentedButtonGap),
              CASegmentedButtonWithSanitizedAndPaddedTextField(
                key: const Key("ca-process-group-harmony-home-widget"),
                segButtonTextOption1:
                    AppLocalizations.of(context)?.l10n_yes ??
                    "Issue with the l10n for 'Yes'",
                segButtonTextOption2:
                    AppLocalizations.of(context)?.l10n_no ??
                    "Issue with the l10n for 'No'",
                segButtonTextOption3:
                    AppLocalizations.of(context)?.l10n_I_don_t_know ??
                    "Issue with the l10n for 'I don't know'",
                segButtonTextOptionsfontSize: 16,
                segButtonStartValue: _dtoCAForm!.groupHarmonyHome.selection,
                textFieldStartValue: _dtoCAForm!.groupHarmonyHome.text,
                textFieldHint: los.caFormPleaseDevelopTextFieldHint,
                onSegmentedButtonOptionsSelectedCallbackFunction: (v) async =>
                    await _onSegmentedButtonSelected(
                      _dtoCAForm!.groupHarmonyHome,
                      v,
                    ),
                onTextFieldValueSubmittedCallbackFunction: (v) async =>
                    await _onDTOSegmentedButtonWithTextFieldUpdate(
                      _dtoCAForm!.groupHarmonyHome,
                      v,
                    ),
              ),

              const Gap(preAndPostLevel3DividerGap),
              const Divider(thickness: betweenLevel3DividerThickness),
              const Gap(preAndPostLevel3DividerGap),

              /**** ➡️ Sub-point  ****/
              // Question about appreciability at work
              CustomHeading(
                headingText:
                    AppLocalizations.of(
                      context,
                    )?.ca_process_group_perspective_appreciability_work ??
                    "Issue with the question related to the consistency with appreciability at work?",
                headingLevel: 3,
              ),
              const Gap(level3AndSegmentedButtonGap),
              CASegmentedButtonWithSanitizedAndPaddedTextField(
                key: const Key(
                  "ca-process-group-appreciability-at-work-widget",
                ),
                segButtonTextOption1:
                    AppLocalizations.of(context)?.l10n_yes ??
                    "Issue with the l10n for 'Yes'",
                segButtonTextOption2:
                    AppLocalizations.of(context)?.l10n_no ??
                    "Issue with the l10n for 'No'",
                segButtonTextOption3:
                    AppLocalizations.of(context)?.l10n_I_don_t_know ??
                    "Issue with the l10n for 'I don't know'",
                segButtonTextOptionsfontSize: 16,
                segButtonStartValue:
                    _dtoCAForm!.groupAppreciabilityAtWork.selection,
                textFieldStartValue: _dtoCAForm!.groupAppreciabilityAtWork.text,
                textFieldHint: los.caFormPleaseDevelopTextFieldHint,
                onSegmentedButtonOptionsSelectedCallbackFunction: (v) async =>
                    await _onSegmentedButtonSelected(
                      _dtoCAForm!.groupAppreciabilityAtWork,
                      v,
                    ),
                onTextFieldValueSubmittedCallbackFunction: (v) async =>
                    await _onDTOSegmentedButtonWithTextFieldUpdate(
                      _dtoCAForm!.groupAppreciabilityAtWork,
                      v,
                    ),
              ),

              const Gap(preAndPostLevel3DividerGap),
              const Divider(thickness: betweenLevel3DividerThickness),
              const Gap(preAndPostLevel3DividerGap),

              /**** ➡️ Sub-point  ****/
              // Question about the earning ability
              CustomHeading(
                headingText:
                    AppLocalizations.of(
                      context,
                    )?.ca_process_group_perspective_earning_ability ??
                    "Issue with the question related to the consistency with earning ability?",
                headingLevel: 3,
              ),
              const Gap(level3AndSegmentedButtonGap),
              CASegmentedButtonWithSanitizedAndPaddedTextField(
                key: const Key("ca-process-group-earning-ability-widget"),
                segButtonTextOption1:
                    AppLocalizations.of(context)?.l10n_yes ??
                    "Issue with the l10n for 'Yes'",
                segButtonTextOption2:
                    AppLocalizations.of(context)?.l10n_no ??
                    "Issue with the l10n for 'No'",
                segButtonTextOption3:
                    AppLocalizations.of(context)?.l10n_I_don_t_know ??
                    "Issue with the l10n for 'I don't know'",
                segButtonTextOptionsfontSize: 16,
                segButtonStartValue: _dtoCAForm!.groupEarningAbility.selection,
                textFieldStartValue: _dtoCAForm!.groupEarningAbility.text,
                textFieldHint: los.caFormPleaseDevelopTextFieldHint,
                onSegmentedButtonOptionsSelectedCallbackFunction: (v) async =>
                    await _onSegmentedButtonSelected(
                      _dtoCAForm!.groupEarningAbility,
                      v,
                    ),
                onTextFieldValueSubmittedCallbackFunction: (v) async =>
                    await _onDTOSegmentedButtonWithTextFieldUpdate(
                      _dtoCAForm!.groupEarningAbility,
                      v,
                    ),
              ),
            ],
          ),
        ),
        // ─── EXPANSION TILE DIPLAYING THE GROUP PERSPECTIVE: end ───────────────────────────────────────

        const Gap(preAndPostLevel2DividerGap),
        const Divider(thickness: betweenLevel2DividerThickness),
        const Gap(preAndPostLevel2DividerGap),
      ],
    );
  }
}
