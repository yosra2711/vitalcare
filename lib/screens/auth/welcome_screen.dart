//  VitalCare — Welcome / Onboarding Screen
//  Design : Teal Premium Medical


import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants.dart';
import 'login_screen.dart';
import 'register_screen.dart'; // fichier temporaire — on créera après

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {

  // Contrôle le slide actuel (onboarding 3 pages)
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<_OnboardingData> _pages = [
    _OnboardingData(
      icon: Icons.monitor_heart_rounded,
      title: 'Triage intelligent\ndes patients',
      subtitle: 'Classifiez automatiquement chaque patient selon son niveau de risque anesthésique grâce à l\'IA.',
      color: VitalColors.primary,
    ),
    _OnboardingData(
      icon: Icons.camera_alt_rounded,
      title: 'Analyse visuelle\nen temps réel',
      subtitle: 'Capturez 3 photos cliniques et obtenez une évaluation Mallampati instantanée par intelligence artificielle.',
      color: const Color(0xFF00897B),
    ),
    _OnboardingData(
      icon: Icons.verified_rounded,
      title: 'Décision médicale\nassistée',
      subtitle: 'L\'anesthésiste reçoit un rapport structuré et prend la décision finale en toute confiance.',
      color: VitalColors.primary,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: VitalColors.background,
      body: Stack(
        children: [

          // Formes décoratives haut 
          _buildTopDecoration(size),

          // Contenu principal 
          Column(
            children: [

              // Zone illustration (60% de l'écran)
              SizedBox(
                height: size.height * 0.55,
                child: PageView.builder(
                  controller: _pageController,
                  onPageChanged: (i) => setState(() => _currentPage = i),
                  itemCount: _pages.length,
                  itemBuilder: (context, index) {
                    return _buildIllustrationPage(
                      _pages[index],
                      size,
                      index,
                    );
                  },
                ),
              ),

              // Zone texte + boutons (40% de l'écran)
              Expanded(
                child: _buildBottomContent(size),
              ),
            ],
          ),

          // Bouton Skip 
          Positioned(
            top: 50,
            right: 24,
            child: TextButton(
              onPressed: _goToLogin,
              child: Text(
                'Passer',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.white.withOpacity(0.9),
                ),
              ),
            ).animate().fadeIn(duration: 600.ms, delay: 400.ms),
          ),
        ],
      ),
    );
  }

  
  //  Décoration en haut (fond teal arrondi)
  
  Widget _buildTopDecoration(Size size) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: Container(
        height: size.height * 0.58,
        decoration: BoxDecoration(
          color: VitalColors.primary,
          borderRadius: BorderRadius.only(
            bottomLeft: Radius.circular(size.width * 0.12),
            bottomRight: Radius.circular(size.width * 0.12),
          ),
        ),
        child: Stack(
          children: [
            // Cercle décoratif haut droit
            Positioned(
              top: -40,
              right: -40,
              child: Container(
                width: 180,
                height: 180,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: VitalColors.primaryDark.withOpacity(0.5),
                ),
              ),
            ),
            // Cercle décoratif bas gauche
            Positioned(
              bottom: 20,
              left: -50,
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withOpacity(0.07),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  
  //  Page illustration (icône + titre page)
  
  Widget _buildIllustrationPage(
    _OnboardingData data,
    Size size,
    int index,
  ) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [

        const SizedBox(height: 60),

        // Icône dans un container blanc avec ombre
        Container(
          width: 140,
          height: 140,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(40),
            boxShadow: [
              BoxShadow(
                color: VitalColors.primaryDark.withOpacity(0.3),
                blurRadius: 40,
                offset: const Offset(0, 20),
              ),
            ],
          ),
          child: Icon(
            data.icon,
            size: 72,
            color: VitalColors.primary,
          ),
        )
        .animate(key: ValueKey('icon_$index'))
        .scale(
          begin: const Offset(0.7, 0.7),
          end: const Offset(1.0, 1.0),
          duration: 500.ms,
          curve: Curves.elasticOut,
        )
        .fadeIn(duration: 400.ms),

        const SizedBox(height: 32),

        // Titre de la slide
        Text(
          data.title,
          textAlign: TextAlign.center,
          style: GoogleFonts.poppins(
            fontSize: 26,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            height: 1.2,
          ),
        )
        .animate(key: ValueKey('title_$index'))
        .fadeIn(duration: 400.ms, delay: 100.ms)
        .slideY(begin: 0.2, end: 0),

      ],
    );
  }

  
  // Contenu bas — texte, dots, boutons
  
  Widget _buildBottomContent(Size size) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [

          // Sous-titre de la page courante
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 400),
            child: Text(
              _pages[_currentPage].subtitle,
              key: ValueKey(_currentPage),
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: VitalColors.textSecondary,
                height: 1.6,
              ),
            ),
          ),

          // Indicateurs de pages (dots)
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              _pages.length,
              (i) => AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: _currentPage == i ? 28 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: _currentPage == i
                      ? VitalColors.primary
                      : VitalColors.primaryLight,
                  borderRadius: BorderRadius.circular(VitalRadius.full),
                ),
              ),
            ),
          ),

          // Boutons
          Column(
            children: [

              // Bouton principal (Suivant / Commencer)
              ElevatedButton(
                onPressed: () {
                  if (_currentPage < _pages.length - 1) {
                    _pageController.nextPage(
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeInOut,
                    );
                  } else {
                    _goToLogin();
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: VitalColors.primary,
                  minimumSize: const Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(VitalRadius.lg),
                  ),
                  elevation: 0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _currentPage < _pages.length - 1
                          ? 'Suivant'
                          : 'Commencer',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Lien inscription
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Nouveau médecin ? ',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: VitalColors.textSecondary,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const RegisterScreen(),
                        ),
                      );
                    },
                    child: Text(
                      "S'inscrire",
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: VitalColors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _goToLogin() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }
}


// Modèle de données pour chaque slide

class _OnboardingData {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  const _OnboardingData({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
  });
}