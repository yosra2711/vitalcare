//  VitalCare — Capture des 5 Photos Cliniques
//  Médecin Spécialiste → Analyse IA


import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/constants.dart';

class CapturePhotosScreen extends StatefulWidget {
  const CapturePhotosScreen({super.key});
  @override
  State<CapturePhotosScreen> createState() => _CapturePhotosScreenState();
}

class _CapturePhotosScreenState extends State<CapturePhotosScreen> {

  final ImagePicker _picker = ImagePicker();

  // Les 5 photos capturées
  final List<XFile?> _photos = List.filled(5, null);

  // Photo sélectionnée pour le guide
  int _selectedIndex = 0;

  // Définition des 5 photos
  final List<Map<String, dynamic>> _photoConfigs = [
    {
      'titre':       'Bouche fermée',
      'description': 'Patient en position neutre, lèvres fermées naturellement. Cadrez le visage de face.',
      'guide':       'Visage de face — bouche fermée — lumière uniforme',
      'modele':      'État dentaire',
      'icon':        Icons.sentiment_neutral_rounded,
      'color':       VitalColors.primary,
      'conseil':     'Assurez-vous que les dents ne sont pas visibles',
    },
    {
      'titre':       'Bouche ouverte',
      'description': 'Patient ouvre grand la bouche. Évaluez l\'état des dents, prothèses et gencives.',
      'guide':       'Visage de face — bouche ouverte — dents visibles',
      'modele':      'État dentaire',
      'icon':        Icons.sentiment_satisfied_alt_rounded,
      'color':       VitalColors.primary,
      'conseil':     'Vérifiez prothèses mobiles, dents cassées ou mobiles',
    },
    {
      'titre':       'Mallampati',
      'description': 'Patient ouvre grand la bouche et tire la langue au maximum. Dit "Aaaah".',
      'guide':       'Bouche grande ouverte — langue sortie — dire "A"',
      'modele':      'Classe Mallampati',
      'icon':        Icons.medical_services_rounded,
      'color':       const Color(0xFF8E44AD),
      'conseil':     'La luette doit être visible — éclairage direct nécessaire',
    },
    {
      'titre':       'Nuque au repos',
      'description': 'Patient en profil strict. Tête en position neutre, regard horizontal.',
      'guide':       'Profil strict — tête neutre — regard horizontal',
      'modele':      'Extension cervicale',
      'icon':        Icons.person_outline_rounded,
      'color':       const Color(0xFF2980B9),
      'conseil':     'Le profil doit être parfaitement de côté — oreille visible',
    },
    {
      'titre':       'Nuque en extension',
      'description': 'Patient en profil strict. Extension cervicale maximale — tête levée au maximum.',
      'guide':       'Profil strict — extension maximale — menton levé',
      'modele':      'Extension cervicale',
      'icon':        Icons.person_rounded,
      'color':       const Color(0xFF2980B9),
      'conseil':     'Demandez au patient de lever le menton le plus haut possible',
    },
  ];

  bool get _allPhotosCaptured =>
      _photos.every((p) => p != null);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VitalColors.surface,
      body: Column(
        children: [
          _buildTopBar(),
          Expanded(
            child: Row(
              children: [
                // Liste des 5 photos (gauche)
                _buildPhotoList(),
                // Zone principale (droite)
                Expanded(child: _buildMainZone()),
              ],
            ),
          ),
          _buildBottomBar(),
        ],
      ),
    );
  }

  // ─── Top Bar ──────────────────────────────────────────────────────────────

  Widget _buildTopBar() {
    final captured = _photos.where((p) => p != null).length;

    return Container(
      height: 64,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Row(
              children: [
                const Icon(
                  Icons.arrow_back_ios_rounded,
                  size: 16,
                  color: VitalColors.textSecondary,
                ),
                const SizedBox(width: 4),
                Text(
                  'Retour',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: VitalColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 20),

          Text(
            'Capture des photos cliniques',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: VitalColors.textPrimary,
            ),
          ),

          const Spacer(),

          // Progression photos
          Text(
            '$captured / 5 photos',
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: captured == 5
                  ? VitalColors.success
                  : VitalColors.textSecondary,
            ),
          ),

          const SizedBox(width: 12),

          // Barre progression
          SizedBox(
            width: 140,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(VitalRadius.full),
              child: LinearProgressIndicator(
                value: captured / 5,
                backgroundColor: VitalColors.primaryLight,
                valueColor: AlwaysStoppedAnimation<Color>(
                  captured == 5
                      ? VitalColors.success
                      : VitalColors.primary,
                ),
                minHeight: 6,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Liste des 5 photos (sidebar gauche) ─────────────────────────────────

  Widget _buildPhotoList() {
    return Container(
      width: 200,
      color: Colors.white,
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Color(0xFFEEEEEE)),
              ),
            ),
            child: Text(
              'Photos requises',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: VitalColors.textPrimary,
              ),
            ),
          ),

          // Liste
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: 5,
              itemBuilder: (context, index) =>
                  _buildPhotoListItem(index),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoListItem(int index) {
    final config   = _photoConfigs[index];
    final photo    = _photos[index];
    final isActive = _selectedIndex == index;
    final isDone   = photo != null;

    return GestureDetector(
      onTap: () => setState(() => _selectedIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.symmetric(
          horizontal: 8, vertical: 3,
        ),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isActive
              ? VitalColors.primaryLight
              : Colors.transparent,
          borderRadius: BorderRadius.circular(VitalRadius.md),
          border: isActive
              ? Border.all(
                  color: VitalColors.primary.withOpacity(0.3),
                )
              : null,
        ),
        child: Row(
          children: [
            // Miniature ou numéro
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: isDone
                    ? Colors.transparent
                    : (config['color'] as Color).withOpacity(0.1),
                border: Border.all(
                  color: isDone
                      ? VitalColors.success.withOpacity(0.4)
                      : (config['color'] as Color).withOpacity(0.3),
                ),
              ),
              child: isDone
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(7),
                      child: Image.file(
                        File(photo!.path),
                        fit: BoxFit.cover,
                      ),
                    )
                  : Center(
                      child: Text(
                        '${index + 1}',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: config['color'] as Color,
                        ),
                      ),
                    ),
            ),

            const SizedBox(width: 10),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    config['titre'] as String,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isActive
                          ? VitalColors.primaryDark
                          : VitalColors.textPrimary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Icon(
                        isDone
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        size: 12,
                        color: isDone
                            ? VitalColors.success
                            : VitalColors.textHint,
                      ),
                      const SizedBox(width: 3),
                      Text(
                        isDone ? 'Capturée' : 'En attente',
                        style: GoogleFonts.poppins(
                          fontSize: 10,
                          color: isDone
                              ? VitalColors.success
                              : VitalColors.textHint,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Zone principale (aperçu + guide) ────────────────────────────────────

  Widget _buildMainZone() {
    final config = _photoConfigs[_selectedIndex];
    final photo  = _photos[_selectedIndex];
    final color  = config['color'] as Color;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // En-tête photo sélectionnée
          Row(
            children: [
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  config['icon'] as IconData,
                  size: 20, color: color,
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Photo ${_selectedIndex + 1} — ${config['titre']}',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: VitalColors.textPrimary,
                    ),
                  ),
                  Text(
                    'Modèle cible : ${config['modele']}',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: color,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          )
          .animate()
          .fadeIn(duration: 300.ms),

          const SizedBox(height: 20),

          // Zone principale : aperçu + guide
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // Zone aperçu photo
              Expanded(
                flex: 6,
                child: _buildPhotoPreview(photo, color, config),
              ),

              const SizedBox(width: 20),

              // Guide clinique
              Expanded(
                flex: 4,
                child: _buildClinicalGuide(config, color),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Navigation entre photos
          _buildPhotoNavigation(),
        ],
      ),
    );
  }

  // ─── Aperçu photo ─────────────────────────────────────────────────────────

  Widget _buildPhotoPreview(
    XFile? photo,
    Color color,
    Map<String, dynamic> config,
  ) {
    return Container(
      height: 360,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(VitalRadius.xl),
        border: Border.all(
          color: photo != null
              ? VitalColors.success.withOpacity(0.4)
              : color.withOpacity(0.2),
          width: photo != null ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: photo != null
          ? _buildPhotoWithOverlay(photo, color)
          : _buildPhotoPlaceholder(color, config),
    );
  }

  Widget _buildPhotoWithOverlay(XFile photo, Color color) {
    return Stack(
      children: [
        // Photo
        ClipRRect(
          borderRadius: BorderRadius.circular(VitalRadius.xl - 1),
          child: Image.file(
            File(photo.path),
            width: double.infinity,
            height: double.infinity,
            fit: BoxFit.cover,
          ),
        ),

        // Badge succès
        Positioned(
          top: 16, right: 16,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 12, vertical: 6,
            ),
            decoration: BoxDecoration(
              color: VitalColors.success,
              borderRadius: BorderRadius.circular(VitalRadius.full),
              boxShadow: [
                BoxShadow(
                  color: VitalColors.success.withOpacity(0.4),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.check_rounded,
                  color: Colors.white, size: 14,
                ),
                const SizedBox(width: 4),
                Text(
                  'Capturée',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ).animate().scale(duration: 300.ms, curve: Curves.elasticOut),

        // Bouton recapturer
        Positioned(
          bottom: 16, right: 16,
          child: GestureDetector(
            onTap: () => _capturePhoto(_selectedIndex),
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14, vertical: 8,
              ),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.6),
                borderRadius: BorderRadius.circular(VitalRadius.full),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.refresh_rounded,
                    color: Colors.white, size: 16,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Recapturer',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPhotoPlaceholder(
    Color color,
    Map<String, dynamic> config,
  ) {
    return GestureDetector(
      onTap: () => _capturePhoto(_selectedIndex),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [

          // Icône caméra animée
          Container(
            width: 90, height: 90,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.camera_alt_rounded,
              size: 44, color: color,
            ),
          )
          .animate(onPlay: (c) => c.repeat())
          .shimmer(
            duration: 2000.ms,
            color: color.withOpacity(0.3),
          ),

          const SizedBox(height: 20),

          Text(
            'Appuyer pour capturer',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: VitalColors.textPrimary,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            config['guide'] as String,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),

          const SizedBox(height: 20),

          // Bouton capture
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 28, vertical: 12,
            ),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(VitalRadius.lg),
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.35),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.camera_alt_rounded,
                  color: Colors.white, size: 20,
                ),
                const SizedBox(width: 10),
                Text(
                  'Prendre la photo',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Guide clinique ───────────────────────────────────────────────────────

  Widget _buildClinicalGuide(
    Map<String, dynamic> config,
    Color color,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        // Description
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(VitalRadius.lg),
            border: Border.all(color: Colors.grey.shade200),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 10,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 16, color: color,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Instructions cliniques',
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: VitalColors.textPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                config['description'] as String,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: VitalColors.textSecondary,
                  height: 1.6,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Conseil important
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: color.withOpacity(0.08),
            borderRadius: BorderRadius.circular(VitalRadius.lg),
            border: Border.all(
              color: color.withOpacity(0.2),
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.lightbulb_outline_rounded,
                size: 18, color: color,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  config['conseil'] as String,
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: color,
                    fontWeight: FontWeight.w500,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Statut des 5 photos
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(VitalRadius.lg),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Progression',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: VitalColors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              ...List.generate(5, (i) {
                final isDone = _photos[i] != null;
                final isActive = i == _selectedIndex;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      Icon(
                        isDone
                            ? Icons.check_circle_rounded
                            : isActive
                                ? Icons.radio_button_checked_rounded
                                : Icons.radio_button_unchecked_rounded,
                        size: 16,
                        color: isDone
                            ? VitalColors.success
                            : isActive
                                ? VitalColors.primary
                                : VitalColors.textHint,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${i + 1}. ${_photoConfigs[i]['titre']}',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: isActive
                              ? FontWeight.w600
                              : FontWeight.w400,
                          color: isDone
                              ? VitalColors.success
                              : isActive
                                  ? VitalColors.primary
                                  : VitalColors.textHint,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    ).animate().fadeIn(duration: 400.ms).slideX(begin: 0.05, end: 0);
  }

  // ─── Navigation entre photos ──────────────────────────────────────────────

  Widget _buildPhotoNavigation() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(5, (index) {
        final isDone   = _photos[index] != null;
        final isActive = _selectedIndex == index;
        final color    = _photoConfigs[index]['color'] as Color;

        return GestureDetector(
          onTap: () => setState(() => _selectedIndex = index),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.symmetric(horizontal: 6),
            width: isActive ? 48 : 36,
            height: 36,
            decoration: BoxDecoration(
              color: isDone
                  ? VitalColors.success.withOpacity(0.1)
                  : isActive
                      ? color.withOpacity(0.12)
                      : Colors.white,
              borderRadius: BorderRadius.circular(VitalRadius.md),
              border: Border.all(
                color: isDone
                    ? VitalColors.success.withOpacity(0.5)
                    : isActive
                        ? color
                        : Colors.grey.shade300,
                width: isActive ? 2 : 1,
              ),
            ),
            child: Center(
              child: isDone
                  ? const Icon(
                      Icons.check_rounded,
                      size: 16,
                      color: VitalColors.success,
                    )
                  : Text(
                      '${index + 1}',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: isActive ? color : VitalColors.textHint,
                      ),
                    ),
            ),
          ),
        );
      }),
    );
  }

  // ─── Barre du bas ─────────────────────────────────────────────────────────

  Widget _buildBottomBar() {
    final captured = _photos.where((p) => p != null).length;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 24, vertical: 16,
      ),
      color: Colors.white,
      child: Row(
        children: [

          // Info
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$captured photo${captured > 1 ? 's' : ''} capturée${captured > 1 ? 's' : ''}',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: captured == 5
                      ? VitalColors.success
                      : VitalColors.textPrimary,
                ),
              ),
              Text(
                captured == 5
                    ? 'Toutes les photos sont prêtes pour l\'analyse IA'
                    : '${5 - captured} photo${5 - captured > 1 ? 's' : ''} manquante${5 - captured > 1 ? 's' : ''}',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: VitalColors.textSecondary,
                ),
              ),
            ],
          ),

          const Spacer(),

          // ── Bouton Envoyer à l'IA — toujours cliquable ──────────────────
          GestureDetector(
            onTap: () => _handleEnvoyerIA(),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(
                horizontal: 32, vertical: 14,
              ),
              decoration: BoxDecoration(
                gradient: _allPhotosCaptured
                    ? const LinearGradient(
                        colors: [
                          VitalColors.primary,
                          VitalColors.primaryDark,
                        ],
                      )
                    : null,
                color: _allPhotosCaptured
                    ? null
                    : Colors.grey.shade200,
                borderRadius: BorderRadius.circular(VitalRadius.lg),
                boxShadow: _allPhotosCaptured
                    ? [
                        BoxShadow(
                          color: VitalColors.primary.withOpacity(0.35),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ]
                    : [],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.psychology_rounded,
                    color: _allPhotosCaptured
                        ? Colors.white
                        : VitalColors.textHint,
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'Envoyer à l\'IA',
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: _allPhotosCaptured
                          ? Colors.white
                          : VitalColors.textHint,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ══════════════════════════════════════════════════════════
  //  Validation avant envoi à l'IA
  // ══════════════════════════════════════════════════════════

  void _handleEnvoyerIA() {
    final List<String> manquantes = [];

    final labels = [
      'Bouche fermée',
      'Bouche ouverte',
      'Mallampati',
      'Nuque au repos',
      'Nuque en extension',
    ];

    for (int i = 0; i < 5; i++) {
      if (_photos[i] == null) {
        manquantes.add('Photo ${i + 1} — ${labels[i]}');
      }
    }

    if (manquantes.isNotEmpty) {
      _showPhotosMissingDialog(manquantes);
      return;
    }

    // Toutes les photos sont présentes → on continue
    _confirmerEnvoi();
  }

  // ══════════════════════════════════════════════════════════
  //  Dialog photos manquantes
  // ══════════════════════════════════════════════════════════

  void _showPhotosMissingDialog(List<String> manquantes) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(VitalRadius.xl),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [

            // Icône avertissement
            Container(
              width: 64, height: 64,
              decoration: BoxDecoration(
                color: VitalColors.warning.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.camera_alt_rounded,
                size: 32, color: VitalColors.warning,
              ),
            )
            .animate()
            .scale(duration: 300.ms, curve: Curves.elasticOut),

            const SizedBox(height: 16),

            Text(
              'Photos manquantes',
              style: GoogleFonts.poppins(
                fontSize: 17, fontWeight: FontWeight.w700,
                color: VitalColors.textPrimary,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'L\'analyse IA nécessite les 5 photos cliniques. Veuillez capturer les photos suivantes :',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 13, color: VitalColors.textSecondary,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 16),

            // Liste des photos manquantes
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: VitalColors.warning.withOpacity(0.06),
                borderRadius: BorderRadius.circular(VitalRadius.lg),
                border: Border.all(
                  color: VitalColors.warning.withOpacity(0.25),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: manquantes.asMap().entries.map((e) =>
                  Padding(
                    padding: EdgeInsets.only(
                      bottom: e.key < manquantes.length - 1 ? 8 : 0,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 24, height: 24,
                          decoration: BoxDecoration(
                            color: VitalColors.warning.withOpacity(0.15),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.close_rounded,
                            size: 14, color: VitalColors.warning,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Text(
                          e.value,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: VitalColors.textPrimary,
                          ),
                        ),
                      ],
                    )
                    .animate(delay: Duration(milliseconds: 60 * e.key))
                    .fadeIn(duration: 300.ms)
                    .slideX(begin: 0.05, end: 0),
                  ),
                ).toList(),
              ),
            ),

            const SizedBox(height: 20),

            // Bouton retour
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(0, 48),
                  backgroundColor: VitalColors.warning,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(VitalRadius.lg),
                  ),
                ),
                child: Text(
                  'Compléter les photos',
                  style: GoogleFonts.poppins(
                    fontSize: 14, fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ══════════════════════════════════════════════════════════
  //  Confirmation envoi (toutes photos présentes)
  // ══════════════════════════════════════════════════════════

  void _confirmerEnvoi() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(VitalRadius.xl),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64, height: 64,
              decoration: BoxDecoration(
                color: VitalColors.primaryLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.psychology_rounded,
                size: 32, color: VitalColors.primary,
              ),
            )
            .animate()
            .scale(duration: 300.ms, curve: Curves.elasticOut),

            const SizedBox(height: 16),

            Text(
              'Envoyer à l\'IA ?',
              style: GoogleFonts.poppins(
                fontSize: 17, fontWeight: FontWeight.w700,
                color: VitalColors.textPrimary,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'Les 5 photos seront analysées par les modèles IA. Le rapport sera disponible dans quelques secondes.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 13, color: VitalColors.textSecondary,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 8),

            // Résumé 5/5 photos
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14, vertical: 8,
              ),
              decoration: BoxDecoration(
                color: VitalColors.primaryLight,
                borderRadius: BorderRadius.circular(VitalRadius.full),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    size: 16, color: VitalColors.success,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '5 / 5 photos prêtes',
                    style: GoogleFonts.poppins(
                      fontSize: 13, fontWeight: FontWeight.w600,
                      color: VitalColors.primary,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 46),
                      side: const BorderSide(color: VitalColors.primary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(VitalRadius.lg),
                      ),
                    ),
                    child: Text(
                      'Vérifier',
                      style: GoogleFonts.poppins(
                        fontSize: 13, color: VitalColors.primary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _sendToAI();
                    },
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 46),
                      backgroundColor: VitalColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(VitalRadius.lg),
                      ),
                    ),
                    child: Text(
                      'Envoyer',
                      style: GoogleFonts.poppins(
                        fontSize: 13, fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ─── Logique — Capture photo ──────────────────────────────────────────────

  Future<void> _capturePhoto(int index) async {
    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // Titre
            Text(
              'Photo ${index + 1} — ${_photoConfigs[index]['titre']}',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: VitalColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Choisissez la source de la photo',
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: VitalColors.textSecondary,
              ),
            ),

            const SizedBox(height: 20),

            // Option 1 — Caméra
            GestureDetector(
              onTap: () async {
                Navigator.pop(context);
                await _pickPhoto(index, ImageSource.camera);
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: VitalColors.primaryLight,
                  borderRadius: BorderRadius.circular(VitalRadius.lg),
                  border: Border.all(
                    color: VitalColors.primary.withOpacity(0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48, height: 48,
                      decoration: BoxDecoration(
                        color: VitalColors.primary,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.camera_alt_rounded,
                        color: Colors.white, size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Prendre une photo',
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: VitalColors.primaryDark,
                          ),
                        ),
                        Text(
                          'Utiliser la caméra de la tablette',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: VitalColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 14,
                      color: VitalColors.primary,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Option 2 — Galerie
            GestureDetector(
              onTap: () async {
                Navigator.pop(context);
                await _pickPhoto(index, ImageSource.gallery);
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(VitalRadius.lg),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48, height: 48,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        Icons.photo_library_rounded,
                        color: Colors.grey.shade600, size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Importer depuis la galerie',
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: VitalColors.textPrimary,
                          ),
                        ),
                        Text(
                          'Choisir une photo existante',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: VitalColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 14,
                      color: Colors.grey.shade400,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Bouton annuler
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Annuler',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: VitalColors.textSecondary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Méthode séparée pour la capture réelle
  Future<void> _pickPhoto(int index, ImageSource source) async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: source,
        imageQuality: 90,
        preferredCameraDevice: CameraDevice.rear,
      );

      if (photo != null) {
        setState(() {
          _photos[index] = photo;
          // Auto-navigation vers la photo suivante
          if (index < 4) _selectedIndex = index + 1;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              source == ImageSource.camera
                  ? 'Caméra non disponible — essayez la galerie'
                  : 'Impossible d\'accéder à la galerie',
              style: GoogleFonts.poppins(fontSize: 13),
            ),
            backgroundColor: VitalColors.warning,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      }
    }
  }

  // ─── Logique — Envoi à l'IA ───────────────────────────────────────────────

  void _sendToAI() {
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

            // Animation chargement
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(
                color: VitalColors.primaryLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.psychology_rounded,
                size: 40,
                color: VitalColors.primary,
              ),
            )
            .animate(onPlay: (c) => c.repeat())
            .rotate(duration: 3000.ms),

            const SizedBox(height: 20),

            Text(
              'Analyse en cours...',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: VitalColors.textPrimary,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'Les 5 photos sont envoyées aux modèles IA.\nMallampati · État dentaire · Extension cervicale',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: VitalColors.textSecondary,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 20),

            const LinearProgressIndicator(
              backgroundColor: Color(0xFFE0F2F1),
              valueColor: AlwaysStoppedAnimation<Color>(
                VitalColors.primary,
              ),
            ),

            const SizedBox(height: 20),

            // Simule l'analyse puis ferme
            FutureBuilder(
              future: Future.delayed(const Duration(seconds: 3)),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.done) {
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    Navigator.of(context).pop();
                    _showAnalysisComplete();
                  });
                }
                return const SizedBox.shrink();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showAnalysisComplete() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(VitalRadius.xl),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 70, height: 70,
              decoration: const BoxDecoration(
                color: Color(0xFFE8F5E9),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_rounded,
                size: 40,
                color: VitalColors.success,
              ),
            )
            .animate()
            .scale(duration: 400.ms, curve: Curves.elasticOut),

            const SizedBox(height: 16),

            Text(
              'Analyse terminée',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: VitalColors.textPrimary,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'Le dossier a été transmis au médecin anesthésiste avec le rapport IA.',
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
                Navigator.of(context).pop();
                Navigator.of(context).pop();
              },
              child: Text(
                'Retour au dashboard',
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