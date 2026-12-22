import "dart:io";

import "package:journeyers/utils/generic/dashboard/dashboard_utils.dart";
import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata_ca.dart";
import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata_provider.dart";
import "package:localstorage/localstorage.dart";
import "package:material_ui/material_ui.dart";
import "package:flutter_test/flutter_test.dart";
import "package:path_provider_platform_interface/path_provider_platform_interface.dart";

import "package:shared_preferences/shared_preferences.dart";

import "package:journeyers/l10n/app_localizations.dart";
import "package:journeyers/pages/context_analysis/context_analysis_form.dart";
import "package:journeyers/utils/generic/testing/test_utils.dart";


void main() {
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
  group("SessionFileNameOnDesktopPlatforms Tests: \n", () {      
      testWidgets("The elevated button, for the file picker, is available to the user.", 
      (WidgetTester tester) async 
      {
        // Setting mock values for SharedPreferences
        SharedPreferences.setMockInitialValues
        ({
            // Setting a value. 
            // getApplicationFolderPath() is called in initState.
            // Otherwise a "pumpAndSettle timed out" is thrown
            "applicationFolderPath": ""
        });

        // Loading the widget
        await tester.pumpWidget
        (
          MaterialApp(
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: CAForm
              (
                provider: provider,
                caPageCallbackFunctionToRefreshThePage: (){},
                caPageCallbackFunctionToSetFocusabilityOfBottomBarItems: (_){},              
              )
            ),
          )
        );
        await tester.pumpAndSettle();

        logt("Platform", Platform.operatingSystem);

        // Verifying the button text present
        expect(find.textContaining("Click to save your data"), findsOneWidget);         
      }
      );
  });

}