//  VitalCare — Register Screen
//  Formulaire d'inscription médecin (3 étapes)


import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants.dart';
import 'login_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {

  final _formKey = GlobalKey<FormState>();
  int _currentStep = 0; // 0, 1, 2

  // Contrôleurs 
  final _nomController         = TextEditingController();
  final _prenomController      = TextEditingController();
  final _telController         = TextEditingController();
  final _emailController       = TextEditingController();
  final _passwordController    = TextEditingController();
  final _confirmController     = TextEditingController();
  final _justificatifController= TextEditingController();

  bool _obscurePassword  = true;
  bool _obscureConfirm   = true;
  bool _isLoading        = false;
  String? _selectedRole;

  final List<String> _roles = [
    'Médecin Spécialiste',
    'Médecin Anesthésiste',
  ];

  @override
  void dispose() {
    _nomController.dispose();
    _prenomController.dispose();
    _telController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    _justificatifController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: VitalColors.background,
      body: Row(
        children: [

          // Panneau gauche teal 
          if (size.width > 600)
            Expanded(
              flex: 4,
              child: _buildLeftPanel(size),
            ),

          // Panneau droit formulaire 
          Expanded(
            flex: size.width > 600 ? 6 : 10,
            child: _buildRightPanel(),
          ),
        ],
      ),
    );
  }

  
  //  Panneau gauche
  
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
          Positioned(
            top: -60, left: -60,
            child: _circle(220, Colors.white.withOpacity(0.07)),
          ),
          Positioned(
            bottom: -80, right: -80,
            child: _circle(260, Colors.white.withOpacity(0.05)),
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.all(36),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [

                  Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 30,
                          offset: const Offset(0, 12),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.person_add_rounded,
                      size: 46,
                      color: VitalColors.primary,
                    ),
                  )
                  .animate()
                  .scale(duration: 600.ms, curve: Curves.elasticOut),

                  const SizedBox(height: 24),

                  Text(
                    'Rejoignez\nVitalCare',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      height: 1.2,
                    ),
                  )
                  .animate(delay: 200.ms)
                  .fadeIn(duration: 500.ms)
                  .slideY(begin: 0.2, end: 0),

                  const SizedBox(height: 12),

                  Text(
                    'Votre demande sera examinée\npar l\'administrateur\navant activation.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: Colors.white.withOpacity(0.8),
                      height: 1.6,
                    ),
                  )
                  .animate(delay: 350.ms)
                  .fadeIn(duration: 500.ms),

                  const SizedBox(height: 36),

                  // Étapes visuelles
                  ...[
                    (0, 'Informations personnelles'),
                    (1, 'Accès & sécurité'),
                    (2, 'Justificatif professionnel'),
                  ].map((e) => _stepIndicator(e.$1, e.$2)),
                ],
              ),
            ),
          ),

          Positioned(
            bottom: 32, left: 0, right: 0,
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

  Widget _stepIndicator(int stepIndex, String label) {
    final isDone    = _currentStep > stepIndex;
    final isActive  = _currentStep == stepIndex;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isDone || isActive
                  ? Colors.white
                  : Colors.white.withOpacity(0.2),
            ),
            child: Center(
              child: isDone
                  ? const Icon(
                      Icons.check_rounded,
                      size: 16,
                      color: VitalColors.primary,
                    )
                  : Text(
                      '${stepIndex + 1}',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isActive
                            ? VitalColors.primary
                            : Colors.white.withOpacity(0.6),
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: isActive
                  ? FontWeight.w600
                  : FontWeight.w400,
              color: isActive
                  ? Colors.white
                  : Colors.white.withOpacity(0.6),
            ),
          ),
        ],
      ),
    );
  }

  Widget _circle(double size, Color color) {
    return Container(
      width: size, height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }

  
  // Panneau droit — formulaire multi-étapes
  
  Widget _buildRightPanel() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 40),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 480),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // Bouton retour 
              GestureDetector(
                onTap: () => _currentStep > 0
                    ? setState(() => _currentStep--)
                    : Navigator.of(context).pop(),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.arrow_back_ios_rounded,
                      size: 16,
                      color: VitalColors.textSecondary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _currentStep > 0 ? 'Retour' : 'Connexion',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: VitalColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Titre étape 
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Column(
                  key: ValueKey(_currentStep),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _stepTitle(_currentStep),
                      style: GoogleFonts.poppins(
                        fontSize: 26,
                        fontWeight: FontWeight.w700,
                        color: VitalColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _stepSubtitle(_currentStep),
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: VitalColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 8),

              // Barre de progression 
              _buildProgressBar(),

              const SizedBox(height: 28),

              // Contenu de l'étape 
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 350),
                transitionBuilder: (child, anim) => FadeTransition(
                  opacity: anim,
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.05, 0),
                      end: Offset.zero,
                    ).animate(anim),
                    child: child,
                  ),
                ),
                child: KeyedSubtree(
                  key: ValueKey(_currentStep),
                  child: _buildStepContent(_currentStep),
                ),
              ),

              const SizedBox(height: 28),

              // Bouton suivant/soumettre 
              _buildActionButton(),

              const SizedBox(height: 20),

              // Lien connexion 
              if (_currentStep == 0)
                Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Déjà inscrit ? ',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          color: VitalColors.textSecondary,
                        ),
                      ),
                      GestureDetector(
                        onTap: () => Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (_) => const LoginScreen(),
                          ),
                        ),
                        child: Text(
                          'Se connecter',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: VitalColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  
  // Barre de progression
  
  Widget _buildProgressBar() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Étape ${_currentStep + 1} sur 3',
          style: GoogleFonts.poppins(
            fontSize: 11,
            color: VitalColors.textHint,
          ),
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(VitalRadius.full),
          child: LinearProgressIndicator(
            value: (_currentStep + 1) / 3,
            backgroundColor: VitalColors.primaryLight,
            valueColor: const AlwaysStoppedAnimation<Color>(
              VitalColors.primary,
            ),
            minHeight: 5,
          ),
        ),
      ],
    );
  }

  
  // Contenu selon l'étape
  
  Widget _buildStepContent(int step) {
    switch (step) {
      case 0: return _buildStep0();
      case 1: return _buildStep1();
      case 2: return _buildStep2();
      default: return const SizedBox();
    }
  }

  // Étape 0 : Informations personnelles 
  Widget _buildStep0() {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _field(
                controller: _nomController,
                hint: 'Nom',
                icon: Icons.person_outline,
                validator: (v) =>
                    v!.isEmpty ? 'Nom requis' : null,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _field(
                controller: _prenomController,
                hint: 'Prénom',
                icon: Icons.person_outline,
                validator: (v) =>
                    v!.isEmpty ? 'Prénom requis' : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _field(
          controller: _telController,
          hint: 'Numéro de téléphone',
          icon: Icons.phone_outlined,
          keyboardType: TextInputType.phone,
          validator: (v) =>
              v!.isEmpty ? 'Téléphone requis' : null,
        ),
        const SizedBox(height: 14),
        // Sélection du rôle
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 16, vertical: 4,
          ),
          decoration: BoxDecoration(
            color: VitalColors.surface,
            borderRadius: BorderRadius.circular(VitalRadius.lg),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedRole,
              isExpanded: true,
              hint: Row(
                children: [
                  const Icon(
                    Icons.medical_services_outlined,
                    size: 20,
                    color: VitalColors.textSecondary,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Spécialité / Rôle',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: VitalColors.textHint,
                    ),
                  ),
                ],
              ),
              items: _roles.map((role) => DropdownMenuItem(
                value: role,
                child: Text(
                  role,
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: VitalColors.textPrimary,
                  ),
                ),
              )).toList(),
              onChanged: (v) => setState(() => _selectedRole = v),
              icon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: VitalColors.textSecondary,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // Étape 1 : Email + Mot de passe 
  Widget _buildStep1() {
    return Column(
      children: [
        _field(
          controller: _emailController,
          hint: 'Email professionnel',
          icon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
          validator: (v) {
            if (v!.isEmpty) return 'Email requis';
            if (!v.contains('@')) return 'Email invalide';
            return null;
          },
        ),
        const SizedBox(height: 14),
        _field(
          controller: _passwordController,
          hint: 'Mot de passe',
          icon: Icons.lock_outline,
          obscure: _obscurePassword,
          onToggleObscure: () =>
              setState(() => _obscurePassword = !_obscurePassword),
          validator: (v) {
            if (v!.isEmpty) return 'Mot de passe requis';
            if (v.length < 6) return 'Minimum 6 caractères';
            return null;
          },
        ),
        const SizedBox(height: 14),
        _field(
          controller: _confirmController,
          hint: 'Confirmer le mot de passe',
          icon: Icons.lock_outline,
          obscure: _obscureConfirm,
          onToggleObscure: () =>
              setState(() => _obscureConfirm = !_obscureConfirm),
          validator: (v) {
            if (v!.isEmpty) return 'Confirmation requise';
            if (v != _passwordController.text) {
              return 'Mots de passe différents';
            }
            return null;
          },
        ),
      ],
    );
  }

  // Étape 2 : Justificatif 
  Widget _buildStep2() {
    return Column(
      children: [
        _field(
          controller: _justificatifController,
          hint: "Numéro d'inscription ordinale",
          icon: Icons.badge_outlined,
          validator: (v) =>
              v!.isEmpty ? 'Numéro requis' : null,
        ),
        const SizedBox(height: 20),

        // Zone upload justificatif
        GestureDetector(
          onTap: () {
            // On branchera image_picker plus tard
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Upload de justificatif — bientôt disponible',
                  style: GoogleFonts.poppins(fontSize: 13),
                ),
                backgroundColor: VitalColors.primary,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            );
          },
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: VitalColors.primaryLight,
              borderRadius: BorderRadius.circular(VitalRadius.lg),
              border: Border.all(
                color: VitalColors.primary.withOpacity(0.3),
                style: BorderStyle.solid,
              ),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.cloud_upload_outlined,
                  size: 40,
                  color: VitalColors.primary,
                ),
                const SizedBox(height: 10),
                Text(
                  'Télécharger votre justificatif',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: VitalColors.primary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Carte CPS, ordre des médecins\nou badge hospitalier',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: VitalColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        // Note informative
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF8E1),
            borderRadius: BorderRadius.circular(VitalRadius.md),
            border: Border.all(
              color: VitalColors.warning.withOpacity(0.3),
            ),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.info_outline_rounded,
                color: VitalColors.warning,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Votre compte sera activé après vérification par l\'administrateur.',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: const Color(0xFF795548),
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  
  // Bouton action (Suivant / Soumettre)
  
  Widget _buildActionButton() {
    final isLast = _currentStep == 2;

    return GestureDetector(
      onTap: _isLoading ? null : _handleNext,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(VitalRadius.lg),
          color: _isLoading
              ? VitalColors.primary.withOpacity(0.7)
              : VitalColors.primary,
          boxShadow: [
            BoxShadow(
              color: VitalColors.primary.withOpacity(0.3),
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
                    color: Colors.white,
                    strokeWidth: 2.5,
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      isLast ? 'Soumettre la demande' : 'Continuer',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      isLast
                          ? Icons.check_rounded
                          : Icons.arrow_forward_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  
  // Champ de texte réutilisable
  
  Widget _field({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool obscure = false,
    VoidCallback? onToggleObscure,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscure,
      style: GoogleFonts.poppins(
        fontSize: 14,
        color: VitalColors.textPrimary,
      ),
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: Icon(icon, size: 22),
        suffixIcon: onToggleObscure != null
            ? IconButton(
                icon: Icon(
                  obscure
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  size: 22,
                  color: VitalColors.textSecondary,
                ),
                onPressed: onToggleObscure,
              )
            : null,
      ),
      validator: validator,
    );
  }

  
  // Logique navigation étapes
  
  void _handleNext() async {
    if (!_formKey.currentState!.validate()) return;

    if (_currentStep == 0 && _selectedRole == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Veuillez sélectionner votre spécialité',
            style: GoogleFonts.poppins(fontSize: 13),
          ),
          backgroundColor: VitalColors.warning,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }

    if (_currentStep < 2) {
      setState(() => _currentStep++);
      return;
    }

    // Étape finale — soumission
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 2));
    setState(() => _isLoading = false);

    if (mounted) {
      // Dialog de confirmation
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(VitalRadius.xl),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  color: VitalColors.primaryLight,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  size: 40,
                  color: VitalColors.primary,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Demande envoyée',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: VitalColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Votre demande a été soumise avec succès. L\'administrateur examinera votre dossier et vous notifiera par email.',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: VitalColors.textSecondary,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (_) => const LoginScreen(),
                    ),
                  );
                },
                child: Text(
                  'Retour à la connexion',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
  }

  String _stepTitle(int step) {
    switch (step) {
      case 0: return 'Vos informations';
      case 1: return 'Accès & sécurité';
      case 2: return 'Justificatif';
      default: return '';
    }
  }

  String _stepSubtitle(int step) {
    switch (step) {
      case 0: return 'Renseignez votre identité médicale';
      case 1: return 'Créez vos identifiants de connexion';
      case 2: return 'Fournissez votre numéro professionnel';
      default: return '';
    }
  }
}