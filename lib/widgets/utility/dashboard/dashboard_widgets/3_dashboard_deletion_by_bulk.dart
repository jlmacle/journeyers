import "dart:io";

import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata.dart";
import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata_ca.dart";
import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata_gps.dart";
import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata_provider.dart";
import "package:material_ui/material_ui.dart";

import "package:journeyers/app_themes.dart";
import "package:journeyers/debug_constants.dart";
import "package:journeyers/l10n/localized_dashboard_strings.dart";
import "package:journeyers/utils/generic/dashboard/dashboard_utils.dart";
import "package:journeyers/utils/generic/dev/utility_classes_import.dart";
import "package:journeyers/utils/generic/testing/test_utils.dart";

/// {@category Utility widgets}
/// {@category Dashboard}
/// A widget handling bulk deletion of session data.
class DashboardDeletionByBulk extends StatefulWidget {

  /// The [SessionMetadataProvider] instance for the dashboard.
  /// Nullable to remove
  final SessionMetadataProvider<SessionMetadata>? provider;

  /// Boolean used to store if some sessions are selected for deletion.
  final bool areSessionsForDeletion;

  /// List containing the sessions selected for deletion metadata.
  final List<String>? sessionsMetadataSelectedForDeletion;

  /// Callback function used to refresh the sessions displayed.
  final VoidCallback dashboardCallbackFunctionToRefreshTheSessionsList;

  /// Callback function used to notify the dashboard of a bulk deletion.
  final VoidCallback dashboardCallbackFunctionToNotifyDashboardOfBulkDeletion;

  /// Callback function used to refresh the CA page if there is no data to display
  final VoidCallback onAllSessionFilesDeletedContextPageCallbackFunction;

  const DashboardDeletionByBulk({
    super.key,
    required this.provider,
    required this.areSessionsForDeletion,
    required this.sessionsMetadataSelectedForDeletion,
    required this.dashboardCallbackFunctionToRefreshTheSessionsList,
    required this.dashboardCallbackFunctionToNotifyDashboardOfBulkDeletion, 
    required this.onAllSessionFilesDeletedContextPageCallbackFunction
  });

  @override
  State<DashboardDeletionByBulk> createState() =>
      DashboardDeletionByBulkState();
}

class DashboardDeletionByBulkState extends State<DashboardDeletionByBulk> {

  late bool areSessionsForDeletion;

  // todo to clean
  // ─── BULK DELETION OF SESSION DATA ───────────────────────────────────────
  // Method used to delete several session data
  Future<void> _sessionsMetadataSelectedDelete() async {
    // Getting the localized strings
    LocalizedDashboardStrings lds = .new(context);

    // deleting from the provider
    print("file paths?: ${widget.sessionsMetadataSelectedForDeletion!}");
    widget.provider!.removeSessionMetadataBulk(widget.sessionsMetadataSelectedForDeletion!);

    // re-building the dashboard for display list refresh
    widget.dashboardCallbackFunctionToRefreshTheSessionsList();

    // reseting the bulk deletion label
    widget.dashboardCallbackFunctionToNotifyDashboardOfBulkDeletion();
   
    // displaying an informational message
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(lds.snackbarMessageDataDeleted),
        duration: const Duration(seconds: 2),
      ),
    );

    // REFRESHING THE UI
    
    // 1. IF NO SESSION DATA LEFT
    // Refreshing and applying resetWasSessionDataSavedStatus
    if (widget.provider!.completeMetadataList.isEmpty) {
      print("widget.provider!.completeMetadataList.isEmpty");
      var dashboardContext = "";
      if (widget.provider is SessionMetadataProvider<SessionMetadataCA>){
        dashboardContext = DashboardUtils.caContext;
      }
      else if (widget.provider is SessionMetadataProvider<SessionMetadataGPS>){
        dashboardContext = DashboardUtils.gpsContext;
      }
      else {
        throw Exception("DashboardDeletionByBulkState: _sessionsMetadataSelectedDelete: Unexpected type for widget.provider: ${widget.provider}");
      }

      // resetWasSessionDataSavedStatus to false
      await rtdu.resetWasSessionDataSavedStatus(context: dashboardContext);

      // no data to display: refreshing the CA page
      widget.onAllSessionFilesDeletedContextPageCallbackFunction();

      // refreshing the page, to re-start in the process page
      // if (dashboardContext == DashboardUtils.caContext) {
      //   print("caPageKey.currentState?.onAllSessionFilesDeleted()");
      //   caPageKey.currentState?.onAllSessionFilesDeleted();

      // } else if (dashboardContext == DashboardUtils.gpsContext) {
      //   gpsPageKey.currentState?.gpsOnAllSessionsDataDeleted();
      // } else {
      //   pu.printd("Error: Unexpected context: ->${dashboardContext}<-");
      // }
    }
    // 2. ELSE: SOME SESSION DATA LEFT AND TO REFRESH
    else {
      print("widget.provider!.completeMetadataList.isNotEmpty");
      print("widget.provider!.completeMetadataList.length: ${widget.provider!.completeMetadataList.length}");
      print("widget.provider!.completeMetadataList: ${widget.provider!.completeMetadataList}");
      // Updating the sessions list UI
      widget.dashboardCallbackFunctionToRefreshTheSessionsList();
    }

    setState(() {
      areSessionsForDeletion = false;
    });

    // Updating the file names list: _deleteSelectedSessions
    if (Platform.isAndroid || Platform.isIOS) {
      await du.getStoredFileNamesOnMobile();
      logd(
        "currentListOfStoredFileNames (after retrieval): ${du.currentListOfStoredFileNames}",
      );
    }
  }

  @override
  void initState() {
    super.initState();

    if (widgetSequenceDebug) pu.printdLine();
    if (widgetSequenceDebug) pu.printd("DashboardDeletionByBulk");

    areSessionsForDeletion = widget.areSessionsForDeletion;
    print("DashboardDeletionByBulkState: initState: areSessionsForDeletion: $areSessionsForDeletion");
  }

  @override
  void didUpdateWidget(covariant DashboardDeletionByBulk oldWidget) {
    super.didUpdateWidget(oldWidget);
    areSessionsForDeletion = widget.areSessionsForDeletion;
    print("DashboardDeletionByBulkState: initState: areSessionsForDeletion: $areSessionsForDeletion");
  }

  @override
  Widget build(BuildContext context) {
    // todo: to clean
    // Getting the localized strings
    LocalizedDashboardStrings lds = .new(context);

    var bulkDeletionTextEnd = "";
    if (widget.sessionsMetadataSelectedForDeletion?.length == 1) {
      bulkDeletionTextEnd = "1 item";
    } else {
      bulkDeletionTextEnd =
          "${widget.sessionsMetadataSelectedForDeletion?.length} items";
    }

    return Semantics(
      excludeSemantics: !areSessionsForDeletion,
      child: Center(
        child: TextButton.icon(
          onPressed: _sessionsMetadataSelectedDelete,
          icon: Icon(
            Icons.delete,
            color: (areSessionsForDeletion == true)
                ? Colors.red
                : transparent,
          ),
          label: Text(
            "${lds.bulkDeletionText}: $bulkDeletionTextEnd",
            style: TextStyle(
              color: (areSessionsForDeletion == true)
                  ? Colors.red
                  : transparent,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
