//  VitalCare — Modifier Rapport IA
//  Médecin Anesthésiste — Correction avant décision finale


import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants.dart';

class EditReportScreen extends StatefulWidget {
  final Map<String, dynamic> dossier;
  const EditReportScreen({super.key, required this.dossier});

  @override
  State<EditReportScreen> createState() => _EditReportScreenState();
}

class _EditReportScreenState extends State<EditReportScreen> {

  bool _isLoading = false;

  // Valeurs modifiables (initialisées depuis le dossier) 
  late String _mallampati;
  late String _asa;
  late String _extensionCervicale;
  late String _etatDentaire;
  late String _risque;
  late String _nyha;

  // Contrôleurs texte libre 
  late TextEditingController _recommendationsController;
  late TextEditingController _consignesController;
  late TextEditingController _notesController;

  // Options dropdowns 
  final List<String> _mallampatiOptions = ['I', 'II', 'III', 'IV'];
  final List<String> _asaOptions        = ['I', 'II', 'III', 'IV', 'V'];
  final List<String> _nyhaOptions       = ['I', 'II', 'III', 'IV'];
  final List<String> _extensionOptions  = ['Bonne', 'Moyenne', 'Limitée'];
  final List<String> _dentaireOptions   = [
    'Sain',
    'Mobile',
    'Prothèse fixe',
    'Prothèse mobile',
    'Dents cassées',
  ];
  final List<String> _risqueOptions = ['facile', 'moyen', 'difficile'];

  @override
  void initState() {
    super.initState();
    // Initialise avec les valeurs IA actuelles
    _mallampati         = widget.dossier['mallampati'] ?? 'II';
    _asa                = widget.dossier['asa'] ?? 'II';
    _extensionCervicale = 'Bonne';
    _etatDentaire       = 'Sain';
    _risque             = widget.dossier['risque'] ?? 'moyen';
    _nyha               = 'II';

    _recommendationsController = TextEditingController(
      text: _defaultRecommendations(_risque),
    );
    _consignesController = TextEditingController(
      text: _defaultConsignes(_risque),
    );
    _notesController = TextEditingController();
  }

  @override
  void dispose() {
    _recommendationsController.dispose();
    _consignesController.dispose();
    _notesController.dispose();
    super.dispose();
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
                // Colonne gauche — Scores IA modifiables
                Expanded(
                  flex: 5,
                  child: _buildLeftColumn(),
                ),
                // Colonne droite — Textes libres
                Expanded(
                  flex: 5,
                  child: _buildRightColumn(),
                ),
              ],
            ),
          ),
          _buildBottomBar(),
        ],
      ),
    );
  }

  
  //  Top Bar
  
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
                'Modifier le rapport IA',
                style: GoogleFonts.poppins(
                  fontSize: 18, fontWeight: FontWeight.w700,
                  color: VitalColors.textPrimary,
                ),
              ),
              Text(
                '${widget.dossier['prenom']} ${widget.dossier['nom']} · N° ${widget.dossier['dossier']}',
                style: GoogleFonts.poppins(
                  fontSize: 12, color: VitalColors.textSecondary,
                ),
              ),
            ],
          ),
          const Spacer(),

          // Badge avertissement modification
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14, vertical: 8,
            ),
            decoration: BoxDecoration(
              color: VitalColors.warning.withOpacity(0.1),
              borderRadius: BorderRadius.circular(VitalRadius.md),
              border: Border.all(
                color: VitalColors.warning.withOpacity(0.3),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.edit_note_rounded,
                  size: 16, color: VitalColors.warning,
                ),
                const SizedBox(width: 6),
                Text(
                  'Mode modification — Les changements remplaceront l\'analyse IA',
                  style: GoogleFonts.poppins(
                    fontSize: 12, fontWeight: FontWeight.w500,
                    color: VitalColors.warning,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  
  //  Colonne gauche — Scores modifiables
  
  Widget _buildLeftColumn() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // Décision de risque globale 
          _buildSection(
            'Risque global d\'intubation',
            Icons.psychology_rounded,
            VitalColors.primary,
            _buildRisqueSelector(),
          )
          .animate().fadeIn(duration: 400.ms).slideY(begin: 0.05, end: 0),

          const SizedBox(height: 20),

          // Mallampati 
          _buildSection(
            'Classe Mallampati',
            Icons.medical_services_rounded,
            VitalColors.primary,
            _buildMallampatiSelector(),
          )
          .animate(delay: 100.ms)
          .fadeIn(duration: 400.ms).slideY(begin: 0.05, end: 0),

          const SizedBox(height: 20),

          // ASA 
          _buildSection(
            'Classe ASA',
            Icons.monitor_heart_rounded,
            const Color(0xFF8E44AD),
            _buildASASelector(),
          )
          .animate(delay: 150.ms)
          .fadeIn(duration: 400.ms).slideY(begin: 0.05, end: 0),

          const SizedBox(height: 20),

          // NYHA 
          _buildSection(
            'Classe NYHA',
            Icons.favorite_border_rounded,
            VitalColors.danger,
            _buildNYHASelector(),
          )
          .animate(delay: 200.ms)
          .fadeIn(duration: 400.ms).slideY(begin: 0.05, end: 0),

          const SizedBox(height: 20),

          // Extension cervicale 
          _buildSection(
            'Extension cervicale',
            Icons.person_rounded,
            const Color(0xFF2980B9),
            _buildDropdownField(
              value: _extensionCervicale,
              items: _extensionOptions,
              onChanged: (v) =>
                  setState(() => _extensionCervicale = v!),
              colors: [
                VitalColors.success,
                VitalColors.warning,
                VitalColors.danger,
              ],
            ),
          )
          .animate(delay: 250.ms)
          .fadeIn(duration: 400.ms).slideY(begin: 0.05, end: 0),

          const SizedBox(height: 20),

          // État dentaire 
          _buildSection(
            'État dentaire',
            Icons.sentiment_satisfied_rounded,
            VitalColors.success,
            _buildDropdownField(
              value: _etatDentaire,
              items: _dentaireOptions,
              onChanged: (v) => setState(() => _etatDentaire = v!),
              colors: [
                VitalColors.success,
                VitalColors.warning,
                VitalColors.warning,
                VitalColors.danger,
                VitalColors.danger,
              ],
            ),
          )
          .animate(delay: 300.ms)
          .fadeIn(duration: 400.ms).slideY(begin: 0.05, end: 0),
        ],
      ),
    );
  }

  
  //  Colonne droite — Textes libres
  
  Widget _buildRightColumn() {
    return Container(
      color: Colors.white,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // Recommandations 
            _buildTextSection(
              'Recommandations',
              Icons.list_alt_rounded,
              VitalColors.primary,
              _recommendationsController,
              maxLines: 7,
            )
            .animate().fadeIn(duration: 400.ms).slideX(begin: 0.05, end: 0),

            const SizedBox(height: 20),

            // Consignes préopératoires 
            _buildTextSection(
              'Consignes préopératoires',
              Icons.checklist_rounded,
              const Color(0xFF2980B9),
              _consignesController,
              maxLines: 5,
            )
            .animate(delay: 100.ms)
            .fadeIn(duration: 400.ms).slideX(begin: 0.05, end: 0),

            const SizedBox(height: 20),

            // Notes anesthésiste 
            _buildTextSection(
              'Notes personnelles de l\'anesthésiste',
              Icons.note_alt_rounded,
              VitalColors.warning,
              _notesController,
              maxLines: 4,
              placeholder:
                  'Ajoutez vos observations, précisions ou corrections...',
            )
            .animate(delay: 200.ms)
            .fadeIn(duration: 400.ms).slideX(begin: 0.05, end: 0),

            const SizedBox(height: 20),

            // Résumé des modifications 
            _buildChangeSummary()
            .animate(delay: 300.ms)
            .fadeIn(duration: 400.ms),
          ],
        ),
      ),
    );
  }

  
  //  Sélecteur risque global
  
  Widget _buildRisqueSelector() {
    final options = [
      ('facile', 'Facile', VitalColors.success),
      ('moyen', 'Modéré', VitalColors.warning),
      ('difficile', 'Difficile', VitalColors.danger),
    ];

    return Row(
      children: options.map((o) {
        final isSelected = _risque == o.$1;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: options.indexOf(o) < options.length - 1 ? 10 : 0,
            ),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _risque = o.$1;
                  // Met à jour les recommandations automatiquement
                  _recommendationsController.text =
                      _defaultRecommendations(o.$1);
                  _consignesController.text =
                      _defaultConsignes(o.$1);
                });
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  color: isSelected
                      ? o.$3.withOpacity(0.1)
                      : VitalColors.surface,
                  borderRadius: BorderRadius.circular(VitalRadius.lg),
                  border: Border.all(
                    color: isSelected ? o.$3 : Colors.grey.shade200,
                    width: isSelected ? 2 : 1,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: o.$3.withOpacity(0.15),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : [],
                ),
                child: Column(
                  children: [
                    Icon(
                      isSelected
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked_rounded,
                      size: 22,
                      color: isSelected ? o.$3 : VitalColors.textHint,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      o.$2,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w400,
                        color: isSelected ? o.$3 : VitalColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  
  //  Sélecteur Mallampati avec descriptions
  
  Widget _buildMallampatiSelector() {
    final descriptions = {
      'I': 'Luette totalement visible',
      'II': 'Luette partiellement visible',
      'III': 'Palais mou visible uniquement',
      'IV': 'Palais dur uniquement',
    };

    return Row(
      children: _mallampatiOptions.map((m) {
        final isSelected = _mallampati == m;
        final color = (m == 'I' || m == 'II')
            ? VitalColors.success
            : VitalColors.danger;

        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: _mallampatiOptions.indexOf(m) < 3 ? 8 : 0,
            ),
            child: GestureDetector(
              onTap: () => setState(() => _mallampati = m),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isSelected
                      ? color.withOpacity(0.1)
                      : VitalColors.surface,
                  borderRadius: BorderRadius.circular(VitalRadius.md),
                  border: Border.all(
                    color: isSelected ? color : Colors.grey.shade200,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      'Classe $m',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: isSelected ? color : VitalColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      descriptions[m]!,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 9,
                        color: VitalColors.textSecondary,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  
  //  Sélecteur ASA
  
  Widget _buildASASelector() {
    final descriptions = {
      'I': 'Patient sain',
      'II': 'Maladie légère',
      'III': 'Maladie sévère',
      'IV': 'Menace vitale',
      'V': 'Moribond',
    };

    return Row(
      children: _asaOptions.map((a) {
        final isSelected = _asa == a;
        final index = _asaOptions.indexOf(a);
        final color = index < 2
            ? VitalColors.success
            : index == 2
                ? VitalColors.warning
                : VitalColors.danger;

        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: index < 4 ? 6 : 0,
            ),
            child: GestureDetector(
              onTap: () => setState(() => _asa = a),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isSelected
                      ? color.withOpacity(0.1)
                      : VitalColors.surface,
                  borderRadius: BorderRadius.circular(VitalRadius.md),
                  border: Border.all(
                    color: isSelected ? color : Colors.grey.shade200,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      'ASA $a',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: isSelected ? color : VitalColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      descriptions[a]!,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 9,
                        color: VitalColors.textSecondary,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  
  //  Sélecteur NYHA
  
  Widget _buildNYHASelector() {
    final descriptions = {
      'I': 'Aucune limitation',
      'II': 'Légère limitation',
      'III': 'Limitation marquée',
      'IV': 'Symptômes au repos',
    };

    return Row(
      children: _nyhaOptions.map((n) {
        final isSelected = _nyha == n;
        final index = _nyhaOptions.indexOf(n);
        final color = index < 2
            ? VitalColors.success
            : VitalColors.danger;

        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: index < 3 ? 8 : 0),
            child: GestureDetector(
              onTap: () => setState(() => _nyha = n),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: isSelected
                      ? color.withOpacity(0.1)
                      : VitalColors.surface,
                  borderRadius: BorderRadius.circular(VitalRadius.md),
                  border: Border.all(
                    color: isSelected ? color : Colors.grey.shade200,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      'NYHA $n',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: isSelected ? color : VitalColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      descriptions[n]!,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 9,
                        color: VitalColors.textSecondary,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  
  //  Dropdown générique
  
  Widget _buildDropdownField({
    required String value,
    required List<String> items,
    required void Function(String?) onChanged,
    List<Color>? colors,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: VitalColors.surface,
        borderRadius: BorderRadius.circular(VitalRadius.lg),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          items: items.asMap().entries.map((e) {
            final itemColor = (colors != null && e.key < colors.length)
                ? colors[e.key]
                : VitalColors.primary;
            return DropdownMenuItem(
              value: e.value,
              child: Row(
                children: [
                  Container(
                    width: 8, height: 8,
                    decoration: BoxDecoration(
                      color: itemColor, shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    e.value,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: VitalColors.textPrimary,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
          onChanged: onChanged,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: VitalColors.textSecondary,
          ),
        ),
      ),
    );
  }

  
  //  Section avec titre
  
  Widget _buildSection(
    String title,
    IconData icon,
    Color color,
    Widget child,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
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
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8, vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: VitalColors.warning.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(VitalRadius.full),
                ),
                child: Text(
                  'Modifiable',
                  style: GoogleFonts.poppins(
                    fontSize: 9, fontWeight: FontWeight.w500,
                    color: VitalColors.warning,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  
  //  Section texte libre
  
  Widget _buildTextSection(
    String title,
    IconData icon,
    Color color,
    TextEditingController controller, {
    int maxLines = 4,
    String? placeholder,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: VitalColors.surface,
        borderRadius: BorderRadius.circular(VitalRadius.xl),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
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
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: controller,
            maxLines: maxLines,
            style: GoogleFonts.poppins(
              fontSize: 13, color: VitalColors.textPrimary,
              height: 1.6,
            ),
            decoration: InputDecoration(
              hintText: placeholder ??
                  'Modifiez ce champ si nécessaire...',
              hintStyle: GoogleFonts.poppins(
                fontSize: 13, color: VitalColors.textHint,
              ),
              fillColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  
  //  Résumé des modifications
  
  Widget _buildChangeSummary() {
    final original = widget.dossier;
    final changes = <Map<String, String>>[];

    if (_mallampati != (original['mallampati'] ?? 'II')) {
      changes.add({
        'champ': 'Mallampati',
        'avant': original['mallampati'] ?? 'II',
        'apres': _mallampati,
      });
    }
    if (_asa != (original['asa'] ?? 'II')) {
      changes.add({
        'champ': 'ASA',
        'avant': original['asa'] ?? 'II',
        'apres': _asa,
      });
    }
    if (_risque != (original['risque'] ?? 'moyen')) {
      changes.add({
        'champ': 'Risque global',
        'avant': original['risque'] ?? 'moyen',
        'apres': _risque,
      });
    }

    if (changes.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: VitalColors.primaryLight,
          borderRadius: BorderRadius.circular(VitalRadius.lg),
          border: Border.all(
            color: VitalColors.primary.withOpacity(0.2),
          ),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.info_outline_rounded,
              size: 16, color: VitalColors.primary,
            ),
            const SizedBox(width: 8),
            Text(
              'Aucune modification par rapport à l\'analyse IA',
              style: GoogleFonts.poppins(
                fontSize: 12, color: VitalColors.primaryDark,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: VitalColors.warning.withOpacity(0.06),
        borderRadius: BorderRadius.circular(VitalRadius.lg),
        border: Border.all(
          color: VitalColors.warning.withOpacity(0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.compare_arrows_rounded,
                size: 16, color: VitalColors.warning,
              ),
              const SizedBox(width: 8),
              Text(
                '${changes.length} modification${changes.length > 1 ? 's' : ''} par rapport à l\'IA',
                style: GoogleFonts.poppins(
                  fontSize: 12, fontWeight: FontWeight.w600,
                  color: VitalColors.warning,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...changes.map((c) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                Text(
                  c['champ']!,
                  style: GoogleFonts.poppins(
                    fontSize: 12, fontWeight: FontWeight.w500,
                    color: VitalColors.textPrimary,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6, vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: VitalColors.danger.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    c['avant']!,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: VitalColors.danger,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    size: 14, color: VitalColors.textHint,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6, vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: VitalColors.success.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    c['apres']!,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: VitalColors.success,
                      fontWeight: FontWeight.w600,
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

  
  //  Barre du bas
  
  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      color: Colors.white,
      child: Row(
        children: [

          // Bouton annuler
          OutlinedButton(
            onPressed: () => Navigator.of(context).pop(),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(160, 48),
              side: const BorderSide(color: VitalColors.primary),
              foregroundColor: VitalColors.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(VitalRadius.lg),
              ),
            ),
            child: Text(
              'Annuler',
              style: GoogleFonts.poppins(
                fontSize: 14, fontWeight: FontWeight.w500,
              ),
            ),
          ),

          const Spacer(),

          // Bouton enregistrer modifications
          GestureDetector(
            onTap: _isLoading ? null : _saveChanges,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(
                horizontal: 32, vertical: 14,
              ),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [VitalColors.primary, VitalColors.primaryDark],
                ),
                borderRadius: BorderRadius.circular(VitalRadius.lg),
                boxShadow: [
                  BoxShadow(
                    color: VitalColors.primary.withOpacity(0.35),
                    blurRadius: 16, offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: _isLoading
                  ? const SizedBox(
                      width: 22, height: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2,
                      ),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.save_rounded,
                          color: Colors.white, size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Enregistrer les modifications',
                          style: GoogleFonts.poppins(
                            fontSize: 15, fontWeight: FontWeight.w600,
                            color: Colors.white,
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

  
  //  Logique sauvegarde
  
  Future<void> _saveChanges() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 1200));
    setState(() => _isLoading = false);

    if (!mounted) return;

    // Retourne les données modifiées au screen précédent
    Navigator.of(context).pop({
      'mallampati':          _mallampati,
      'asa':                 _asa,
      'nyha':                _nyha,
      'extensionCervicale':  _extensionCervicale,
      'etatDentaire':        _etatDentaire,
      'risque':              _risque,
      'recommandations':     _recommendationsController.text,
      'consignes':           _consignesController.text,
      'notes':               _notesController.text,
      'modifiedByDoctor':    true,
    });
  }

  
  //  Textes par défaut selon risque
  
  String _defaultRecommendations(String risque) {
    switch (risque) {
      case 'facile':
        return '• Intubation oro-trachéale standard recommandée.\n'
            '• Jeûne préopératoire standard (6h solides, 2h liquides).\n'
            '• Pas de réserve sanguine nécessaire.\n'
            '• Prémédication anxiolytique légère si nécessaire.';
      case 'moyen':
        return '• Évaluation complémentaire des voies aériennes recommandée.\n'
            '• Matériel de vidéolaryngoscopie disponible en salle.\n'
            '• Bilan préopératoire à vérifier (ECG si > 50 ans).\n'
            '• Informer le patient du risque modéré.';
      case 'difficile':
        return '• Voies aériennes difficiles probables.\n'
            '• Intubation vigile sous fibroscope à envisager.\n'
            '• Présence d\'un second anesthésiste recommandée.\n'
            '• Matériel complet de contrôle des voies difficiles requis.\n'
            '• Envisager une alternative à l\'AG si possible.';
      default:
        return '';
    }
  }

  String _defaultConsignes(String risque) {
    switch (risque) {
      case 'facile':
        return '• Jeûne strict à partir de minuit.\n'
            '• Arrêt du tabac 48h avant si applicable.\n'
            '• Continuer le traitement habituel sauf indication contraire.';
      case 'moyen':
        return '• Jeûne strict à partir de minuit.\n'
            '• Arrêt anticoagulants selon protocole (à vérifier).\n'
            '• ECG préopératoire si non récent.\n'
            '• Consultation cardiologique si nécessaire.';
      case 'difficile':
        return '• Consultation préanesthésique présentielle obligatoire.\n'
            '• Jeûne strict à partir de minuit.\n'
            '• Arrêt anticoagulants 5 jours avant (si applicable).\n'
            '• Prémédication et surveillance renforcée.\n'
            '• Surveillance en USI post-opératoire recommandée.';
      default:
        return '';
    }
  }
}