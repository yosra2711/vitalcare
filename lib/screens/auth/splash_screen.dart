//  VitalCare — Splash Screen
//  Design : Teal Premium Medical


import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants.dart';
import 'welcome_screen.dart'; // On créera ce fichier après

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {

  @override
  void initState() {
    super.initState();
    // Navigation automatique vers Welcome après 3 secondes
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          PageRouteBuilder(
            pageBuilder: (_, __, ___) => const WelcomeScreen(),
            // Transition fondu élégant
            transitionsBuilder: (_, anim, __, child) {
              return FadeTransition(opacity: anim, child: child);
            },
            transitionDuration: const Duration(milliseconds: 600),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: VitalColors.primary,
      body: Stack(
        children: [

          // Formes décoratives teal 
          _buildDecorativeShapes(size),

          // Contenu centré 
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [

                // Logo container blanc
                Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(32),
                    boxShadow: [
                      BoxShadow(
                        color: VitalColors.primaryDark.withOpacity(0.4),
                        blurRadius: 40,
                        offset: const Offset(0, 16),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Icon(
                      Icons.monitor_heart_rounded,
                      size: 56,
                      color: VitalColors.primary,
                    ),
                  ),
                )
                .animate()
                .scale(
                  begin: const Offset(0.5, 0.5),
                  end: const Offset(1.0, 1.0),
                  duration: 700.ms,
                  curve: Curves.elasticOut,
                )
                .fadeIn(duration: 400.ms),

                const SizedBox(height: 28),

                // Nom de l'app
                Text(
                  'VitalCare',
                  style: GoogleFonts.poppins(
                    fontSize: 40,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: -0.5,
                  ),
                )
                .animate(delay: 300.ms)
                .fadeIn(duration: 500.ms)
                .slideY(begin: 0.3, end: 0),

                const SizedBox(height: 8),

                // Sous-titre
                Text(
                  'Évaluation du risque anesthésique',
                  style: GoogleFonts.poppins(
                    fontSize: 15,
                    fontWeight: FontWeight.w400,
                    color: Colors.white.withOpacity(0.85),
                    letterSpacing: 0.3,
                  ),
                )
                .animate(delay: 500.ms)
                .fadeIn(duration: 500.ms)
                .slideY(begin: 0.3, end: 0),

                const SizedBox(height: 12),

                // Badge hôpital
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(VitalRadius.full),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.4),
                    ),
                  ),
                  child: Text(
                    'EPS Taher Sfar · Mahdia',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                )
                .animate(delay: 700.ms)
                .fadeIn(duration: 500.ms),

              ],
            ),
          ),

          // Indicateur de chargement en bas 
          Positioned(
            bottom: 60,
            left: 0,
            right: 0,
            child: Column(
              children: [
                // Barre de progression animée
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 80),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(VitalRadius.full),
                    child: LinearProgressIndicator(
                      backgroundColor: Colors.white.withOpacity(0.3),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Colors.white,
                      ),
                      minHeight: 3,
                    ),
                  ),
                )
                .animate(delay: 800.ms)
                .fadeIn(duration: 400.ms),

                const SizedBox(height: 16),

                Text(
                  'Chargement en cours...',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: Colors.white.withOpacity(0.7),
                  ),
                )
                .animate(delay: 900.ms)
                .fadeIn(duration: 400.ms),
              ],
            ),
          ),
        ],
      ),
    );
  }

  
  // Formes décoratives teal (cercles + arche)
  
  Widget _buildDecorativeShapes(Size size) {
    return Stack(
      children: [

        // Grand cercle en haut à droite
        Positioned(
          top: -size.width * 0.25,
          right: -size.width * 0.15,
          child: Container(
            width: size.width * 0.6,
            height: size.width * 0.6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: VitalColors.primaryDark.withOpacity(0.5),
            ),
          ),
        ),

        // Cercle moyen en bas à gauche
        Positioned(
          bottom: -size.width * 0.2,
          left: -size.width * 0.15,
          child: Container(
            width: size.width * 0.55,
            height: size.width * 0.55,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: VitalColors.primaryDark.withOpacity(0.4),
            ),
          ),
        ),

        // Petit cercle décoratif milieu gauche
        Positioned(
          top: size.height * 0.25,
          left: -30,
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.08),
            ),
          ),
        ),

        // Petit cercle décoratif milieu droit
        Positioned(
          bottom: size.height * 0.3,
          right: -20,
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.08),
            ),
          ),
        ),

      ],
    );
  }
}