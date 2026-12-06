import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:main_app/screens/onboardings/splash_screen.dart';
import 'package:main_app/services/auth_session.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Hide the phone's navigation buttons; a swipe from the bottom brings them back.
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual,
      overlays: [SystemUiOverlay.top]);
  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {
    dotenv.env['BASE_URL'] = 'http://185.149.192.42:3005';
  }
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: appNavigatorKey,
      localizationsDelegates: [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('fa', 'IR'),
        Locale('en', 'US'),
      ],
      locale: const Locale('fa', 'IR'),
      title: 'Salemina',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        // Disabled buttons keep white labels, so they need a visible grey.
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            disabledBackgroundColor: const Color(0xFF9AA5B1),
            disabledForegroundColor: Colors.white,
          ),
        ),
        textSelectionTheme: TextSelectionThemeData(
          cursorColor: const Color(0xFF657380),
          selectionColor: const Color(0xFF657380).withOpacity(0.3),
          selectionHandleColor: const Color(0xFF657380),
        ),
        inputDecorationTheme: InputDecorationTheme(
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15.0),
            borderSide: const BorderSide(
              color: Color(0xFF018A08),
              width: 2.0,
            ),
          ),
        ),
        primarySwatch: Colors.blue,
        fontFamily: 'yekanBakh',
      ),
      home: const SplashScreen(),
    );
  }
}
