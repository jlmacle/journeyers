
import "dart:io";

import "package:material_ui/material_ui.dart";

import "package:flutter_test/flutter_test.dart";

import "package:localstorage/localstorage.dart";

import "package:journeyers/debug_constants.dart";
import "package:journeyers/l10n/app_localizations.dart";
import "package:journeyers/utils/generic/dashboard/dashboard_utils.dart";
import "package:journeyers/utils/generic/testing/test_utils.dart";
import "package:journeyers/widgets/utility/dashboard/dashboard_widgets/2_dashboard_filtering_and_sorting_feature.dart";
import "package:journeyers/widgets/utility/dashboard/dashboard_widgets/2a_dashboard_sorting_by_title.dart";
import "package:journeyers/widgets/utility/dashboard/dashboard_widgets/2b_dashboard_sorting_by_date.dart";
import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata_ca.dart";
import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata_gps.dart";
import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata_provider.dart";
import "package:path_provider_platform_interface/path_provider_platform_interface.dart";
import "package:provider/provider.dart";

void main() {
  group("DashboardFilteringFeature Widget Tests: \n", () {
    late SessionMetadataProvider<SessionMetadataCA> provider;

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
    });

    // Helper to wrap the widget under test
    Widget createWidgetUnderTest() {
      return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SessionMetadataProvider<SessionMetadataCA>(storage: localStorage, storageKey: DashboardUtils.storageKeyCA, fromJson: (json) => SessionMetadataCA.fromJson(json))),
        ChangeNotifierProvider(create: (_) => SessionMetadataProvider<SessionMetadataGPS>(storage: localStorage, storageKey: DashboardUtils.storageKeyGPS, fromJson: (json) => SessionMetadataGPS.fromJson(json))),
      ],
      child:
      MaterialApp(
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale(testingLocaleOption),
        home: Scaffold(
          body: DashboardSortingAndFilteringFeature(
            dashboardContext: DashboardUtils.caContext,
            provider: provider, 
            dashboardCallbackFunctionToRefreshTheDashboard: () {  },
          ),
        ),
      )
      );
    }

    testWidgets("Wraps sorting widgets inside a Wrap widget", (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(createWidgetUnderTest());

      // Checks for Wrap widget
      final wrapFinder = find.byType(Wrap).first;
      expect(wrapFinder, findsOneWidget);

      // Verifies sorting widgets are children of the Wrap
      expect(
        find.descendant(
          of: wrapFinder,
          matching: find.byType(DashboardSortingByTitle),
        ),
        findsOneWidget,
      );

      expect(
        find.descendant(
          of: wrapFinder,
          matching: find.byType(DashboardSortingByDate),
        ),
        findsOneWidget,
      );

    });
  });
}
