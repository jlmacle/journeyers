import "package:journeyers/app_themes.dart";
import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata.dart";
import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata_provider.dart";
import "package:material_ui/material_ui.dart";

import "package:journeyers/debug_constants.dart";
import "package:journeyers/l10n/localized_dashboard_strings.dart";
import "package:journeyers/utils/generic/dev/utility_classes_import.dart";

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

  @override
  void initState() {
    super.initState();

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
                  icon: const Icon(
                    semanticLabel: "",
                    Icons.calendar_today,
                    color: black,
                  ),
                  label: Text(
                    semanticsLabel: "",
                    "${lds.sortByDateLabel} (${isSortedNewestFirst ? "Oldest first": "Newest first" })",
                    style: const TextStyle(fontWeight: FontWeight.w400, fontSize: 16, color: black),
                  ),
                ),    
    );
  }
}
