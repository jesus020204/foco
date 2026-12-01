import 'package:flutter/material.dart';

/// Configuración centralizada del tema claro y la paleta de colores de Foco.
class AppTheme {
  // Paleta principal definida en la guía de estilo.
  static const Color mistGray = Color(0xFFF4F5F8);
  static const Color indigoBlue = Color(0xFF3B38F2);
  static const Color acidLime = Color(0xFFCEF47A);
  static const Color inkBlack = Color(0xFF141416);

  // Colores de soporte para superficies de tarjetas, textos secundarios y bordes.
  static const Color surfaceWhite = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF5A5B63);
  static const Color borderColor = Color(0xFFE2E4EC);

  /// Tema claro principal con la tipografía local DMSans.
  static ThemeData get lightTheme {
    return ThemeData(
      fontFamily: 'DMSans',
      scaffoldBackgroundColor: mistGray,
      primaryColor: indigoBlue,
      // Esquema explícito para mantener los códigos HEX exactos de la guía.
      colorScheme: const ColorScheme.light(
        primary: indigoBlue,
        onPrimary: surfaceWhite,
        secondary: acidLime,
        onSecondary: inkBlack,
        surface: surfaceWhite,
        onSurface: inkBlack,
        outline: borderColor,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: mistGray,
        foregroundColor: inkBlack,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontFamily: 'DMSans',
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: inkBlack,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: indigoBlue,
          foregroundColor: surfaceWhite,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontFamily: 'DMSans',
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      textTheme: const TextTheme(
        headlineMedium: TextStyle(fontWeight: FontWeight.w700, color: inkBlack),
        titleMedium: TextStyle(fontWeight: FontWeight.w700, color: inkBlack),
        bodyMedium: TextStyle(fontWeight: FontWeight.w400, color: inkBlack),
        bodySmall: TextStyle(fontWeight: FontWeight.w400, color: textSecondary),
      ),
    );
  }
}
