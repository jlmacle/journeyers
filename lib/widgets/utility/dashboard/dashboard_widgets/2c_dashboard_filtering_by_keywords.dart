import "package:journeyers/utils/generic/dashboard/dashboard_utils.dart";
import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata.dart";
import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata_ca.dart";
import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata_gps.dart";
import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata_provider.dart";
import "package:material_ui/material_ui.dart";

import "package:journeyers/debug_constants.dart";
import "package:journeyers/utils/generic/dev/utility_classes_import.dart";
import "package:provider/provider.dart";

/// {@category Utility widgets}
/// {@category Dashboard}
/// A widget handling the filtering by keywords of session data.
class DashboardFilteringByKeywords extends StatefulWidget {

  /// The [SessionMetadataProvider] instance for the dashboard.
  /// Nullable to remove
  final SessionMetadataProvider<SessionMetadata>? provider;

  /// The context of the dashboard (context analyses or group problem-solving sessions).
  final String dashboardContext;

  const DashboardFilteringByKeywords({
    super.key,
    required this.provider,
    required this.dashboardContext
  });

  @override
  State<DashboardFilteringByKeywords> createState() =>
      DashboardFilteringByKeywordsState();
}

class DashboardFilteringByKeywordsState
    extends State<DashboardFilteringByKeywords> {
      
  // 
  // Used in DashboardPage.
  // Method used to filter the session data by keywords.
  // Future<void> keywordsApplyFiltering() async {
  //   if (widget.keywordsSelected.isEmpty) {
  //     // Working with the list while keeping the same reference
  //     widget.sessionsMetadataFiltered!.clear();
  //     widget.sessionsMetadataFiltered!.addAll(widget.sessionsMetadataAll!);
  //   } else {
  //     List<dynamic> sortingResults = widget.sessionsMetadataAll!.where((
  //       session,
  //     ) {
  //       final sessionKeywords = session[DashboardUtils.keyKeywords]
  //           .cast<String>();
  //       return widget.keywordsSelected.every(
  //         (k) => sessionKeywords.contains(k),
  //       );
  //     }).toList();

  //     // Working with the list while keeping the same reference
  //     widget.sessionsMetadataFiltered!.clear();
  //     widget.sessionsMetadataFiltered!.addAll(sortingResults);
  //   }

  //   // Refreshing the sessions list
  //   widget.dashboardCallbackFunctionToRefreshTheSessionsList();
  // }


  // Method used to add/remove a keyword from the filtering criteria
  // Future<void> _keywordToggleSelection(String keyword) async {
  //   if (selectedKeywordsSet.contains(keyword)) {
  //     selectedKeywordsSet.remove(keyword);
  //   } else {
  //     selectedKeywordsSet.add(keyword);
  //   }

  
  //   // if (widget.keywordsSelected.contains(keyword)) {
  //   //   widget.keywordsSelected.remove(keyword);
  //   // } else {
  //   //   widget.keywordsSelected.add(keyword);
  //   // }

  //   // Applying the filtering by keywords
  //   await keywordsApplyFiltering();
  // }


  // Used in DashboardPage.
  // Method used to refresh the keywords list after deletion of session data.
  // Future<void> keywordsRefreshAfterSessionDeletion() async {
  //   logt("DashboardFilteringByKeywords: keywordsRefreshAfterSessionDeletion");
  //   // if no sessions left, nothing to do
  //   if (widget.sessionsMetadataAll == null) return;

  //   // Re-building the keywords" list from the remaining session data
  //   Set<String> remainingKws = {};
  //   for (var sessionData in widget.sessionsMetadataAll!) {
  //     List<dynamic> kws = sessionData[DashboardUtils.keyKeywords];
  //     remainingKws.addAll(kws.cast<String>());
  //   }

  //   // Refreshing the used keywords" list, the selection of keywords,
  //   // and the DashboardFilteringByKeywords widget
  //   widget.keywordsAll.clear();
  //   widget.keywordsAll.addAll(remainingKws);
  //   // Removing selected filters if the keyword no longer exists
  //   widget.keywordsSelected.removeWhere((kw) => !remainingKws.contains(kw));

  //   setState(() {});
  // }

  late Set<String> selectedKeywordsSet;


  @override
  void initState() {
    super.initState();

     selectedKeywordsSet = widget.provider!.selectedKeywordsSet;

    // if (widget.dashboardContext == DashboardUtils.caContext) {
    //   // listen: false is required in initState: listening here is not allowed.
      
    // } else if (widget.dashboardContext == DashboardUtils.gpsContext) {
   // }

    if (widgetSequenceDebug) pu.printdLine();
    if (widgetSequenceDebug) pu.printd("DashboardFilteringByKeywords");
  }

  @override
  Widget build(BuildContext context) {

    final completeKeywordsSetCA = context.select((SessionMetadataProvider<SessionMetadataCA> m) => m.completeKeywordsSet.toSet());
    final completeKeywordsSetGPS = context.select((SessionMetadataProvider<SessionMetadataGPS> m) => m.completeKeywordsSet.toSet());

    return Padding(
      padding: const EdgeInsets.only(left: 12.0, right: 12, bottom: 12),
      child: Wrap(
        spacing: 8.0,
        children:
        [                   
          ... (
                widget.dashboardContext == DashboardUtils.caContext 
                ? completeKeywordsSetCA
                : completeKeywordsSetGPS
              )          
          .map(
              (
                (kw) => _filterChipGenerator(kw, widget.provider!)
              )
            )         
        ]


            // (widget.keywordsAll.toList()..sort((a, b) {
            //       // Different letters
            //       int comparison = a.toLowerCase().compareTo(b.toLowerCase());
            //       // Same letter
            //       if (comparison == 0) {
            //         return b.compareTo(a);
            //       }
            //       return comparison;
            //     }))
            //     .map((kw) {
            //       return FilterChip(
            //         label: Text(kw),
            //         onSelected: (_) async => await _keywordToggleSelection(kw),
            //         selected: widget.keywordsSelected.contains(kw),
            //       );
            //     })
            //     .toList(),
      ),
    );
  }

Widget _filterChipGenerator(String kw, SessionMetadataProvider<SessionMetadata> provider){
    return 
    FilterChip(
      label: Text(kw),
      selected: selectedKeywordsSet.contains(kw),
      onSelected: //toggling
      (value) async {
        await provider.updateKeywordSelection(kw);
        setState(() {}); // for the check mark
      },
    );
  }



}
