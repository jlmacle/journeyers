import "package:journeyers/utils/generic/testing/test_utils.dart";
import "package:material_ui/material_ui.dart" hide DateUtils;

import "package:flutter_test/flutter_test.dart";

import "package:intl/date_symbol_data_local.dart";

import "package:journeyers/debug_constants.dart";
import "package:journeyers/l10n/app_localizations.dart";
import "package:journeyers/l10n/localized_dashboard_strings.dart";
import "package:journeyers/utils/generic/dashboard/dashboard_utils.dart";
import "package:journeyers/utils/generic/date/date_utils.dart";
import "package:journeyers/utils/generic/dev/test_externalized_strings.dart";
import "package:journeyers/widgets/utility/dashboard/dashboard_widgets/4_dashboard_sessions_list_item.dart";
import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata_ca.dart";
import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata_gps.dart";


void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  var title = "Legacy";
  var date = "March 20, 2026 4:51 PM";
  var keywordsListKw1Kw2 = {"Kw", "Kw2"};

  // Data for the test
  late SessionMetadataGPS testMetadataGPS ;
  late SessionMetadataCA testMetadataCA ;

  setUp(() async {
    // to avoid LocaleDataException: Locale data has not been initialized, call initializeDateFormatting(<locale>).
    await initializeDateFormatting("en_US");
    testMetadataGPS = SessionMetadataGPS
    (
      title: title, 
      titleLowerCase: title.toLowerCase(), 
      keywords: keywordsListKw1Kw2, 
      date: date, 
      dateISO8601: DateUtils.toIso8601(date), 
      filePath: "filePath"
    );

    testMetadataCA = SessionMetadataCA
    (
      title: title, 
      titleLowerCase: title.toLowerCase(), 
      keywords: keywordsListKw1Kw2, 
      date: date, 
      dateISO8601: DateUtils.toIso8601(date), 
      filePath: "filePath", 
      linkToExternalNotes: ""
    );
  });
  
  
  group("SessionsListItem Tests: \n", () {
    group("Info and tooltips Tests: \n", () {
      testWidgets("Displays session info correctly (Title, date, keywords)", (
        WidgetTester tester,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale(testingLocaleOption),
            home: Scaffold(
              body: SessionsListItem(
                sessionMetadata: testMetadataGPS,
                sessionDataIndex: 0,
                isChecked: false,
                dashboardContext: DashboardUtils.caContext,
                onCheckboxChangedCallbackFunction: (_) {},
                onEditTitleCallbackFunction: () {},
                onEditPressedCallbackFunction: () {},
                onRetrievedSessionDataBeforeEditionCallbackFunction:
                    ({
                      required String dashboardContext,
                      required bool isSessionDataBeingEdited,
                      required String titleWhenEdition,
                      required Set<String> keywordsWhenEdition,
                      required Object dtoWhenEdition,
                      String? linkToExternalNotesWhenEdition,
                      required String fileNameWithoutExtensionWhenEdition,
                      required String filePathWhenEdition,
                    }) {},
                onDeleteCallbackFunction: () {}, onEditKeywordsCallbackFunction: () {  },
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Getting the localized strings
        var context = tester.element(find.byType(Scaffold).first);
        LocalizedDashboardStrings lds = .new(context);

        // Verifies title
        expect(find.text(title), findsOneWidget);

        // Verifies date
        var dateFinder = find.byType(Text).at(1);
        Text dateWidget = tester.widget(dateFinder);
        expect(dateWidget.data, "($date)");

        // Verifies keywords
        expect(find.text("${lds.keywordsLabel} Kw, Kw2"), findsOneWidget);
      });

      testWidgets("Finds the preview tooltip label", (
        WidgetTester tester,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: SessionsListItem(
                sessionMetadata: testMetadataGPS,
                sessionDataIndex: 0,
                isChecked: false,
                dashboardContext: DashboardUtils.caContext,
                onCheckboxChangedCallbackFunction: (_) {},
                onEditTitleCallbackFunction: () {},
                onEditPressedCallbackFunction: () {},
                onRetrievedSessionDataBeforeEditionCallbackFunction:
                    ({
                      required String dashboardContext,
                      required bool isSessionDataBeingEdited,
                      required String titleWhenEdition,
                      required Set<String> keywordsWhenEdition,
                      required Object dtoWhenEdition,
                      String? linkToExternalNotesWhenEdition,
                      required String fileNameWithoutExtensionWhenEdition,
                      required String filePathWhenEdition,
                    }) {},
                 onDeleteCallbackFunction: () {}, onEditKeywordsCallbackFunction: () {  },
              ),
            ),
          ),
        );

        // Getting the localized strings
        var context = tester.element(find.byType(Scaffold).first);
        LocalizedDashboardStrings lds = .new(context);

        // Verifies preview tooltip present
        expect(find.byTooltip(lds.previewTooltipLabel), findsOneWidget);
      });

      testWidgets("Finds the edit tooltip label", (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: SessionsListItem(
                sessionMetadata: testMetadataGPS,
                sessionDataIndex: 0,
                isChecked: false,
                dashboardContext: DashboardUtils.caContext,
                onCheckboxChangedCallbackFunction: (_) {},
                onEditTitleCallbackFunction: () {},
                onEditPressedCallbackFunction: () {},
                onRetrievedSessionDataBeforeEditionCallbackFunction:
                    ({
                      required String dashboardContext,
                      required bool isSessionDataBeingEdited,
                      required String titleWhenEdition,
                      required Set<String> keywordsWhenEdition,
                      required Object dtoWhenEdition,
                      String? linkToExternalNotesWhenEdition,
                      required String fileNameWithoutExtensionWhenEdition,
                      required String filePathWhenEdition,
                    }) {},
                onDeleteCallbackFunction: () {}, onEditKeywordsCallbackFunction: () {  },
              ),
            ),
          ),
        );

        // Getting the localized strings
        var context = tester.element(find.byType(Scaffold).first);
        LocalizedDashboardStrings lds = .new(context);

        // Verifies edit tooltip present
        expect(
          find.byTooltip(lds.editFromDashboardItemTooltipLabel),
          findsOneWidget,
        );
      });

      testWidgets("Finds the keywords tooltip label", (
        WidgetTester tester,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: SessionsListItem(
                sessionMetadata: testMetadataGPS,
                sessionDataIndex: 0,
                isChecked: false,
                dashboardContext: DashboardUtils.caContext,
                onCheckboxChangedCallbackFunction: (_) {},
                onEditTitleCallbackFunction: () {},
                onEditPressedCallbackFunction: () {},
                onRetrievedSessionDataBeforeEditionCallbackFunction:
                    ({
                      required String dashboardContext,
                      required bool isSessionDataBeingEdited,
                      required String titleWhenEdition,
                      required Set<String> keywordsWhenEdition,
                      required Object dtoWhenEdition,
                      String? linkToExternalNotesWhenEdition,
                      required String fileNameWithoutExtensionWhenEdition,
                      required String filePathWhenEdition,
                    }) {},
                onDeleteCallbackFunction: () {}, onEditKeywordsCallbackFunction: () {  },
              ),
            ),
          ),
        );

        // Getting the localized strings
        var context = tester.element(find.byType(Scaffold).first);
        LocalizedDashboardStrings lds = .new(context);

        // Verifies keywords tooltip present
        expect(find.byTooltip(lds.keywordsTooltipLabel), findsOneWidget);
      });

      testWidgets("Finds the delete tooltip label", (
        WidgetTester tester,
      ) async {
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(
              body: SessionsListItem(
                sessionMetadata: testMetadataGPS,
                sessionDataIndex: 0,
                isChecked: false,
                dashboardContext: DashboardUtils.caContext,
                onCheckboxChangedCallbackFunction: (_) {},
                onEditTitleCallbackFunction: () {},
                onEditPressedCallbackFunction: () {},
                onRetrievedSessionDataBeforeEditionCallbackFunction:
                    ({
                      required String dashboardContext,
                      required bool isSessionDataBeingEdited,
                      required String titleWhenEdition,
                      required Set<String> keywordsWhenEdition,
                      required Object dtoWhenEdition,
                      String? linkToExternalNotesWhenEdition,
                      required String fileNameWithoutExtensionWhenEdition,
                      required String filePathWhenEdition,
                    }) {},
                onDeleteCallbackFunction: () {}, onEditKeywordsCallbackFunction: () {  },
              ),
            ),
          ),
        );

        // Getting the localized strings
        var context = tester.element(find.byType(Scaffold).first);
        LocalizedDashboardStrings lds = .new(context);

        // Verifies delete tooltip present
        expect(find.byTooltip(lds.deleteTooltipLabel), findsOneWidget);
      });
    });

    // group("Preview Tests: \n", () {
    //   testWidgets("Opens the CA preview", (WidgetTester tester) async {
    //     await tester.pumpWidget(
    //       MaterialApp(
    //         localizationsDelegates: const [
    //           AppLocalizations.delegate,
    //           ...GlobalMaterialLocalizations.delegates,
    //         ],
    //         supportedLocales: AppLocalizations.supportedLocales,
    //         home: Scaffold(
    //           body: SessionsListItem(
    //             sessionMetadata: testMetadataCA,
    //             sessionDataIndex: 0,
    //             isChecked: false,
    //             dashboardContext: DashboardUtils.caContext,
    //             onCheckboxChangedCallbackFunction: (_) {},
    //             onEditTitleCallbackFunction: () {},
    //             onEditPressedCallbackFunction: () {},
    //             onRetrievedSessionDataBeforeEditionCallbackFunction:
    //                 ({
    //                   required String dashboardContext,
    //                   required bool isSessionDataBeingEdited,
    //                   required String titleWhenEdition,
    //                   required Set<String> keywordsWhenEdition,
    //                   required Object dtoWhenEdition,
    //                   String? linkToExternalNotesWhenEdition,
    //                   required String fileNameWithoutExtensionWhenEdition,
    //                   required String filePathWhenEdition,
    //                 }) {},
    //             onDeleteCallbackFunction: () {}, onEditKeywordsCallbackFunction: () {  },
    //           ),
    //         ),
    //       ),
    //     );

    //     // Getting the localized strings
    //     var context = tester.element(find.byType(Scaffold).first);
    //     LocalizedDashboardStrings lds = .new(context);

    //     // Preview tooltip
    //     var previewTooltipFinder = find.byTooltip(lds.previewTooltipLabel);
    //     await tester.tap(previewTooltipFinder);
    //     isCircularProgressIndicatorPresent(tester);
    //     await tester.pumpAndSettle();
    //     // Verifies title level 2 present
    //     expect(find.text(testDataMessage), findsOneWidget);
    //   });

    //   testWidgets("Opens the GPS preview", (WidgetTester tester) async {
    //     await tester.pumpWidget(
    //       MaterialApp(
    //         localizationsDelegates: const [
    //           AppLocalizations.delegate,
    //           ...GlobalMaterialLocalizations.delegates,
    //         ],
    //         supportedLocales: AppLocalizations.supportedLocales,
    //         home: Scaffold(
    //           body: SessionsListItem(
    //             sessionMetadata: testMetadataGPS,
    //             sessionDataIndex: 0,
    //             isChecked: false,
    //             dashboardContext: DashboardUtils.gpsContext,
    //             onCheckboxChangedCallbackFunction: (_) {},
    //             onEditTitleCallbackFunction: () {},
    //             onEditPressedCallbackFunction: () {},
    //             onRetrievedSessionDataBeforeEditionCallbackFunction:
    //                 ({
    //                   required String dashboardContext,
    //                   required bool isSessionDataBeingEdited,
    //                   required String titleWhenEdition,
    //                   required Set<String> keywordsWhenEdition,
    //                   required Object dtoWhenEdition,
    //                   String? linkToExternalNotesWhenEdition,
    //                   required String fileNameWithoutExtensionWhenEdition,
    //                   required String filePathWhenEdition,
    //                 }) {},
    //             onDeleteCallbackFunction: () {}, onEditKeywordsCallbackFunction: () {  },
    //           ),
    //         ),
    //       ),
    //     );

    //     // Getting the localized strings
    //     var context = tester.element(find.byType(Scaffold).first);
    //     LocalizedDashboardStrings lds = .new(context);

    //     // Preview tooltip
    //     var previewTooltipFinder = find.byTooltip(lds.previewTooltipLabel);
    //     await tester.tap(previewTooltipFinder);

    //     await tester.pump(const Duration(seconds: 5));
    //     isCircularProgressIndicatorPresent(tester);
    //     printTextData(tester);
    //     // await tester.pumpAndSettle();
    //     // Verifies text
    //     expect(find.textContaining(testDataMessage), findsOneWidget);
    //   });
    // });
  
  
  });
}
