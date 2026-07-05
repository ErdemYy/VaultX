import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

abstract final class VaultXColors {
  static const deepSpace = Color(0xFF050816);
  static const voidBlack = Color(0xFF02030A);
  static const obsidian = Color(0xFF080D20);
  static const deepNavy = Color(0xFF1E3A8A);
  static const electricNavy = Color(0xFF153E97);
  static const premiumGold = Color(0xFFD4AF37);
  static const paleGold = Color(0xFFFFE8A3);
  static const crystalBlue = Color(0xFF79B7FF);
  static const porcelain = Color(0xFFF7F3E8);
}

abstract final class VaultXTheme {
  static ThemeData get dark {
    final base = ThemeData.dark(useMaterial3: true);
    final textTheme = GoogleFonts.spaceGroteskTextTheme(base.textTheme).apply(
      bodyColor: VaultXColors.porcelain,
      displayColor: VaultXColors.porcelain,
    );

    return base.copyWith(
      scaffoldBackgroundColor: VaultXColors.deepSpace,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      colorScheme:
          ColorScheme.fromSeed(
            seedColor: VaultXColors.deepNavy,
            brightness: Brightness.dark,
          ).copyWith(
            primary: VaultXColors.premiumGold,
            secondary: VaultXColors.crystalBlue,
            surface: VaultXColors.deepSpace,
            onSurface: VaultXColors.porcelain,
          ),
      textTheme: textTheme,
    );
  }
}
