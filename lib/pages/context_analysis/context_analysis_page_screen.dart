import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata_ca.dart";
import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata_provider.dart";
import "package:material_ui/material_ui.dart";

import "package:journeyers/app_themes.dart";
import "package:journeyers/debug_constants.dart";
import "package:journeyers/l10n/localized_ca_other_strings.dart";
import "package:journeyers/pages/context_analysis/context_analysis_process_widgets/dto_ca_form.dart";
import "package:journeyers/utils/generic/dashboard/dashboard_utils.dart";
import "package:journeyers/utils/generic/dev/utility_classes_import.dart";
import "package:journeyers/utils/generic/dev/placeholder_functions.dart";
import "package:journeyers/l10n/app_localizations.dart";
import "package:journeyers/pages/context_analysis/context_analysis_form.dart";
import "package:journeyers/utils/generic/accessibility/accessibility_utils.dart";
import "package:journeyers/utils/generic/testing/test_utils.dart";
import "package:journeyers/utils/project_specific/global_keys/global_keys.dart";
import "package:journeyers/widgets/utility/dashboard/dashboard_page.dart";
import "package:journeyers/widgets/utility/process/new_process_button.dart";
import "package:provider/provider.dart";


/// {@category Pages}
/// {@category Context analysis}
/// The root page for the context analysis sessions.
/// The context analysis page embeds a [DashboardPage] widget and/or a [CAForm] widget.
class CAPageScreen extends StatefulWidget 
{
  /// The [SessionMetadataProvider] instance for the dashboard.
  // final SessionMetadataProvider<SessionMetadata> provider;

  /// An "expansion tile folded/unfolded"-related callback function for the parent widget, to enhance the tab navigation.
  final ValueChanged<bool> homepageCallbackFunctionToSetFocusabilityOfBottomBarItems;

  const CAPageScreen
  ({
    super.key,
    this.homepageCallbackFunctionToSetFocusabilityOfBottomBarItems = placeHolderVoidFunctionBool
  });

  @override
  State<CAPageScreen> createState() => CAPageScreenState();
}

class CAPageScreenState extends State<CAPageScreen> 
{ 
  late SessionMetadataProvider provider;


  // ─── EDITION related data ───────────────────────────────────────
  // Values for the CA Form at edition time
  DTOCAForm? _dtoCAFormWhenEdition;
  // Value for the file name (without extension) at edition time 
  String _fileNameWithoutExtensionWhenEdition = "";
  // Value for the title at edition time
  String _titleWhenEdition = "";
  // Values for the keywords at edition time
  Set<String> _keywordsWhenEdition = {};
  // Value for the link to the external notes at edition time
  String? _linkToExternalNotesWhenEdition = "";
  // Value for the file path at edition time
  String _filePathWhenEdition = "";

  // if an edition is in progress
  bool _isSessionDataBeingEdited = false;

  // ─── PROVIDER related data and methods ───────────────────────────────────────
  // late SessionMetadataProvider<SessionMetadataCA> providerCA;

  Future<void> _loadData() async {
    // Loading stored metadata list and keyword set building
    await provider.loadStoredMetadataListAndBuildKeywordSet();
  }

  // ─── RUNTIME DATA related data and methods ───────────────────────────────────────

  // if runtime data is being loaded
  bool _runtimeDataLoading = true;
  // if the modal was acknowledged at app first run 
  bool? _firstRunModalAcknowledged;
  // if context analysis data is stored 
  bool? _caSessionDataSaved;

  // Method used to get stored run-time data
  getRuntimeData() async 
  {
    logr("CAPAge: getRuntimeData()");

    _firstRunModalAcknowledged = await rtdu.wasFirstRunModalAcknowledged();
    _caSessionDataSaved = await rtdu.wasSessionDataSaved(context: DashboardUtils.caContext);
    setState(() {_runtimeDataLoading = false;});

    logr("CAPAge: _firstRunModalAcknowledged: $_firstRunModalAcknowledged");
    logr("CAPAge: _caSessionDataSaved: $_caSessionDataSaved");

    // IF FIRST-RUN MODAL NOT ACKNOWLEDGED:
    // (Modal displayed at app installation time)
    if ((_firstRunModalAcknowledged == false) && mounted) 
    {
      showDialog
      (
        context: context,
        builder: (BuildContext context) 
        {
          // Getting the localized strings
          LocalizedCAOtherStrings los= .new(context);

          return 
          AlertDialog
          (
            contentPadding: const EdgeInsets.only(top: 25),
            content: 
            Focus
            (
              child: 
              TextButton
              (
                onPressed: () async
                {
                  // Run-time data: modal acknowledged stored
                  await rtdu.saveFirstRunModalAcknowledgement(wasAcknowledged: true);

                  if (!context.mounted) return;
                  // Closing dialog
                  Navigator.pop(context);
                },
                child: 
                Padding
                (
                  padding: const EdgeInsets.only(bottom: 24.0),
                  child: Text
                  (
                    los.caAppStartMessage,
                    semanticsLabel: removeNewLines(los.caAppStartMessage),
                    textAlign: TextAlign.center,                                          
                    style: dialogStyle, 
                  ),
                ),
              ),
            ),
          );
        },
      );
    }
  }

  // ─── METHODS USED TO REFRESH VIEWS ───────────────────────────────────────

  // Used in DashboardDeletionByBulk.
  // Method used to refresh the page from dashboard to context analysis process, 
  // after all session files have been deleted
  void onAllSessionFilesDeleted() 
  {
    logd("CAPage: onAllSessionFilesDeleted");

    setState(() {
      // to reset the display to CAProcess only
      _caSessionDataSaved = false;
    });
  }

  // Method used to refresh the page from context analysis process to dashboard, 
  // after process data has been saved
  void _onDataSaved() 
  {
    setState(() {
      // To have the dashboard displayed
      _caSessionDataSaved = true;
    });
  }

  // ─── METHODS USED TO EDIT SESSION DATA ───────────────────────────────────────

  // Method used to edit a session data
  void _onEditSessionData
  ({
    required String dashboardContext,
    required bool isSessionDataBeingEdited, 
    required String titleWhenEdition, 
    required Set<String> keywordsWhenEdition,
    required DTOCAForm? dtoCAFormWhenEdition, 
    String? linkToExternalNotesWhenEdition,
    required String fileNameWithoutExtensionWhenEdition,    
    required String filePathWhenEdition
  })
  {
    loge("CAPage: onEditSessionData");

    setState(() {
      // To have the CAProcess widget loaded with the values to edit
      _caSessionDataSaved = false;

      // Loading the CA Process with the values to edit
      _isSessionDataBeingEdited = isSessionDataBeingEdited;
      _titleWhenEdition  = titleWhenEdition;
      _keywordsWhenEdition = keywordsWhenEdition;
      _dtoCAFormWhenEdition = dtoCAFormWhenEdition;
      _linkToExternalNotesWhenEdition = linkToExternalNotesWhenEdition;
      _fileNameWithoutExtensionWhenEdition = fileNameWithoutExtensionWhenEdition;
      _filePathWhenEdition = filePathWhenEdition;
    });
  }

  // ─── FOCUS NODE related data and methods ───────────────────────────────────────
  final FocusNode _caProcessFocusNode = .new();

  @override
  void dispose() 
  {
    _caProcessFocusNode.dispose();
    super.dispose();
  } 

  @override
  void didUpdateWidget(covariant CAPageScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widgetSequenceDebug) pu.printdLine();
    if (widgetSequenceDebug) pu.printd("CAPage: didUpdateWidget");
  }

  @override
  void initState() 
  {
    super.initState();
    
    if (widgetSequenceDebug) pu.printdLine();
    if (widgetSequenceDebug) pu.printd("CAPage");

    // Ref: listen: false is necessary to be able to call Provider.of inside [State.initState] 
    provider = Provider.of<SessionMetadataProvider<SessionMetadataCA>>(context, listen: false);

    // loading the data (microtask to let the build finish before the notifyListeners call)
    Future.microtask(_loadData);
    
    // Getting the values for _firstRunModalAcknowledged, _caSessionDataSaved
    getRuntimeData();

  }  

  @override
  Widget build(BuildContext context) 
  {
    return 
    Scaffold
    (
      body: 
      Column
      (
        mainAxisAlignment: MainAxisAlignment.start,
        children: 
        [
          // RUNTIME DATA LOADING: Circular progress indicator while runtime data is loading
          if (_runtimeDataLoading)
            const Center(child: RepaintBoundary(child: CircularProgressIndicator()))

          // OR RUNTIME DATA LOADED
          else ...
          [
            // IF CA DATA STORED: Checking if context analysis session data has been stored
            if (_caSessionDataSaved!) ...
            [
              // If so, a screen-wide rectangle, with an invite to start a new context analysis
              NewProcessButton
              ( 
                dashboardContext: DashboardUtils.caContext, 
                buttonText: AppLocalizations.of(context)?.ca_new_process_button ?? "Issue with the text inviting to click to start a new context analysis.",
                onNewProcessButtonPressedCAPageCallbackFunction: 
                () 
                {
                  // Reset of edition-related data
                  _titleWhenEdition = "";
                  _keywordsWhenEdition = {};
                  _linkToExternalNotesWhenEdition = "";
                  _dtoCAFormWhenEdition = DTOCAForm();
                  _fileNameWithoutExtensionWhenEdition = "";
                  // To display the CAProcess page, without the dashboard
                  setState(() { _caSessionDataSaved = false;});
                },
              ),

              // and the session data dashboard in the remaining space
              Expanded
              (
                // todo: to clean (dtoCAFormWhenEdition)
                child: DashboardPage
                (
                  dashboardContext: DashboardUtils.caContext,
                  provider: provider,
                  onAllSessionFilesDeletedContextPageCallbackFunction: onAllSessionFilesDeleted,
                  onRetrievedSessionDataBeforeEditionCallbackFunction: 
                  ({
                    required String dashboardContext,
                    required bool isSessionDataBeingEdited, 
                    required Object dtoWhenEdition, 
                    required String fileNameWithoutExtensionWhenEdition, 
                    required String titleWhenEdition, 
                    required Set<String> keywordsWhenEdition,
                    String? linkToExternalNotesWhenEdition,
                    required String filePathWhenEdition
                  }) 
                    => _onEditSessionData
                    (
                      dashboardContext: DashboardUtils.caContext,
                      isSessionDataBeingEdited: true, 
                      titleWhenEdition: titleWhenEdition, 
                      keywordsWhenEdition: keywordsWhenEdition,
                      dtoCAFormWhenEdition: dtoWhenEdition as DTOCAForm, 
                      linkToExternalNotesWhenEdition: linkToExternalNotesWhenEdition,
                      fileNameWithoutExtensionWhenEdition: fileNameWithoutExtensionWhenEdition,
                      filePathWhenEdition: filePathWhenEdition
                    )                
                )
              ),
            ]

            // OR CA DATA NOT STORED
            else
            // if no context analysis data has been stored, the context analysis process is displayed
            Expanded
            (
              child: 
              Padding
              (
                padding: const EdgeInsets.all(15.0),
                child: 
                Focus
                (
                  focusNode: _caProcessFocusNode,
                  child: CAForm
                  (
                    key: caProcessKey, 
                    provider: provider,
                    isSessionDataBeingEdited: _isSessionDataBeingEdited,  
                    titleWhenEdition: _titleWhenEdition, 
                    keywordsWhenEdition:  _keywordsWhenEdition, 
                    dtoCAFormWhenEdition: _dtoCAFormWhenEdition, 
                    linkToExternalNotesWhenEdition: _linkToExternalNotesWhenEdition,
                    fileNameWithoutExtensionWhenEdition: _fileNameWithoutExtensionWhenEdition, 
                    filePathWhenEdition: _filePathWhenEdition,
                    caPageCallbackFunctionToRefreshThePage: _onDataSaved, 
                    caPageCallbackFunctionToSetFocusabilityOfBottomBarItems: widget.homepageCallbackFunctionToSetFocusabilityOfBottomBarItems
                  ),
                ),
              ),
            )
          ],
        ],
      ),
    );
  }
}
