import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_application_1/pages/conditions.dart';
import 'package:flutter_application_1/pages/edit_profile.dart';
import 'package:flutter_application_1/pages/main/plan.dart';
import 'package:flutter_application_1/pages/report_tecnica.dart';
import 'package:flutter_application_1/pages/sedes.dart';
import 'package:flutter_application_1/pages/solucion_tecnica.dart';
import 'package:flutter_application_1/pages/tips.dart';
import 'package:flutter_application_1/pages/visites.dart';
import 'firebase_options.dart';
import 'util.dart';
import 'theme.dart';
import 'package:flutter_application_1/pages/login_page.dart';
import 'package:flutter_application_1/pages/main_page.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('es_ES', null);
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

@override
Widget build(BuildContext context) {
  final brightness = View.of(context).platformDispatcher.platformBrightness;
  TextTheme textTheme = createTextTheme(
    context,
    "AR One Sans",
    "AR One Sans",
  );
  MaterialTheme theme = MaterialTheme(textTheme);

  return MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: brightness == Brightness.light ? theme.light() : theme.light(),
    themeMode: ThemeMode.light,
    
    localizationsDelegates: const [
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: const [
      Locale('es', 'ES'), // Español
    ],
    locale: const Locale('es', 'ES'),

    initialRoute: 'login',
    routes: {
      'login': (context) => LoginPage(),
      'main': (context) => MainPage(),
      'plan': (context) => Plan(),
      'editProfile': (context) => EditProfile(),
      'solucionTecnica': (context) => SolucionTecnica(),
      'reportTecnica': (context) => ReportTecnica(),
      'sedes': (context) => SedesPage(),
      'conditions': (context) => ConditionsPage(),
      'tips': (context) => TipsPage(),
      'visitas': (context) => Visites(),
    },
  );
}
}