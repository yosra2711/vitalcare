//  VitalCare — Gestion des Comptes Médecins
//  Administrateur — Suspension, suppression, journal


import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants.dart';

class AccountManagementScreen extends StatefulWidget {
  const AccountManagementScreen({super.key});
  @override
  State<AccountManagementScreen> createState() =>
      _AccountManagementScreenState();
}

class _AccountManagementScreenState extends State<AccountManagementScreen>
    with SingleTickerProviderStateMixin {

  late TabController _tabController;
  final _searchController = TextEditingController();
  String _searchQuery = '';

  // Liste des médecins 
  final List<Map<String, dynamic>> _medecins = [
    {
      'id': '1',
      'nom': 'Bannou', 'prenom': 'Imen',
      'role': 'Médecin Anesthésiste',
      'specialite': 'Anesthésie-Réanimation',
      'email': 'i.bannou@eps-mahdia.tn',
      'tel': '+216 73 000 001',
      'statut': 'actif',
      'dateCreation': '01/01/2024',
      'derniereConnexion': 'Aujourd\'hui 22:15',
      'nbDossiers': 47,
    },
    {
      'id': '2',
      'nom': 'Boughanmi', 'prenom': 'Karim',
      'role': 'Médecin Spécialiste',
      'specialite': 'Chirurgie générale',
      'email': 'k.boughanmi@eps-mahdia.tn',
      'tel': '+216 73 000 002',
      'statut': 'actif',
      'dateCreation': '15/02/2024',
      'derniereConnexion': 'Aujourd\'hui 14:30',
      'nbDossiers': 23,
    },
    {
      'id': '3',
      'nom': 'Mansouri', 'prenom': 'Sonia',
      'role': 'Médecin Spécialiste',
      'specialite': 'Gynécologie',
      'email': 's.mansouri@eps-mahdia.tn',
      'tel': '+216 73 000 003',
      'statut': 'suspendu',
      'dateCreation': '10/03/2024',
      'derniereConnexion': 'Hier 09:00',
      'nbDossiers': 12,
    },
    {
      'id': '4',
      'nom': 'Chaabane', 'prenom': 'Leila',
      'role': 'Médecin Spécialiste',
      'specialite': 'Chirurgie orthopédique',
      'email': 'l.chaabane@eps-mahdia.tn',
      'tel': '+216 73 000 004',
      'statut': 'actif',
      'dateCreation': '20/03/2024',
      'derniereConnexion': 'Il y a 2 jours',
      'nbDossiers': 31,
    },
    {
      'id': '5',
      'nom': 'Haddad', 'prenom': 'Mohamed',
      'role': 'Médecin Spécialiste',
      'specialite': 'Urologie',
      'email': 'm.haddad@eps-mahdia.tn',
      'tel': '+216 73 000 005',
      'statut': 'actif',
      'dateCreation': '05/04/2024',
      'derniereConnexion': 'Il y a 3 jours',
      'nbDossiers': 18,
    },
  ];

  // Journal des actions admin
  final List<Map<String, dynamic>> _journal = [
    {
      'action': 'Suspension',
      'cible': 'Sonia Mansouri',
      'raison': 'Activité suspecte signalée',
      'date': '05/04/2025 14:30',
      'admin': 'Administrateur',
      'type': 'suspension',
    },
    {
      'action': 'Activation',
      'cible': 'Karim Boughanmi',
      'raison': 'Réactivation après vérification',
      'date': '03/04/2025 10:15',
      'admin': 'Administrateur',
      'type': 'activation',
    },
    {
      'action': 'Suppression',
      'cible': 'Ancien médecin (retraité)',
      'raison': 'Départ définitif de l\'établissement',
      'date': '01/04/2025 09:00',
      'admin': 'Administrateur',
      'type': 'suppression',
    },
    {
      'action': 'Modification',
      'cible': 'Imen Bannou',
      'raison': 'Mise à jour du rôle',
      'date': '28/03/2025 16:45',
      'admin': 'Administrateur',
      'type': 'modification',
    },
  ];

  // Filtrage médecins
  List<Map<String, dynamic>> get _filteredMedecins {
    return _medecins.where((m) {
      final matchSearch = _searchQuery.isEmpty ||
          m['nom'].toLowerCase().contains(_searchQuery.toLowerCase()) ||
          m['prenom'].toLowerCase().contains(_searchQuery.toLowerCase()) ||
          m['email'].toLowerCase().contains(_searchQuery.toLowerCase()) ||
          m['specialite'].toLowerCase().contains(_searchQuery.toLowerCase());
      return matchSearch;
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VitalColors.surface,
      body: Column(
        children: [
          _buildTopBar(),
          _buildTabBar(),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildMedecinsTab(),
                _buildJournalTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  
  //  Top Bar
  
  Widget _buildTopBar() {
    final actifs    = _medecins.where((m) => m['statut'] == 'actif').length;
    final suspendus = _medecins.where((m) => m['statut'] == 'suspendu').length;

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
      child: Column(
        children: [
          Row(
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
                        fontSize: 13,
                        color: VitalColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              Text(
                'Gestion des comptes',
                style: GoogleFonts.poppins(
                  fontSize: 20, fontWeight: FontWeight.w700,
                  color: VitalColors.textPrimary,
                ),
              ),
              const Spacer(),
              // Stats rapides
              _statBadge(
                '${_medecins.length} médecins',
                VitalColors.primary,
                VitalColors.primaryLight,
              ),
              const SizedBox(width: 8),
              _statBadge(
                '$actifs actifs',
                VitalColors.success,
                const Color(0xFFE8F5E9),
              ),
              const SizedBox(width: 8),
              if (suspendus > 0)
                _statBadge(
                  '$suspendus suspendu${suspendus > 1 ? 's' : ''}',
                  VitalColors.danger,
                  const Color(0xFFFFEBEE),
                ),
            ],
          ),
          const SizedBox(height: 14),
          // Barre de recherche
          Container(
            height: 44,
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
                hintText: 'Rechercher par nom, email ou spécialité...',
                hintStyle: GoogleFonts.poppins(
                  fontSize: 13, color: VitalColors.textHint,
                ),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  size: 20, color: VitalColors.textSecondary,
                ),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 18, color: VitalColors.textSecondary,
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
        ],
      ),
    );
  }

  Widget _statBadge(String label, Color color, Color bg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(VitalRadius.full),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontSize: 12, fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  
  //  Tab Bar
  
  Widget _buildTabBar() {
    return Container(
      color: Colors.white,
      child: TabBar(
        controller: _tabController,
        labelStyle: GoogleFonts.poppins(
          fontSize: 13, fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: GoogleFonts.poppins(
          fontSize: 13, fontWeight: FontWeight.w400,
        ),
        labelColor: VitalColors.primary,
        unselectedLabelColor: VitalColors.textSecondary,
        indicatorColor: VitalColors.primary,
        indicatorWeight: 2,
        tabs: [
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.people_rounded, size: 16),
                const SizedBox(width: 6),
                Text('Médecins (${_medecins.length})'),
              ],
            ),
          ),
          Tab(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.history_rounded, size: 16),
                const SizedBox(width: 6),
                Text('Journal (${_journal.length})'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  
  //  Tab 1 — Liste des médecins
  
  Widget _buildMedecinsTab() {
    if (_filteredMedecins.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.search_off_rounded,
              size: 48, color: VitalColors.textHint,
            ),
            const SizedBox(height: 12),
            Text(
              'Aucun médecin trouvé',
              style: GoogleFonts.poppins(
                fontSize: 15, color: VitalColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: _filteredMedecins.length,
      itemBuilder: (context, index) =>
          _buildMedecinCard(_filteredMedecins[index], index),
    );
  }

  
  //  Carte médecin
  
  Widget _buildMedecinCard(Map<String, dynamic> m, int index) {
    final isActif = m['statut'] == 'actif';
    final statutColor = isActif ? VitalColors.success : VitalColors.danger;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(VitalRadius.xl),
        border: Border.all(
          color: isActif
              ? Colors.grey.shade200
              : VitalColors.danger.withOpacity(0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 14, offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Ligne principale
            Row(
              children: [

                // Avatar
                Container(
                  width: 50, height: 50,
                  decoration: BoxDecoration(
                    color: isActif
                        ? VitalColors.primaryLight
                        : const Color(0xFFFFEBEE),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '${m['prenom'][0]}${m['nom'][0]}',
                      style: GoogleFonts.poppins(
                        fontSize: 16, fontWeight: FontWeight.w700,
                        color: isActif
                            ? VitalColors.primary
                            : VitalColors.danger,
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 16),

                // Infos identité
                Expanded(
                  flex: 3,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${m['prenom']} ${m['nom']}',
                        style: GoogleFonts.poppins(
                          fontSize: 15, fontWeight: FontWeight.w700,
                          color: VitalColors.textPrimary,
                        ),
                      ),
                      Text(
                        '${m['role']} · ${m['specialite']}',
                        style: GoogleFonts.poppins(
                          fontSize: 12, color: VitalColors.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.email_outlined,
                            size: 12, color: VitalColors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            m['email'],
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: VitalColors.textSecondary,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Icon(
                            Icons.phone_outlined,
                            size: 12, color: VitalColors.textSecondary,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            m['tel'],
                            style: GoogleFonts.poppins(
                              fontSize: 11,
                              color: VitalColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Stats dossiers
                Expanded(
                  flex: 1,
                  child: Column(
                    children: [
                      Text(
                        '${m['nbDossiers']}',
                        style: GoogleFonts.poppins(
                          fontSize: 22, fontWeight: FontWeight.w700,
                          color: VitalColors.primary,
                        ),
                      ),
                      Text(
                        'dossiers',
                        style: GoogleFonts.poppins(
                          fontSize: 11, color: VitalColors.textSecondary,
                        ),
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
                        m['derniereConnexion'],
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 11, fontWeight: FontWeight.w500,
                          color: VitalColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Depuis le ${m['dateCreation']}',
                        style: GoogleFonts.poppins(
                          fontSize: 10, color: VitalColors.textHint,
                        ),
                      ),
                    ],
                  ),
                ),

                // Statut badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: statutColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(VitalRadius.full),
                    border: Border.all(
                      color: statutColor.withOpacity(0.3),
                    ),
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
                        isActif ? 'Actif' : 'Suspendu',
                        style: GoogleFonts.poppins(
                          fontSize: 11, fontWeight: FontWeight.w600,
                          color: statutColor,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 16),

                // Menu actions
                _buildActionsMenu(m, index),
              ],
            ),

            // Barre d'actions rapides (si suspendu)
            if (!isActif) ...[
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFEBEE),
                  borderRadius: BorderRadius.circular(VitalRadius.md),
                  border: Border.all(
                    color: VitalColors.danger.withOpacity(0.2),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.block_rounded,
                      size: 16, color: VitalColors.danger,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Compte suspendu — accès à VitalCare bloqué',
                      style: GoogleFonts.poppins(
                        fontSize: 12, color: VitalColors.danger,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Spacer(),
                    GestureDetector(
                      onTap: () => _activerCompte(m),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: VitalColors.success,
                          borderRadius: BorderRadius.circular(VitalRadius.md),
                        ),
                        child: Text(
                          'Réactiver',
                          style: GoogleFonts.poppins(
                            fontSize: 12, fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    )
    .animate(delay: Duration(milliseconds: 60 * index))
    .fadeIn(duration: 400.ms)
    .slideY(begin: 0.05, end: 0);
  }

  
  //  Menu contextuel actions
  
  Widget _buildActionsMenu(Map<String, dynamic> m, int index) {
    final isActif = m['statut'] == 'actif';

    return PopupMenuButton<String>(
      onSelected: (action) => _handleAction(action, m),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(VitalRadius.lg),
      ),
      elevation: 4,
      itemBuilder: (_) => [
        // Suspendre / Activer
        PopupMenuItem(
          value: isActif ? 'suspendre' : 'activer',
          child: _menuItem(
            isActif
                ? Icons.pause_circle_outline_rounded
                : Icons.play_circle_outline_rounded,
            isActif ? 'Suspendre le compte' : 'Activer le compte',
            isActif ? VitalColors.warning : VitalColors.success,
          ),
        ),
        // Réinitialiser mdp
        PopupMenuItem(
          value: 'reset_mdp',
          child: _menuItem(
            Icons.lock_reset_rounded,
            'Réinitialiser le mot de passe',
            VitalColors.primary,
          ),
        ),
        // Modifier le rôle
        PopupMenuItem(
          value: 'modifier_role',
          child: _menuItem(
            Icons.manage_accounts_rounded,
            'Modifier les informations',
            const Color(0xFF2980B9),
          ),
        ),
        const PopupMenuDivider(),
        // Supprimer
        PopupMenuItem(
          value: 'supprimer',
          child: _menuItem(
            Icons.delete_forever_rounded,
            'Supprimer définitivement',
            VitalColors.danger,
          ),
        ),
      ],
      child: Container(
        width: 38, height: 38,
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
    );
  }

  Widget _menuItem(IconData icon, String label, Color color) {
    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 10),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 13, color: VitalColors.textPrimary,
          ),
        ),
      ],
    );
  }

  
  //  Tab 2 — Journal des actions
  
  Widget _buildJournalTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: _journal.length,
      itemBuilder: (context, index) =>
          _buildJournalEntry(_journal[index], index),
    );
  }

  Widget _buildJournalEntry(Map<String, dynamic> entry, int index) {
    final typeConfig = _getJournalTypeConfig(entry['type']);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(VitalRadius.lg),
        border: Border.all(
          color: (typeConfig['color'] as Color).withOpacity(0.15),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8, offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [

            // Icône action
            Container(
              width: 42, height: 42,
              decoration: BoxDecoration(
                color: (typeConfig['color'] as Color).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                typeConfig['icon'] as IconData,
                size: 20,
                color: typeConfig['color'] as Color,
              ),
            ),

            const SizedBox(width: 14),

            // Détails action
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        entry['action'],
                        style: GoogleFonts.poppins(
                          fontSize: 14, fontWeight: FontWeight.w700,
                          color: typeConfig['color'] as Color,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '—',
                        style: GoogleFonts.poppins(
                          fontSize: 14, color: VitalColors.textHint,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        entry['cible'],
                        style: GoogleFonts.poppins(
                          fontSize: 14, fontWeight: FontWeight.w600,
                          color: VitalColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Raison : ${entry['raison']}',
                    style: GoogleFonts.poppins(
                      fontSize: 12, color: VitalColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),

            // Date + admin
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.access_time_rounded,
                      size: 12, color: VitalColors.textHint,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      entry['date'],
                      style: GoogleFonts.poppins(
                        fontSize: 11, color: VitalColors.textHint,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    const Icon(
                      Icons.admin_panel_settings_rounded,
                      size: 12, color: VitalColors.primary,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      entry['admin'],
                      style: GoogleFonts.poppins(
                        fontSize: 11, fontWeight: FontWeight.w500,
                        color: VitalColors.primary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    )
    .animate(delay: Duration(milliseconds: 60 * index))
    .fadeIn(duration: 400.ms)
    .slideX(begin: 0.05, end: 0);
  }

  Map<String, dynamic> _getJournalTypeConfig(String type) {
    switch (type) {
      case 'suspension':
        return {
          'icon': Icons.pause_circle_rounded,
          'color': VitalColors.warning,
        };
      case 'activation':
        return {
          'icon': Icons.play_circle_rounded,
          'color': VitalColors.success,
        };
      case 'suppression':
        return {
          'icon': Icons.delete_forever_rounded,
          'color': VitalColors.danger,
        };
      case 'modification':
        return {
          'icon': Icons.edit_rounded,
          'color': VitalColors.primary,
        };
      default:
        return {
          'icon': Icons.info_rounded,
          'color': VitalColors.textSecondary,
        };
    }
  }

  
  //  Gestion des actions
  
  void _handleAction(String action, Map<String, dynamic> m) {
    switch (action) {
      case 'suspendre':
        _confirmerSuspension(m);
        break;
      case 'activer':
        _activerCompte(m);
        break;
      case 'reset_mdp':
        _resetMotDePasse(m);
        break;
      case 'modifier_role':
        _modifierInfos(m);
        break;
      case 'supprimer':
        _confirmerSuppression(m);
        break;
    }
  }

  void _confirmerSuspension(Map<String, dynamic> m) {
    final raisonCtrl = TextEditingController();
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
              width: 60, height: 60,
              decoration: BoxDecoration(
                color: const Color(0xFFFFF3E0),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.pause_circle_rounded,
                size: 30, color: VitalColors.warning,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Suspendre le compte ?',
              style: GoogleFonts.poppins(
                fontSize: 16, fontWeight: FontWeight.w700,
                color: VitalColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${m['prenom']} ${m['nom']} ne pourra plus accéder à VitalCare.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 13, color: VitalColors.textSecondary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: raisonCtrl,
              style: GoogleFonts.poppins(fontSize: 13),
              decoration: InputDecoration(
                hintText: 'Raison de la suspension...',
                hintStyle: GoogleFonts.poppins(
                  fontSize: 13, color: VitalColors.textHint,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 44),
                      side: BorderSide(color: Colors.grey.shade300),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(VitalRadius.lg),
                      ),
                    ),
                    child: Text(
                      'Annuler',
                      style: GoogleFonts.poppins(
                        fontSize: 13, color: VitalColors.textSecondary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _suspendreCompte(m, raisonCtrl.text);
                    },
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 44),
                      backgroundColor: VitalColors.warning,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(VitalRadius.lg),
                      ),
                    ),
                    child: Text(
                      'Suspendre',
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

  void _confirmerSuppression(Map<String, dynamic> m) {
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
              width: 60, height: 60,
              decoration: BoxDecoration(
                color: const Color(0xFFFFEBEE),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.delete_forever_rounded,
                size: 30, color: VitalColors.danger,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Supprimer définitivement ?',
              style: GoogleFonts.poppins(
                fontSize: 16, fontWeight: FontWeight.w700,
                color: VitalColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Cette action est irréversible. Le compte de ${m['prenom']} ${m['nom']} sera supprimé définitivement. Les dossiers patients seront conservés.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 13, color: VitalColors.textSecondary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 18),
            // Confirmation par saisie
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFEBEE),
                borderRadius: BorderRadius.circular(VitalRadius.md),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.warning_rounded,
                    size: 16, color: VitalColors.danger,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Les données médicales sont conservées pour traçabilité légale.',
                      style: GoogleFonts.poppins(
                        fontSize: 11, color: VitalColors.danger,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 44),
                      side: BorderSide(color: Colors.grey.shade300),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(VitalRadius.lg),
                      ),
                    ),
                    child: Text(
                      'Annuler',
                      style: GoogleFonts.poppins(
                        fontSize: 13, color: VitalColors.textSecondary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _supprimerCompte(m);
                    },
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 44),
                      backgroundColor: VitalColors.danger,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(VitalRadius.lg),
                      ),
                    ),
                    child: Text(
                      'Supprimer',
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

  // Actions réelles─
  void _suspendreCompte(Map<String, dynamic> m, String raison) {
    setState(() {
      final i = _medecins.indexWhere((x) => x['id'] == m['id']);
      if (i != -1) _medecins[i]['statut'] = 'suspendu';
      _journal.insert(0, {
        'action': 'Suspension',
        'cible': '${m['prenom']} ${m['nom']}',
        'raison': raison.isEmpty ? 'Non précisée' : raison,
        'date': _now(),
        'admin': 'Administrateur',
        'type': 'suspension',
      });
    });
    _showSnack(
      '${m['prenom']} ${m['nom']} suspendu avec succès',
      VitalColors.warning,
      Icons.pause_circle_rounded,
    );
  }

  void _activerCompte(Map<String, dynamic> m) {
    setState(() {
      final i = _medecins.indexWhere((x) => x['id'] == m['id']);
      if (i != -1) _medecins[i]['statut'] = 'actif';
      _journal.insert(0, {
        'action': 'Activation',
        'cible': '${m['prenom']} ${m['nom']}',
        'raison': 'Réactivation du compte',
        'date': _now(),
        'admin': 'Administrateur',
        'type': 'activation',
      });
    });
    _showSnack(
      '${m['prenom']} ${m['nom']} activé avec succès',
      VitalColors.success,
      Icons.play_circle_rounded,
    );
  }

  void _supprimerCompte(Map<String, dynamic> m) {
    setState(() {
      _journal.insert(0, {
        'action': 'Suppression',
        'cible': '${m['prenom']} ${m['nom']}',
        'raison': 'Suppression définitive du compte',
        'date': _now(),
        'admin': 'Administrateur',
        'type': 'suppression',
      });
      _medecins.removeWhere((x) => x['id'] == m['id']);
    });
    _showSnack(
      '${m['prenom']} ${m['nom']} supprimé définitivement',
      VitalColors.danger,
      Icons.delete_forever_rounded,
    );
  }

  void _resetMotDePasse(Map<String, dynamic> m) {
    _showSnack(
      'Email de réinitialisation envoyé à ${m['email']}',
      VitalColors.primary,
      Icons.lock_reset_rounded,
    );
  }

  void _modifierInfos(Map<String, dynamic> m) {
    _showSnack(
      'Formulaire de modification — bientôt disponible',
      VitalColors.primary,
      Icons.edit_rounded,
    );
  }

  String _now() {
    final now = DateTime.now();
    return '${now.day.toString().padLeft(2, '0')}/'
        '${now.month.toString().padLeft(2, '0')}/'
        '${now.year} '
        '${now.hour.toString().padLeft(2, '0')}:'
        '${now.minute.toString().padLeft(2, '0')}';
  }

  void _showSnack(String message, Color color, IconData icon) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: GoogleFonts.poppins(fontSize: 13),
              ),
            ),
          ],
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