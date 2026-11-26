import 'package:flutter/material.dart';

class AppTheme {
  static const Color lilas = Color(0xFFE9DFF8);
  static const Color lilasClaro = Color(0xFFF5F0FC);
  static const Color lilasEscuro = Color(0xFF9275BD);

  static const Color azul = Color(0xFFDCECF8);
  static const Color azulClaro = Color(0xFFF0F7FC);
  static const Color azulEscuro = Color(0xFF729BB9);

  static const Color fundo = Colors.white;
  static const Color texto = Color(0xFF393644);
  static const Color textoSecundario = Color(0xFF85818E);
  static const Color borda = Color(0xFFECE9F0);

  static const Color verde = Color(0xFFDDF1E2);
  static const Color amarelo = Color(0xFFFFF0C9);
  static const Color vermelho = Color(0xFFFFE0E0);

  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: Colors.white,
      primaryColor: lilasEscuro,
      colorScheme: ColorScheme.fromSeed(
        seedColor: lilasEscuro,
        primary: lilasEscuro,
        secondary: azulEscuro,
        surface: Colors.white,
      ),
      fontFamily: 'Roboto',
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        foregroundColor: texto,
        elevation: 0,
        centerTitle: false,
        surfaceTintColor: Colors.transparent,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: const Color(0xFFFAF9FC),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 17,
        ),
        hintStyle: const TextStyle(color: textoSecundario),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(17),
          borderSide: const BorderSide(color: borda),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(17),
          borderSide: const BorderSide(color: borda),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(17),
          borderSide: const BorderSide(color: lilasEscuro, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: lilasEscuro,
          foregroundColor: Colors.white,
          elevation: 0,
          minimumSize: const Size(double.infinity, 54),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(17),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
