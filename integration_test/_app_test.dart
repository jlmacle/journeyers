import "dart:io";

import "package:flutter/services.dart";
import "package:flutter_test/flutter_test.dart";

import "package:material_ui/material_ui.dart";

import "package:integration_test/integration_test.dart";
import "package:localstorage/localstorage.dart";
import "package:path_provider_platform_interface/path_provider_platform_interface.dart";
import "package:provider/provider.dart";
import "package:shared_preferences/shared_preferences.dart";

import "package:journeyers/app_themes.dart";
import "package:journeyers/debug_constants.dart";
import "package:journeyers/l10n/app_localizations.dart";
import "package:journeyers/l10n/localized_ca_other_strings.dart";
import "package:journeyers/l10n/localized_dashboard_strings.dart";
import "package:journeyers/l10n/localized_gps_strings.dart";
import "package:journeyers/l10n/localized_testing_strings.dart";
import "package:journeyers/main.dart";
import "package:journeyers/pages/group_problem_solving/group_problem_solving_page_screen.dart";
import "package:journeyers/pages/group_problem_solving/group_problem_solving_process_widgets/4_group_problem_solving_keywords_declaration.dart";
import "package:journeyers/pages/homepage.dart";
import "package:journeyers/utils/generic/dashboard/dashboard_utils.dart";
import "package:journeyers/utils/generic/testing/test_utils.dart";
import "package:journeyers/widgets/utility/dashboard/dashboard_widgets/4_dashboard_sessions_list_item.dart";
import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata_ca.dart";
import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata_gps.dart";
import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata_provider.dart";


import "externalized_code/externalized_testing_code.dart";

// ─── Test suite ───────────────────────────────────────────────────────────────

Future<void> main() async {
  setUp(() async {
      // to avoid No implementation found for method getApplicationDocumentsDirectory on channel plugins.flutter.io/path_provider
      final tmp = await Directory.systemTemp.createTemp("journeyers_test");
      PathProviderPlatform.instance = PathProviderPlatformRedirectForTesting(tmp.path);
    
      await initLocalStorage();
  });
  // Required by the integration_test package.
  // https://docs.flutter.dev/testing/integration-tests#project-setup
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  await initLocalStorage();

  // On mobile: keeping the app in portrait mode for usability
  if (Platform.isAndroid || Platform.isIOS) {
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }

  // ── Widget/App pumping ─────────────────────────────────────────────────────────────

  Future<void> pumpHomePage(WidgetTester tester) async {
    // Pumping the homepage
    await tester.pumpWidget(
      MultiProvider(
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
          home: HomePage(onUpdateLocaleCallbackFunction: (_) async {}),
          theme: appTheme,
        ),
      ) 
    );
    await tester.pumpAndSettle();
  }

  Future<void> pumpApp(WidgetTester tester) async {
    // Pumping the app
    await tester.pumpWidget(GPSapp(localStorage: localStorage));
    await tester.pumpAndSettle();
  }

  // ── Constants ─────────────────────────────────────────────────────────────

  // Ideas
  const ideasList2Ideas = ["idea1", "idea2"];

  // File names
  const fileNameWithoutExtensionRoot = "file";

  // ── TESTS PREPARATION AND CLEANUP ─────────────────────────────────────────────────────────────
  Directory? testTmpDir;

  setUp(() async {
    // Creating a temporary folder to store the files to save
    testTmpDir = await Directory.systemTemp.createTemp(
      "context_analysis_integration_test_",
    );
    PathProviderPlatform.instance = PathProviderPlatformRedirectForTesting(
      testTmpDir!.path,
    );
    // To intercept the way the date is saved
    dateForTestingIndex = 0; 
  });

  // This function will be called after each test is run. The body may be asynchronous; if so, it must return a Future.
  tearDown(() async {
    if (testTmpDir!.existsSync()) {
      // Deleting the temporary folder created to store the saved files
      await testTmpDir!.delete(recursive: true);
    }
  });

  // ── Test cases ─────────────────────────────────────────────────────────────

  group("Application Tests: Mobile: \n", () {
    testWidgets("CA + GPS: Session data entered in the context analysis "
        "is available for the group problem-solving"
        " (assuming an already selected path to the user session data folder)", (
      WidgetTester tester,
    ) async {
      // Setting mock values for SharedPreferences
      SharedPreferences.setMockInitialValues({
        // Setting value for the first-run modal to be absent,
        "wasFirstRunModalAcknowledged": true,
        // to have the context analysis page, with the dashboard,
        "wasCASessionDataSaved": true,
        // and to have the group problem-solving page, with the dashboard.
        "wasGPSSessionDataSaved": true,
        // Temporary test dir as application folder path
        "applicationFolderPath": testTmpDir!.path,
      });

      if (Platform.isAndroid || Platform.isIOS) {
        // Pumping the homepage
        await pumpHomePage(tester);

        // Getting the localized strings
        var context = tester.element(find.byType(Scaffold).first);
        LocalizedGPSStrings lgps = .new(context);
        LocalizedTestingStrings lts = .new(context);        

        // ── 1. ENTERING NEW CA PROCESS DATA ────────────────────────────────────────────
        // ───────────────────────────────────────────────────────────────────────────────
        var testAnalysisTitleRoot = lts.caTitleRoot;
        var totalEntries = 5;
        var titlesList = List.generate(
          totalEntries,
          (i) => "$testAnalysisTitleRoot ($i)",
        );
        var kwsLists = List.generate(totalEntries, (i) => ["keyword-$i"]);
        var fileNamesWithoutExtensionList = List.generate(
          totalEntries,
          (i) => "${fileNameWithoutExtensionRoot}_${i}",
        );

        // formToFill: false to skip the form filling
        await caEnterSeveralTimesNewProcessDataWithoutFormData(
          tester: tester,
          formToFill: false,
          titlesList: titlesList,
          kwsLists: kwsLists,
          fileNamesWithoutExtensionList: fileNamesWithoutExtensionList,
        );

        // await tester.pump(const Duration(seconds: 2));

        // ── 2. REACHING THE GPS PROCESS PAGE  ──────────────────────────────────────
        // ───────────────────────────────────────────────────────────────────────────
        // Reaching the GPS process page from the home page
        await gpsFromHomePageToProcessPage(tester, firstDataEntered: true);

        // ── 3. SEARCHING FOR THE CA SESSION DATA IN THE GPS PROCESS  ──────────────────
        // ──────────────────────────────────────────────────────────────────────────────
        // Searching the placeholder title
        var placeholderTitleFinder = find.text(
          lgps.gpsDefaultProcessSessionTitle,
        );

        // Tapping on it
        await tester.tap(placeholderTitleFinder);
        await tester.pumpAndSettle();
        // Searching for the last title of the CA data
        // Scrolling to tap on the last title
        var lastTitle = find.text("$testAnalysisTitleRoot (0)");
        // printTextData(tester);

        await tester.scrollUntilVisible(
          lastTitle,
          45,
          scrollable: find.descendant(
            of: find.byKey(const Key("gps-title-scrollview")),
            matching: find.byType(Scrollable),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(lastTitle);
        await tester.pumpAndSettle();
        // await tester.pump(const Duration(seconds: 2));

        // Searching the keywords declaration title
        var keywordsDeclarationTitleFinder = find.descendant(
          of: find.byType(GPSKeywordsDeclaration),
          matching: find.text(lgps.gpsKeywordsTitle),
        );

        // Tapping on it to open the overlay
        await tester.tap(keywordsDeclarationTitleFinder);
        // pumpAndSettle timed out
        // await tester.pumpAndSettle();
        await tester.pump(const Duration(seconds: 2));

        // Verifying that the keyword has been imported
        var inputChipTextFinder = find.descendant(
          of: find.byType(InputChip),
          matching: find.byType(Text),
        );
        expect(inputChipTextFinder, findsOne);
        expect(find.text("keyword-0"), findsOne);

        // Searching the tooltip to close the overlay
        var closingIconFinder = find.byTooltip(
          lgps.gpsKeywordsDeclarationOverlayCloseIconButtonToolTip,
        );

        // Closing the overlay
        await tester.tap(closingIconFinder);
        // pumpAndSettle timed out
        // await tester.pumpAndSettle();
        await tester.pump(const Duration(seconds: 2));

        // Verifying the overlay absent
        expect(
          find.descendant(
            of: find.byType(GPSKeywordsDeclaration),
            matching: find.byType(StatefulBuilder),
          ),
          findsNothing,
        );

        // ── 4. ADDING ADDITIONAL GPS DATA  ──
        // ────────────────────────────────────

        // Adding ideas
        // Searching the text field used to add ideas
        var newIdeaTextFieldFinder = find.ancestor(
          of: find.text(lgps.newIdeaTextFieldHint),
          matching: find.byType(TextField),
        );

        // Adding the ideas
        for (var idea in ideasList2Ideas) {
          await tester.enterText(newIdeaTextFieldFinder, idea);
          await tester.testTextInput.receiveAction(TextInputAction.done);
          // pumpAndSettle timed out
          // await tester.pumpAndSettle();
          await tester.pump(const Duration(seconds: 2));

          await tester.tap(newIdeaTextFieldFinder);
        }

        // Submitting the GPS data
        await dashboardEnterFileNameAndSubmitDataOnMobile(
          tester: tester,
          fileNameWithoutExtension: fileNameWithoutExtensionRoot,
        );

        await tester.pump(const Duration(seconds: 5));
        // ── 5. VERIFYING THE CA DATA ON THE GPS PAGE  ───
        // ────────────────────────────────────────────────

        // Verifying the GPS page present
        expect(find.byType(GPSPageScreen), findsOne);

        // Searching for the title imported from the CA
        expect(
          find.text("$testAnalysisTitleRoot (0)${lgps.gpsTitleSuffix}"),
          findsOne,
        );

        // Searching for the keyword imported from the CA
        expect(find.text("keyword-0"), findsOne);

        // await tester.pump(const Duration(seconds: 2));
      }
    });

    group("Sorting with US English/French content: \n", () {
      testWidgets("Sorting by date: US English/French dates \n"
          "(assuming an already selected path to the user session data folder)", (
        WidgetTester tester,
      ) async {
        // Setting mock values for SharedPreferences
        SharedPreferences.setMockInitialValues({
          // Setting value for the first-run modal to be absent,
          "wasFirstRunModalAcknowledged": true,
          // and to have the context analysis page, with the dashboard.
          "wasCASessionDataSaved": true,
          // Temporary test dir as application folder path
          "applicationFolderPath": testTmpDir!.path,
        });

        if (Platform.isAndroid || Platform.isIOS) {
          // Pumping the app
          await pumpApp(tester);
          await tester.pumpAndSettle();

          // Getting the localized strings
          var context = tester.element(find.byType(Scaffold).first);
          LocalizedDashboardStrings lds = .new(context);
          LocalizedTestingStrings lts = .new(context);

          var testAnalysisTitleRoot = lts.caTitleRoot;

          // ── 1. ENTERING NEW CA PROCESS DATA IN ENGLISH ──────────────────────────────────
          // ───────────────────────────────────────────────────────────────────────────────

          // Selecting English on the interface
          await selectLanguage(tester: tester, languageCodeToSet: "en");
          lts = .new(context);
          testAnalysisTitleRoot = lts.caTitleRoot;

          // await tester.pump(const Duration(seconds: 5));
          int dataIndex = 1;
          await caEnterNewProcessDataOnMobile(
            formToFill: false,
            tester: tester,
            title: "${testAnalysisTitleRoot} $dataIndex",
            kwsList: [],
            fileNameWithoutExtension:
                "${fileNameWithoutExtensionRoot}$dataIndex",
          );
          // await tester.pump(const Duration(seconds: 2));

          // ── 2. ENTERING NEW CA PROCESS DATA IN FRENCH ──────────────────────────────────
          // ───────────────────────────────────────────────────────────────────────────────

          // Selecting French on the interface
          await selectLanguage(tester: tester, languageCodeToSet: "fr");
          lts = .new(context);
          testAnalysisTitleRoot = lts.caTitleRoot;

          // await tester.pump(const Duration(seconds: 5));
          dataIndex = 2;
          await caEnterNewProcessDataOnMobile(
            formToFill: false,
            tester: tester,
            title: "${testAnalysisTitleRoot} $dataIndex",
            kwsList: [],
            fileNameWithoutExtension:
                "${fileNameWithoutExtensionRoot}$dataIndex",
          );

          // ── 3. ENTERING NEW CA PROCESS DATA IN ENGLISH ──────────────────────────────────
          // ───────────────────────────────────────────────────────────────────────────────

          // Selecting English on the interface
          await selectLanguage(tester: tester, languageCodeToSet: "en");
          lts = .new(context);
          testAnalysisTitleRoot = lts.caTitleRoot;

          // await tester.pump(const Duration(seconds: 5));

          dataIndex = 3;
          await caEnterNewProcessDataOnMobile(
            formToFill: false,
            tester: tester,
            title: "${testAnalysisTitleRoot} $dataIndex",
            kwsList: [],
            fileNameWithoutExtension:
                "${fileNameWithoutExtensionRoot}$dataIndex",
          );

          // ── 4. SORTING BY DATE ──────────────────────────────────
          // ────────────────────────────────────────────────────────
          // Triggering the sort
          lds = .new(context);
          var sortByDateFinder = find.textContaining(lds.sortByDateLabel);
          await tester.tap(sortByDateFinder);
          await tester.pumpAndSettle();
          // await tester.pump(const Duration(seconds: 2));

          // Searching the dates
          var datesFinder = find.byWidgetPredicate((widget) {
            if (widget.key is ValueKey<String>) {
              return (widget.key as ValueKey<String>).value.contains(
                "session-date-",
              );
            }
            return false;
          });

          var totalDates = datesFinder.evaluate().length;

          // Verifying the order
          for (var index = 0; index < totalDates; index++) {
            var dashboardDateWithParenthesis = tester
                .widget<Text>(datesFinder.at(index))
                .data;
            var dashboardDateWithoutParenthesis = dashboardDateWithParenthesis
                ?.replaceAll("(", "")
                .replaceAll(")", "");

            expect(
              // Mapping any French date to a US date
              "(${datesFrEnMap[dashboardDateWithoutParenthesis] ?? dashboardDateWithoutParenthesis})",
              "(${constJanuaryDatesListSorted[index]})",
            );
          }

          // Re-triggering the sort
          await tester.tap(sortByDateFinder);
          await tester.pumpAndSettle();
          // await tester.pump(const Duration(seconds: 2));

          datesFinder = find.byWidgetPredicate((widget) {
            if (widget.key is ValueKey<String>) {
              return (widget.key as ValueKey<String>).value.contains(
                "session-date-",
              );
            }
            return false;
          });

          // Verifying the order
          for (var index = 0; index < totalDates; index++) {
            var dashboardDateWithParenthesis = tester
                .widget<Text>(datesFinder.at(index))
                .data;
            var dashboardDateWithoutParenthesis = dashboardDateWithParenthesis
                ?.replaceAll("(", "")
                .replaceAll(")", "");

            expect(
              // Mapping any French date to a US date
              "(${datesFrEnMap[dashboardDateWithoutParenthesis] ?? dashboardDateWithoutParenthesis})",
              "(${constJanuaryDatesListSorted.reversed.toList()[index]})",
            );
          }
        }
      });
    });

    group("Potential side effects", () {
      testWidgets("Data entered previously on the context analysis side "
          "is not impacted by data entered and modified on the group problem-solving side "
          "(assuming an already selected path to the user session data folder)", (
        WidgetTester tester,
      ) async {
        // Setting mock values for SharedPreferences
        SharedPreferences.setMockInitialValues({
          // Setting value for the first-run modal to be absent,
          "wasFirstRunModalAcknowledged": true,
          // to have the context analysis page, with the dashboard,
          "wasCASessionDataSaved": true,
          // and to have the group problem-solving page, with the dashboard.
          "wasGPSSessionDataSaved": true,
          // Temporary test dir as application folder path
          "applicationFolderPath": testTmpDir!.path,
        });

        if (Platform.isAndroid || Platform.isIOS) {
          // Pumping the homepage
          await pumpHomePage(tester);
          // Getting the localized strings
          var context = tester.element(find.byType(Scaffold).first);
          LocalizedTestingStrings lts = .new(context);
          LocalizedCAOtherStrings los= .new(context);

          // ── 1. ENTERING NEW CA PROCESS DATA ────────────────────────────────────────────
          // ───────────────────────────────────────────────────────────────────────────────
          var totalEntries = 2;
          var titlesList = List.generate(
            totalEntries,
            (i) => "${lts.caTitleRoot} ($i)",
          );
          var kwsLists = List.generate(totalEntries, (i) => ["${lts.kw}-$i"]);

          // Individual perspective testing values
          // 7 values are necessary
          List<bool> checkboxesValues = List.filled(7, true);
          // a1 to a7
          List<String> checkboxTextFieldValues = List.generate(
            7,
            (i) => "a${i + 1}",
          );
          String indivAnotherIssueStrValue = "a8";

          // Group/teams perspective testing values
          String groupProblemsToSolveStrValue = "b1";
          // 4 values are necessary
          List<Set<String>> segmentedButtonsValues = [
            {los.yes},
            {los.no},
            {los.iDontKnow},
            {los.no, los.yes},
          ];
          // b2 to b5
          List<String> segmentedButtonTextFieldValues = List.generate(
            4,
            (i) => "b${i + 2}",
          );
          var linkToExternalNotes = "https://ext-notes.com";
          var linksToExternalNotes = List.generate(totalEntries, (i)=> "linkToExternalNotes${i}");
          var fileNamesWithoutExtensionList = List.generate(
            totalEntries,
            (i) => "${lts.fileNameWithoutExtensionRoot}_${i}",
          );

          // formToFill: false to skip the form filling
          await caEnterSeveralTimesNewProcessData(
            tester: tester,
            formToFill: false,
            titlesList: titlesList,
            kwsLists: kwsLists,
            checkboxValues: checkboxesValues,
            checkboxTextFieldValues: checkboxTextFieldValues,
            indivAnotherIssueStrValue: indivAnotherIssueStrValue,
            groupProblemsToSolveStrValue: groupProblemsToSolveStrValue,
            segmentedButtonValues: segmentedButtonsValues,
            segmentedButtonTextFieldValues: segmentedButtonTextFieldValues,
            linksToExternalNotes: linksToExternalNotes,
            fileNamesWithoutExtensionList: fileNamesWithoutExtensionList,
          );

          // ── 2. ENTERING NEW GPS PROCESS DATA ────────────────────────────────────────────
          // ───────────────────────────────────────────────────────────────────────────────
          // Reaching the GPS process page from the home page
          await gpsFromHomePageToGPSPage(tester);

          // Entering data
          await gpsEnterNewProcessDataOnMobile(
            tester: tester,
            firstDataEntered: true,
            title: lts.gpsTitleRoot,
            kwsList: [lts.kwCompanionship],
            ideasList: [lts.idea],
            fileNameWithoutExtension: lts.fileNameWithoutExtensionRoot,
          );

          // ── 3. EDITING THE GPS PROCESS DATA ────────────────────────────────────────────
          // ───────────────────────────────────────────────────────────────────────────────
          await gpsEditDataOnMobile(
            tester: tester,
            titleWithoutSuffix: lts.gpsTitleRoot,
            kwsList: [lts.kwCompanionship],
            ideasList: [lts.idea],
            fileNameWithoutExtension: lts.fileNameWithoutExtensionRoot,
          );

          await tester.pump(const Duration(seconds: 2));

          // ── 4. TESTING THE EDITED GPS KEYWORDS DATA ────────────────────────────────────────────
          // ───────────────────────────────────────────────────────────────────────────────
          await testKeywordsOnDashboardAndOnSession(
            context: context,
            tester: tester,
            kwsSet: {"${lts.kwCompanionship}${lts.editionSuffix}"},
          );

          // ── 5. PREVIEWING AND TESTING THE GPS EDITED TITLE AND IDEA ────────────────────────────────────────────
          // ───────────────────────────────────────────────────────────────────────────────
          dateForTestingIndex = 0;
          await gpsTestPreview(
            context: context,
            tester: tester,
            title: "${lts.gpsTitleRoot}${lts.editionSuffix}",
            ideasList: ["${lts.idea}${lts.editionSuffix}"],
          );

          await tester.pump(const Duration(seconds: 5));

          // ── 6. VERIFYING THE CA DATA unchanged ────────────────────────────────────────────
          // ───────────────────────────────────────────────────────────────────────────────
          // Going to the CA Page
          await gpsFromGPSPageToCAPage(tester);

          List<String> individualStringValues = [
            ...checkboxTextFieldValues,
            indivAnotherIssueStrValue,
          ];

          List<String> groupStringValues = [
            groupProblemsToSolveStrValue,
            ...segmentedButtonTextFieldValues,
          ];

          // Verifying the data
          for (var i = 0; i < totalEntries; i++) {
            var sessionItemFinder = find.ancestor(
              of: find.textContaining(titlesList[i]),
              matching: find.byType(SessionsListItem),
            );

            var previewFinder = find.descendant(
              of: sessionItemFinder,
              matching: find.byIcon(Icons.find_in_page_rounded),
            );

            await caTestPreview(
              context: context,
              tester: tester,
              previewFinder: previewFinder,
              title: titlesList[i],
              linkToExternalNotes: linkToExternalNotes,
              individualStringValues: individualStringValues,
              groupStringValues: groupStringValues,
              segmentedButtonsValues: segmentedButtonsValues, 
              checkboxesValues: checkboxesValues,
            );
          }

          // await tester.pump(const Duration(seconds: 2));
        }
      });

      testWidgets("Data entered previously on the group problem-solving side "
          "is not impacted by data entered and modified on the context analysis side "
          "(assuming an already selected path to the user session data folder)", (
        WidgetTester tester,
      ) async {
        // Setting mock values for SharedPreferences
        SharedPreferences.setMockInitialValues({
          // Setting value for the first-run modal to be absent,
          "wasFirstRunModalAcknowledged": true,
          // to have the context analysis page, with the dashboard,
          "wasCASessionDataSaved": true,
          // and to have the group problem-solving page, with the dashboard.
          "wasGPSSessionDataSaved": true,
          // Temporary test dir as application folder path
          "applicationFolderPath": testTmpDir!.path,
        });

        if (Platform.isAndroid || Platform.isIOS) {
          // Pumping the app
          await pumpApp(tester);
          // Getting the localized strings
          var context = tester.element(find.byType(Scaffold).first);
          LocalizedTestingStrings lts = .new(context);
          LocalizedCAOtherStrings los= .new(context);

          // ── 1. ENTERING NEW GPS PROCESS DATA ────────────────────────────────────────────
          // ───────────────────────────────────────────────────────────────────────────────
          // Reaching the GPS process page from the home page
          await gpsFromHomePageToGPSPage(tester);

          var totalEntries = 2;
          var titlesList = List.generate(
            totalEntries,
            (i) => "${lts.gpsTitleRoot}-$i",
          );
          var kwsLists = List.generate(totalEntries, (i) => ["${lts.kw}-$i"]);
          var ideasLists = List.generate(
            totalEntries,
            (i) => ["${lts.idea}-$i"],
          );
          var fileNamesWithoutExtensionList = List.generate(
            totalEntries,
            (i) => "${lts.fileNameWithoutExtensionRoot}-$i",
          );

          // Entering data
          await gpsEnterSeveralTimesNewProcessData(
            tester: tester,
            titlesList: titlesList,
            kwsLists: kwsLists,
            ideasList: ideasLists,
            fileNamesWithoutExtensionList: fileNamesWithoutExtensionList,
          );

          // ── 2. ENTERING NEW CA PROCESS DATA ────────────────────────────────────────────
          // ───────────────────────────────────────────────────────────────────────────────
          // Reaching the CA page from the GPS page
          await gpsFromGPSPageToCAPage(tester);

          // Individual perspective testing values
          // 7 values are necessary
          List<bool> checkboxesValues = List.filled(7, true);
          // a1 to a7
          List<String> checkboxesTextFieldValues = List.generate(
            7,
            (i) => "a${i + 1}",
          );
          String indivAnotherIssueStrValue = "a8";

          // Group/teams perspective testing values
          String groupProblemsToSolveStrValue = "b1";
          // 4 values are necessary
          List<Set<String>> segmentedButtonsValues = [
            {los.yes},
            {los.no},
            {los.iDontKnow},
            {los.no, los.yes},
          ];
          // b2 to b5
          List<String> segmentedButtonsTextFieldValues = List.generate(
            4,
            (i) => "b${i + 2}",
          );

          var title = lts.caTitleRoot;
          var linkToExternalNotes = "https://ext-notes.com";
          var kwsList = kwsLists[0];
          var fileNameWithoutExtension = lts.fileNameWithoutExtensionRoot;

          await caEnterNewProcessDataOnMobile(
            tester: tester,
            title: title,
            kwsList: kwsList,
            checkboxesValues: checkboxesValues,
            checkboxesTextFieldValues: checkboxesTextFieldValues,
            indivAnotherIssueStrValue: indivAnotherIssueStrValue,
            groupProblemsToSolveStrValue: groupProblemsToSolveStrValue,
            segmentedButtonsValues: segmentedButtonsValues,
            segmentedButtonsTextFieldValues: segmentedButtonsTextFieldValues,
            linkToExternalNotes: linkToExternalNotes,
            fileNameWithoutExtension: fileNameWithoutExtension,
          );

          // ── 3. EDITING THE CA PROCESS DATA ────────────────────────────────────────────
          // ───────────────────────────────────────────────────────────────────────────────
          var newKwsSet = {"${lts.kw}${lts.editionSuffix}"};
          var newCheckboxesValues = [
            true,
            false,
            false,
            true,
            true,
            false,
            true,
          ];
          var newSegmentedButtonsValues = [
            {los.yes, los.no},
            {los.yes},
            {los.yes, los.iDontKnow},
            {los.no, los.iDontKnow},
          ];
          await caEditDataOnMobile(
            tester: tester,
            title: title,
            kwsList: kwsList,
            newKwsSet: newKwsSet,
            checkboxesValues: checkboxesValues,
            newCheckboxesValues: newCheckboxesValues,
            checkboxesTextFieldValues: checkboxesTextFieldValues,
            indivAnotherIssueStrValue: indivAnotherIssueStrValue,
            groupProblemsToSolveStrValue: groupProblemsToSolveStrValue,
            segmentedButtonsValues: segmentedButtonsValues,
            newSegmentedButtonsValues: newSegmentedButtonsValues,
            segmentedButtonsTextFieldValues: segmentedButtonsTextFieldValues,
            linkToExternalNotes: linkToExternalNotes,
            fileNameWithoutExtension: fileNameWithoutExtension,
          );

          // await tester.pump(const Duration(seconds: 10));

          // ── 4. TESTING THE EDITED CA KEYWORDS DATA ────────────────────────────────────────────
          // ───────────────────────────────────────────────────────────────────────────────
          await testKeywordsOnDashboardAndOnSession(
            context: context,
            tester: tester,
            kwsSet: newKwsSet,
          );

          // ── 5. PREVIEWING AND TESTING THE CA EDITED TITLE AND ANSWERS ────────────────────────────────────────────
          // ───────────────────────────────────────────────────────────────────────────────
          var checkboxTextFieldValuesEdited = [
            for (var item in checkboxesTextFieldValues)
              "$item${lts.editionSuffix}",
          ];

          List<String> individualStringValuesEdited = [
            ...checkboxTextFieldValuesEdited,
            "$indivAnotherIssueStrValue${lts.editionSuffix}",
          ];

          var segmentedButtonTextFieldValuesEdited = [
            for (var item in segmentedButtonsTextFieldValues)
              "$item${lts.editionSuffix}",
          ];
          List<String> groupStringValueEdited = [
            "$groupProblemsToSolveStrValue${lts.editionSuffix}",
            ...segmentedButtonTextFieldValuesEdited,
          ];

          await caTestPreview(
            context: context,
            tester: tester,
            title: title,
            linkToExternalNotes: linkToExternalNotes,
            checkboxesValues: newCheckboxesValues,
            individualStringValues: individualStringValuesEdited,
            segmentedButtonsValues: newSegmentedButtonsValues,
            groupStringValues: groupStringValueEdited,
          );

          // ── 6. VERIFYING THE GPS DATA unchanged ────────────────────────────────────────────
          // ───────────────────────────────────────────────────────────────────────────────
          await tester.pump(const Duration(seconds: 3));

          // Date reset after incrementation for data saving
          dateForTestingIndex = 0;
          // Verifying the stored data for the two entries
          for (var entryIndex = 0; entryIndex < totalEntries; entryIndex++)
          {
            // Going to the GPS Page (moved from outside the loop to fix an issue)
            await gpsFromHomePageToGPSPage(tester);
            
            await gpsTestPreview
            (
              context: context,
              tester: tester, 
              title: titlesList[entryIndex], 
              ideasList: ideasLists[entryIndex],              
            );

            // Next date for next test preview
            dateForTestingIndex++;
          }

        }
      });
    });
  });
}
