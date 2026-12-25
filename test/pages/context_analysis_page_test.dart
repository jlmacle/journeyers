import "dart:io";

import "package:material_ui/material_ui.dart";

import "package:flutter_test/flutter_test.dart";

import "package:localstorage/localstorage.dart";
import "package:path_provider_platform_interface/path_provider_platform_interface.dart";
import "package:provider/provider.dart";
import "package:shared_preferences/shared_preferences.dart";

import "package:journeyers/pages/context_analysis/context_analysis_page_screen.dart";
import "package:journeyers/pages/context_analysis/context_analysis_form.dart";
import "package:journeyers/utils/generic/dashboard/dashboard_utils.dart";
import "package:journeyers/utils/generic/testing/test_utils.dart";
import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata_ca.dart";
import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata_gps.dart";
import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata_provider.dart";
import "package:journeyers/widgets/utility/dashboard/dashboard_page.dart";
import "package:journeyers/widgets/utility/process/new_process_button.dart";

void main() {
  setUp(() async {
      // to avoid No implementation found for method getApplicationDocumentsDirectory on channel plugins.flutter.io/path_provider
      final tmp = await Directory.systemTemp.createTemp("journeyers_test");
      PathProviderPlatform.instance = PathProviderPlatformRedirectForTesting(tmp.path);
    
      await initLocalStorage();
  });
  group("CAPage Tests: \n", () {
    group("CAPage: Runtime behavior\n", () {
      testWidgets(
        "First-run modal: A newly installed app should display the first-run modal,\n"
        "before starting the first context analysis.",
        (WidgetTester tester) async {
          // Setting mock values for SharedPreferences
          SharedPreferences.setMockInitialValues({
            // Setting value for first-run modal to be present,
            "wasFirstRunModalAcknowledged": false,
            // and to have the context analysis page, without the dashboard.
            "wasCASessionDataSaved": false,
          });

          // Widget wrapped in a MaterialApp because the page uses Scaffold,
          // showDialog (Navigator), and AppLocalizations
          await tester.pumpWidget
          (
            MultiProvider(
              providers: [
                ChangeNotifierProvider(create: (_) => SessionMetadataProvider<SessionMetadataCA>(storage: localStorage, storageKey: DashboardUtils.storageKeyCA, fromJson: (json) => SessionMetadataCA.fromJson(json))),
              ],
              child:
                const MaterialApp(home: CAPageScreen())
            )
          );
          // getPreferences is async and calls setState.
          // Need to pump and wait for the microtasks to finish.
          await tester.pumpAndSettle();
          // "Repeatedly calls pump with the given duration
          // until there are no longer any frames scheduled."

          // Verifying that the modal is present
          final modalFinder = find.byType(AlertDialog);
          expect(modalFinder, findsOneWidget);

          // Verifying the modal's behavior
          await tester.tap(modalFinder);
          await tester.pumpAndSettle();

          // Verifying that the modal is absent
          expect(modalFinder, findsNothing);

          // Verifying the dashboard absent
          final dashboardFinder = find.byType(DashboardPage);
          expect(dashboardFinder, findsNothing);

          // Verifying the presence of the context analysis process page
          final caProcessFinder = find.byType(CAForm);
          expect(caProcessFinder, findsOneWidget);
        },
      );

      testWidgets(
        "First-run modal: The first-run modal is not displayed when already acknowledged",
        (WidgetTester tester) async {
          // Setting mock values for SharedPreferences
          SharedPreferences.setMockInitialValues({
            // To not have the modal at startup
            "wasFirstRunModalAcknowledged": true,
            // To have the context analysis page, without the dashboard
            "wasCASessionDataSaved": false,
          });

          // Widget wrapped in a MaterialApp because the page uses Scaffold,
          // showDialog (Navigator), and AppLocalizations
          await tester.pumpWidget
          (
            MultiProvider(
              providers: [
                ChangeNotifierProvider(create: (_) => SessionMetadataProvider<SessionMetadataCA>(storage: localStorage, storageKey: DashboardUtils.storageKeyCA, fromJson: (json) => SessionMetadataCA.fromJson(json))),
              ],
              child:
                const MaterialApp(home: CAPageScreen())
            )
          );

          // getPreferences is async and calls setState.
          // Need to pump and wait for the microtasks to finish.
          await tester.pumpAndSettle();

          // Verifying the modal absent
          final modalTextFinder = find.byType(AlertDialog);
          expect(modalTextFinder, findsNothing);

          // Verifying the dashboard absent
          final dashboardFinder = find.byType(DashboardPage);
          expect(dashboardFinder, findsNothing);

          // Verifying the presence of the context analysis process page
          final caProcessFinder = find.byType(CAForm);
          expect(caProcessFinder, findsOneWidget);
        },
      );

      testWidgets(
        "No session data stored: When no session data is stored, the context analysis process page should be displayed,\n"
        "without the dashboard.",
        (tester) async {
          // Setting mock values for SharedPreferences
          SharedPreferences.setMockInitialValues({
            "wasFirstRunModalAcknowledged": true,
            "wasCASessionDataSaved": false,
          });

          // Widget wrapped in a MaterialApp because the page uses Scaffold,
          // showDialog (Navigator), and AppLocalizations
          await tester.pumpWidget
          (
            MultiProvider(
              providers: [
                ChangeNotifierProvider(create: (_) => SessionMetadataProvider<SessionMetadataCA>(storage: localStorage, storageKey: DashboardUtils.storageKeyCA, fromJson: (json) => SessionMetadataCA.fromJson(json))),
              ],
              child:
                const MaterialApp(home: CAPageScreen())
            )
          );

          // getPreferences is async and calls setState.
          // Need to pump and wait for the microtasks to finish.
          await tester.pumpAndSettle();

          // Verifying the presence of the context analysis process page
          final caProcessFinder = find.byType(CAForm);
          expect(caProcessFinder, findsOneWidget);

          // Verifying the dashboard absent
          final dashboardFinder = find.byType(DashboardPage);
          expect(dashboardFinder, findsNothing);
        },
      );

      testWidgets(
        "Data stored: New context analysis button: The context analysis page should have a button to start a new context analysis.",
        (WidgetTester tester) async {
          // Setting mock values for SharedPreferences
          SharedPreferences.setMockInitialValues({
            "wasFirstRunModalAcknowledged": true,
            "wasCASessionDataSaved": true,
          });

          // Pumping the widget
          await tester.pumpWidget
          (
            MultiProvider(
              providers: [
                ChangeNotifierProvider(create: (_) => SessionMetadataProvider<SessionMetadataCA>(storage: localStorage, storageKey: DashboardUtils.storageKeyCA, fromJson: (json) => SessionMetadataCA.fromJson(json))),
                ChangeNotifierProvider(create: (_) => SessionMetadataProvider<SessionMetadataGPS>(storage: localStorage, storageKey: DashboardUtils.storageKeyGPS, fromJson: (json) => SessionMetadataGPS.fromJson(json))),
              ],
              child:
                const MaterialApp(home: CAPageScreen())
            )
          );

          // Waiting for the preferences to be loaded
          // pumpAndSettle timed out
          // await tester.pumpAndSettle();
          await tester.pump(const Duration(seconds: 2));

          // Verifying the new process button present
          final buttonWidget = find.byType(NewProcessButton);
          expect(buttonWidget, findsOneWidget);

          // Verifying the dashboard present
          final dashboardFinder = find.byType(DashboardPage);
          expect(dashboardFinder, findsOneWidget);
        },
      );
    });
  });
}
