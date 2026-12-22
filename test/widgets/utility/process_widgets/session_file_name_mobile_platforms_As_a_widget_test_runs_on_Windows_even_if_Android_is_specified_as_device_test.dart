import "dart:io";

import "package:material_ui/material_ui.dart";

import "package:flutter_test/flutter_test.dart";

import "package:localstorage/localstorage.dart";
import "package:path_provider_platform_interface/path_provider_platform_interface.dart";
import "package:shared_preferences/shared_preferences.dart";

import "package:journeyers/pages/context_analysis/context_analysis_form.dart";
import "package:journeyers/utils/generic/dashboard/dashboard_utils.dart";
import "package:journeyers/utils/generic/testing/test_utils.dart";
import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata_ca.dart";
import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata_provider.dart";


void main() {
  const textFieldHintPart = "Please add the"; // todo: localisation
  TestWidgetsFlutterBinding.ensureInitialized();
  late SessionMetadataProvider<SessionMetadataCA> provider;

  setUp(() async {
    final tmp = await Directory.systemTemp.createTemp("journeyers_test");
    PathProviderPlatform.instance = PathProviderPlatformRedirectForTesting(tmp.path);
    await initLocalStorage(); 

    provider = SessionMetadataProvider<SessionMetadataCA>(
      storage: localStorage,
      storageKey: DashboardUtils.storageKeyCA,
      fromJson: (json) => SessionMetadataCA.fromJson(json),
    );
  });

  group("SessionFileNameOnMobilePlatforms Tests: \n", () {
    // Important: As a widget test, runs on Windows, even if Android is selected as a device.
    testWidgets(
      "On mobile: The button to call the folder picker is available to the user, when the user didn't select of folder for its files yet.",
      (WidgetTester tester) async {
        // Setting mock values for SharedPreferences
        SharedPreferences.setMockInitialValues({
          // Setting to "" to have the folder picker
          "applicationFolderPath": "",
        });

        // Loading the widget
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: CAForm(
                provider: provider,
                caPageCallbackFunctionToRefreshThePage: () {},
                caPageCallbackFunctionToSetFocusabilityOfBottomBarItems: (_) {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        logt("Platform", Platform.operatingSystem);

        if (Platform.isAndroid || Platform.isIOS) {
          // Verifying the text field absent
          expect(find.textContaining(textFieldHintPart), findsNothing);

          // Verifying the elevated button present
          expect(find.byType(ElevatedButton), findsOneWidget);
        }
      },
    );

    // Important: As a widget test, runs on Windows, even if Android is selected as a device.
    testWidgets(
      "On mobile: The text field is available for the user to enter the file name, when the user did select a folder for its files.",
      (WidgetTester tester) async {
        // Setting mock values for SharedPreferences
        SharedPreferences.setMockInitialValues({
          // Setting to "a/path" to not have the folder picker
          "applicationFolderPath": "a/path",
        });

        // Loading the widget
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: CAForm(
                provider: provider,
                caPageCallbackFunctionToRefreshThePage: () {},
                caPageCallbackFunctionToSetFocusabilityOfBottomBarItems: (_) {},
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        logt("Platform: ${Platform.operatingSystem}");

        if (Platform.isAndroid || Platform.isIOS) {
          // Verifying the elevated button absent
          expect(find.byType(ElevatedButton), findsNothing);

          // Verifying the text field present
          expect(find.textContaining(textFieldHintPart), findsOneWidget);
        }
      },
    );
  });
}
