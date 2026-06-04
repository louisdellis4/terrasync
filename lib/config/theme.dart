import 'package:flutter/material.dart';

class AppColors {
  static const bg = Color(0xFFF4EFE1);
  static const bg2 = Color(0xFFEDE8D8);
  static const card = Color(0xFFFEFCF5);
  static const alt = Color(0x0D2D503C);

  static const green = Color(0xFF1B3A2D);
  static const greenMid = Color(0xFF2D5F3E);
  static const greenAccent = Color(0xFF4A9B6A);
  static const greenPale = Color(0xFFE8F0E4);
  static const greenDark = Color(0xFF0F2419);

  static const gold = Color(0xFFD4A843);
  static const goldDark = Color(0xFFB8912C);
  static const goldLight = Color(0x1FD4A843);

  static const text = Color(0xFF1B3A2D);
  static const muted = Color(0xFF6B7C6F);
  static const light = Color(0xFF8A9B8E);

  static const border = Color(0xFFD8D2C0);
  static const borderLight = Color(0xFFE8E2D0);

  static const error = Color(0xFFC45B4A);
  static const errorBg = Color(0x14C45B4A);
  static const warning = Color(0xFFE8A83E);
  static const warningBg = Color(0x14E8A83E);
  static const white = Color(0xFFFFFFFF);
}

class AppTheme {
  static ThemeData get theme => ThemeData(
        useMaterial3: true,
        fontFamily: 'DMSans',
        scaffoldBackgroundColor: AppColors.bg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.green,
          brightness: Brightness.light,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          foregroundColor: AppColors.text,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.card,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.border, width: 1.5),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: AppColors.border, width: 1.5),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide:
                const BorderSide(color: AppColors.greenAccent, width: 2),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.green,
            foregroundColor: AppColors.white,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            textStyle:
                const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
      );

  static const serif = TextStyle(fontFamily: 'DMSerifDisplay');

  static TextStyle title = const TextStyle(
    fontFamily: 'DMSerifDisplay',
    fontSize: 28,
    fontWeight: FontWeight.w400,
    color: AppColors.green,
    height: 1.2,
  );

  static const subtitle = TextStyle(
    fontSize: 14,
    color: AppColors.muted,
    height: 1.55,
  );

  static const sectionLabel = TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w700,
    letterSpacing: 1.5,
    color: AppColors.greenAccent,
  );
}
