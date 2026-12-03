import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  CoinEmoji — muestra 🪙 en Android 12+ y en iOS/Web,
//  y 💰 en Android 11 o inferior donde 🪙 no está disponible.
//
//  Uso:
//    CoinEmoji(size: 14)   → inline en texto
//    CoinEmoji(size: 28)   → icono grande
// ─────────────────────────────────────────────────────────────────────────────
class CoinEmoji extends StatelessWidget {
  final double size;
  const CoinEmoji({super.key, this.size = 16});

  static bool? _supported;

  static bool _isCoinSupported() {
    if (_supported != null) return _supported!;
    if (kIsWeb || !Platform.isAndroid) {
      _supported = true;
      return true;
    }
    // 🪙 fue añadido en Android 12 (API 31)
    // Platform.operatingSystemVersion devuelve algo como "12" o "11"
    try {
      final v = int.tryParse(
            Platform.operatingSystemVersion.split(' ').first) ?? 0;
      _supported = v >= 12;
    } catch (_) {
      _supported = false;
    }
    return _supported!;
  }

  @override
  Widget build(BuildContext context) {
    final emoji = _isCoinSupported() ? '🪙' : '💰';
    return Text(emoji, style: TextStyle(fontSize: size));
  }
}