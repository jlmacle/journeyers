import "package:journeyers/app_themes.dart";
import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata.dart";
import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata_ca.dart";
import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata_provider.dart";
import "package:material_ui/material_ui.dart";

import "package:journeyers/debug_constants.dart";
import "package:journeyers/l10n/localized_dashboard_strings.dart";
import "package:journeyers/utils/generic/dev/utility_classes_import.dart";

/// {@category Utility widgets}
/// {@category Dashboard}
/// A widget handling the sorting by title of session data.
class DashboardSortingByTitle extends StatefulWidget {

  /// The [SessionMetadataProvider] instance for the dashboard.
  final SessionMetadataProvider<SessionMetadata> provider;

  const DashboardSortingByTitle({
    super.key,
    required this.provider,
  });

  @override
  State<DashboardSortingByTitle> createState() =>
      _DashboardSortingByTitleState();
}

class _DashboardSortingByTitleState extends State<DashboardSortingByTitle> {

  // sorting
  bool? isSortedAtoZ;

  @override
  void initState() {
    super.initState();

    if (widgetSequenceDebug) pu.printdLine();
    if (widgetSequenceDebug) pu.printd("DashboardSortingByTitle");
  }

  @override
  Widget build(BuildContext context) {
    // Getting the localized strings
    LocalizedDashboardStrings lds = .new(context);

    return Semantics(
      // To have the change voiced when the re-build occurs
      liveRegion: true,
      label:
          "${lds.sortByTitleLabel} (${(isSortedAtoZ?? true) ? "A to Z" : "Z to A" })",
      // child: TextButton.icon(
      //   onPressed: () async {
      //     _isAscendingTitle = !_isAscendingTitle;
      //     // Updating the widget UI
      //     setState(() {});

      //     // Sorting
      //     // await _sortSessionsByTitle();
      //     if (widget.dashboardContext == DashboardUtils.caContext) {
      //       await providerCA.updateSortAtoZAndNotifyListeners(isSortedAtoZ: !_isAscendingTitle);
      //     } else if (widget.dashboardContext == DashboardUtils.gpsContext) {
      //       // providerGPS
      //     }


      //     // Updating the sessions list UI
      //     widget.dashboardCallbackFunctionToRefreshTheSessionsList();
      //   },
      //   icon: const Icon(Icons.sort_by_alpha, semanticLabel: "", color: Colors.black),
      //   label: Text(
      //     semanticsLabel: "",
      //     "${lds.sortByTitleLabel} (${_isAscendingTitle ? "Z to A" : "A to Z"})",
      //     // TODO: style to externalize
      //     style: const TextStyle(fontWeight: FontWeight.w400, fontSize: 16),
      //   ),
      // ),
    
      child: TextButton.icon (
                onPressed: () async { 
                  await widget.provider.updateSortAtoZAndNotifyListeners(isSortedAtoZ: (isSortedAtoZ?? true)); 
                  setState(() {
                    isSortedAtoZ = !(isSortedAtoZ?? true);
                  });                    
                }, 
                icon: const Icon(Icons.sort_by_alpha, semanticLabel: "", color: black),
                label: Text(
                  semanticsLabel: "",
                  "${lds.sortByTitleLabel} (${(isSortedAtoZ?? true) ? "A to Z" : "Z to A" })",
                  style: const TextStyle(fontWeight: FontWeight.w400, fontSize: 16, color: black),
                ),
              )
              
    
    
    );
  }
}
