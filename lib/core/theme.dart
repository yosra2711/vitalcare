import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'constants.dart';

class VitalTheme {
  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,

      colorScheme: const ColorScheme.light(
        primary:    VitalColors.primary,
        secondary:  VitalColors.primaryDark,
        error:      VitalColors.danger,
        surface:    VitalColors.surface,
        onPrimary:  Colors.white,
        onSurface:  VitalColors.textPrimary,
      ),

      scaffoldBackgroundColor: VitalColors.background,

      // Typographie Poppins 
      textTheme: TextTheme(
        displayLarge: GoogleFonts.poppins(
          fontSize: 32, fontWeight: FontWeight.w700,
          color: VitalColors.textPrimary,
        ),
        displayMedium: GoogleFonts.poppins(
          fontSize: 26, fontWeight: FontWeight.w700,
          color: VitalColors.textPrimary,
        ),
        headlineLarge: GoogleFonts.poppins(
          fontSize: 22, fontWeight: FontWeight.w600,
          color: VitalColors.textPrimary,
        ),
        headlineMedium: GoogleFonts.poppins(
          fontSize: 18, fontWeight: FontWeight.w600,
          color: VitalColors.textPrimary,
        ),
        bodyLarge: GoogleFonts.poppins(
          fontSize: 16, fontWeight: FontWeight.w400,
          color: VitalColors.textPrimary, height: 1.6,
        ),
        bodyMedium: GoogleFonts.poppins(
          fontSize: 14, fontWeight: FontWeight.w400,
          color: VitalColors.textSecondary, height: 1.5,
        ),
        bodySmall: GoogleFonts.poppins(
          fontSize: 12, fontWeight: FontWeight.w400,
          color: VitalColors.textHint,
        ),
        labelLarge: GoogleFonts.poppins(
          fontSize: 16, fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),

      // AppBar 
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.white,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        titleTextStyle: GoogleFonts.poppins(
          fontSize: 18, fontWeight: FontWeight.w600,
          color: VitalColors.textPrimary,
        ),
        iconTheme: const IconThemeData(color: VitalColors.textPrimary),
      ),

      // Boutons 
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: VitalColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 56),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(VitalRadius.lg),
          ),
          elevation: 0,
          textStyle: GoogleFonts.poppins(
            fontSize: 16, fontWeight: FontWeight.w600,
          ),
        ),
      ),

      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: VitalColors.primary,
          minimumSize: const Size(double.infinity, 56),
          side: const BorderSide(color: VitalColors.primary, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(VitalRadius.lg),
          ),
          textStyle: GoogleFonts.poppins(
            fontSize: 16, fontWeight: FontWeight.w600,
          ),
        ),
      ),

      // Champs de saisie 
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: VitalColors.surface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 20, vertical: 18,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(VitalRadius.lg),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(VitalRadius.lg),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(VitalRadius.lg),
          borderSide: const BorderSide(
            color: VitalColors.primary, width: 2,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(VitalRadius.lg),
          borderSide: const BorderSide(color: VitalColors.danger),
        ),
        hintStyle: GoogleFonts.poppins(
          fontSize: 14, color: VitalColors.textHint,
        ),
        prefixIconColor: VitalColors.textSecondary,
      ),

      // Cards 
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(VitalRadius.xl),
        ),
        shadowColor: Colors.black.withOpacity(0.08),
        margin: EdgeInsets.zero,
      ),
    );
  }
}