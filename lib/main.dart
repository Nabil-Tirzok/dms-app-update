import 'package:dms_app/api/api_client.dart';
import 'package:dms_app/firebase_options.dart';
import 'package:dms_app/pages/splash/splash_screen.dart';
import 'package:dms_app/providers/language_provider.dart';
import 'package:dms_app/providers/theme_provider.dart';
import 'package:dms_app/utils/theme.dart';
import 'package:dms_app/widgets/auth_wrapper.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest.dart' as tz;

import 'l10n/app_localizations.dart';

// main.dart

// ... (keep your imports)

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
final container = ProviderContainer();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");

  ApiClient.providerContainer = container;
  tz.initializeTimeZones();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
https://testdms.tplerp.com/web
  runApp(UncontrolledProviderScope(container: container, child: const MyApp()));
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeType = ref.watch(themeProvider);
    final language = ref.watch(languageProvider);

    final locale = switch (language) {
      AppLanguageType.bangla => const Locale('bn'),
      AppLanguageType.english => const Locale('en'),
      _ => const Locale('en'),
    };

    return MaterialApp(
      navigatorKey: navigatorKey,
      locale: locale,
      supportedLocales: const [Locale('en'), Locale('bn')],
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      title: 'Distribution Management System',
      debugShowCheckedModeBanner: false,
      theme: AppThemes.getThemeData(themeType),

      builder: (context, child) {
        return AuthListenerWrapper(child: child!);
      },

      home: const SplashScreen(),
    );
  }
}
