//  VitalCare — Dashboard Administrateur

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants.dart';
import '../../widgets/profile_update_sheet.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});
  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {

  int _selectedTab = 0; // 0=Médecins actifs  1=En attente

  // Médecins actifs 
  final List<Map<String, dynamic>> _medecins = [
    {
      'nom': 'Bannou', 'prenom': 'Imen',
      'role': 'Médecin Anesthésiste',
      'email': 'i.bannou@eps-mahdia.tn',
      'tel': '+216 73 000 001',
      'statut': 'actif',
      'lastLogin': 'Aujourd\'hui 22:15',
    },
    {
      'nom': 'Boughanmi', 'prenom': 'Karim',
      'role': 'Médecin Spécialiste',
      'email': 'k.boughanmi@eps-mahdia.tn',
      'tel': '+216 73 000 002',
      'statut': 'actif',
      'lastLogin': 'Aujourd\'hui 14:30',
    },
    {
      'nom': 'Mansouri', 'prenom': 'Sonia',
      'role': 'Médecin Spécialiste',
      'email': 's.mansouri@eps-mahdia.tn',
      'tel': '+216 73 000 003',
      'statut': 'suspendu',
      'lastLogin': 'Hier 09:00',
    },
    {
      'nom': 'Chaabane', 'prenom': 'Leila',
      'role': 'Médecin Spécialiste',
      'email': 'l.chaabane@eps-mahdia.tn',
      'tel': '+216 73 000 004',
      'statut': 'actif',
      'lastLogin': 'Il y a 2 jours',
    },
  ];

  // Demandes en attente 
  final List<Map<String, dynamic>> _demandes = [
    {
      'nom': 'Hammami', 'prenom': 'Rania',
      'role': 'Médecin Spécialiste',
      'email': 'r.hammami@eps-mahdia.tn',
      'tel': '+216 73 000 010',
      'numero': 'ORD-2024-1547',
      'date': '01/04/2025',
    },
    {
      'nom': 'Nasri', 'prenom': 'Bilel',
      'role': 'Médecin Anesthésiste',
      'email': 'b.nasri@eps-mahdia.tn',
      'tel': '+216 73 000 011',
      'numero': 'ORD-2024-1589',
      'date': '02/04/2025',
    },
  ];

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

  
  // Sidebar
  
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
          _navItem(Icons.people_rounded, false),
          _navItem(Icons.security_rounded, false),
          _navItem(Icons.bar_chart_rounded, false),
          const Spacer(),
          _navItem(Icons.settings_rounded, false),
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
                'Administration',
                style: GoogleFonts.poppins(
                  fontSize: 20, fontWeight: FontWeight.w700,
                  color: VitalColors.textPrimary,
                ),
              ),
              Text(
                'Gestion des accès — EPS Taher Sfar Mahdia',
                style: GoogleFonts.poppins(
                  fontSize: 12, color: VitalColors.textSecondary,
                ),
              ),
            ],
          ),
          const Spacer(),

          // Badge demandes en attente
          if (_demandes.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14, vertical: 8,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3E0),
                borderRadius: BorderRadius.circular(VitalRadius.full),
                border: Border.all(
                  color: VitalColors.warning.withOpacity(0.4),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.pending_actions_rounded,
                    size: 16, color: VitalColors.warning,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${_demandes.length} demande${_demandes.length > 1 ? 's' : ''} en attente',
                    style: GoogleFonts.poppins(
                      fontSize: 13, fontWeight: FontWeight.w500,
                      color: VitalColors.warning,
                    ),
                  ),
                ],
              ),
            ),

          const SizedBox(width: 16),

          // ✅ Avatar cliquable — Mise à jour profil
          GestureDetector(
            onTap: () => showProfileSheet(
              context,
              {
                'nom':    'Admin',
                'prenom': 'VitalCare',
                'email':  'admin@eps-mahdia.tn',
                'tel':    '+216 73 000 000',
                'role':   'Administrateur',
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
        ]
      )    
    );
  }

  
  // Contenu
  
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

          // Sécurité — tentatives suspectes
          _buildSecurityAlert()
          .animate(delay: 200.ms).fadeIn(duration: 400.ms),

          const SizedBox(height: 24),

          // Tabs
          _buildTabs()
          .animate(delay: 300.ms).fadeIn(duration: 400.ms),

          const SizedBox(height: 16),

          // Contenu tab
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: _selectedTab == 0
                ? _buildMedecinsList()
                : _buildDemandesList(),
          ),
        ],
      ),
    );
  }

  
  // Stats
  
  Widget _buildStatsRow() {
    final actifs = _medecins.where((m) => m['statut'] == 'actif').length;
    final suspendus = _medecins.where((m) => m['statut'] == 'suspendu').length;

    final stats = [
      (
        label: 'Médecins actifs',
        value: '$actifs',
        icon: Icons.people_rounded,
        color: VitalColors.success,
        bg: const Color(0xFFE8F5E9),
      ),
      (
        label: 'En attente',
        value: '${_demandes.length}',
        icon: Icons.pending_actions_rounded,
        color: VitalColors.warning,
        bg: const Color(0xFFFFF3E0),
      ),
      (
        label: 'Suspendus',
        value: '$suspendus',
        icon: Icons.block_rounded,
        color: VitalColors.danger,
        bg: const Color(0xFFFFEBEE),
      ),
      (
        label: 'Total inscrits',
        value: '${_medecins.length}',
        icon: Icons.manage_accounts_rounded,
        color: VitalColors.primary,
        bg: VitalColors.primaryLight,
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

  
  // Alerte sécurité
  
  Widget _buildSecurityAlert() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(VitalRadius.xl),
        border: Border.all(
          color: VitalColors.danger.withOpacity(0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFFFEBEE),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.security_rounded,
              color: VitalColors.danger, size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tentatives de connexion suspectes',
                  style: GoogleFonts.poppins(
                    fontSize: 14, fontWeight: FontWeight.w600,
                    color: VitalColors.textPrimary,
                  ),
                ),
                Text(
                  '1 compte bloqué après 3 tentatives échouées aujourd\'hui',
                  style: GoogleFonts.poppins(
                    fontSize: 12, color: VitalColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: _showSecurityDetail,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14, vertical: 8,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFFFEBEE),
                borderRadius: BorderRadius.circular(VitalRadius.md),
              ),
              child: Text(
                'Voir détails',
                style: GoogleFonts.poppins(
                  fontSize: 12, fontWeight: FontWeight.w600,
                  color: VitalColors.danger,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  
  // Tabs
  
  Widget _buildTabs() {
    final tabs = [
      'Médecins actifs (${_medecins.length})',
      'Demandes en attente (${_demandes.length})',
    ];

    return Row(
      children: tabs.asMap().entries.map((e) {
        final isActive = _selectedTab == e.key;
        return GestureDetector(
          onTap: () => setState(() => _selectedTab = e.key),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            margin: const EdgeInsets.only(right: 12),
            padding: const EdgeInsets.symmetric(
              horizontal: 20, vertical: 10,
            ),
            decoration: BoxDecoration(
              color: isActive ? VitalColors.primary : Colors.white,
              borderRadius: BorderRadius.circular(VitalRadius.full),
              border: Border.all(
                color: isActive
                    ? VitalColors.primary
                    : Colors.grey.shade200,
              ),
              boxShadow: isActive
                  ? [
                      BoxShadow(
                        color: VitalColors.primary.withOpacity(0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : [],
            ),
            child: Text(
              e.value,
              style: GoogleFonts.poppins(
                fontSize: 13, fontWeight: FontWeight.w500,
                color: isActive
                    ? Colors.white
                    : VitalColors.textSecondary,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  
  // Liste médecins actifs
  
  Widget _buildMedecinsList() {
    return Column(
      key: const ValueKey('medecins'),
      children: _medecins.asMap().entries.map((e) =>
        _buildMedecinCard(e.value, e.key)
      ).toList(),
    );
  }

  Widget _buildMedecinCard(Map<String, dynamic> m, int index) {
    final isActif    = m['statut'] == 'actif';
    final statutColor = isActif ? VitalColors.success : VitalColors.danger;
    final statutLabel = isActif ? 'Actif' : 'Suspendu';

    final initials =
        '${m['prenom'][0]}${m['nom'][0]}';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(VitalRadius.xl),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12, offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [

          // Avatar
          Container(
            width: 48, height: 48,
            decoration: BoxDecoration(
              color: VitalColors.primaryLight,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                initials,
                style: GoogleFonts.poppins(
                  fontSize: 16, fontWeight: FontWeight.w700,
                  color: VitalColors.primary,
                ),
              ),
            ),
          ),

          const SizedBox(width: 16),

          // Infos
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${m['prenom']} ${m['nom']}',
                  style: GoogleFonts.poppins(
                    fontSize: 15, fontWeight: FontWeight.w600,
                    color: VitalColors.textPrimary,
                  ),
                ),
                Text(
                  m['role'],
                  style: GoogleFonts.poppins(
                    fontSize: 12, color: VitalColors.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          // Contact
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.email_outlined,
                      size: 13, color: VitalColors.textSecondary,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      m['email'],
                      style: GoogleFonts.poppins(
                        fontSize: 12, color: VitalColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    const Icon(
                      Icons.phone_outlined,
                      size: 13, color: VitalColors.textSecondary,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      m['tel'],
                      style: GoogleFonts.poppins(
                        fontSize: 12, color: VitalColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Dernière connexion
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  'Dernière connexion',
                  style: GoogleFonts.poppins(
                    fontSize: 10, color: VitalColors.textHint,
                  ),
                ),
                Text(
                  m['lastLogin'],
                  style: GoogleFonts.poppins(
                    fontSize: 12, fontWeight: FontWeight.w500,
                    color: VitalColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),

          // Statut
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
                    color: statutColor, shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  statutLabel,
                  style: GoogleFonts.poppins(
                    fontSize: 11, fontWeight: FontWeight.w500,
                    color: statutColor,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 12),

          // Actions
          PopupMenuButton<String>(
            onSelected: (value) => _handleMedecinAction(value, m, index),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(VitalRadius.lg),
            ),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: isActif ? 'suspendre' : 'activer',
                child: Row(
                  children: [
                    Icon(
                      isActif
                          ? Icons.block_rounded
                          : Icons.check_circle_outline_rounded,
                      size: 16,
                      color: isActif
                          ? VitalColors.warning
                          : VitalColors.success,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isActif ? 'Suspendre' : 'Activer',
                      style: GoogleFonts.poppins(fontSize: 13),
                    ),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'supprimer',
                child: Row(
                  children: [
                    const Icon(
                      Icons.delete_outline_rounded,
                      size: 16, color: VitalColors.danger,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Supprimer',
                      style: GoogleFonts.poppins(
                        fontSize: 13, color: VitalColors.danger,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            child: Container(
              width: 36, height: 36,
              decoration: BoxDecoration(
                color: VitalColors.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: const Icon(
                Icons.more_vert_rounded,
                size: 18, color: VitalColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    )
    .animate(delay: Duration(milliseconds: 80 * index))
    .fadeIn(duration: 400.ms)
    .slideY(begin: 0.05, end: 0);
  }

  
  // Liste demandes en attente
  
  Widget _buildDemandesList() {
    if (_demandes.isEmpty) {
      return Container(
        key: const ValueKey('demandes'),
        padding: const EdgeInsets.symmetric(vertical: 60),
        child: Center(
          child: Column(
            children: [
              Container(
                width: 70, height: 70,
                decoration: BoxDecoration(
                  color: VitalColors.primaryLight,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  size: 36, color: VitalColors.primary,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Aucune demande en attente',
                style: GoogleFonts.poppins(
                  fontSize: 16, fontWeight: FontWeight.w600,
                  color: VitalColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      key: const ValueKey('demandes'),
      children: _demandes.asMap().entries.map((e) =>
        _buildDemandeCard(e.value, e.key)
      ).toList(),
    );
  }

  Widget _buildDemandeCard(Map<String, dynamic> d, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(VitalRadius.xl),
        border: Border.all(
          color: VitalColors.warning.withOpacity(0.3),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 12, offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Avatar
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3E0),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '${d['prenom'][0]}${d['nom'][0]}',
                    style: GoogleFonts.poppins(
                      fontSize: 16, fontWeight: FontWeight.w700,
                      color: VitalColors.warning,
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 16),

              // Infos
              Expanded(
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
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF3E0),
                            borderRadius: BorderRadius.circular(
                              VitalRadius.full,
                            ),
                          ),
                          child: Text(
                            'En attente',
                            style: GoogleFonts.poppins(
                              fontSize: 10, fontWeight: FontWeight.w600,
                              color: VitalColors.warning,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      d['role'],
                      style: GoogleFonts.poppins(
                        fontSize: 12, color: VitalColors.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              Text(
                'Soumis le ${d['date']}',
                style: GoogleFonts.poppins(
                  fontSize: 11, color: VitalColors.textHint,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),
          const Divider(height: 1),
          const SizedBox(height: 14),

          // Détails
          Row(
            children: [
              _infoChip(Icons.email_outlined, d['email']),
              const SizedBox(width: 16),
              _infoChip(Icons.phone_outlined, d['tel']),
              const SizedBox(width: 16),
              _infoChip(Icons.badge_outlined, d['numero']),
              const Spacer(),

              // Bouton rejeter
              GestureDetector(
                onTap: () => _rejectDemande(d, index),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18, vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFEBEE),
                    borderRadius: BorderRadius.circular(VitalRadius.md),
                    border: Border.all(
                      color: VitalColors.danger.withOpacity(0.3),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.close_rounded,
                        size: 16, color: VitalColors.danger,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Rejeter',
                        style: GoogleFonts.poppins(
                          fontSize: 13, fontWeight: FontWeight.w600,
                          color: VitalColors.danger,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(width: 10),

              // Bouton approuver
              GestureDetector(
                onTap: () => _approveDemande(d, index),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18, vertical: 10,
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
                    children: [
                      const Icon(
                        Icons.check_rounded,
                        size: 16, color: Colors.white,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Approuver',
                        style: GoogleFonts.poppins(
                          fontSize: 13, fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    )
    .animate(delay: Duration(milliseconds: 100 * index))
    .fadeIn(duration: 400.ms)
    .slideY(begin: 0.05, end: 0);
  }

  Widget _infoChip(IconData icon, String label) {
    return Row(
      children: [
        Icon(icon, size: 14, color: VitalColors.textSecondary),
        const SizedBox(width: 5),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12, color: VitalColors.textSecondary,
          ),
        ),
      ],
    );
  }

  
  // Actions
  
  void _handleMedecinAction(
    String action,
    Map<String, dynamic> m,
    int index,
  ) {
    if (action == 'supprimer') {
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(VitalRadius.xl),
          ),
          title: Text(
            'Supprimer le compte ?',
            style: GoogleFonts.poppins(
              fontSize: 16, fontWeight: FontWeight.w600,
            ),
          ),
          content: Text(
            '${m['prenom']} ${m['nom']} n\'aura plus accès à VitalCare.',
            style: GoogleFonts.poppins(fontSize: 13),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Annuler',
                style: GoogleFonts.poppins(
                  color: VitalColors.textSecondary,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() => _medecins.removeAt(index));
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: VitalColors.danger,
                minimumSize: const Size(0, 40),
              ),
              child: Text(
                'Supprimer',
                style: GoogleFonts.poppins(
                  fontSize: 13, fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
    } else {
      setState(() {
        _medecins[index]['statut'] =
            action == 'suspendre' ? 'suspendu' : 'actif';
      });
      _showSnack(
        action == 'suspendre'
            ? '${m['prenom']} ${m['nom']} suspendu'
            : '${m['prenom']} ${m['nom']} activé',
        action == 'suspendre' ? VitalColors.warning : VitalColors.success,
      );
    }
  }

  void _approveDemande(Map<String, dynamic> d, int index) {
    setState(() {
      _medecins.add({
        'nom': d['nom'], 'prenom': d['prenom'],
        'role': d['role'], 'email': d['email'],
        'tel': d['tel'], 'statut': 'actif',
        'lastLogin': 'Jamais connecté',
      });
      _demandes.removeAt(index);
    });
    _showSnack(
      '${d['prenom']} ${d['nom']} approuvé — compte activé',
      VitalColors.success,
    );
  }

  void _rejectDemande(Map<String, dynamic> d, int index) {
    setState(() => _demandes.removeAt(index));
    _showSnack(
      'Demande de ${d['prenom']} ${d['nom']} rejetée',
      VitalColors.danger,
    );
  }

  void _showSecurityDetail() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(VitalRadius.xl),
        ),
        title: Row(
          children: [
            const Icon(
              Icons.security_rounded,
              color: VitalColors.danger, size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              'Alertes de sécurité',
              style: GoogleFonts.poppins(
                fontSize: 16, fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _securityRow(
              'Compte bloqué',
              'unknown@test.com — 3 tentatives échouées à 21:45',
              VitalColors.danger,
            ),
            const SizedBox(height: 12),
            _securityRow(
              'IP suspecte',
              '192.168.1.45 — Tentative depuis une adresse inconnue',
              VitalColors.warning,
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Fermer',
              style: GoogleFonts.poppins(
                fontSize: 13, fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _securityRow(String title, String detail, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.06),
        borderRadius: BorderRadius.circular(VitalRadius.md),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_rounded, color: color, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.poppins(
                    fontSize: 12, fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
                Text(
                  detail,
                  style: GoogleFonts.poppins(
                    fontSize: 11, color: VitalColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showSnack(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.poppins(fontSize: 13),
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}