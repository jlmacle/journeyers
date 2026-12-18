import "dart:io";
import "dart:ui";

// import "package:flutter/rendering.dart";
import "package:flutter/services.dart";
import "package:journeyers/utils/generic/dashboard/dashboard_utils.dart";
import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata_gps.dart";

import "package:material_ui/material_ui.dart";

import "package:localstorage/localstorage.dart";
import "package:provider/provider.dart";

import "package:journeyers/app_themes.dart";
import "package:journeyers/debug_constants.dart";
import "package:journeyers/utils/generic/dev/utility_classes_import.dart";
import "package:journeyers/utils/generic/testing/test_utils.dart";
import "package:journeyers/l10n/app_localizations.dart";
import "package:journeyers/pages/homepage.dart";
import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata_ca.dart";
import "package:journeyers/widgets/utility/dashboard/models_and_providers/session_metadata_provider.dart";



void main() async {
  // To help debug the layout
  // debugPaintSizeEnabled = true;
  WidgetsFlutterBinding.ensureInitialized();
  await initLocalStorage();

  // On mobile: keeping the app in portrait mode for usability
  if (Platform.isAndroid || Platform.isIOS) {
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);
  }

  runApp(GPSapp(localStorage: localStorage));
}

class GPSapp extends StatefulWidget {
  final LocalStorage localStorage;
  const GPSapp({super.key, required this.localStorage});
  @override
  State<GPSapp> createState() => _GPSappState();
}

class _GPSappState extends State<GPSapp> {
  // to wait on the file names loading
  var areFileNamesLoading = true;

  @override
  void initState() {
    super.initState();

    if (widgetSequenceDebug) pu.printdLine();
    if (widgetSequenceDebug) pu.printd("GPSapp");

    // Getting the stored file names at start on mobile
    if (Platform.isAndroid || Platform.isIOS) {
      du.getStoredFileNamesOnMobile();
      setState(() {
        areFileNamesLoading = false;
      });
    }
    // no file names to load on desktop
    else {
      areFileNamesLoading = false;
    }
  }
  // ─── LOCALE related data and methods ───────────────────────────────────────

  // Getting the locale from the platform
  Locale? _currentLocale = PlatformDispatcher.instance.locale;
  List<String> availableTranslationsCodes = ["fr", "fr_fr", "en", "en_us"];

  // Method used to set a new locale value
  Future<void> _setLocale(Locale newLocale) async {
    if (newLocale != _currentLocale) {
      setState(() {
        _currentLocale = newLocale;

        logr("GPSapp: _setLocale: new locale: $newLocale");
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!availableTranslationsCodes.contains(
      _currentLocale!.languageCode.toLowerCase(),
    )) {

      logr("availableTranslationsCodes: $availableTranslationsCodes");
      logr("_currentLocale!.languageCode.toLowerCase(): ${_currentLocale!.languageCode.toLowerCase()}");
      logr("GPSapp: Translations not available for ${_currentLocale!.languageCode}. Defaulting to English.");
 
      _currentLocale = const Locale("en");
    }

    logr("GPSapp: current locale language code: ${_currentLocale!.languageCode}");

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SessionMetadataProvider<SessionMetadataCA>(storage: localStorage, storageKey: DashboardUtils.storageKeyCA, fromJson: (json) => SessionMetadataCA.fromJson(json))),
        ChangeNotifierProvider(create: (_) => SessionMetadataProvider<SessionMetadataGPS>(storage: localStorage, storageKey: DashboardUtils.storageKeyGPS, fromJson: (json) => SessionMetadataGPS.fromJson(json))),
        
      ],
      child: MaterialApp(
        // To visualize the semantics tree
        // showSemanticsDebugger: true,
        debugShowCheckedModeBanner: false,
        theme: appTheme,
        localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
        // "By default only the American English locale is supported.
        // Apps should configure this list to match the locales they support."
        supportedLocales: const [
          Locale("en"), // English
          Locale("fr"), // French
        ],

        locale: _currentLocale, // to be able to swap translated strings,
        home: SafeArea(
          child: (areFileNamesLoading)
              // Waiting on the stored file names
              ? const RepaintBoundary(child: CircularProgressIndicator())
              :
                // Loading the homepage when done
                HomePage(onUpdateLocaleCallbackFunction: _setLocale),
        ),
      )
    );
  }
}
