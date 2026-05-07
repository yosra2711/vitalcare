//  VitalCare — Dashboard Médecin Anesthésiste
//  Liste patients + codes couleur + rapport IA

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants.dart';
import 'ai_report_screen.dart'; // On créera après
import '../../widgets/profile_update_sheet.dart';

class AnesthetistDashboard extends StatefulWidget {
  const AnesthetistDashboard({super.key});
  @override
  State<AnesthetistDashboard> createState() => _AnesthetistDashboardState();
}

class _AnesthetistDashboardState extends State<AnesthetistDashboard> {

  final _searchController = TextEditingController();
  String _searchQuery     = '';
  int _selectedFilter     = 0;

  // Données de test
  final List<Map<String, dynamic>> _dossiers = [
    {
      'nom': 'Ben Salah', 'prenom': 'Ahmed',
      'dossier': '2024-0847', 'diagnostic': 'Cholécystectomie',
      'risque': 'facile', 'statut': 'nouveau',
      'date': '28/03/2025', 'specialiste': 'Dr. Karim Boughanmi',
      'mallampati': 'II', 'asa': 'I',
    },
    {
      'nom': 'Trabelsi', 'prenom': 'Fatma',
      'dossier': '2024-0851', 'diagnostic': 'Appendicectomie',
      'risque': 'difficile', 'statut': 'nouveau',
      'date': '29/03/2025', 'specialiste': 'Dr. Sonia Mansouri',
      'mallampati': 'III', 'asa': 'III',
    },
    {
      'nom': 'Boughanmi', 'prenom': 'Karim',
      'dossier': '2024-0855', 'diagnostic': 'Hernie inguinale',
      'risque': 'moyen', 'statut': 'valide',
      'date': '30/03/2025', 'specialiste': 'Dr. Leila Chaabane',
      'mallampati': 'II', 'asa': 'II',
    },
    {
      'nom': 'Mansouri', 'prenom': 'Sonia',
      'dossier': '2024-0860', 'diagnostic': 'Thyroïdectomie',
      'risque': 'moyen', 'statut': 'consultation',
      'date': '30/03/2025', 'specialiste': 'Dr. Ahmed Haddad',
      'mallampati': 'III', 'asa': 'II',
    },
    {
      'nom': 'Haddad', 'prenom': 'Mohamed',
      'dossier': '2024-0863', 'diagnostic': 'Prostatectomie',
      'risque': 'facile', 'statut': 'valide',
      'date': '31/03/2025', 'specialiste': 'Dr. Karim Boughanmi',
      'mallampati': 'I', 'asa': 'I',
    },
    {
      'nom': 'Chaabane', 'prenom': 'Leila',
      'dossier': '2024-0867', 'diagnostic': 'Mastectomie',
      'risque': 'difficile', 'statut': 'consultation',
      'date': '31/03/2025', 'specialiste': 'Dr. Sonia Mansouri',
      'mallampati': 'IV', 'asa': 'III',
    },
  ];

  List<Map<String, dynamic>> get _filtered {
    return _dossiers.where((d) {
      final matchSearch = _searchQuery.isEmpty ||
          d['nom'].toLowerCase().contains(_searchQuery.toLowerCase()) ||
          d['prenom'].toLowerCase().contains(_searchQuery.toLowerCase()) ||
          d['dossier'].contains(_searchQuery);
      final matchFilter = _selectedFilter == 0 ||
          (_selectedFilter == 1 && d['statut'] == 'nouveau') ||
          (_selectedFilter == 2 && d['statut'] == 'valide') ||
          (_selectedFilter == 3 && d['statut'] == 'consultation');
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
          _buildSidebar(),
          Expanded(
            child: Column(
              children: [
                _buildTopBar(),
                Expanded(child: _buildContent()),
              ],
            ),
          ),
        ],
      ),
    );
  }

  //  Sidebar
  
  Widget _buildSidebar() {
    return Container(
      width: 72,
      color: Colors.white,
      child: Column(
        children: [
          const SizedBox(height: 24),
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(
              color: VitalColors.primary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.monitor_heart_rounded,
              color: Colors.white, size: 24,
            ),
          ),
          const SizedBox(height: 32),
          const Divider(indent: 12, endIndent: 12),
          const SizedBox(height: 16),
          _navItem(Icons.dashboard_rounded, true),
          _navItem(Icons.folder_shared_rounded, false),
          _navItem(Icons.notifications_outlined, false),
          const Spacer(),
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
        width: 44, height: 44,
        decoration: BoxDecoration(
          color: active ? VitalColors.primaryLight : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(
          icon, size: 22,
          color: active ? VitalColors.primary : VitalColors.textSecondary,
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
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Dossiers à évaluer',
                style: GoogleFonts.poppins(
                  fontSize: 20, fontWeight: FontWeight.w700,
                  color: VitalColors.textPrimary,
                ),
              ),
              Text(
                'Dr. Bannou Imen · Anesthésiste — EPS Mahdia',
                style: GoogleFonts.poppins(
                  fontSize: 12, color: VitalColors.textSecondary,
                ),
              ),
            ],
          ),
          const Spacer(),

          // Barre recherche
          Container(
            width: 280, height: 42,
            decoration: BoxDecoration(
              color: VitalColors.surface,
              borderRadius: BorderRadius.circular(VitalRadius.lg),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _searchQuery = v),
              style: GoogleFonts.poppins(
                fontSize: 13, color: VitalColors.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: 'Rechercher par nom ou dossier...',
                hintStyle: GoogleFonts.poppins(
                  fontSize: 13, color: VitalColors.textHint,
                ),
                prefixIcon: const Icon(
                  Icons.search_rounded, size: 20,
                  color: VitalColors.textSecondary,
                ),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(
                          Icons.close_rounded, size: 18,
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

          // Notification badge
          Stack(
            children: [
              IconButton(
                onPressed: () {},
                icon: const Icon(
                  Icons.notifications_outlined,
                  color: VitalColors.textPrimary, size: 24,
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
                'nom':    'Bannou',
                'prenom': 'Imen',
                'email':  'i.bannou@eps-mahdia.tn',
                'tel':    '+216 73 000 001',
                'role':   'Médecin Anesthésiste',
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
  
  Widget _buildContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // Stats
          _buildStatsRow()
          .animate().fadeIn(duration: 500.ms).slideY(begin: 0.1, end: 0),

          const SizedBox(height: 24),

          // Filtres
          _buildFilters()
          .animate(delay: 200.ms).fadeIn(duration: 400.ms),

          const SizedBox(height: 20),

          // Titre + compte
          Row(
            children: [
              Text(
                'Liste des dossiers',
                style: GoogleFonts.poppins(
                  fontSize: 16, fontWeight: FontWeight.w600,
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
                    fontSize: 12, fontWeight: FontWeight.w600,
                    color: VitalColors.primary,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Liste
          ..._filtered.asMap().entries.map((e) =>
            _buildDossierCard(e.value, e.key)
          ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  
  // Stats
  
  Widget _buildStatsRow() {
    final stats = [
      (
        label: 'À évaluer',
        value: '${_dossiers.where((d) => d['statut'] == 'nouveau').length}',
        icon: Icons.pending_actions_rounded,
        color: VitalColors.primary,
        bg: VitalColors.primaryLight,
      ),
      (
        label: 'Validés',
        value: '${_dossiers.where((d) => d['statut'] == 'valide').length}',
        icon: Icons.check_circle_rounded,
        color: VitalColors.success,
        bg: const Color(0xFFE8F5E9),
      ),
      (
        label: 'Consultation',
        value: '${_dossiers.where((d) => d['statut'] == 'consultation').length}',
        icon: Icons.medical_services_rounded,
        color: VitalColors.danger,
        bg: const Color(0xFFFFEBEE),
      ),
      (
        label: 'Total',
        value: '${_dossiers.length}',
        icon: Icons.folder_shared_rounded,
        color: VitalColors.warning,
        bg: const Color(0xFFFFF3E0),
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
                  blurRadius: 16, offset: const Offset(0, 4),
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
                        fontSize: 24, fontWeight: FontWeight.w700,
                        color: VitalColors.textPrimary,
                      ),
                    ),
                    Text(
                      s.label,
                      style: GoogleFonts.poppins(
                        fontSize: 12, color: VitalColors.textSecondary,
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
    final filters = ['Tous', 'Nouveaux', 'Validés', 'Consultation'];
    final colors = [
      VitalColors.primary,
      VitalColors.primary,
      VitalColors.success,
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
                  color: isActive ? colors[e.key] : Colors.grey.shade200,
                ),
                boxShadow: isActive
                    ? [BoxShadow(
                        color: colors[e.key].withOpacity(0.3),
                        blurRadius: 12, offset: const Offset(0, 4),
                      )]
                    : [],
              ),
              child: Text(
                e.value,
                style: GoogleFonts.poppins(
                  fontSize: 13, fontWeight: FontWeight.w500,
                  color: isActive ? Colors.white : VitalColors.textSecondary,
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  
  // Carte dossier (liste horizontale)
  
  Widget _buildDossierCard(Map<String, dynamic> d, int index) {
    final risqueColor = d['risque'] == 'facile'
        ? VitalColors.success
        : d['risque'] == 'moyen'
            ? VitalColors.warning
            : VitalColors.danger;

    final risqueLabel = d['risque'] == 'facile'
        ? 'Facile'
        : d['risque'] == 'moyen' ? 'Modéré' : 'Difficile';

    final statutColor = d['statut'] == 'valide'
        ? VitalColors.success
        : d['statut'] == 'consultation'
            ? VitalColors.danger
            : VitalColors.primary;

    final statutLabel = d['statut'] == 'valide'
        ? 'Validé'
        : d['statut'] == 'consultation'
            ? 'Consultation'
            : 'Nouveau';

    final isNew = d['statut'] == 'nouveau';

    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => AIReportScreen(dossier: d),
        ),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(VitalRadius.xl),
          border: Border(
            left: BorderSide(color: risqueColor, width: 4),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 16, offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [

              // Avatar
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(
                  color: risqueColor.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '${d['prenom'][0]}${d['nom'][0]}',
                    style: GoogleFonts.poppins(
                      fontSize: 15, fontWeight: FontWeight.w700,
                      color: risqueColor,
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 16),

              // Infos patient
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          '${d['prenom']} ${d['nom']}',
                          style: GoogleFonts.poppins(
                            fontSize: 15, fontWeight: FontWeight.w600,
                            color: VitalColors.textPrimary,
                          ),
                        ),
                        if (isNew) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: VitalColors.primary,
                              borderRadius: BorderRadius.circular(
                                VitalRadius.full,
                              ),
                            ),
                            child: Text(
                              'NOUVEAU',
                              style: GoogleFonts.poppins(
                                fontSize: 9, fontWeight: FontWeight.w700,
                                color: Colors.white, letterSpacing: 0.5,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'N° ${d['dossier']} · ${d['diagnostic']}',
                      style: GoogleFonts.poppins(
                        fontSize: 12, color: VitalColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Spécialiste : ${d['specialiste']}',
                      style: GoogleFonts.poppins(
                        fontSize: 11, color: VitalColors.textHint,
                      ),
                    ),
                  ],
                ),
              ),

              // Scores IA
              Expanded(
                flex: 2,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _scoreChip(
                      'Mallampati',
                      d['mallampati'],
                      VitalColors.primary,
                    ),
                    const SizedBox(width: 8),
                    _scoreChip('ASA', d['asa'], VitalColors.warning),
                  ],
                ),
              ),

              // Badge risque
              Expanded(
                flex: 1,
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: risqueColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(VitalRadius.full),
                      border: Border.all(
                        color: risqueColor.withOpacity(0.3),
                      ),
                    ),
                    child: Text(
                      risqueLabel,
                      style: GoogleFonts.poppins(
                        fontSize: 12, fontWeight: FontWeight.w600,
                        color: risqueColor,
                      ),
                    ),
                  ),
                ),
              ),

              // Statut + date
              Expanded(
                flex: 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4,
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
                          const SizedBox(width: 5),
                          Text(
                            statutLabel,
                            style: GoogleFonts.poppins(
                              fontSize: 10, fontWeight: FontWeight.w500,
                              color: statutColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      d['date'],
                      style: GoogleFonts.poppins(
                        fontSize: 10, color: VitalColors.textHint,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 12),

              // Bouton consulter
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 10,
                ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [VitalColors.primary, VitalColors.primaryDark],
                  ),
                  borderRadius: BorderRadius.circular(VitalRadius.md),
                  boxShadow: [
                    BoxShadow(
                      color: VitalColors.primary.withOpacity(0.3),
                      blurRadius: 10, offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.visibility_rounded,
                      color: Colors.white, size: 16,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Consulter',
                      style: GoogleFonts.poppins(
                        fontSize: 12, fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      )
      .animate(delay: Duration(milliseconds: 80 * index))
      .fadeIn(duration: 400.ms)
      .slideX(begin: 0.05, end: 0),
    );
  }

  Widget _scoreChip(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(VitalRadius.md),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 9, color: VitalColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 14, fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}