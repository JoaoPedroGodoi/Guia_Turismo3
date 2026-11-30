import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'controllers/auth_controller.dart';
import 'controllers/gps_controller.dart';
import 'controllers/lugar_controller.dart';
import 'screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  bool firebaseOk = true;
  try {
    await Firebase.initializeApp();
  } catch (_) {
    // Sem google-services.json: mostra um aviso em vez de fechar o app.
    firebaseOk = false;
  }
  runApp(MyApp(firebaseOk: firebaseOk));
}

class MyApp extends StatelessWidget {
  final bool firebaseOk;
  const MyApp({super.key, required this.firebaseOk});

  @override
  Widget build(BuildContext context) {
    final tema = ThemeData(
      colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      useMaterial3: true,
    );
    if (!firebaseOk) {
      return MaterialApp(
        theme: tema,
        home: const Scaffold(
          body: Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Firebase não configurado.\nAdicione android/app/google-services.json.',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      );
    }
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthController()),
        ChangeNotifierProvider(create: (_) => LugarController()),
        ChangeNotifierProvider(create: (_) => GpsController()),
      ],
      child: MaterialApp(
        title: 'Guia Turismo',
        debugShowCheckedModeBanner: false,
        theme: tema,
        home: const SplashScreen(),
      ),
    );
  }
}
