import "dart:convert";

import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata.dart";
import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata_ca.dart";
import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata_gps.dart";
import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata_provider.dart";
import "package:material_ui/material_ui.dart";

import "package:path/path.dart" as path;

import "package:journeyers/debug_constants.dart";
import "package:journeyers/pages/context_analysis/context_analysis_process_widgets/dto_ca_form.dart";
import "package:journeyers/pages/group_problem_solving/group_problem_solving_process_widgets/dto_gps_form.dart";
import "package:journeyers/utils/generic/dashboard/dashboard_utils.dart";
import "package:journeyers/utils/generic/dev/type_defs.dart";
import "package:journeyers/utils/generic/dev/utility_classes_import.dart";
import "package:journeyers/utils/generic/testing/test_utils.dart";

// Method used to retrieve context analysis session data before edition
Future<void> retrieveCASessionData({
  required BuildContext context,
  required String dashboardContext,
  required SessionMetadataCA sessionMetadata,
  required String filePathWhenEdition,
  required OnRetrievedSessionDataBeforeEditionCallbackFunctionType
  onRetrievedCASessionDataBeforeEditionCallbackFunction,
}) async {
  // Getting the title
  // List<dynamic> sessionDataRetrieved = await du.retrieveAllDashboardMetadata(
  //   typeOfDashboardContext: DashboardUtils.caContext,
  // );
  // var sessionToEdit =
  //     sessionDataRetrieved
  //             .where(
  //               (session) =>
  //                   session[DashboardUtils.keyFilePath] == filePathWhenEdition,
  //             )
  //             .first
  //         as Map<String, dynamic>;

  var titleWhenEdition = sessionMetadata.title;
  Set<String> keywordsWhenEdition =
      (sessionMetadata.keywords as Set).cast<String>();

  String linkToExternalNotesWhenEdition = sessionMetadata.linkToExternalNotes ?? "";

  // Getting the CSV content
  String fileNameWithExtension = path.basename(filePathWhenEdition);
  String fileNameWithoutExtensionWhenEdition = fileNameWithExtension.split(".").first;
  String csvContent = await fu.readTextFile(filePath: filePathWhenEdition);

  // Loading the data from the CSV into a DTO
  DTOCAForm dtoWhenEdition = DTOCAForm.fromCSV(context, csvContent);

  Set<String> keywordsSetWhenEdition = keywordsWhenEdition.toSet();

  loge("retrieveCASessionData: titleWhenEdition: $titleWhenEdition");
  loge("retrieveCASessionData: keywordsWhenEdition: $keywordsSetWhenEdition");
  loge("retrieveCASessionData: dtoWhenEdition:");
  loge("retrieveCASessionData: linkToExternalNotesWhenEdition: $linkToExternalNotesWhenEdition");
  if (editDebug) dtoWhenEdition.printToConsole();
  loge("retrieveCASessionData: fileNameWithoutExtensionWhenEdition: $fileNameWithoutExtensionWhenEdition");

  // CA process page re-build with the loaded data
  onRetrievedCASessionDataBeforeEditionCallbackFunction(
    dashboardContext: dashboardContext,
    isSessionDataBeingEdited: true,
    titleWhenEdition: titleWhenEdition,
    keywordsWhenEdition: keywordsSetWhenEdition,
    dtoWhenEdition: dtoWhenEdition,    
    linkToExternalNotesWhenEdition: linkToExternalNotesWhenEdition,
    fileNameWithoutExtensionWhenEdition: fileNameWithoutExtensionWhenEdition,
    filePathWhenEdition: filePathWhenEdition,
  );
}

// Method used to retrieve group problem-solving session data before edition
Future<void> retrieveGPSSessionData({
  required String dashboardContext,
  required SessionMetadataGPS sessionMetadata,
  required String filePathWhenEdition,
  required OnRetrievedSessionDataBeforeEditionCallbackFunctionType
  onRetrievedGPSSessionDataBeforeEditionCallbackFunction,
}) async {
  // Getting the title
  // List<dynamic> sessionDataRetrieved = await du.retrieveAllDashboardMetadata(
  //   typeOfDashboardContext: DashboardUtils.gpsContext,
  // );
  // var sessionToEdit =
  //     sessionDataRetrieved
  //             .where(
  //               (session) =>
  //                   session[DashboardUtils.keyFilePath] == filePathWhenEdition,
  //             )
  //             .first
  //         as Map<String, dynamic>;
  var titleWhenEdition = sessionMetadata.title;
  Set<String> keywordsWhenEdition =
      (sessionMetadata.keywords as Set).cast<String>();

  // Getting the TXT content
  String txtContent = await fu.readTextFile(filePath: filePathWhenEdition);
  String fileNameWithExtension = path.basename(filePathWhenEdition);
  String fileNameWithoutExtension = fileNameWithExtension.split(".").first;

  // Loading the data from the TXT into a DTO
  DTOGPSForm dtoWhenEdition = await DTOGPSForm.fromTXT(txtContent);

  Set<String> keywordsSetWhenEdition = keywordsWhenEdition.toSet();

  loge("retrieveGPSSessionData: titleWhenEdition: $titleWhenEdition");
  loge("retrieveGPSSessionData: keywordsWhenEdition: $keywordsSetWhenEdition");
  loge("retrieveGPSSessionData: dtoWhenEdition:");
  if (editDebug) dtoWhenEdition.printToConsole();
  loge("retrieveGPSSessionData: fileNameWithoutExtension: $fileNameWithoutExtension");

  // GPS process page re-build with the loaded data
  onRetrievedGPSSessionDataBeforeEditionCallbackFunction(
    dashboardContext: dashboardContext,
    isSessionDataBeingEdited: true,
    titleWhenEdition: titleWhenEdition,
    keywordsWhenEdition: keywordsSetWhenEdition,
    dtoWhenEdition: dtoWhenEdition,
    fileNameWithoutExtensionWhenEdition: fileNameWithoutExtension,
    filePathWhenEdition: filePathWhenEdition,
  );
}

// Method used to edit group problem-solving session data
Future<List<String>> retrieveGPSIdeas(
  String filePath,
  OnRetrievedSessionDataBeforeEditionCallbackFunctionType
  onEditGPSSessionDataCallbackFunction,
) async {
  // Getting the title
  List<dynamic> sessionsMetadataAll = await du.retrieveAllDashboardMetadata(
    typeOfDashboardContext: DashboardUtils.gpsContext,
  );

  loge("retrieveGPSIdeas: sessionsMetadataAll : $sessionsMetadataAll");

  var sessionToEditMetadata =
      sessionsMetadataAll
              .where(
                (session) => session[DashboardUtils.keyFilePath] == filePath,
              )
              .first
          as Map<String, dynamic>;

  loge("retrieveGPSIdeas: sessionToEditMetadata : $sessionToEditMetadata");

  var title = sessionToEditMetadata[DashboardUtils.keyTitle];

  // Getting the TXT content
  String fileNameWithExtension = path.basename(filePath);
  String fileNameWithoutExtension = fileNameWithExtension.split(".").first;
  var content = await fu.readTextFile(filePath: filePath);
  var txtLines = LineSplitter.split(content).toList();

  // Getting the ideas
  List<String> ideas = [];
  if (txtLines.length >= 2) {
    // Ideas start after the "---" separator (index 3 onwards)
    // We strip the "1. ", "2. " numbering prefix
    ideas = txtLines
        .skip(4)
        .where((line) => line.trim().isNotEmpty)
        .map((line) => line.replaceFirst(RegExp(r"^\d+\.\s"), ""))
        .toList();
  }

  loge("retrieveGPSIdeas: original ideas: $ideas");
  loge("retrieveGPSIdeas: original fileNameWithoutExtension: $fileNameWithoutExtension");
  loge("retrieveGPSIdeas: original title: $title");

  return ideas;
}
