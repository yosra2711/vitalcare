//  VitalCare — Rapport IA + Décision Anesthésiste

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants.dart';
import 'edit_report_screen.dart';

class AIReportScreen extends StatefulWidget {
  final Map<String, dynamic> dossier;
  const AIReportScreen({super.key, required this.dossier});
  @override
  State<AIReportScreen> createState() => _AIReportScreenState();
}

class _AIReportScreenState extends State<AIReportScreen>
    with TickerProviderStateMixin {

  bool _isEditing    = false;
  bool _isSubmitting = false;
  String? _decision;
  late Map<String, dynamic> _dossier;

  final _notesController = TextEditingController();

  late AnimationController _gaugeController;
  late Animation<double>   _gaugeAnimation;

  @override
  void initState() {
    super.initState();
    _dossier = Map<String, dynamic>.from(widget.dossier);
    _gaugeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..forward();
    _gaugeAnimation = CurvedAnimation(
      parent: _gaugeController,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _gaugeController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  // Helpers risque
  double get _riskScore {
    switch (_dossier['risque']) {
      case 'facile':    return 0.25;
      case 'moyen':     return 0.60;
      case 'difficile': return 0.88;
      default:          return 0.5;
    }
  }

  Color get _riskColor {
    switch (_dossier['risque']) {
      case 'facile':    return VitalColors.success;
      case 'moyen':     return VitalColors.warning;
      case 'difficile': return VitalColors.danger;
      default:          return VitalColors.primary;
    }
  }

  String get _riskLabel {
    switch (_dossier['risque']) {
      case 'facile':    return 'Facile';
      case 'moyen':     return 'Modéré';
      case 'difficile': return 'Difficile';
      default:          return '—';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VitalColors.surface,
      body: Column(
        children: [
          _buildTopBar(),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 6, child: _buildReportColumn()),
                Expanded(flex: 4, child: _buildDecisionColumn()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  
  // Top Bar
  
  Widget _buildTopBar() {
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
                  size: 16, color: VitalColors.textSecondary,
                ),
                const SizedBox(width: 4),
                Text(
                  'Retour',
                  style: GoogleFonts.poppins(
                    fontSize: 13, color: VitalColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 20),

          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${_dossier['prenom']} ${_dossier['nom']}',
                style: GoogleFonts.poppins(
                  fontSize: 17, fontWeight: FontWeight.w700,
                  color: VitalColors.textPrimary,
                ),
              ),
              Text(
                'N° ${_dossier['dossier']} · ${_dossier['diagnostic']}',
                style: GoogleFonts.poppins(
                  fontSize: 12, color: VitalColors.textSecondary,
                ),
              ),
            ],
          ),

          const Spacer(),

          // Bouton modifier — navigue vers EditReportScreen
          GestureDetector(
            onTap: () async {
              final result = await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => EditReportScreen(dossier: _dossier),
                ),
              );
              // Met à jour le dossier avec les modifications
              if (result != null && result is Map<String, dynamic>) {
                setState(() {
                  _dossier = {..._dossier, ...result};
                  // Relance l'animation de la jauge
                  _gaugeController.reset();
                  _gaugeController.forward();
                });
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Rapport modifié avec succès',
                        style: GoogleFonts.poppins(fontSize: 13),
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
            },
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 8,
              ),
              decoration: BoxDecoration(
                color: VitalColors.primaryLight,
                borderRadius: BorderRadius.circular(VitalRadius.md),
                border: Border.all(
                  color: VitalColors.primary.withOpacity(0.3),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.edit_rounded,
                    size: 16, color: VitalColors.primary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Modifier',
                    style: GoogleFonts.poppins(
                      fontSize: 13, fontWeight: FontWeight.w500,
                      color: VitalColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(width: 12),

          // Bouton imprimer
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 16, vertical: 8,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(VitalRadius.md),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.print_rounded,
                  size: 16, color: VitalColors.textSecondary,
                ),
                const SizedBox(width: 6),
                Text(
                  'Imprimer',
                  style: GoogleFonts.poppins(
                    fontSize: 13, color: VitalColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  
  // Colonne gauche — Rapport IA
  
  Widget _buildReportColumn() {
    return Container(
      color: VitalColors.surface,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildRiskGauge()
            .animate().fadeIn(duration: 500.ms),

            const SizedBox(height: 20),

            _buildAIScores()
            .animate(delay: 200.ms).fadeIn(duration: 400.ms),

            const SizedBox(height: 20),

            _buildPhotosSection()
            .animate(delay: 300.ms).fadeIn(duration: 400.ms),

            const SizedBox(height: 20),

            _buildPatientInfo()
            .animate(delay: 400.ms).fadeIn(duration: 400.ms),

            const SizedBox(height: 20),

            _buildAIRecommendations()
            .animate(delay: 500.ms).fadeIn(duration: 400.ms),

            if (_isEditing) ...[
              const SizedBox(height: 20),
              _buildNotesEditor()
              .animate()
              .fadeIn(duration: 300.ms)
              .slideY(begin: 0.05, end: 0),
            ],
          ],
        ),
      ),
    );
  }

  
  // Jauge de risque animée
  
  Widget _buildRiskGauge() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(VitalRadius.xl),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 16, offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 36, height: 36,
                decoration: BoxDecoration(
                  color: _riskColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.psychology_rounded,
                  size: 20, color: _riskColor,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Score de risque d\'intubation',
                style: GoogleFonts.poppins(
                  fontSize: 15, fontWeight: FontWeight.w600,
                  color: VitalColors.textPrimary,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14, vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _riskColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(VitalRadius.full),
                  border: Border.all(color: _riskColor.withOpacity(0.3)),
                ),
                child: Text(
                  _riskLabel,
                  style: GoogleFonts.poppins(
                    fontSize: 14, fontWeight: FontWeight.w700,
                    color: _riskColor,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Barre de risque animée
          AnimatedBuilder(
            animation: _gaugeAnimation,
            builder: (_, __) {
              final value = _riskScore * _gaugeAnimation.value;
              return Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Facile',
                        style: GoogleFonts.poppins(
                          fontSize: 11, color: VitalColors.success,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        'Modéré',
                        style: GoogleFonts.poppins(
                          fontSize: 11, color: VitalColors.warning,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        'Difficile',
                        style: GoogleFonts.poppins(
                          fontSize: 11, color: VitalColors.danger,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final barWidth  = constraints.maxWidth;
                      final filled    = barWidth * value;
                      final indicatorX = filled.clamp(8.0, barWidth - 8.0);
                      return Stack(
                        clipBehavior: Clip.none,
                        children: [
                          // Fond gradient complet
                          Container(
                            height: 14,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(
                                VitalRadius.full,
                              ),
                              gradient: const LinearGradient(
                                colors: [
                                  VitalColors.success,
                                  VitalColors.warning,
                                  VitalColors.danger,
                                ],
                              ),
                            ),
                          ),
                          // Masque blanc sur la partie non remplie
                          Positioned(
                            right: 0,
                            child: Container(
                              width: barWidth * (1 - value),
                              height: 14,
                              decoration: BoxDecoration(
                                color: VitalColors.surface,
                                borderRadius: const BorderRadius.only(
                                  topRight: Radius.circular(VitalRadius.full),
                                  bottomRight: Radius.circular(
                                    VitalRadius.full,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          // Indicateur de position
                          Positioned(
                            left: indicatorX - 10,
                            top: -3,
                            child: Container(
                              width: 20, height: 20,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: _riskColor, width: 3,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: _riskColor.withOpacity(0.4),
                                    blurRadius: 8,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  
  //  Scores IA (mis à jour dynamiquement après modification)
  
  Widget _buildAIScores() {
    final extensionVal = _dossier['extensionCervicale']
        ?? (_dossier['risque'] == 'facile' ? 'Bonne' : 'Limitée');
    final dentaireVal = _dossier['etatDentaire'] ?? 'Sain';

    final scores = [
      (
        label: 'Mallampati',
        value: _dossier['mallampati'] as String,
        icon: Icons.medical_services_rounded,
        color: VitalColors.primary,
        desc: _mallampatiDesc(_dossier['mallampati']),
      ),
      (
        label: 'Classe ASA',
        value: _dossier['asa'] as String,
        icon: Icons.monitor_heart_rounded,
        color: const Color(0xFF8E44AD),
        desc: _asaDesc(_dossier['asa']),
      ),
      (
        label: 'Extension cervicale',
        value: extensionVal,
        icon: Icons.person_rounded,
        color: const Color(0xFF2980B9),
        // Description dynamique
        desc: _extensionDesc(extensionVal),
      ),
      (
        label: 'État dentaire',
        value: dentaireVal,
        icon: Icons.sentiment_satisfied_rounded,
        color: VitalColors.success,
        // Description dynamique
        desc: _dentaireDesc(dentaireVal),
      ),
    ];

    return Row(
      children: scores.map((s) => Expanded(
        child: Padding(
          padding: EdgeInsets.only(
            right: scores.indexOf(s) < scores.length - 1 ? 12 : 0,
          ),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(VitalRadius.lg),
              border: Border.all(color: s.color.withOpacity(0.15)),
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
                    Container(
                      width: 32, height: 32,
                      decoration: BoxDecoration(
                        color: s.color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Icon(s.icon, size: 16, color: s.color),
                    ),
                    const Spacer(),
                    Text(
                      s.value,
                      style: GoogleFonts.poppins(
                        fontSize: 22, fontWeight: FontWeight.w700,
                        color: s.color,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  s.label,
                  style: GoogleFonts.poppins(
                    fontSize: 12, fontWeight: FontWeight.w600,
                    color: VitalColors.textPrimary,
                  ),
                ),
                Text(
                  s.desc,
                  style: GoogleFonts.poppins(
                    fontSize: 10, color: VitalColors.textSecondary,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ),
      )).toList(),
    );
  }

  
  //  Photos cliniques (miniatures)
  
  Widget _buildPhotosSection() {
    final photoLabels = [
      'Bouche fermée',
      'Bouche ouverte',
      'Mallampati',
      'Nuque repos',
      'Nuque extension',
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(VitalRadius.xl),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32, height: 32,
                decoration: BoxDecoration(
                  color: VitalColors.primaryLight,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Icon(
                  Icons.camera_alt_rounded,
                  size: 16, color: VitalColors.primary,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Photos cliniques',
                style: GoogleFonts.poppins(
                  fontSize: 14, fontWeight: FontWeight.w600,
                  color: VitalColors.textPrimary,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10, vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: VitalColors.primaryLight,
                  borderRadius: BorderRadius.circular(VitalRadius.full),
                ),
                child: Text(
                  '5 / 5',
                  style: GoogleFonts.poppins(
                    fontSize: 11, fontWeight: FontWeight.w600,
                    color: VitalColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: List.generate(5, (i) => Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: i < 4 ? 10 : 0),
                child: Column(
                  children: [
                    Container(
                      height: 70,
                      decoration: BoxDecoration(
                        color: VitalColors.primaryLight,
                        borderRadius: BorderRadius.circular(VitalRadius.md),
                        border: Border.all(
                          color: VitalColors.primary.withOpacity(0.2),
                        ),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.image_rounded,
                              size: 24, color: VitalColors.primary,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${i + 1}',
                              style: GoogleFonts.poppins(
                                fontSize: 10, fontWeight: FontWeight.w600,
                                color: VitalColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      photoLabels[i],
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 9, color: VitalColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            )),
          ),
        ],
      ),
    );
  }

  
  //  Informations patient
  
  Widget _buildPatientInfo() {
    final infos = [
      ('Nom complet',  '${_dossier['prenom']} ${_dossier['nom']}'),
      ('N° Dossier',   _dossier['dossier'] as String),
      ('Diagnostic',   _dossier['diagnostic'] as String),
      ('Spécialiste',  _dossier['specialiste'] as String),
      ('Date',         _dossier['date'] as String),
    ];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(VitalRadius.xl),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32, height: 32,
                decoration: BoxDecoration(
                  color: VitalColors.primaryLight,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Icon(
                  Icons.person_outline_rounded,
                  size: 16, color: VitalColors.primary,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Informations patient',
                style: GoogleFonts.poppins(
                  fontSize: 14, fontWeight: FontWeight.w600,
                  color: VitalColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...infos.asMap().entries.map((e) => Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Text(
                      e.value.$1,
                      style: GoogleFonts.poppins(
                        fontSize: 13, color: VitalColors.textSecondary,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      e.value.$2,
                      style: GoogleFonts.poppins(
                        fontSize: 13, fontWeight: FontWeight.w600,
                        color: VitalColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              if (e.key < infos.length - 1) const Divider(height: 1),
            ],
          )),
        ],
      ),
    );
  }

  
  //  Recommandations IA
  
  Widget _buildAIRecommendations() {
    // Utilise les recommandations modifiées par le médecin
    // si elles existent, sinon celles générées par l'IA
    final recs = (_dossier.containsKey('recommandations') &&
            (_dossier['recommandations'] as String).isNotEmpty)
        ? (_dossier['recommandations'] as String)
            .split('\n')
            .where((l) => l.trim().isNotEmpty)
            .map((l) => l.replaceFirst('• ', '').trim())
            .toList()
        : _getRecommendations();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(VitalRadius.xl),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32, height: 32,
                decoration: BoxDecoration(
                  color: _riskColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  Icons.psychology_rounded,
                  size: 16, color: _riskColor,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Recommandations',
                style: GoogleFonts.poppins(
                  fontSize: 14, fontWeight: FontWeight.w600,
                  color: VitalColors.textPrimary,
                ),
              ),
              const Spacer(),
              // Badge indiquant si modifié par le médecin
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10, vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: _dossier['modifiedByDoctor'] == true
                      ? VitalColors.warning.withOpacity(0.1)
                      : VitalColors.primaryLight,
                  borderRadius: BorderRadius.circular(VitalRadius.full),
                ),
                child: Text(
                  _dossier['modifiedByDoctor'] == true
                      ? 'Modifié par médecin'
                      : 'Généré par IA',
                  style: GoogleFonts.poppins(
                    fontSize: 10, fontWeight: FontWeight.w500,
                    color: _dossier['modifiedByDoctor'] == true
                        ? VitalColors.warning
                        : VitalColors.primary,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          ...recs.map((rec) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 6, height: 6,
                  margin: const EdgeInsets.only(top: 6, right: 10),
                  decoration: BoxDecoration(
                    color: _riskColor, shape: BoxShape.circle,
                  ),
                ),
                Expanded(
                  child: Text(
                    rec,
                    style: GoogleFonts.poppins(
                      fontSize: 13, color: VitalColors.textPrimary,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  
  //  Éditeur de notes (mode édition inline)
  
  Widget _buildNotesEditor() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(VitalRadius.xl),
        border: Border.all(color: VitalColors.warning.withOpacity(0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32, height: 32,
                decoration: BoxDecoration(
                  color: VitalColors.warning.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Icon(
                  Icons.edit_note_rounded,
                  size: 16, color: VitalColors.warning,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Notes de l\'anesthésiste',
                style: GoogleFonts.poppins(
                  fontSize: 14, fontWeight: FontWeight.w600,
                  color: VitalColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _notesController,
            maxLines: 4,
            style: GoogleFonts.poppins(
              fontSize: 13, color: VitalColors.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: 'Ajoutez vos observations ou précisions...',
              hintStyle: GoogleFonts.poppins(
                fontSize: 13, color: VitalColors.textHint,
              ),
            ),
          ),
        ],
      ),
    );
  }

  
  //  Colonne droite — Décision finale
  
  Widget _buildDecisionColumn() {
    return Container(
      color: Colors.white,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Text(
              'Décision finale',
              style: GoogleFonts.poppins(
                fontSize: 18, fontWeight: FontWeight.w700,
                color: VitalColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Votre décision remplacera la recommandation IA',
              style: GoogleFonts.poppins(
                fontSize: 12, color: VitalColors.textSecondary,
              ),
            ),

            const SizedBox(height: 24),

            // Option Valider
            _buildDecisionOption(
              value:    'valide',
              icon:     Icons.check_circle_rounded,
              title:    'Valider pour le bloc',
              subtitle: 'Le patient est prêt pour l\'intervention chirurgicale',
              color:    VitalColors.success,
            )
            .animate(delay: 200.ms)
            .fadeIn(duration: 400.ms)
            .slideX(begin: 0.05, end: 0),

            const SizedBox(height: 14),

            // Option Consultation
            _buildDecisionOption(
              value:    'consultation',
              icon:     Icons.medical_services_rounded,
              title:    'Consultation présentielle',
              subtitle: 'Une consultation anesthésique directe est nécessaire',
              color:    VitalColors.danger,
            )
            .animate(delay: 300.ms)
            .fadeIn(duration: 400.ms)
            .slideX(begin: 0.05, end: 0),

            const SizedBox(height: 28),

            // Résumé décision sélectionnée
            if (_decision != null) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: (_decision == 'valide'
                          ? VitalColors.success
                          : VitalColors.danger)
                      .withOpacity(0.08),
                  borderRadius: BorderRadius.circular(VitalRadius.lg),
                  border: Border.all(
                    color: (_decision == 'valide'
                            ? VitalColors.success
                            : VitalColors.danger)
                        .withOpacity(0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _decision == 'valide'
                          ? Icons.check_circle_rounded
                          : Icons.warning_rounded,
                      color: _decision == 'valide'
                          ? VitalColors.success
                          : VitalColors.danger,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _decision == 'valide'
                            ? 'Décision : Validé pour le bloc opératoire'
                            : 'Décision : Consultation préanesthésique obligatoire',
                        style: GoogleFonts.poppins(
                          fontSize: 12, fontWeight: FontWeight.w600,
                          color: _decision == 'valide'
                              ? VitalColors.success
                              : VitalColors.danger,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              )
              .animate()
              .fadeIn(duration: 300.ms)
              .scale(
                begin: const Offset(0.95, 0.95),
                end: const Offset(1.0, 1.0),
              ),

              const SizedBox(height: 20),
            ],

            // Bouton confirmer et notifier
            GestureDetector(
              onTap: _decision == null || _isSubmitting
                  ? null
                  : _submitDecision,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: double.infinity,
                height: 54,
                decoration: BoxDecoration(
                  gradient: _decision != null
                      ? LinearGradient(
                          colors: _decision == 'valide'
                              ? [
                                  VitalColors.success,
                                  const Color(0xFF00A046),
                                ]
                              : [
                                  VitalColors.danger,
                                  const Color(0xFFB71C1C),
                                ],
                        )
                      : null,
                  color: _decision == null
                      ? Colors.grey.shade200
                      : null,
                  borderRadius: BorderRadius.circular(VitalRadius.lg),
                  boxShadow: _decision != null
                      ? [
                          BoxShadow(
                            color: (_decision == 'valide'
                                    ? VitalColors.success
                                    : VitalColors.danger)
                                .withOpacity(0.35),
                            blurRadius: 16,
                            offset: const Offset(0, 6),
                          ),
                        ]
                      : [],
                ),
                child: Center(
                  child: _isSubmitting
                      ? const SizedBox(
                          width: 24, height: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2,
                          ),
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.send_rounded,
                              color: _decision != null
                                  ? Colors.white
                                  : VitalColors.textHint,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Confirmer et notifier',
                              style: GoogleFonts.poppins(
                                fontSize: 15, fontWeight: FontWeight.w600,
                                color: _decision != null
                                    ? Colors.white
                                    : VitalColors.textHint,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            )
            .animate(delay: 400.ms)
            .fadeIn(duration: 400.ms),

            const SizedBox(height: 16),

            Center(
              child: Text(
                'Une notification sera envoyée au médecin spécialiste',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 11, color: VitalColors.textHint,
                ),
              ),
            ),

            const SizedBox(height: 28),

            // Recommandation IA
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: VitalColors.primaryLight,
                borderRadius: BorderRadius.circular(VitalRadius.lg),
                border: Border.all(
                  color: VitalColors.primary.withOpacity(0.2),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.smart_toy_rounded,
                        size: 16, color: VitalColors.primary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Recommandation IA',
                        style: GoogleFonts.poppins(
                          fontSize: 12, fontWeight: FontWeight.w600,
                          color: VitalColors.primaryDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _dossier['risque'] == 'facile'
                        ? 'L\'IA recommande une validation directe. Risque d\'intubation faible.'
                        : _dossier['risque'] == 'moyen'
                            ? 'L\'IA suggère une évaluation approfondie avant décision.'
                            : 'L\'IA recommande une consultation préanesthésique. Risque élevé.',
                    style: GoogleFonts.poppins(
                      fontSize: 12, color: VitalColors.primaryDark,
                      height: 1.5,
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
    );
  }

  
  //  Option de décision sélectionnable
  
  Widget _buildDecisionOption({
    required String value,
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
  }) {
    final isSelected = _decision == value;

    return GestureDetector(
      onTap: () => setState(() => _decision = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withOpacity(0.06)
              : VitalColors.surface,
          borderRadius: BorderRadius.circular(VitalRadius.lg),
          border: Border.all(
            color: isSelected ? color : Colors.grey.shade200,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: color.withOpacity(0.12),
                    blurRadius: 16, offset: const Offset(0, 4),
                  ),
                ]
              : [],
        ),
        child: Row(
          children: [
            Container(
              width: 44, height: 44,
              decoration: BoxDecoration(
                color: isSelected ? color : color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon, size: 22,
                color: isSelected ? Colors.white : color,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 14, fontWeight: FontWeight.w600,
                      color: isSelected ? color : VitalColors.textPrimary,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.poppins(
                      fontSize: 11, color: VitalColors.textSecondary,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 22, height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? color : Colors.transparent,
                border: Border.all(
                  color: isSelected ? color : Colors.grey.shade300,
                  width: 2,
                ),
              ),
              child: isSelected
                  ? const Icon(
                      Icons.check_rounded,
                      size: 14, color: Colors.white,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  
  //  Logique soumission décision
  
  Future<void> _submitDecision() async {
    setState(() => _isSubmitting = true);
    await Future.delayed(const Duration(seconds: 2));
    setState(() => _isSubmitting = false);

    if (!mounted) return;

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
              width: 70, height: 70,
              decoration: BoxDecoration(
                color: (_decision == 'valide'
                        ? VitalColors.success
                        : VitalColors.danger)
                    .withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _decision == 'valide'
                    ? Icons.check_circle_rounded
                    : Icons.medical_services_rounded,
                size: 36,
                color: _decision == 'valide'
                    ? VitalColors.success
                    : VitalColors.danger,
              ),
            )
            .animate()
            .scale(duration: 400.ms, curve: Curves.elasticOut),

            const SizedBox(height: 16),

            Text(
              _decision == 'valide'
                  ? 'Patient validé pour le bloc'
                  : 'Consultation requise',
              style: GoogleFonts.poppins(
                fontSize: 17, fontWeight: FontWeight.w700,
                color: VitalColors.textPrimary,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'Le médecin spécialiste a été notifié de votre décision.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 13, color: VitalColors.textSecondary,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop();
              },
              child: Text(
                'Retour à la liste',
                style: GoogleFonts.poppins(
                  fontSize: 14, fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  
  //  Helpers descriptions médicales
  
  String _mallampatiDesc(String classe) {
    switch (classe) {
      case 'I':   return 'Luette totalement visible';
      case 'II':  return 'Luette partiellement visible';
      case 'III': return 'Palais mou visible uniquement';
      case 'IV':  return 'Palais dur uniquement visible';
      default:    return '—';
    }
  }

  String _asaDesc(String classe) {
    switch (classe) {
      case 'I':   return 'Patient sain';
      case 'II':  return 'Maladie systémique légère';
      case 'III': return 'Maladie systémique sévère';
      case 'IV':  return 'Menace vitale constante';
      default:    return '—';
    }
  }

  // ── Nouvelles descriptions dynamiques ───────────────────
  String _extensionDesc(String val) {
    switch (val) {
      case 'Bonne':   return 'Extension cervicale normale';
      case 'Moyenne': return 'Extension légèrement limitée';
      case 'Limitée': return 'Extension cervicale insuffisante';
      default:        return 'Évaluée par modèle IA';
    }
  }

  String _dentaireDesc(String val) {
    switch (val) {
      case 'Sain':            return 'Aucune anomalie détectée';
      case 'Mobile':          return 'Dents mobiles — risque accru';
      case 'Prothèse fixe':   return 'Prothèse fixe en place';
      case 'Prothèse mobile': return 'Prothèse mobile — à retirer';
      case 'Dents cassées':   return 'Dents cassées — risque élevé';
      default:                return '—';
    }
  }

  List<String> _getRecommendations() {
    switch (_dossier['risque']) {
      case 'facile':
        return [
          'Intubation oro-trachéale standard recommandée.',
          'Jeûne préopératoire standard (6h solides, 2h liquides clairs).',
          'Pas de réserve sanguine nécessaire pour ce type d\'intervention.',
          'Prémédication anxiolytique légère si nécessaire.',
        ];
      case 'moyen':
        return [
          'Évaluation complémentaire des voies aériennes recommandée.',
          'Matériel de vidéolaryngoscopie disponible en salle.',
          'Bilan préopératoire à vérifier (ECG si > 50 ans).',
          'Informer le patient du risque modéré d\'intubation difficile.',
        ];
      case 'difficile':
        return [
          'Voies aériennes difficiles probables — consultation présentielle obligatoire.',
          'Intubation vigile sous fibroscope à envisager.',
          'Présence d\'un second anesthésiste recommandée.',
          'Matériel complet de contrôle des voies aériennes difficiles requis.',
          'Envisager une alternative à l\'anesthésie générale si possible.',
        ];
      default:
        return [];
    }
  }
}