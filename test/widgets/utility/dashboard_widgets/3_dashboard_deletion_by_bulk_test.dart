import "dart:io";

import "package:material_ui/material_ui.dart";

import "package:flutter_test/flutter_test.dart";

import "package:localstorage/localstorage.dart";
import "package:path_provider_platform_interface/path_provider_platform_interface.dart";

import "package:journeyers/app_themes.dart";
import "package:journeyers/l10n/app_localizations.dart";
import "package:journeyers/utils/generic/dashboard/dashboard_utils.dart";
import "package:journeyers/utils/generic/testing/test_utils.dart";
import "package:journeyers/widgets/utility/dashboard/dashboard_widgets/3_dashboard_deletion_by_bulk.dart";
import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata_ca.dart";
import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata_provider.dart";


void main() {
  late SessionMetadataProvider<SessionMetadataCA> provider;
  List<String>? _pathsOfSessionsMetadataSelectedForDeletion;

  setUp(() async {
    // to avoid No implementation found for method getApplicationDocumentsDirectory on channel plugins.flutter.io/path_provider
    final tmp = await Directory.systemTemp.createTemp("journeyers_test");
    PathProviderPlatform.instance = PathProviderPlatformRedirectForTesting(tmp.path);
   
    await initLocalStorage();
    provider = SessionMetadataProvider<SessionMetadataCA>(
      storage: localStorage,
      storageKey: DashboardUtils.storageKeyCA,
      fromJson: (json) => SessionMetadataCA.fromJson(json),
    );

    _pathsOfSessionsMetadataSelectedForDeletion = [
      "path/1",
    ]; 
  });

  Widget createWidgetUnderTest({
    bool areSessionsForDeletion = true,
    String context = DashboardUtils.caContext,
  }) {
    return MaterialApp(
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: DashboardDeletionByBulk(
          provider: provider,
          areSessionsForDeletion: areSessionsForDeletion,
          pathsOfSessionsMetadataSelectedForDeletion: _pathsOfSessionsMetadataSelectedForDeletion!, 
          dashboardCallbackFunctionToRefreshTheSessionsList: () {  }, 
          dashboardCallbackFunctionToNotifyDashboardOfBulkDeletion: () {  }, 
          onAllSessionFilesDeletedContextPageCallbackFunction: () {  },
        ),
      ),
    );
  }

  group("DashboardDeletionByBulk UI Tests: \n", () {
    testWidgets("Empty selection color is transparent", (
      WidgetTester tester,
    ) async {
      _pathsOfSessionsMetadataSelectedForDeletion = [];
      await tester.pumpWidget(
        createWidgetUnderTest(areSessionsForDeletion: false),
      );

      // Checks the delete icon is transparent
      var iconDeleteFinder = find.byIcon(Icons.delete).first;
      Icon deleteIcon = tester.widget(iconDeleteFinder);
      expect(deleteIcon.color, transparent);

      // Checks if the label is transparent
      var textDeleteFinder = find.byType(Text).first;
      Text textDelete = tester.widget(textDeleteFinder);
      expect(textDelete.style?.color, transparent);
    });

    testWidgets(
      "Non empty selection has 'Delete data: n item(s)' in label, and color is red",
      (WidgetTester tester) async {
        await tester.pumpWidget(createWidgetUnderTest());

        var textDeleteFinder = find.byType(Text).first;
        Text textDelete = tester.widget(textDeleteFinder);

        // Checks if the label displays the correct count from sessionsMetadataSelectedForDeletion
        expect(textDelete.data, "Delete data: 1 item");
        // Checks if the label is red
        expect(textDelete.style?.color, red);

        // Checks the delete icon is red
        var iconDeleteFinder = find.byIcon(Icons.delete).first;
        Icon deleteIcon = tester.widget(iconDeleteFinder);
        expect(deleteIcon.color, red);
      },
    );
  });
}
