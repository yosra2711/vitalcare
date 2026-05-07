//  VitalCare — Dashboard Médecin Spécialiste
//  Layout tablette : Header + Stats + Grid patients 2 col


import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants.dart';
import 'create_patient_screen.dart';
import '../../widgets/profile_update_sheet.dart';

class SpecialistDashboard extends StatefulWidget {
  const SpecialistDashboard({super.key});
  @override
  State<SpecialistDashboard> createState() => _SpecialistDashboardState();
}

class _SpecialistDashboardState extends State<SpecialistDashboard> {

  final _searchController = TextEditingController();
  String _searchQuery     = '';
  int _selectedFilter     = 0; // 0=Tous 1=Facile 2=Modéré 3=Difficile

  // Données de test 
  final List<Map<String, dynamic>> _patients = [
    {
      'nom': 'Ben Salah',
      'prenom': 'Ahmed',
      'dossier': '2024-0847',
      'diagnostic': 'Cholécystectomie',
      'risque': 'facile',
      'statut': 'valide',
      'date': '28/03/2025',
    },
    {
      'nom': 'Trabelsi',
      'prenom': 'Fatma',
      'dossier': '2024-0851',
      'diagnostic': 'Appendicectomie',
      'risque': 'difficile',
      'statut': 'consultation',
      'date': '29/03/2025',
    },
    {
      'nom': 'Boughanmi',
      'prenom': 'Karim',
      'dossier': '2024-0855',
      'diagnostic': 'Hernie inguinale',
      'risque': 'moyen',
      'statut': 'attente',
      'date': '30/03/2025',
    },
    {
      'nom': 'Mansouri',
      'prenom': 'Sonia',
      'dossier': '2024-0860',
      'diagnostic': 'Thyroïdectomie',
      'risque': 'moyen',
      'statut': 'analyse',
      'date': '30/03/2025',
    },
    {
      'nom': 'Haddad',
      'prenom': 'Mohamed',
      'dossier': '2024-0863',
      'diagnostic': 'Prostatectomie',
      'risque': 'facile',
      'statut': 'valide',
      'date': '31/03/2025',
    },
    {
      'nom': 'Chaabane',
      'prenom': 'Leila',
      'dossier': '2024-0867',
      'diagnostic': 'Mastectomie',
      'risque': 'difficile',
      'statut': 'consultation',
      'date': '31/03/2025',
    },
  ];

  // Filtrage dynamique 
  List<Map<String, dynamic>> get _filtered {
    return _patients.where((p) {
      final matchSearch =
          _searchQuery.isEmpty ||
          p['nom'].toLowerCase().contains(_searchQuery.toLowerCase()) ||
          p['prenom'].toLowerCase().contains(_searchQuery.toLowerCase()) ||
          p['dossier'].contains(_searchQuery);

      final matchFilter = _selectedFilter == 0 ||
          (_selectedFilter == 1 && p['risque'] == 'facile') ||
          (_selectedFilter == 2 && p['risque'] == 'moyen') ||
          (_selectedFilter == 3 && p['risque'] == 'difficile');

      return matchSearch && matchFilter;
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VitalColors.surface,
      body: Row(
        children: [
          // Sidebar navigation 
          _buildSidebar(),

          // Contenu principal 
          Expanded(
            child: Column(
              children: [
                _buildTopBar(),
                Expanded(
                  child: _buildMainContent(),
                ),
              ],
            ),
          ),
        ],
      ),

      // FAB créer dossier 
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreatePatient,
        backgroundColor: VitalColors.primary,
        elevation: 4,
        icon: const Icon(Icons.add_rounded, color: Colors.white, size: 22),
        label: Text(
          'Nouveau dossier',
          style: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
      )
      .animate()
      .scale(delay: 600.ms, duration: 400.ms, curve: Curves.elasticOut),
    );
  }

  
  // Sidebar
  
  Widget _buildSidebar() {
    return Container(
      width: 72,
      color: Colors.white,
      child: Column(
        children: [
          const SizedBox(height: 24),

          // Logo
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: VitalColors.primary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.monitor_heart_rounded,
              color: Colors.white,
              size: 24,
            ),
          ),

          const SizedBox(height: 32),
          const Divider(indent: 12, endIndent: 12),
          const SizedBox(height: 16),

          // Items nav
          _navItem(Icons.dashboard_rounded, true),
          _navItem(Icons.folder_shared_rounded, false),
          _navItem(Icons.notifications_outlined, false),

          const Spacer(),

          // Avatar + déconnexion
          _navItem(Icons.person_outline_rounded, false),
          _navItem(Icons.logout_rounded, false),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _navItem(IconData icon, bool active) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: active
              ? VitalColors.primaryLight
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          icon,
          size: 22,
          color: active
              ? VitalColors.primary
              : VitalColors.textSecondary,
        ),
      ),
    );
  }

  
  // Top Bar
  
 Widget _buildTopBar() {
  return Container(
    height: 72,
    color: Colors.white,
    padding: const EdgeInsets.symmetric(horizontal: 24),
    child: Row(
      children: [

        // Titre
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Mes patients',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: VitalColors.textPrimary,
              ),
            ),
            Text(
              'Dr. Médecin Spécialiste · EPS Mahdia',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: VitalColors.textSecondary,
              ),
            ),
          ],
        ),

        const Spacer(),

        // Barre de recherche
        Container(
          width: 280,
          height: 42,
          decoration: BoxDecoration(
            color: VitalColors.surface,
            borderRadius: BorderRadius.circular(VitalRadius.lg),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: TextField(
            controller: _searchController,
            onChanged: (v) => setState(() => _searchQuery = v),
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: VitalColors.textPrimary,
            ),
            decoration: InputDecoration(
              hintText: 'Rechercher par nom ou dossier...',
              hintStyle: GoogleFonts.poppins(
                fontSize: 13,
                color: VitalColors.textHint,
              ),
              prefixIcon: const Icon(
                Icons.search_rounded,
                size: 20,
                color: VitalColors.textSecondary,
              ),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: VitalColors.textSecondary,
                      ),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                  : null,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ),

        const SizedBox(width: 16),

        // Cloche notification
        Stack(
          children: [
            IconButton(
              onPressed: () {},
              icon: const Icon(
                Icons.notifications_outlined,
                color: VitalColors.textPrimary,
                size: 24,
              ),
            ),
            Positioned(
              top: 8, right: 8,
              child: Container(
                width: 8, height: 8,
                decoration: const BoxDecoration(
                  color: VitalColors.danger,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(width: 8),

        // ✅ Avatar cliquable — Mise à jour profil
        GestureDetector(
          onTap: () => showProfileSheet(
            context,
            {
              'nom':    'Boughanmi',
              'prenom': 'Karim',
              'email':  'k.boughanmi@eps-mahdia.tn',
              'tel':    '+216 73 000 002',
              'role':   'Médecin Spécialiste',
            },
          ),
          child: Container(
            width: 40, height: 40,
            decoration: const BoxDecoration(
              color: VitalColors.primaryLight,
              shape: BoxShape.circle,
            ),
            child: Stack(
              children: [
                const Center(
                  child: Icon(
                    Icons.person_rounded,
                    color: VitalColors.primary,
                    size: 22,
                  ),
                ),
                Positioned(
                  bottom: 0, right: 0,
                  child: Container(
                    width: 14, height: 14,
                    decoration: BoxDecoration(
                      color: VitalColors.primary,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white, width: 1.5,
                      ),
                    ),
                    child: const Icon(
                      Icons.edit_rounded,
                      size: 8, color: Colors.white,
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
  
  // Contenu principal
  
  Widget _buildMainContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // Cartes statistiques 
          _buildStatsRow()
          .animate()
          .fadeIn(duration: 500.ms)
          .slideY(begin: 0.1, end: 0),

          const SizedBox(height: 24),

          // Filtres 
          _buildFilters()
          .animate(delay: 200.ms)
          .fadeIn(duration: 400.ms),

          const SizedBox(height: 20),

          // Titre liste 
          Row(
            children: [
              Text(
                'Dossiers patients',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: VitalColors.textPrimary,
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10, vertical: 3,
                ),
                decoration: BoxDecoration(
                  color: VitalColors.primaryLight,
                  borderRadius: BorderRadius.circular(VitalRadius.full),
                ),
                child: Text(
                  '${_filtered.length}',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: VitalColors.primary,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Grid 2 colonnes
          _filtered.isEmpty
              ? _buildEmptyState()
              : GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.9,
                  ),
                  itemCount: _filtered.length,
                  itemBuilder: (context, index) => _buildPatientCard(
                    _filtered[index],
                    index,
                  ),
                ),

          // Espace pour le FAB
          const SizedBox(height: 80),
        ],
      ),
    );
  }

  
  // Cartes statistiques
  
  Widget _buildStatsRow() {
    final stats = [
      (
        label: 'Total patients',
        value: '${_patients.length}',
        icon: Icons.folder_shared_rounded,
        color: VitalColors.primary,
        bg: VitalColors.primaryLight,
      ),
      (
        label: 'Validés',
        value: '${_patients.where((p) => p['statut'] == 'valide').length}',
        icon: Icons.check_circle_rounded,
        color: VitalColors.success,
        bg: const Color(0xFFE8F5E9),
      ),
      (
        label: 'En attente',
        value: '${_patients.where((p) => p['statut'] == 'attente' || p['statut'] == 'analyse').length}',
        icon: Icons.hourglass_empty_rounded,
        color: VitalColors.warning,
        bg: const Color(0xFFFFF3E0),
      ),
      (
        label: 'Consultation',
        value: '${_patients.where((p) => p['statut'] == 'consultation').length}',
        icon: Icons.medical_services_rounded,
        color: VitalColors.danger,
        bg: const Color(0xFFFFEBEE),
      ),
    ];

    return Row(
      children: stats.map((s) => Expanded(
        child: Padding(
          padding: EdgeInsets.only(
            right: stats.indexOf(s) < stats.length - 1 ? 16 : 0,
          ),
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(VitalRadius.xl),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 48, height: 48,
                  decoration: BoxDecoration(
                    color: s.bg,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(s.icon, color: s.color, size: 24),
                ),
                const SizedBox(width: 14),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.value,
                      style: GoogleFonts.poppins(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: VitalColors.textPrimary,
                      ),
                    ),
                    Text(
                      s.label,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: VitalColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      )).toList(),
    );
  }

  
  // Filtres
  
  Widget _buildFilters() {
    final filters = ['Tous', 'Facile', 'Modéré', 'Difficile'];
    final colors = [
      VitalColors.primary,
      VitalColors.success,
      VitalColors.warning,
      VitalColors.danger,
    ];

    return Row(
      children: filters.asMap().entries.map((e) {
        final isActive = _selectedFilter == e.key;
        return Padding(
          padding: const EdgeInsets.only(right: 10),
          child: GestureDetector(
            onTap: () => setState(() => _selectedFilter = e.key),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(
                horizontal: 18, vertical: 9,
              ),
              decoration: BoxDecoration(
                color: isActive ? colors[e.key] : Colors.white,
                borderRadius: BorderRadius.circular(VitalRadius.full),
                border: Border.all(
                  color: isActive
                      ? colors[e.key]
                      : Colors.grey.shade200,
                ),
                boxShadow: isActive
                    ? [
                        BoxShadow(
                          color: colors[e.key].withOpacity(0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ]
                    : [],
              ),
              child: Text(
                e.value,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: isActive
                      ? Colors.white
                      : VitalColors.textSecondary,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  
  // Carte patient (grid 2 col)
  
  Widget _buildPatientCard(Map<String, dynamic> patient, int index) {

    final risqueColor = patient['risque'] == 'facile'
        ? VitalColors.success
        : patient['risque'] == 'moyen'
            ? VitalColors.warning
            : VitalColors.danger;

    final risqueLabel = patient['risque'] == 'facile'
        ? 'Facile'
        : patient['risque'] == 'moyen'
            ? 'Modéré'
            : 'Difficile';

    final statutColor = patient['statut'] == 'valide'
        ? VitalColors.success
        : patient['statut'] == 'consultation'
            ? VitalColors.danger
            : patient['statut'] == 'analyse'
                ? VitalColors.primary
                : VitalColors.warning;

    final statutLabel = patient['statut'] == 'valide'
        ? 'Validé'
        : patient['statut'] == 'consultation'
            ? 'Consultation'
            : patient['statut'] == 'analyse'
                ? 'Analyse IA'
                : 'En attente';

    return GestureDetector(
      onTap: () => _openPatientDetail(patient),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(VitalRadius.xl),
          border: Border(
            left: BorderSide(color: risqueColor, width: 4),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // Ligne 1 : Avatar + Nom + Badges ─────────
              Row(
                children: [
                  // Avatar initiales
                  Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      color: risqueColor.withOpacity(0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '${patient['prenom'][0]}${patient['nom'][0]}',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: risqueColor,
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
                          '${patient['prenom']} ${patient['nom']}',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: VitalColors.textPrimary,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          'N° ${patient['dossier']}',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: VitalColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Badge risque
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: risqueColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(VitalRadius.full),
                    ),
                    child: Text(
                      risqueLabel,
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: risqueColor,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Diagnostic 
              Row(
                children: [
                  const Icon(
                    Icons.medical_services_outlined,
                    size: 14,
                    color: VitalColors.textSecondary,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      patient['diagnostic'],
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: VitalColors.textSecondary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),

              const Spacer(),

              // Ligne bas : Statut + Date + Actions
              Row(
                children: [
                  // Badge statut
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8, vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: statutColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(VitalRadius.full),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6, height: 6,
                          decoration: BoxDecoration(
                            color: statutColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          statutLabel,
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                            color: statutColor,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const Spacer(),

                  // Date
                  Text(
                    patient['date'],
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      color: VitalColors.textHint,
                    ),
                  ),

                  const SizedBox(width: 8),

                  // Bouton modifier
                  GestureDetector(
                    onTap: () => _openEditPatient(patient),
                    child: Container(
                      width: 28, height: 28,
                      decoration: BoxDecoration(
                        color: VitalColors.primaryLight,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.edit_outlined,
                        size: 14,
                        color: VitalColors.primary,
                      ),
                    ),
                  ),

                  const SizedBox(width: 6),

                  // Bouton supprimer
                  GestureDetector(
                    onTap: () => _confirmDelete(patient),
                    child: Container(
                      width: 28, height: 28,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFEBEE),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.delete_outline_rounded,
                        size: 14,
                        color: VitalColors.danger,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      )
      .animate(delay: Duration(milliseconds: 100 * index))
      .fadeIn(duration: 400.ms)
      .slideY(begin: 0.1, end: 0),
    );
  }

  
  // État vide
  
  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 60),
        child: Column(
          children: [
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(
                color: VitalColors.primaryLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.folder_open_rounded,
                size: 40,
                color: VitalColors.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Aucun patient trouvé',
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: VitalColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Créez votre premier dossier patient',
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: VitalColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  
  // Actions
  
  void _openCreatePatient() {
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => const CreatePatientScreen(),
    ),
  );
}

  void _openPatientDetail(Map<String, dynamic> patient) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Détail : ${patient['prenom']} ${patient['nom']}',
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

  void _openEditPatient(Map<String, dynamic> patient) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Modifier : ${patient['prenom']} ${patient['nom']}',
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

  void _confirmDelete(Map<String, dynamic> patient) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(VitalRadius.xl),
        ),
        title: Text(
          'Supprimer le dossier ?',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        content: Text(
          'Le dossier de ${patient['prenom']} ${patient['nom']} sera définitivement supprimé.',
          style: GoogleFonts.poppins(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Annuler',
              style: GoogleFonts.poppins(color: VitalColors.textSecondary),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _patients.removeWhere(
                  (p) => p['dossier'] == patient['dossier'],
                );
              });
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: VitalColors.danger,
              minimumSize: const Size(0, 40),
            ),
            child: Text(
              'Supprimer',
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}