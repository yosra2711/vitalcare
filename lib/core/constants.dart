import 'package:flutter/material.dart';

//  VitalCare — Palette & Constantes (Nouveau Design Teal)

class VitalColors {
  // Couleurs principales 
  static const Color primary       = Color(0xFF00BFA5);
  static const Color primaryDark   = Color(0xFF00897B);
  static const Color primaryLight  = Color(0xFFE0F2F1);

  // Fonds
  static const Color background    = Color(0xFFFFFFFF);
  static const Color surface       = Color(0xFFF8FFFE);

  // Textes
  static const Color textPrimary   = Color(0xFF1A2E35);
  static const Color textSecondary = Color(0xFF607D8B);
  static const Color textHint      = Color(0xFFB0BEC5);

  // États
  static const Color success       = Color(0xFF00C853);
  static const Color warning       = Color(0xFFFF6D00);
  static const Color danger        = Color(0xFFD50000);

  // Risque patients
  static const Color riskEasy      = Color(0xFF00C853);
  static const Color riskMedium    = Color(0xFFFF6D00);
  static const Color riskHard      = Color(0xFFD50000);
}

class VitalSpacing {
  static const double xs   = 4.0;
  static const double sm   = 8.0;
  static const double md   = 16.0;
  static const double lg   = 24.0;
  static const double xl   = 32.0;
  static const double xxl  = 48.0;
}

class VitalRadius {
  static const double sm   = 8.0;
  static const double md   = 16.0;
  static const double lg   = 24.0;
  static const double xl   = 32.0;
  static const double full = 100.0;
}