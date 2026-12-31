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
  /// The context of the dashboard (context analyses or group problem-solving sessions).
  final String dashboardContext;

  /// The [SessionMetadataProvider] instance for the dashboard.
  /// Nullable to remove
  final SessionMetadataProvider<SessionMetadata>? provider;

  /// A callback function called to refresh the dashboard
  final VoidCallback dashboardCallbackFunctionToRefreshTheDashboard;

  const DashboardFilteringByKeywords({
    super.key,
    required this.dashboardContext,
    required this.provider,
    required this.dashboardCallbackFunctionToRefreshTheDashboard
  });

  @override
  State<DashboardFilteringByKeywords> createState() =>
      DashboardFilteringByKeywordsState();
}

class DashboardFilteringByKeywordsState
    extends State<DashboardFilteringByKeywords> {
 
  late Set<String>? selectedKeywordsSet;

  @override
  void initState() {
    super.initState();

     selectedKeywordsSet = widget.provider?.selectedKeywordsSet;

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
                ? cu.sortedFromSet(completeKeywordsSetCA)
                : cu.sortedFromSet(completeKeywordsSetGPS)
              )          
          .map(
              (
                (kw) => _filterChipGenerator(kw, widget.provider!)
              )
            )         
        ]

      ),
    );
  }

Widget _filterChipGenerator(String kw, SessionMetadataProvider<SessionMetadata> provider){
    return 
    FilterChip(
      label: Text(kw),
      selected: selectedKeywordsSet?.contains(kw) ?? false,
      onSelected: //toggling
      (value) async {
        await provider.updateKeywordSelection(kw);
        setState(() {}); // for the check mark
        widget.dashboardCallbackFunctionToRefreshTheDashboard(); // to call build() in the dashboard
      },
    );
  }
}

