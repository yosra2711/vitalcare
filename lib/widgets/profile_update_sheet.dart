//  VitalCare — Bottom Sheet Mise à jour profil
//  Partagé entre tous les dashboards


import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../core/constants.dart';

// Fonction utilitaire pour ouvrir le sheet 
void showProfileSheet(BuildContext context, Map<String, dynamic> user) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => ProfileUpdateSheet(user: user),
  );
}

class ProfileUpdateSheet extends StatefulWidget {
  final Map<String, dynamic> user;
  const ProfileUpdateSheet({super.key, required this.user});

  @override
  State<ProfileUpdateSheet> createState() => _ProfileUpdateSheetState();
}

class _ProfileUpdateSheetState extends State<ProfileUpdateSheet> {

  bool _isSaving = false;
  bool _showPassword = false;

  late TextEditingController _nomController;
  late TextEditingController _prenomController;
  late TextEditingController _emailController;
  late TextEditingController _telController;
  late TextEditingController _passwordController;
  late TextEditingController _confirmPasswordController;

  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _nomController    = TextEditingController(text: widget.user['nom'] ?? '');
    _prenomController = TextEditingController(text: widget.user['prenom'] ?? '');
    _emailController  = TextEditingController(text: widget.user['email'] ?? '');
    _telController    = TextEditingController(text: widget.user['tel'] ?? '');
    _passwordController        = TextEditingController();
    _confirmPasswordController = TextEditingController();
  }

  @override
  void dispose() {
    _nomController.dispose();
    _prenomController.dispose();
    _emailController.dispose();
    _telController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(28, 20, 28, 28),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [

                // ── Handle bar ─────────────────────────────
                Center(
                  child: Container(
                    width: 40, height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // ── En-tête ────────────────────────────────
                Row(
                  children: [
                    Container(
                      width: 52, height: 52,
                      decoration: BoxDecoration(
                        color: VitalColors.primaryLight,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${(widget.user['prenom'] ?? 'U')[0]}'
                          '${(widget.user['nom'] ?? 'U')[0]}',
                          style: GoogleFonts.poppins(
                            fontSize: 18, fontWeight: FontWeight.w700,
                            color: VitalColors.primary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Mise à jour du profil',
                          style: GoogleFonts.poppins(
                            fontSize: 17, fontWeight: FontWeight.w700,
                            color: VitalColors.textPrimary,
                          ),
                        ),
                        Text(
                          widget.user['role'] ?? 'Médecin',
                          style: GoogleFonts.poppins(
                            fontSize: 12, color: VitalColors.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        width: 36, height: 36,
                        decoration: BoxDecoration(
                          color: VitalColors.surface,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.grey.shade200),
                        ),
                        child: const Icon(
                          Icons.close_rounded,
                          size: 18, color: VitalColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),
                const Divider(height: 1),
                const SizedBox(height: 24),

                // Section Informations personnelles 
                _sectionTitle(
                  'Informations personnelles',
                  Icons.person_outline_rounded,
                  VitalColors.primary,
                ),

                const SizedBox(height: 16),

                // Nom + Prénom
                Row(
                  children: [
                    Expanded(
                      child: _buildField(
                        controller: _prenomController,
                        label: 'Prénom',
                        icon: Icons.badge_outlined,
                        validator: (v) => v!.isEmpty
                            ? 'Champ requis'
                            : null,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildField(
                        controller: _nomController,
                        label: 'Nom',
                        icon: Icons.badge_outlined,
                        validator: (v) => v!.isEmpty
                            ? 'Champ requis'
                            : null,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Email
                _buildField(
                  controller: _emailController,
                  label: 'Adresse email professionnelle',
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                    if (v!.isEmpty) return 'Champ requis';
                    if (!v.contains('@')) return 'Email invalide';
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // Téléphone
                _buildField(
                  controller: _telController,
                  label: 'Téléphone',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                ),

                const SizedBox(height: 24),
                const Divider(height: 1),
                const SizedBox(height: 24),

                // ── Section Sécurité ───────────────────────
                _sectionTitle(
                  'Changer le mot de passe',
                  Icons.lock_outline_rounded,
                  const Color(0xFF8E44AD),
                ),

                const SizedBox(height: 6),

                Text(
                  'Laissez vide pour conserver le mot de passe actuel',
                  style: GoogleFonts.poppins(
                    fontSize: 11, color: VitalColors.textHint,
                  ),
                ),

                const SizedBox(height: 16),

                // Nouveau mot de passe
                _buildField(
                  controller: _passwordController,
                  label: 'Nouveau mot de passe',
                  icon: Icons.lock_outlined,
                  isPassword: true,
                  showPassword: _showPassword,
                  onTogglePassword: () =>
                      setState(() => _showPassword = !_showPassword),
                  validator: (v) {
                    if (v!.isNotEmpty && v.length < 8) {
                      return 'Minimum 8 caractères';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // Confirmer mot de passe
                _buildField(
                  controller: _confirmPasswordController,
                  label: 'Confirmer le mot de passe',
                  icon: Icons.lock_outlined,
                  isPassword: true,
                  showPassword: _showPassword,
                  validator: (v) {
                    if (_passwordController.text.isNotEmpty &&
                        v != _passwordController.text) {
                      return 'Les mots de passe ne correspondent pas';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 28),

                // Boutons 
                Row(
                  children: [

                    // Annuler
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size(0, 52),
                          side: const BorderSide(color: VitalColors.primary),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(VitalRadius.lg),
                          ),
                        ),
                        child: Text(
                          'Annuler',
                          style: GoogleFonts.poppins(
                            fontSize: 14, color: VitalColors.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(width: 16),

                    // Sauvegarder
                    Expanded(
                      flex: 2,
                      child: GestureDetector(
                        onTap: _isSaving ? null : _saveProfile,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          height: 52,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                VitalColors.primary,
                                VitalColors.primaryDark,
                              ],
                            ),
                            borderRadius: BorderRadius.circular(VitalRadius.lg),
                            boxShadow: [
                              BoxShadow(
                                color: VitalColors.primary.withOpacity(0.3),
                                blurRadius: 14,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Center(
                            child: _isSaving
                                ? const SizedBox(
                                    width: 22, height: 22,
                                    child: CircularProgressIndicator(
                                      color: Colors.white, strokeWidth: 2,
                                    ),
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(
                                        Icons.save_rounded,
                                        color: Colors.white, size: 18,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Enregistrer',
                                        style: GoogleFonts.poppins(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    ).animate().slideY(begin: 0.1, end: 0, duration: 300.ms);
  }

  
  //  Widgets helpers
  
  Widget _sectionTitle(String title, IconData icon, Color color) {
    return Row(
      children: [
        Container(
          width: 32, height: 32,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, size: 16, color: color),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 14, fontWeight: FontWeight.w600,
            color: VitalColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    bool isPassword = false,
    bool showPassword = false,
    VoidCallback? onTogglePassword,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: isPassword && !showPassword,
      keyboardType: keyboardType,
      validator: validator,
      style: GoogleFonts.poppins(
        fontSize: 14, color: VitalColors.textPrimary,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.poppins(
          fontSize: 13, color: VitalColors.textSecondary,
        ),
        prefixIcon: Icon(icon, size: 18, color: VitalColors.textSecondary),
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(
                  showPassword
                      ? Icons.visibility_off_rounded
                      : Icons.visibility_rounded,
                  size: 18, color: VitalColors.textSecondary,
                ),
                onPressed: onTogglePassword,
              )
            : null,
      ),
    );
  }

  
  //  Sauvegarde
  
  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    await Future.delayed(const Duration(milliseconds: 1200));
    setState(() => _isSaving = false);

    if (!mounted) return;

    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(
              Icons.check_circle_rounded,
              color: Colors.white, size: 18,
            ),
            const SizedBox(width: 8),
            Text(
              'Profil mis à jour avec succès',
              style: GoogleFonts.poppins(fontSize: 13),
            ),
          ],
        ),
        backgroundColor: VitalColors.success,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}