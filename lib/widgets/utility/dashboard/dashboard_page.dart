import "package:collection/collection.dart";

import "package:material_ui/material_ui.dart";

import "package:provider/provider.dart";

import "package:journeyers/app_themes.dart";
import "package:journeyers/debug_constants.dart";
import "package:journeyers/l10n/app_localizations.dart";
import "package:journeyers/l10n/localized_dashboard_strings.dart";
import "package:journeyers/utils/generic/dashboard/dashboard_utils.dart";
import "package:journeyers/utils/generic/dev/type_defs.dart";
import "package:journeyers/utils/generic/dev/utility_classes_import.dart";
import "package:journeyers/utils/generic/sheets_and_overlays/sheets_and_overlays_utils.dart";
import "package:journeyers/widgets/utility/dashboard/dashboard_helper_functions.dart";
import "package:journeyers/widgets/utility/dashboard/dashboard_widgets/1_dashboard_title.dart";
import "package:journeyers/widgets/utility/dashboard/dashboard_widgets/2_dashboard_filtering_and_sorting_feature.dart";
import "package:journeyers/widgets/utility/dashboard/dashboard_widgets/3_dashboard_deletion_by_bulk.dart";
import "package:journeyers/widgets/utility/dashboard/dashboard_widgets/4_dashboard_sessions_list_item.dart";
import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata.dart";
import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata_ca.dart";
import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata_gps.dart";
import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata_provider.dart";


/// {@category Utility widgets}
/// {@category Dashboard}
/// For the context analyses, the extension is "CSV".
/// For the group problem-solvings, the extension is "TXT".
class DashboardPage extends StatefulWidget {
  /// The context of the dashboard (context analyses or group problem-solving sessions).
  final String dashboardContext;

  /// The [SessionMetadataProvider] instance for the dashboard.
  final SessionMetadataProvider<SessionMetadata>? provider;

  /// A callback function called if all session data is deleted from the dashboard, and used to pass from the dashboard to a new session process.
  final VoidCallback onAllSessionFilesDeletedContextPageCallbackFunction;

  /// A callback function called when session data is retrieved before edition.
  final OnRetrievedSessionDataBeforeEditionCallbackFunctionType
  onRetrievedSessionDataBeforeEditionCallbackFunction;

  const DashboardPage({
    super.key,
    required this.provider,
    required this.dashboardContext,
    required this.onAllSessionFilesDeletedContextPageCallbackFunction,
    required this.onRetrievedSessionDataBeforeEditionCallbackFunction,
  });

  @override
  State<DashboardPage> createState() => DashboardPageState();
}

class DashboardPageState extends State<DashboardPage> {

  // ─── PREFERENCES and DATA RETRIEVAL related data and methods ───────────────────────────────────────

  @override
  void didUpdateWidget(covariant DashboardPage oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widgetSequenceDebug) pu.printdLine();
    if (widgetSequenceDebug) pu.printd("DashboardPage: didUpdateWidget");

    _pathsOfSessionsMetadataSelectedForDeletion.clear();
   
  }

  @override
  void initState() {
    super.initState();

    if (widgetSequenceDebug) pu.printdLine();
    if (widgetSequenceDebug) pu.printd("DashboardPage");

    _pathsOfSessionsMetadataSelectedForDeletion.clear();
   }

  // ─── DELETION OF SINGLE SESSION DATA related data and methods ───────────────────────────────────────
  List<String> _pathsOfSessionsMetadataSelectedForDeletion = [];  

  // ─── EDITION OF SESSION DATA ───────────────────────────────────────
  final TextEditingController _titleTec = .new();
  final TextEditingController _kwsTec = .new();

  @override
  void dispose() {
    _titleTec.dispose();
    _kwsTec.dispose();
    super.dispose();
  }

  // Method used to update the session title
  Future<void> _sessionTitleUpdate(SessionMetadata sessionMetadata,String newTitle) async {
    // Getting the localized strings
    LocalizedDashboardStrings lds = .new(context);
    String previousTitle = sessionMetadata.title;
    sessionMetadata.setTitle(newTitle);     
    await widget.provider?.addOrUpdateSessionMetadata(sessionMetadata);

    if (!mounted) return;
    // Notifying success
    if (previousTitle.trim() != newTitle.trim()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(lds.snackbarMessageTitleUpdated),
          duration: const Duration(seconds: 2),
        ),
      );
    }
    setState(() {
      
    });
  }

  // Method used to update the session title
  Future<void> _sessionKeywordsUpdate(SessionMetadata sessionMetadata,Set<String> newKeywords) async {
    print("_sessionKeywordsUpdate");
    // Getting the localized strings
    LocalizedDashboardStrings lds = .new(context);
    Set<String> previousKeywords = sessionMetadata.keywords;
    print("previousKeywords: $previousKeywords");
    print("newKeywords: $newKeywords");
    sessionMetadata.setKeywords(newKeywords);     
    await widget.provider?.addOrUpdateSessionMetadata(sessionMetadata);

    if (!mounted) return;
    // Notifying success
    bool equalSets = const SetEquality<String>().equals(previousKeywords, newKeywords);
    print("equalSets: $equalSets");
    if (!equalSets) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(lds.snackbarMessageKeywordsUpdated),
          duration: const Duration(seconds: 2),
        ),
      );
    }
    setState(() {
      
    });
  }


  // Method used to refresh the dashboard page
  void _refreshDashboard() {
    setState(() {});
  }

  // ─── SESSION LIST ───────────────────────────────────────
  // Builds the sliver displaying the given sessions
  Widget _buildSessionsSliver(BuildContext context, List<dynamic>? filteredSortedMetadataList) {
    LocalizedDashboardStrings lds = .new(context);

    return SliverPadding(
      padding: const EdgeInsets.only(bottom: 0),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate((context, index) {
          SessionMetadata sessionMetadata = filteredSortedMetadataList![index];
          final String filePath = sessionMetadata.filePath;

          return SessionsListItem(
            sessionMetadata: sessionMetadata,
            sessionDataIndex: index,
            dashboardContext: widget.dashboardContext,
            isChecked: _pathsOfSessionsMetadataSelectedForDeletion.contains(filePath),
            onCheckboxChangedCallbackFunction: (bool? value) {
              setState(() {
                if (value == true) {
                  _pathsOfSessionsMetadataSelectedForDeletion.add(filePath);
                } else {
                  _pathsOfSessionsMetadataSelectedForDeletion.remove(filePath);
                  print("SessionsListItem: after remove: _sessionsMetadataSelectedForDeletion: $_pathsOfSessionsMetadataSelectedForDeletion");

                }
              });
            },
            onEditTitleCallbackFunction: () => showEditSheet(
              context: context,
              textEditingController: _titleTec,
              textFieldKey: const Key("titleDashboardEditField"),
              textFieldStartValue: sessionMetadata.title,
              textFieldLabelText:
                  AppLocalizations.of(
                    context,
                  )?.dashboard_edit_title_sheet_label_text ??
                  "Issue with the l10n for the 'Edit Title' label text",
              textFieldLabelStyle: const TextStyle(color: black),
              textFiedHint: Text(
                AppLocalizations.of(
                      context,
                    )?.dashboard_edit_title_sheet_text_field_hint ??
                    "Issue with the l10n for the 'Title Edition' text field hint",
              ),
              errorTextTriggerFunction: ({required String value}) async {return false;},
              errorTextTriggerFunctionParameter: _titleTec.text.trim(),
              textFieldErrorText:
                  AppLocalizations.of(
                    context,
                  )?.dashboard_edit_title_error_empty_title ??
                  "Issue with the l10n for the 'Title cannot be empty' error message",
              onConfirmSuccessfulCallbackFunction: (String value) async {
                // New title from the controller
                final String newTitle = _titleTec.text.trim();

                // Performing async work outside of setState
                // Updating session data
                await _sessionTitleUpdate(sessionMetadata, newTitle);

                if (!context.mounted) return;
                // Closing the modal sheet
                Navigator.pop(context);
              },
              elevatedButtonText:
                  AppLocalizations.of(context)?.save_button_text ??
                  "Issue with the l10n for the save_button text",
              elevatedButtonStyle: const TextStyle(color: black),
            ),
            onEditKeywordsCallbackFunction: () => showEditSheet(
              context: context,
              textEditingController: _kwsTec,
              textFieldKey: const Key("kwsDashboardEditField"),
              textFieldStartValue: sessionMetadata.keywords.join(", "),
              textFieldLabelText:
                   AppLocalizations.of(
                    context,
                  )?.dashboard_edit_keywords_sheet_label_text ??
                  "Issue with the l10n for the 'Keywords Edition' label text",              
              textFieldLabelStyle: const TextStyle(color: black),
              textFiedHint: Text(
                 AppLocalizations.of(
                    context,
                  )?.dashboard_edit_keywords_sheet_text_field_hint ??
                  "Issue with the l10n for the 'Keywords Edition' text field hint",
              ),
              errorTextTriggerFunction: ({required String value}) async { return false;},
              errorTextTriggerFunctionParameter: "",
              textFieldErrorText:"",
              onConfirmSuccessfulCallbackFunction: (String value) async {
                // New keywords from the controller
                final Set<String> newKeywords = _kwsTec.text
                                            .split(",")
                                            .map((e) => e.trim())
                                            .where((e) => e.isNotEmpty)
                                            .toSet();

                // Performing async work outside of setState
                // Updating session data
                await _sessionKeywordsUpdate(sessionMetadata, newKeywords);

                if (!context.mounted) return;
                // Closing the modal sheet
                Navigator.pop(context);
              },
              elevatedButtonText:
                  AppLocalizations.of(context)?.save_button_text ??
                  "Issue with the l10n for the save_button text",
              elevatedButtonStyle: const TextStyle(color: black),
            ),
            
            onEditPressedCallbackFunction: () {
              if (widget.dashboardContext == DashboardUtils.caContext) {
                retrieveCASessionData(
                  context: context,
                  dashboardContext: DashboardUtils.caContext,
                  sessionMetadata: sessionMetadata as SessionMetadataCA,
                  filePathWhenEdition: filePath,
                  onRetrievedCASessionDataBeforeEditionCallbackFunction: widget
                      .onRetrievedSessionDataBeforeEditionCallbackFunction,
                );
              } else if (widget.dashboardContext ==
                  DashboardUtils.gpsContext) {
                  retrieveGPSSessionData(
                    dashboardContext: DashboardUtils.gpsContext,
                    sessionMetadata: sessionMetadata as SessionMetadataGPS,
                    filePathWhenEdition: filePath,
                    onRetrievedGPSSessionDataBeforeEditionCallbackFunction: widget
                        .onRetrievedSessionDataBeforeEditionCallbackFunction,
                  );
              } else {
                throw Exception("Unknown context: ${widget.dashboardContext}");
              }
            },
            onRetrievedSessionDataBeforeEditionCallbackFunction:
                ({
                  required String dashboardContext,
                  required bool isSessionDataBeingEdited,
                  required Object dtoWhenEdition,
                  required String fileNameWithoutExtensionWhenEdition,
                  required String titleWhenEdition,
                  required Set<String> keywordsWhenEdition,
                  String? linkToExternalNotesWhenEdition,
                  required String filePathWhenEdition,
                }) {
                  if (widget.dashboardContext == DashboardUtils.caContext) {
                    widget.onRetrievedSessionDataBeforeEditionCallbackFunction(
                      dashboardContext: DashboardUtils.caContext,
                      isSessionDataBeingEdited: isSessionDataBeingEdited,
                      titleWhenEdition: titleWhenEdition,
                      keywordsWhenEdition: keywordsWhenEdition,
                      dtoWhenEdition: dtoWhenEdition,
                      linkToExternalNotesWhenEdition:
                          linkToExternalNotesWhenEdition,
                      fileNameWithoutExtensionWhenEdition:
                          fileNameWithoutExtensionWhenEdition,
                      filePathWhenEdition: filePathWhenEdition,
                    );
                  } else if (widget.dashboardContext ==
                      DashboardUtils.gpsContext) {
                    widget.onRetrievedSessionDataBeforeEditionCallbackFunction(
                      dashboardContext: DashboardUtils.gpsContext,
                      isSessionDataBeingEdited: isSessionDataBeingEdited,
                      titleWhenEdition: titleWhenEdition,
                      keywordsWhenEdition: keywordsWhenEdition,
                      dtoWhenEdition: dtoWhenEdition,
                      fileNameWithoutExtensionWhenEdition:
                          fileNameWithoutExtensionWhenEdition,
                      filePathWhenEdition: filePathWhenEdition,
                    );
                  }
                },
            onDeleteCallbackFunction: () async {
              // removing the file
              await widget.provider?.removeSessionMetadataWithFilePath(filePath);
              // if empty list, ca page refresh
              if (widget.provider?.completeMetadataList.isEmpty ?? true) {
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
              }

              // displaying an informational message
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(lds.snackbarMessageDataDeleted),
                  duration: const Duration(seconds: 2),
                ),
              );
            }
          );
        }, childCount: filteredSortedMetadataList?.length ?? 0),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    print("DashboardPageState: build: _sessionsMetadataSelectedForDeletion: $_pathsOfSessionsMetadataSelectedForDeletion");

    List<SessionMetadata> filteredSortedMetadataList;

    if (widget.dashboardContext == DashboardUtils.caContext) {
      print("m.displayedMetadataList.toList(): CA");
      filteredSortedMetadataList 
          = context.select((SessionMetadataProvider<SessionMetadataCA> m) => m.displayedMetadataList.toList());
      print("filteredSortedMetadataList: $filteredSortedMetadataList");
    }
    else if (widget.dashboardContext == DashboardUtils.gpsContext) {
      print("m.displayedMetadataList.toList(): GPS");
      filteredSortedMetadataList 
          = context.select((SessionMetadataProvider<SessionMetadataGPS> m) => m.displayedMetadataList.toList());  
      print("filteredSortedMetadataList: $filteredSortedMetadataList");  
    }
    else {
      throw Exception("Unexpected context: ->${widget.dashboardContext}<-");
    }
    
    return Scaffold(
      body: 
      CustomScrollView(
        key: const Key("dashboard-scrollview"),
        // Using a CustomScrollView to coordinate the fade effect
        slivers: [
          // Static heading (Scrolls away normally)
          // TODO: the sliver code to clean eventually

          // DASHBOARD TITLE
          SliverToBoxAdapter(
            child: DashboardTitle(
              title:
                  AppLocalizations.of(context)?.ca_dashboard_title ??
                  "Issue with the dashboard title",
            ),
          ),

          // DASHBOARD FILTERING FEATURES
          SliverToBoxAdapter(
            child: DashboardSortingAndFilteringFeature(
              /// The context of the dashboard (context analyses or group problem-solving sessions).
              dashboardContext: widget.dashboardContext,
              provider: widget.provider,              
              dashboardCallbackFunctionToRefreshTheDashboard: () {
                _refreshDashboard();
              }
            ),
          ),

          // BULK DELETION
          SliverToBoxAdapter(
            child: DashboardDeletionByBulk(
              provider: widget.provider,
              areSessionsForDeletion:
                  _pathsOfSessionsMetadataSelectedForDeletion.isNotEmpty,
              pathsOfSessionsMetadataSelectedForDeletion:
                  _pathsOfSessionsMetadataSelectedForDeletion,
              dashboardCallbackFunctionToRefreshTheSessionsList:
                        _refreshDashboard, 
              dashboardCallbackFunctionToNotifyDashboardOfBulkDeletion: () {  
                            _pathsOfSessionsMetadataSelectedForDeletion.clear();
              },
              onAllSessionFilesDeletedContextPageCallbackFunction: widget.onAllSessionFilesDeletedContextPageCallbackFunction
            ),
          ),

          // Divider
          const SliverToBoxAdapter(child: Divider()),

          // Session List (rebuilt by the provider through a Consumer)
          _buildSessionsSliver(context, filteredSortedMetadataList),
        ],
      ),
    );
  }
}