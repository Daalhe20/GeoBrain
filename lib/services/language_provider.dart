import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_localizations.dart';

// ─────────────────────────────────────────────────────────────────────────────
// LanguageProvider — notifica cambios de idioma a toda la app
// Uso:
//   // En main.dart:
//   ChangeNotifierProvider(create: (_) => LanguageProvider()..load())
//
//   // En cualquier widget:
//   final loc = context.watch<LanguageProvider>().loc;
//   Text(loc.hello)
// ─────────────────────────────────────────────────────────────────────────────

class LanguageProvider extends ChangeNotifier {
  static const _prefKey = 'app_language';

  AppLocalizations _loc = const AppLocalizations('es');

  AppLocalizations get loc => _loc;
  String get languageCode => _loc.languageCode;

  /// Carga el idioma guardado (llamar en main.dart al arrancar)
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final code  = prefs.getString(_prefKey) ?? _deviceLanguage();
    _loc = AppLocalizations(code);
    notifyListeners();
  }

  /// Cambia el idioma y lo persiste
  Future<void> setLanguage(String code) async {
    if (!AppLocalizations.supported.contains(code)) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, code);
    _loc = AppLocalizations(code);
    notifyListeners();
  }

  /// Detecta el idioma del dispositivo y lo usa si está soportado
  String _deviceLanguage() {
    final deviceLang = WidgetsBinding
        .instance.platformDispatcher.locale.languageCode;
    return AppLocalizations.supported.contains(deviceLang)
        ? deviceLang : 'es';
  }
}