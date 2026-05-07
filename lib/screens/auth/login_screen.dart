import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants.dart';
import 'register_screen.dart';
import '../specialist/specialist_dashboard.dart';
import '../anesthetist/anesthetist_dashboard.dart';
import '../admin/admin_dashboard.dart';
import '../admin/bi_dashboard.dart';
import '../shared/notifications_screen.dart';
import '../admin/doctor_validation_screen.dart';
import '../admin/account_management_screen.dart';
import '../specialist/capture_photos_screen.dart';
import '../../widgets/profile_update_sheet.dart';

import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/api_client.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {

  final _formKey            = GlobalKey<FormState>();
  final _emailController    = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword     = true;
  bool _isLoading           = false;
  int  _tentativesEchouees  = 0;
  bool _compteBloque        = false;
  DateTime? _deblocageAt;   // Heure de déblocage automatique

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: VitalColors.background,
      body: Row(
        children: [

          // Panneau gauche (illustration teal) 
          // Visible uniquement sur tablette (largeur > 600)
          if (size.width > 600)
            Expanded(
              flex: 5,
              child: _buildLeftPanel(size),
            ),

          // Panneau droit (formulaire)
          Expanded(
            flex: size.width > 600 ? 5 : 10,
            child: _buildRightPanel(size),
          ),
        ],
      ),
    );
  }

  // Panneau gauche — illustration teal
  
  Widget _buildLeftPanel(Size size) {
    return Container(
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [VitalColors.primary, VitalColors.primaryDark],
        ),
      ),
      child: Stack(
        children: [

          // Cercles décoratifs
          Positioned(
            top: -60,
            left: -60,
            child: _decorCircle(240, Colors.white.withOpacity(0.08)),
          ),
          Positioned(
            bottom: -80,
            right: -80,
            child: _decorCircle(280, Colors.white.withOpacity(0.06)),
          ),
          Positioned(
            top: size.height * 0.4,
            left: -30,
            child: _decorCircle(120, Colors.white.withOpacity(0.06)),
          ),

          // Contenu centré
          Center(
            child: Padding(
              padding: const EdgeInsets.all(40),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [

                  // Logo
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(28),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 40,
                          offset: const Offset(0, 16),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.monitor_heart_rounded,
                      size: 52,
                      color: VitalColors.primary,
                    ),
                  )
                  .animate()
                  .scale(duration: 600.ms, curve: Curves.elasticOut)
                  .fadeIn(),

                  const SizedBox(height: 28),

                  Text(
                    'VitalCare',
                    style: GoogleFonts.poppins(
                      fontSize: 36,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: -0.5,
                    ),
                  )
                  .animate(delay: 200.ms)
                  .fadeIn(duration: 500.ms)
                  .slideY(begin: 0.2, end: 0),

                  const SizedBox(height: 10),

                  Text(
                    'Évaluation du risque\nanesthésique par IA',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w400,
                      color: Colors.white.withOpacity(0.85),
                      height: 1.5,
                    ),
                  )
                  .animate(delay: 350.ms)
                  .fadeIn(duration: 500.ms),

                  const SizedBox(height: 40),

                  // 3 features
                  ...[
                    (Icons.speed_rounded, 'Triage rapide des patients'),
                    (Icons.psychology_rounded, 'Analyse IA Mallampati'),
                    (Icons.verified_rounded, 'Décision anesthésiste'),
                  ].asMap().entries.map((e) =>
                    _featureItem(e.value.$1, e.value.$2, e.key * 100),
                  ),
                ],
              ),
            ),
          ),

          // Badge hôpital en bas
          Positioned(
            bottom: 32,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(VitalRadius.full),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.3),
                  ),
                ),
                child: Text(
                  'EPS Taher Sfar · Mahdia',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _featureItem(IconData icon, String label, int delayMs) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: Colors.white, size: 18),
          ),
          const SizedBox(width: 12),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Colors.white.withOpacity(0.9),
            ),
          ),
        ],
      ),
    )
    .animate(delay: Duration(milliseconds: 500 + delayMs))
    .fadeIn(duration: 400.ms)
    .slideX(begin: -0.2, end: 0);
  }

  Widget _decorCircle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }

  
  // Panneau droit — formulaire de connexion
  
  Widget _buildRightPanel(Size size) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 48),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // En-tête 
              const SizedBox(height: 20),

              Text(
                'Bon retour',
                style: GoogleFonts.poppins(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  color: VitalColors.textPrimary,
                ),
              )
              .animate()
              .fadeIn(duration: 500.ms)
              .slideY(begin: 0.2, end: 0),

              const SizedBox(height: 6),

              Text(
                'Connectez-vous à votre espace médical',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: VitalColors.textSecondary,
                ),
              )
              .animate(delay: 100.ms)
              .fadeIn(duration: 500.ms),

              const SizedBox(height: 36),

              // Formulaire 
              Form(
                key: _formKey,
                child: Column(
                  children: [

                    // Champ Email
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: VitalColors.textPrimary,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'Email professionnel',
                        prefixIcon: Icon(
                          Icons.email_outlined,
                          size: 22,
                        ),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Email requis';
                        if (!v.contains('@')) return 'Email invalide';
                        return null;
                      },
                    )
                    .animate(delay: 200.ms)
                    .fadeIn(duration: 400.ms)
                    .slideY(begin: 0.1, end: 0),

                    const SizedBox(height: 20),

                    // Champ Mot de passe
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: VitalColors.textPrimary,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Mot de passe',
                        prefixIcon: const Icon(
                          Icons.lock_outline,
                          size: 22,
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                            size: 22,
                            color: VitalColors.textSecondary,
                          ),
                          onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword,
                          ),
                        ),
                      ),
                      validator: (v) {
                        if (v == null || v.isEmpty) {
                          return 'Mot de passe requis';
                        }
                        if (v.length < 6) return 'Minimum 6 caractères';
                        return null;
                      },
                    )
                    .animate(delay: 300.ms)
                    .fadeIn(duration: 400.ms)
                    .slideY(begin: 0.1, end: 0),

                    const SizedBox(height: 12),

                    // Mot de passe oublié
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {},
                        child: Text(
                          'Mot de passe oublié ?',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: VitalColors.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    )
                    .animate(delay: 350.ms)
                    .fadeIn(duration: 400.ms),

                    const SizedBox(height: 24),

                    // Après le champ mot de passe, avant le bouton 
                    if (_tentativesEchouees > 0 && !_compteBloque)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: VitalColors.warning.withOpacity(0.08),
                            borderRadius: BorderRadius.circular(VitalRadius.md),
                            border: Border.all(
                              color: VitalColors.warning.withOpacity(0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.warning_amber_rounded,
                                size: 18, color: VitalColors.warning,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${3 - _tentativesEchouees} tentative${(3 - _tentativesEchouees) > 1 ? 's' : ''} restante${(3 - _tentativesEchouees) > 1 ? 's' : ''} avant blocage',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: VitalColors.warning,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                    // Si compte bloqué 
                    if (_compteBloque)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: VitalColors.danger.withOpacity(0.06),
                            borderRadius: BorderRadius.circular(VitalRadius.md),
                            border: Border.all(
                              color: VitalColors.danger.withOpacity(0.3),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(
                                    Icons.lock_rounded,
                                    size: 18, color: VitalColors.danger,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Compte temporairement bloqué',
                                    style: GoogleFonts.poppins(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: VitalColors.danger,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '3 tentatives échouées détectées. Réessayez dans 5 minutes ou contactez l\'administrateur.',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: VitalColors.danger,
                                  height: 1.4,
                                ),
                              ),
                              const SizedBox(height: 10),
                              // Compte à rebours
                              _buildCountdown(),
                            ],
                          ),
                        ),
                      ),
                    // Après le champ mot de passe, avant le bouton 

                    // Bouton Se connecter 
                    _buildLoginButton()
                    .animate(delay: 400.ms)
                    .fadeIn(duration: 400.ms)
                    .slideY(begin: 0.1, end: 0),

                    const SizedBox(height: 28),

                    // Séparateur ──────
                    Row(
                      children: [
                        Expanded(
                          child: Divider(color: Colors.grey.shade200),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Text(
                            'ou',
                            style: GoogleFonts.poppins(
                              fontSize: 13,
                              color: VitalColors.textHint,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Divider(color: Colors.grey.shade200),
                        ),
                      ],
                    )
                    .animate(delay: 450.ms)
                    .fadeIn(duration: 400.ms),

                    const SizedBox(height: 24),

                    // Lien inscription 
                    Center(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Première connexion ? ',
                            style: GoogleFonts.poppins(
                              fontSize: 14,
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
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: VitalColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                    .animate(delay: 500.ms)
                    .fadeIn(duration: 400.ms),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.poppins(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: VitalColors.textPrimary,
      ),
    );
  }

  Widget _buildCountdown() {
    return TweenAnimationBuilder<int>(
      tween: IntTween(begin: 300, end: 0), // 5 minutes = 300 sec
      duration: const Duration(seconds: 300),
      onEnd: () {
        // Déblocage automatique après 5 minutes
        setState(() {
          _compteBloque       = false;
          _tentativesEchouees = 0;
        });
      },
      builder: (context, seconds, _) {
        final min = (seconds ~/ 60).toString().padLeft(2, '0');
        final sec = (seconds % 60).toString().padLeft(2, '0');
        return Row(
          children: [
            const Icon(
              Icons.timer_rounded,
              size: 14, color: VitalColors.danger,
            ),
            const SizedBox(width: 6),
            Text(
              'Déblocage dans $min:$sec',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: VitalColors.danger,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildLoginButton() {
    final bool disabled = _isLoading || _compteBloque;

    return GestureDetector(
      onTap: disabled ? null : _handleLogin,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(VitalRadius.lg),
          color: disabled
              ? Colors.grey.shade300
              : VitalColors.primary,
          boxShadow: disabled
              ? []
              : [
                  BoxShadow(
                    color: VitalColors.primary.withOpacity(0.35),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
        ),
        child: Center(
          child: _isLoading
              ? const SizedBox(
                  width: 24, height: 24,
                  child: CircularProgressIndicator(
                    color: Colors.white, strokeWidth: 2.5,
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (_compteBloque)
                      const Padding(
                        padding: EdgeInsets.only(right: 8),
                        child: Icon(
                          Icons.lock_rounded,
                          color: Colors.white, size: 18,
                        ),
                      ),
                    Text(
                      _compteBloque ? 'Compte bloqué' : 'Se connecter',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: _compteBloque
                            ? Colors.grey.shade500
                            : Colors.white,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  void _handleLogin() async {
    if (_compteBloque) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final authService = context.read<AuthService>();

      final response = await authService.login(
        email:    _emailController.text.trim(),
        password: _passwordController.text,
      );

      if (!mounted) return;

      // Redirection selon le rôle 
      final role = response['user']['role'].toString().toLowerCase();
      
      // TURN OFF LOADING BEFORE NAVIGATION
      setState(() => _isLoading = false);

      switch (role) {
        case 'specialiste':
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => const SpecialistDashboard(),
            ),
          );
          break;
        case 'anesthesiste':
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => const AnesthetistDashboard(),
            ),
          );
          break;
        case 'admin':
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (_) => const AdminDashboard(),
            ),
          );
          break;
        default:
          throw Exception('Rôle inconnu: $role');
      }

    } on ApiException catch (e) {
      setState(() => _isLoading = false);

      if (e.statusCode == 429 || e.isBlocked) {
        setState(() {
          _compteBloque = true;
          _tentativesEchouees = 3;
        });
      } else if (e.statusCode == 401) {
        setState(() => _tentativesEchouees++);
        if (_tentativesEchouees >= 3) {
          setState(() => _compteBloque = true);
        }
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e.message,
              style: GoogleFonts.poppins(fontSize: 13),
            ),
            backgroundColor: e.isBlocked
                ? VitalColors.danger
                : VitalColors.warning,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Erreur: ${e.toString()}',
              style: GoogleFonts.poppins(fontSize: 13),
            ),
            backgroundColor: VitalColors.danger,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }
}