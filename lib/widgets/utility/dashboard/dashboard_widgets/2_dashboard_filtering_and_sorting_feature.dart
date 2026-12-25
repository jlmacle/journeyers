import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata.dart";
import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata_provider.dart";
import "package:material_ui/material_ui.dart";

import "package:journeyers/debug_constants.dart";
import "package:journeyers/l10n/localized_dashboard_strings.dart";
import "package:journeyers/utils/generic/dev/utility_classes_import.dart";
import "package:journeyers/widgets/utility/dashboard/dashboard_widgets/2a_dashboard_sorting_by_title.dart";
import "package:journeyers/widgets/utility/dashboard/dashboard_widgets/2b_dashboard_sorting_by_date.dart";
import "package:journeyers/widgets/utility/dashboard/dashboard_widgets/2c_dashboard_filtering_by_keywords.dart";

/// {@category Utility widgets}
/// {@category Dashboard}
/// A widget handling sorting and filtering of session data.
class DashboardSortingAndFilteringFeature extends StatefulWidget {
  /// The context of the dashboard (context analyses or group problem-solving sessions).
  final String dashboardContext;

  /// The [SessionMetadataProvider] instance for the dashboard.
  /// Nullable to remove
  final SessionMetadataProvider<SessionMetadata>? provider;

  // A callback function called to refresh the dashboard
  final VoidCallback dashboardCallbackFunctionToRefreshTheDashboard;

  const DashboardSortingAndFilteringFeature({
    super.key,
    required this.dashboardContext,
    required this.provider,
    required this.dashboardCallbackFunctionToRefreshTheDashboard
  });

  @override
  State<DashboardSortingAndFilteringFeature> createState() =>
      _DashboardSortingAndFilteringFeatureState();
}

class _DashboardSortingAndFilteringFeatureState
    extends State<DashboardSortingAndFilteringFeature> {
  @override
  void initState() {
    super.initState();

    if (widgetSequenceDebug) pu.printdLine();
    if (widgetSequenceDebug) pu.printd("DashboardSortingAndFilteringFeature");
  }

  @override
  Widget build(BuildContext context) {
    // Getting the localized strings
    LocalizedDashboardStrings lds = .new(context);

    return Column(
      crossAxisAlignment: .center,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Sorting by date/title wrapped for small screens
              Wrap(
                spacing: 8.0, // horizontal gap between buttons
                runSpacing: 4.0, // vertical gap between wrapped lines
                alignment: WrapAlignment.center,
                children: [
                  // Sorting by title
                  DashboardSortingByTitle(
                    provider: widget.provider,
                  ),
                  // Sorting by date
                  DashboardSortingByDate(
                    provider: widget.provider,
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child:
                    Text // TODO: to move
                    (
                      lds.filterByKeywordsLabel,
                      style: const TextStyle(
                        fontWeight: FontWeight.w400,
                        fontSize: 16,
                      ),
                    ),
              ),
            ],
          ),
        ),
        // Filtering by keywords
        DashboardFilteringByKeywords(
          provider: widget.provider,
          /// The context of the dashboard (context analyses or group problem-solving sessions).
          dashboardContext: widget.dashboardContext,
          dashboardCallbackFunctionToRefreshTheDashboard: widget.dashboardCallbackFunctionToRefreshTheDashboard
        ),
      ],
    );
  }
}
