import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ShadcnTheme {
  // Colors - New Brand Palette
  static const Color background = Color(0xFFF6F6F6); 
  static const Color card = Color(0xFFFFFFFF);
  static const Color foreground = Color(0xFF242424);
  static const Color muted = Color(0xFFF6F6F6); 
  static const Color mutedForeground = Color(0xFF797979);
  static const Color border = Color(0xFFE8E8E8);
  static const Color primary = Color(0xFF185C5C); 
  static const Color primaryForeground = Color(0xFFFFFFFF);
  static const Color accent = Color(0xFFFFA12E); 
  static const Color accentForeground = Color(0xFFFFFFFF);
  static const Color destructive = Color(0xFFF43F5E); 
  static const Color destructiveForeground = Color(0xFFFFFFFF);
  
  // Semantic Status
  static const Color success = Color(0xFF10B981); 
  static const Color info = Color(0xFF3B82F6); 
  static const Color warning = Color(0xFFFFA12E);
  static const Color fieldFill = Color(0xFFF6F6F6);
  static const Color navyCTA = Color(0xFF185C5C); 

  // Elevation / Shadows
  static List<BoxShadow> get shadowSm => [
    BoxShadow(
      color: Colors.black.withOpacity(0.05),
      blurRadius: 2,
      offset: const Offset(0, 1),
    ),
  ];

  static List<BoxShadow> get shadowMd => [
    BoxShadow(
      color: Colors.black.withOpacity(0.08),
      blurRadius: 12,
      offset: const Offset(0, 4),
    ),
  ];

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.light(
      surface: background,
      onSurface: foreground,
      primary: primary,
      onPrimary: primaryForeground,
      secondary: muted,
      onSecondary: mutedForeground,
      error: destructive,
      onError: destructiveForeground,
      outline: border,
    ),
    scaffoldBackgroundColor: background,
    textTheme: GoogleFonts.interTextTheme().copyWith(
      displayLarge: GoogleFonts.inter(fontSize: 32, fontWeight: FontWeight.w800, color: foreground, letterSpacing: -1),
      displayMedium: GoogleFonts.inter(fontSize: 24, fontWeight: FontWeight.w700, color: foreground, letterSpacing: -0.5),
      displaySmall: GoogleFonts.inter(fontSize: 20, fontWeight: FontWeight.w600, color: foreground),
      headlineMedium: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w600, color: foreground),
      bodyLarge: GoogleFonts.inter(fontSize: 16, color: foreground, height: 1.5),
      bodyMedium: GoogleFonts.inter(fontSize: 14, color: foreground, height: 1.5),
      bodySmall: GoogleFonts.inter(fontSize: 12, color: mutedForeground),
      labelLarge: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, color: foreground),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: background,
      foregroundColor: foreground,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: foreground),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primary,
        foregroundColor: primaryForeground,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600, letterSpacing: 0.2),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: foreground,
        side: const BorderSide(color: border, width: 1.5),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: card,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: destructive, width: 1.5),
      ),
      hintStyle: GoogleFonts.inter(color: mutedForeground, fontSize: 14),
      labelStyle: GoogleFonts.inter(color: foreground, fontWeight: FontWeight.w500),
    ),
    dividerTheme: const DividerThemeData(
      color: border,
      thickness: 1,
      space: 1,
    ),
  );
}

