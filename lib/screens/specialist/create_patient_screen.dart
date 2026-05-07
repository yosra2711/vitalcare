//  VitalCare — Créer Dossier Patient
//  Formulaire médical complet — Médecin Spécialiste


import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants.dart';
import 'capture_photos_screen.dart';

class CreatePatientScreen extends StatefulWidget {
  const CreatePatientScreen({super.key});
  @override
  State<CreatePatientScreen> createState() => _CreatePatientScreenState();
}

class _CreatePatientScreenState extends State<CreatePatientScreen> {

  final _formKey    = GlobalKey<FormState>();
  int _currentStep  = 0; // 0=Identité 1=Clinique 2=Biologie 3=Évaluation
  bool _isLoading   = false;

  // Contrôleurs — Identité 
  final _nomController         = TextEditingController();
  final _prenomController      = TextEditingController();
  final _dossierController     = TextEditingController();
  final _ageController         = TextEditingController();
  final _poidsController       = TextEditingController();
  final _tailleController      = TextEditingController();
  final _allergieController    = TextEditingController();
  final _chirurgienController  = TextEditingController();

  // Contrôleurs — Clinique 
  final _diagnosticController  = TextEditingController();
  final _acteController        = TextEditingController();
  final _atcdMedController     = TextEditingController();
  final _atcdChirController    = TextEditingController();

  // Contrôleurs — Médicaments 
  final List<Map<String, TextEditingController>> _medicaments = [];

  // Contrôleurs — Biologie 
  // Biochimie
  final _glycemieCtrl    = TextEditingController();
  final _ureeCtrl        = TextEditingController();
  final _creatCtrl       = TextEditingController();
  final _naCtrl          = TextEditingController();
  final _kCtrl           = TextEditingController();
  // Hémostase
  final _tpCtrl          = TextEditingController();
  final _inrCtrl         = TextEditingController();
  final _tcaCtrl         = TextEditingController();
  // NFS
  final _hbCtrl          = TextEditingController();
  final _gbCtrl          = TextEditingController();
  final _plqCtrl         = TextEditingController();

  // États — Sélections 
  String? _groupeSanguin;
  String? _rhesus;
  String? _urgence;
  String _protheseDentaire  = 'non';
  String _difficultResp     = 'non';
  String _reserveSanguin    = 'non';

  // Sections biologie ouvertes/fermées
  bool _biochimieOpen  = false;
  bool _hemostaseOpen  = false;
  bool _nfsOpen        = false;

  final List<String> _groupes  = ['A', 'B', 'AB', 'O'];
  final List<String> _rhesus_  = ['+', '-'];
  final List<String> _urgences = ['Oui', 'Non'];

  @override
  void dispose() {
    _nomController.dispose();
    _prenomController.dispose();
    _dossierController.dispose();
    _ageController.dispose();
    _poidsController.dispose();
    _tailleController.dispose();
    _allergieController.dispose();
    _chirurgienController.dispose();
    _diagnosticController.dispose();
    _acteController.dispose();
    _atcdMedController.dispose();
    _atcdChirController.dispose();
    super.dispose();
  }

  // Labels des étapes 
  final List<Map<String, String>> _steps = [
    {'title': 'Identité',   'subtitle': 'Informations du patient',    'icon': 'person'},
    {'title': 'Clinique',   'subtitle': 'Diagnostic & antécédents',   'icon': 'medical'},
    {'title': 'Biologie',   'subtitle': 'Bilans optionnels',          'icon': 'science'},
    {'title': 'Évaluation', 'subtitle': 'Prothèse & respiration',     'icon': 'assessment'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VitalColors.surface,
      body: Row(
        children: [
          // Sidebar étapes 
          _buildStepsSidebar(),

          // Contenu formulaire 
          Expanded(
            child: Column(
              children: [
                _buildTopBar(),
                Expanded(child: _buildFormContent()),
                _buildBottomBar(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  
  //  Sidebar étapes
  
  Widget _buildStepsSidebar() {
    return Container(
      width: 220,
      color: Colors.white,
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [VitalColors.primary, VitalColors.primaryDark],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 36, height: 36,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.folder_shared_rounded,
                    color: Colors.white, size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Nouveau dossier',
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      '4 étapes',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: Colors.white.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Étapes
          ..._steps.asMap().entries.map((e) =>
            _buildStepItem(e.key, e.value),
          ),

          const Spacer(),

          // Note info
          Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: VitalColors.primaryLight,
                borderRadius: BorderRadius.circular(VitalRadius.md),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    size: 16,
                    color: VitalColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Les photos seront capturées à l\'étape suivante',
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        color: VitalColors.primaryDark,
                        height: 1.4,
                      ),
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

  Widget _buildStepItem(int index, Map<String, String> step) {
    final isDone   = _currentStep > index;
    final isActive = _currentStep == index;

    return GestureDetector(
      onTap: isDone ? () => setState(() => _currentStep = index) : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isActive
              ? VitalColors.primaryLight
              : Colors.transparent,
          borderRadius: BorderRadius.circular(VitalRadius.md),
          border: isActive
              ? Border.all(color: VitalColors.primary.withOpacity(0.3))
              : null,
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 32, height: 32,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isDone
                    ? VitalColors.success
                    : isActive
                        ? VitalColors.primary
                        : Colors.grey.shade200,
              ),
              child: Center(
                child: isDone
                    ? const Icon(
                        Icons.check_rounded,
                        size: 16, color: Colors.white,
                      )
                    : Text(
                        '${index + 1}',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isActive
                              ? Colors.white
                              : VitalColors.textHint,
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
                    step['title']!,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      fontWeight: isActive
                          ? FontWeight.w600
                          : FontWeight.w400,
                      color: isActive
                          ? VitalColors.primaryDark
                          : isDone
                              ? VitalColors.textPrimary
                              : VitalColors.textHint,
                    ),
                  ),
                  Text(
                    step['subtitle']!,
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: VitalColors.textHint,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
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
          // Bouton retour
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
            _steps[_currentStep]['title']!,
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: VitalColors.textPrimary,
            ),
          ),

          const SizedBox(width: 8),

          Text(
            '— ${_steps[_currentStep]['subtitle']!}',
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: VitalColors.textSecondary,
            ),
          ),

          const Spacer(),

          // Progression
          Text(
            'Étape ${_currentStep + 1} / 4',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: VitalColors.textSecondary,
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 120,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(VitalRadius.full),
              child: LinearProgressIndicator(
                value: (_currentStep + 1) / 4,
                backgroundColor: VitalColors.primaryLight,
                valueColor: const AlwaysStoppedAnimation<Color>(
                  VitalColors.primary,
                ),
                minHeight: 6,
              ),
            ),
          ),
        ],
      ),
    );
  }

  
  // Contenu formulaire selon étape
  
  Widget _buildFormContent() {
    return Form(
      key: _formKey,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        transitionBuilder: (child, anim) => FadeTransition(
          opacity: anim,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0.03, 0),
              end: Offset.zero,
            ).animate(anim),
            child: child,
          ),
        ),
        child: KeyedSubtree(
          key: ValueKey(_currentStep),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: _buildStepContent(_currentStep),
          ),
        ),
      ),
    );
  }

  Widget _buildStepContent(int step) {
    switch (step) {
      case 0: return _buildStep0Identite();
      case 1: return _buildStep1Clinique();
      case 2: return _buildStep2Biologie();
      case 3: return _buildStep3Evaluation();
      default: return const SizedBox();
    }
  }

  
  // ÉTAPE 0 — Identité patient
  
  Widget _buildStep0Identite() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Coordonnées', Icons.person_outline_rounded),
        const SizedBox(height: 16),

        // Nom + Prénom
        _twoColumns(
          _field(_nomController, 'Nom du patient', Icons.person_outline),
          _field(_prenomController, 'Prénom du patient', Icons.person_outline),
        ),
        const SizedBox(height: 14),

        // N° dossier + Chirurgien
        _twoColumns(
          _field(
            _dossierController,
            'Numéro de dossier',
            Icons.folder_outlined,
            placeholder: 'Ex: 2024-0001',
            validator: (v) => v!.isEmpty ? 'Numéro requis' : null,
          ),
          _field(
            _chirurgienController,
            'Chirurgien responsable',
            Icons.medical_services_outlined,
          ),
        ),
        const SizedBox(height: 14),

        // Age + Poids + Taille
        Row(
          children: [
            Expanded(
              child: _field(
                _ageController, 'Âge (ans)', Icons.cake_outlined,
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty ? 'Requis' : null,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _field(
                _poidsController, 'Poids (kg)', Icons.monitor_weight_outlined,
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty ? 'Requis' : null,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _field(
                _tailleController, 'Taille (cm)', Icons.height_rounded,
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty ? 'Requis' : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Groupe sanguin + Rhésus + Urgence
        Row(
          children: [
            Expanded(
              child: _dropdown(
                label: 'Groupe sanguin',
                value: _groupeSanguin,
                items: _groupes,
                icon: Icons.bloodtype_outlined,
                onChanged: (v) => setState(() => _groupeSanguin = v),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _dropdown(
                label: 'Rhésus',
                value: _rhesus,
                items: _rhesus_,
                icon: Icons.add_circle_outline_rounded,
                onChanged: (v) => setState(() => _rhesus = v),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _dropdown(
                label: 'Urgence',
                value: _urgence,
                items: _urgences,
                icon: Icons.emergency_rounded,
                onChanged: (v) => setState(() => _urgence = v),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        // Allergies
        _field(
          _allergieController,
          'Allergies connues (ou RAS)',
          Icons.warning_amber_outlined,
          maxLines: 2,
        ),
      ],
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.05, end: 0);
  }

  
  // ÉTAPE 1 — Clinique
  
  Widget _buildStep1Clinique() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle('Diagnostic & Acte', Icons.medical_services_outlined),
        const SizedBox(height: 16),

        _field(
          _diagnosticController,
          'Diagnostic principal',
          Icons.search_rounded,
          validator: (v) => v!.isEmpty ? 'Diagnostic requis' : null,
        ),
        const SizedBox(height: 14),
        _field(
          _acteController,
          'Type d\'acte opératoire',
          Icons.cut_rounded,
          validator: (v) => v!.isEmpty ? 'Acte requis' : null,
        ),

        const SizedBox(height: 24),
        _sectionTitle('Antécédents', Icons.history_rounded),
        const SizedBox(height: 16),

        _field(
          _atcdMedController,
          'Antécédents médicaux (HTA, diabète, cardiopathie...)',
          Icons.local_hospital_outlined,
          maxLines: 3,
          placeholder: 'RAS si aucun',
        ),
        const SizedBox(height: 14),
        _field(
          _atcdChirController,
          'Antécédents chirurgicaux',
          Icons.cut_outlined,
          maxLines: 3,
          placeholder: 'RAS si aucun',
        ),

        const SizedBox(height: 24),
        _sectionTitle('Médication en cours', Icons.medication_outlined),
        const SizedBox(height: 16),

        // Liste médicaments
        ..._medicaments.asMap().entries.map((e) =>
          _medicamentRow(e.key, e.value),
        ),

        // Bouton ajouter médicament
        GestureDetector(
          onTap: _addMedicament,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              border: Border.all(
                color: VitalColors.primary.withOpacity(0.4),
                style: BorderStyle.solid,
              ),
              borderRadius: BorderRadius.circular(VitalRadius.lg),
              color: VitalColors.primaryLight,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.add_rounded,
                  color: VitalColors.primary, size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Ajouter un médicament',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: VitalColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 14),

        // Réserve sanguine
        _sectionTitle('Réserve sanguine', Icons.bloodtype_rounded),
        const SizedBox(height: 12),
        _radioGroup(
          value: _reserveSanguin,
          options: ['non', '1 CGR', '2 CGR', 'Groupe + RAI'],
          labels: ['Non nécessaire', '1 CGR', '2 CGR', 'Groupe + RAI'],
          onChanged: (v) => setState(() => _reserveSanguin = v),
        ),
      ],
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.05, end: 0);
  }

  Widget _medicamentRow(int index, Map<String, TextEditingController> m) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: TextFormField(
              controller: m['nom'],
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: VitalColors.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: 'Nom du médicament',
                hintStyle: GoogleFonts.poppins(
                  fontSize: 13, color: VitalColors.textHint,
                ),
                prefixIcon: const Icon(
                  Icons.medication_outlined, size: 18,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 2,
            child: TextFormField(
              controller: m['posologie'],
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: VitalColors.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: 'Posologie',
                hintStyle: GoogleFonts.poppins(
                  fontSize: 13, color: VitalColors.textHint,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 2,
            child: TextFormField(
              controller: m['frequence'],
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: VitalColors.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: 'Fréquence',
                hintStyle: GoogleFonts.poppins(
                  fontSize: 13, color: VitalColors.textHint,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            onPressed: () => setState(() => _medicaments.removeAt(index)),
            icon: const Icon(
              Icons.remove_circle_outline_rounded,
              color: VitalColors.danger, size: 20,
            ),
          ),
        ],
      ),
    );
  }

  void _addMedicament() {
    setState(() {
      _medicaments.add({
        'nom':      TextEditingController(),
        'posologie': TextEditingController(),
        'frequence': TextEditingController(),
      });
    });
  }

  
  // ÉTAPE 2 — Biologie (optionnelle)
  
  Widget _buildStep2Biologie() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        // Note optionnelle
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
                color: VitalColors.warning, size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Les bilans biologiques sont optionnels. Remplissez uniquement les valeurs disponibles.',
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
        const SizedBox(height: 20),

        // Biochimie
        _bioSection(
          'Biochimie',
          Icons.science_outlined,
          _biochimieOpen,
          () => setState(() => _biochimieOpen = !_biochimieOpen),
          [
            _twoColumns(
              _bioField(_glycemieCtrl, 'Glycémie (g/L)'),
              _bioField(_ureeCtrl, 'Urée (g/L)'),
            ),
            const SizedBox(height: 10),
            _twoColumns(
              _bioField(_creatCtrl, 'Créatinine (mg/L)'),
              _bioField(_naCtrl, 'Na (mEq/L)'),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity / 2,
              child: _bioField(_kCtrl, 'K (mEq/L)'),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Hémostase
        _bioSection(
          'Hémostase',
          Icons.water_drop_outlined,
          _hemostaseOpen,
          () => setState(() => _hemostaseOpen = !_hemostaseOpen),
          [
            _twoColumns(
              _bioField(_tpCtrl, 'TP (%)'),
              _bioField(_inrCtrl, 'INR'),
            ),
            const SizedBox(height: 10),
            _bioField(_tcaCtrl, 'TCA (sec)'),
          ],
        ),
        const SizedBox(height: 12),

        // NFS
        _bioSection(
          'NFS — Numération Formule Sanguine',
          Icons.bloodtype_outlined,
          _nfsOpen,
          () => setState(() => _nfsOpen = !_nfsOpen),
          [
            _twoColumns(
              _bioField(_hbCtrl, 'Hémoglobine (g/dL)'),
              _bioField(_gbCtrl, 'Globules blancs (G/L)'),
            ),
            const SizedBox(height: 10),
            _bioField(_plqCtrl, 'Plaquettes (G/L)'),
          ],
        ),
      ],
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.05, end: 0);
  }

  Widget _bioSection(
    String title,
    IconData icon,
    bool isOpen,
    VoidCallback onToggle,
    List<Widget> children,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(VitalRadius.lg),
        border: Border.all(
          color: isOpen
              ? VitalColors.primary.withOpacity(0.3)
              : Colors.grey.shade200,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header section
          GestureDetector(
            onTap: onToggle,
            child: Container(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 36, height: 36,
                    decoration: BoxDecoration(
                      color: VitalColors.primaryLight,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(icon, size: 18, color: VitalColors.primary),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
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
                      'Optionnel',
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        color: VitalColors.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    isOpen
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: VitalColors.textSecondary,
                  ),
                ],
              ),
            ),
          ),

          // Contenu pliable
          AnimatedCrossFade(
            firstChild: const SizedBox(width: double.infinity),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Divider(height: 1),
                  const SizedBox(height: 14),
                  ...children,
                ],
              ),
            ),
            crossFadeState: isOpen
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 300),
          ),
        ],
      ),
    );
  }

  Widget _bioField(TextEditingController ctrl, String label) {
    return TextFormField(
      controller: ctrl,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      style: GoogleFonts.poppins(
        fontSize: 13,
        color: VitalColors.textPrimary,
      ),
      decoration: InputDecoration(
        hintText: label,
        hintStyle: GoogleFonts.poppins(
          fontSize: 12,
          color: VitalColors.textHint,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14, vertical: 14,
        ),
      ),
    );
  }

  
  // ÉTAPE 3 — Évaluation clinique
  
  Widget _buildStep3Evaluation() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        // Prothèse dentaire
        _sectionTitle('Prothèse dentaire', Icons.sentiment_satisfied_outlined),
        const SizedBox(height: 12),
        _radioGroup(
          value: _protheseDentaire,
          options: ['non', 'fixe', 'mobile'],
          labels: ['Aucune', 'Fixe', 'Mobile'],
          onChanged: (v) => setState(() => _protheseDentaire = v),
          colors: [VitalColors.success, VitalColors.warning, VitalColors.danger],
        ),

        const SizedBox(height: 28),

        // Difficulté respiratoire
        _sectionTitle('Difficulté respiratoire', Icons.air_rounded),
        const SizedBox(height: 12),
        _radioGroup(
          value: _difficultResp,
          options: ['non', 'minime', 'effort', 'majeure'],
          labels: [
            'Aucune',
            'Minime',
            'Tolérable à l\'effort',
            'Majeure',
          ],
          onChanged: (v) => setState(() => _difficultResp = v),
          colors: [
            VitalColors.success,
            VitalColors.warning,
            VitalColors.warning,
            VitalColors.danger,
          ],
        ),

        const SizedBox(height: 32),

        // Récapitulatif
        _sectionTitle('Récapitulatif', Icons.summarize_rounded),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(VitalRadius.lg),
            border: Border.all(color: Colors.grey.shade200),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 12,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            children: [
              _summaryRow(
                'Patient',
                '${_prenomController.text} ${_nomController.text}'
                    .trim().isEmpty
                    ? '—'
                    : '${_prenomController.text} ${_nomController.text}',
                Icons.person_outline,
              ),
              _summaryRow(
                'N° Dossier',
                _dossierController.text.isEmpty
                    ? '—'
                    : _dossierController.text,
                Icons.folder_outlined,
              ),
              _summaryRow(
                'Diagnostic',
                _diagnosticController.text.isEmpty
                    ? '—'
                    : _diagnosticController.text,
                Icons.medical_services_outlined,
              ),
              _summaryRow(
                'Prothèse',
                _protheseDentaire,
                Icons.sentiment_satisfied_outlined,
              ),
              _summaryRow(
                'Respiration',
                _difficultResp,
                Icons.air_rounded,
                isLast: true,
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        // Note envoi IA
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: VitalColors.primaryLight,
            borderRadius: BorderRadius.circular(VitalRadius.md),
            border: Border.all(
              color: VitalColors.primary.withOpacity(0.2),
            ),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.psychology_rounded,
                color: VitalColors.primary, size: 22,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Après validation, l\'étape suivante sera la capture des 3 photos cliniques, puis l\'analyse par l\'IA.',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: VitalColors.primaryDark,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.05, end: 0);
  }

  Widget _summaryRow(
    String label,
    String value,
    IconData icon, {
    bool isLast = false,
  }) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              Icon(icon, size: 16, color: VitalColors.textSecondary),
              const SizedBox(width: 10),
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: VitalColors.textSecondary,
                ),
              ),
              const Spacer(),
              Text(
                value,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: VitalColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
        if (!isLast) const Divider(height: 1),
      ],
    );
  }

  
  // Barre du bas — Navigation entre étapes
  
  Widget _buildBottomBar() {
    final isLast = _currentStep == 3;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      color: Colors.white,
      child: Row(
        children: [
          // Bouton Précédent
          if (_currentStep > 0)
            OutlinedButton.icon(
              onPressed: () => setState(() => _currentStep--),
              icon: const Icon(Icons.arrow_back_rounded, size: 18),
              label: Text(
                'Précédent',
                style: GoogleFonts.poppins(fontSize: 14),
              ),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(140, 48),
                side: const BorderSide(color: VitalColors.primary),
                foregroundColor: VitalColors.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(VitalRadius.lg),
                ),
              ),
            ),

          const Spacer(),

          // Bouton Suivant / Valider
          GestureDetector(
            onTap: _isLoading ? null : _handleNext,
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
                    blurRadius: 16,
                    offset: const Offset(0, 6),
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
                        Text(
                          isLast
                              ? 'Capturer les photos'
                              : 'Continuer',
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          isLast
                              ? Icons.camera_alt_rounded
                              : Icons.arrow_forward_rounded,
                          color: Colors.white, size: 18,
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  
  // Widgets réutilisables
  
  Widget _sectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Container(
          width: 32, height: 32,
          decoration: BoxDecoration(
            color: VitalColors.primaryLight,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 16, color: VitalColors.primary),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: VitalColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _twoColumns(Widget left, Widget right) {
    return Row(
      children: [
        Expanded(child: left),
        const SizedBox(width: 14),
        Expanded(child: right),
      ],
    );
  }

  Widget _field(
    TextEditingController ctrl,
    String hint,
    IconData icon, {
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? Function(String?)? validator,
    String? placeholder,
  }) {
    return TextFormField(
      controller: ctrl,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: GoogleFonts.poppins(
        fontSize: 14,
        color: VitalColors.textPrimary,
      ),
      decoration: InputDecoration(
        hintText: placeholder ?? hint,
        prefixIcon: Icon(icon, size: 20),
      ),
      validator: validator ??
          (v) => v!.isEmpty ? '$hint requis' : null,
    );
  }

  Widget _dropdown({
    required String label,
    required String? value,
    required List<String> items,
    required IconData icon,
    required void Function(String?) onChanged,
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
          hint: Row(
            children: [
              Icon(icon, size: 18, color: VitalColors.textSecondary),
              const SizedBox(width: 8),
              Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: VitalColors.textHint,
                ),
              ),
            ],
          ),
          items: items.map((item) => DropdownMenuItem(
            value: item,
            child: Text(
              item,
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: VitalColors.textPrimary,
              ),
            ),
          )).toList(),
          onChanged: onChanged,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: VitalColors.textSecondary,
          ),
        ),
      ),
    );
  }

  Widget _radioGroup({
    required String value,
    required List<String> options,
    required List<String> labels,
    required void Function(String) onChanged,
    List<Color>? colors,
  }) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: options.asMap().entries.map((e) {
        final isSelected = value == e.value;
        final color = colors != null && e.key < colors.length
            ? colors[e.key]
            : VitalColors.primary;

        return GestureDetector(
          onTap: () => onChanged(e.value),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(
              horizontal: 18, vertical: 10,
            ),
            decoration: BoxDecoration(
              color: isSelected ? color.withOpacity(0.1) : Colors.white,
              borderRadius: BorderRadius.circular(VitalRadius.full),
              border: Border.all(
                color: isSelected ? color : Colors.grey.shade300,
                width: isSelected ? 2 : 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isSelected) ...[
                  Icon(
                    Icons.check_circle_rounded,
                    size: 16, color: color,
                  ),
                  const SizedBox(width: 6),
                ],
                Text(
                  labels[e.key],
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: isSelected
                        ? FontWeight.w600
                        : FontWeight.w400,
                    color: isSelected ? color : VitalColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  
  // Navigation
  
  void _handleNext() async {
    // Remplace le SnackBar final par :
    if (mounted) {
    Navigator.of(context).push(
        MaterialPageRoute(
        builder: (_) => const CapturePhotosScreen(),
        ),
    );
    }

    // Dernière étape → aller capture photos
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 800));
    setState(() => _isLoading = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Dossier enregistré — Capture photos : page 7',
            style: GoogleFonts.poppins(fontSize: 13),
          ),
          backgroundColor: VitalColors.primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }
}