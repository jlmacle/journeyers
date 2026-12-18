import "package:journeyers/app_themes.dart";
import "package:journeyers/utils/generic/dashboard/dashboard_utils.dart";
import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata.dart";
import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata_ca.dart";
import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata_provider.dart";
import "package:material_ui/material_ui.dart";

import "package:journeyers/debug_constants.dart";
import "package:journeyers/l10n/localized_dashboard_strings.dart";
import "package:journeyers/utils/generic/dashboard/session_sorting_utils.dart";
import "package:journeyers/utils/generic/dev/utility_classes_import.dart";
import "package:provider/provider.dart";

/// {@category Utility widgets}
/// {@category Dashboard}
/// A widget handling the sorting by date of session data.
class DashboardSortingByDate extends StatefulWidget {

  /// The [SessionMetadataProvider] instance for the dashboard.
  final SessionMetadataProvider<SessionMetadata> provider;

  const DashboardSortingByDate({
    super.key,
    required this.provider,
  });

  @override
  State<DashboardSortingByDate> createState() => DashboardSortingByDateState();
}

class DashboardSortingByDateState extends State<DashboardSortingByDate> {
  late SessionMetadataProvider<SessionMetadata> provider;
  
  // bool _isAscendingDate = false;
  bool isSortedNewestFirst = true;

  // Method used to sort session data by date
  // Future<void> _sortSessionsByDate() async {
  //   await sortSessionByDate(
  //     list: widget.sessionsMetadataFilteredToSort!,
  //     byAscendingDate: _isAscendingDate,
  //   );
  //   widget.dashboardCallbackFunctionToRefreshTheSessionsList();
  // }


  @override
  void initState() {
    super.initState();

    
    // if (widget.dashboardContext == DashboardUtils.caContext) {
    //   // listen: false is required in initState: listening here is not allowed.
      
    // } else if (widget.dashboardContext == DashboardUtils.gpsContext) {
    // }

    if (widgetSequenceDebug) pu.printdLine();
    if (widgetSequenceDebug) pu.printd("DashboardSortingByDate");
  }

  @override
  Widget build(BuildContext context) {
    // Getting the localized strings
    LocalizedDashboardStrings lds = .new(context);

    return Semantics(
      // To have the change voiced when the re-build occurs
      liveRegion: true,
      label:
          "${lds.sortByDateLabel} (${isSortedNewestFirst ? "Oldest first": "Newest first" })",
      child: 
        TextButton.icon(
                  onPressed: () async {
                    setState((){
                      isSortedNewestFirst = !isSortedNewestFirst;
                    }); 
                    await provider.updateSortNewestFirstAndNotifyListeners(isSortedNewestFirst: isSortedNewestFirst);  }, 
                  icon: Icon(
                    semanticLabel: "",
                    Icons.calendar_today,
                    color: black,
                  ),
                  label: Text(
                    semanticsLabel: "",
                    "${lds.sortByDateLabel} (${isSortedNewestFirst ? "Oldest first": "Newest first" })",
                    style: TextStyle(fontWeight: FontWeight.w400, fontSize: 16, color: black),
                  ),
                ),
              
      
      // TextButton.icon(
      //   onPressed: () async {
      //     _isAscendingDate = !_isAscendingDate;
      //     // Updating the widget
      //     setState(() {});
      //     // Sorting and updating the sessions list
      //     // await _sortSessionsByDate();
      //     if (widget.dashboardContext == DashboardUtils.caContext) {
      //      
      //     } else if (widget.dashboardContext == DashboardUtils.gpsContext) {
      //       
      //     }
      //   },
      //   icon: Icon(
      //     semanticLabel: "",
      //     _isAscendingDate ? Icons.arrow_upward : Icons.arrow_downward,
      //     color: Colors.black,
      //   ),
      //   label: Text(
      //     semanticsLabel: "",
      //     lds.sortByDateLabel,
      //     style: const TextStyle(fontWeight: FontWeight.w400, fontSize: 16),
      //   ),
      // ),
    
    
    );
  }
}
