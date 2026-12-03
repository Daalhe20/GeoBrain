import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'firebase_options.dart';
import 'screens/login_screen.dart';
import 'screens/new_main_menu_screen.dart';
import 'services/language_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Carga el idioma guardado antes de pintar
  final langProvider = LanguageProvider();
  await langProvider.load();

  runApp(
    ChangeNotifierProvider.value(
      value: langProvider,
      child: const GeoBrainApp(),
    ),
  );
}

class GeoBrainApp extends StatelessWidget {
  const GeoBrainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'GeoBrain',
      debugShowCheckedModeBanner: false,
      theme: _buildTheme(),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              backgroundColor: Color(0xFF07071A),
              body: Center(
                child: CircularProgressIndicator(color: Color(0xFF1A7FD4)),
              ),
            );
          }
          if (snapshot.hasData) return const MainMenuScreen();
          return const LoginScreen();
        },
      ),
    );
  }

  static ThemeData _buildTheme() => ThemeData(
    useMaterial3: false,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: const Color(0xFF07071A),
    canvasColor: const Color(0xFF12122a),
    cardColor: const Color(0xFF12122a),
    dialogBackgroundColor: const Color(0xFF12122a),
    colorScheme: const ColorScheme(
      brightness: Brightness.dark,
      primary: Color(0xFF1A7FD4),
      onPrimary: Colors.white,
      secondary: Color(0xFFFFD700),
      onSecondary: Colors.black,
      error: Color(0xFFCF6679),
      onError: Colors.black,
      surface: Color(0xFF12122a),
      onSurface: Colors.white,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF0D1C2E),
      foregroundColor: Colors.white,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
    ),
    popupMenuTheme: const PopupMenuThemeData(color: Color(0xFF0D1C2E)),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: Color(0xFF0D1C2E),
      contentTextStyle: TextStyle(color: Colors.white),
    ),
  );
}