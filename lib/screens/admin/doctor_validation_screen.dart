// ══════════════════════════════════════════════════════════
//  VitalCare — Validation / Rejet Médecins
//  Administrateur — Gestion des demandes d'inscription
// ══════════════════════════════════════════════════════════

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants.dart';

class DoctorValidationScreen extends StatefulWidget {
  const DoctorValidationScreen({super.key});
  @override
  State<DoctorValidationScreen> createState() =>
      _DoctorValidationScreenState();
}

class _DoctorValidationScreenState extends State<DoctorValidationScreen> {

  // ── Demandes en attente ──────────────────────────────────
  final List<Map<String, dynamic>> _demandes = [
    {
      'id': '1',
      'nom': 'Hammami',
      'prenom': 'Rania',
      'role': 'Médecin Spécialiste',
      'specialite': 'Chirurgie générale',
      'email': 'r.hammami@eps-mahdia.tn',
      'tel': '+216 73 000 010',
      'numero': 'ORD-2024-1547',
      'date': '01/04/2025',
      'statut': 'attente', // attente | approuve | rejete
      'justificatif': 'Carte CPS fournie',
    },
    {
      'id': '2',
      'nom': 'Nasri',
      'prenom': 'Bilel',
      'role': 'Médecin Anesthésiste',
      'specialite': 'Anesthésie-Réanimation',
      'email': 'b.nasri@eps-mahdia.tn',
      'tel': '+216 73 000 011',
      'numero': 'ORD-2024-1589',
      'date': '02/04/2025',
      'statut': 'attente',
      'justificatif': 'Badge hospitalier fourni',
    },
    {
      'id': '3',
      'nom': 'Ferchichi',
      'prenom': 'Amira',
      'role': 'Médecin Spécialiste',
      'specialite': 'Orthopédie',
      'email': 'a.ferchichi@eps-mahdia.tn',
      'tel': '+216 73 000 012',
      'numero': 'ORD-2024-1612',
      'date': '03/04/2025',
      'statut': 'approuve',
      'justificatif': 'Ordre des médecins vérifié',
    },
    {
      'id': '4',
      'nom': 'Zouari',
      'prenom': 'Mehdi',
      'role': 'Médecin Spécialiste',
      'specialite': 'Cardiologie',
      'email': 'm.zouari@eps-mahdia.tn',
      'tel': '+216 73 000 013',
      'numero': 'ORD-2024-1630',
      'date': '04/04/2025',
      'statut': 'rejete',
      'justificatif': 'Justificatif invalide',
    },
  ];

  int _selectedFilter = 0; // 0=Tous 1=Attente 2=Approuvés 3=Rejetés

  List<Map<String, dynamic>> get _filtered {
    switch (_selectedFilter) {
      case 1: return _demandes.where((d) => d['statut'] == 'attente').toList();
      case 2: return _demandes.where((d) => d['statut'] == 'approuve').toList();
      case 3: return _demandes.where((d) => d['statut'] == 'rejete').toList();
      default: return _demandes;
    }
  }

  int get _enAttenteCount =>
      _demandes.where((d) => d['statut'] == 'attente').length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: VitalColors.surface,
      body: Column(
        children: [
          _buildTopBar(),
          Expanded(child: _buildContent()),
        ],
      ),
    );
  }

  // ══════════════════════════════════════════════════════════
  //  Top Bar
  // ══════════════════════════════════════════════════════════
  Widget _buildTopBar() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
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
                        fontSize: 13, color: VitalColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 20),
              Text(
                'Demandes d\'inscription',
                style: GoogleFonts.poppins(
                  fontSize: 20, fontWeight: FontWeight.w700,
                  color: VitalColors.textPrimary,
                ),
              ),
              if (_enAttenteCount > 0) ...[
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10, vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: VitalColors.warning,
                    borderRadius: BorderRadius.circular(VitalRadius.full),
                  ),
                  child: Text(
                    '$_enAttenteCount en attente',
                    style: GoogleFonts.poppins(
                      fontSize: 11, fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
              const Spacer(),
              // Stats rapides
              _topStat(
                'Total',
                '${_demandes.length}',
                VitalColors.primary,
              ),
              const SizedBox(width: 16),
              _topStat(
                'Approuvés',
                '${_demandes.where((d) => d['statut'] == 'approuve').length}',
                VitalColors.success,
              ),
              const SizedBox(width: 16),
              _topStat(
                'Rejetés',
                '${_demandes.where((d) => d['statut'] == 'rejete').length}',
                VitalColors.danger,
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildFilters(),
        ],
      ),
    );
  }

  Widget _topStat(String label, String value, Color color) {
    return Row(
      children: [
        Container(
          width: 8, height: 8,
          decoration: BoxDecoration(
            color: color, shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          '$label : ',
          style: GoogleFonts.poppins(
            fontSize: 12, color: VitalColors.textSecondary,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.poppins(
            fontSize: 12, fontWeight: FontWeight.w700,
            color: color,
          ),
        ),
      ],
    );
  }

  // ══════════════════════════════════════════════════════════
  //  Filtres onglets
  // ══════════════════════════════════════════════════════════
  Widget _buildFilters() {
    final filters = [
      ('Toutes', _demandes.length),
      ('En attente', _enAttenteCount),
      ('Approuvées', _demandes.where((d) => d['statut'] == 'approuve').length),
      ('Rejetées', _demandes.where((d) => d['statut'] == 'rejete').length),
    ];

    return Row(
      children: filters.asMap().entries.map((e) {
        final isActive = _selectedFilter == e.key;
        return GestureDetector(
          onTap: () => setState(() => _selectedFilter = e.key),
          child: Container(
            margin: const EdgeInsets.only(right: 4),
            padding: const EdgeInsets.symmetric(
              horizontal: 16, vertical: 10,
            ),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: isActive
                      ? VitalColors.primary
                      : Colors.transparent,
                  width: 2,
                ),
              ),
            ),
            child: Row(
              children: [
                Text(
                  e.value.$1,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: isActive
                        ? FontWeight.w600
                        : FontWeight.w400,
                    color: isActive
                        ? VitalColors.primary
                        : VitalColors.textSecondary,
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7, vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: isActive
                        ? VitalColors.primaryLight
                        : Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(VitalRadius.full),
                  ),
                  child: Text(
                    '${e.value.$2}',
                    style: GoogleFonts.poppins(
                      fontSize: 10, fontWeight: FontWeight.w600,
                      color: isActive
                          ? VitalColors.primary
                          : VitalColors.textHint,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  // ══════════════════════════════════════════════════════════
  //  Contenu principal
  // ══════════════════════════════════════════════════════════
  Widget _buildContent() {
    if (_filtered.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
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
              'Aucune demande dans cette catégorie',
              style: GoogleFonts.poppins(
                fontSize: 15, fontWeight: FontWeight.w600,
                color: VitalColors.textPrimary,
              ),
            ),
          ],
        ),
      ).animate().fadeIn(duration: 400.ms);
    }

    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: _filtered.length,
      itemBuilder: (context, index) =>
          _buildDemandeCard(_filtered[index], index),
    );
  }

  // ══════════════════════════════════════════════════════════
  //  Carte demande
  // ══════════════════════════════════════════════════════════
  Widget _buildDemandeCard(Map<String, dynamic> d, int index) {
    final statut   = d['statut'] as String;
    final isAttente = statut == 'attente';
    final statutConfig = _getStatutConfig(statut);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(VitalRadius.xl),
        border: Border.all(
          color: isAttente
              ? VitalColors.warning.withOpacity(0.3)
              : (statutConfig['color'] as Color).withOpacity(0.15),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 14, offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [

          // ── En-tête de la carte ────────────────────────
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // Avatar initiales
                Container(
                  width: 52, height: 52,
                  decoration: BoxDecoration(
                    color: isAttente
                        ? const Color(0xFFFFF3E0)
                        : (statutConfig['color'] as Color).withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      '${d['prenom'][0]}${d['nom'][0]}',
                      style: GoogleFonts.poppins(
                        fontSize: 18, fontWeight: FontWeight.w700,
                        color: isAttente
                            ? VitalColors.warning
                            : statutConfig['color'] as Color,
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 16),

                // Infos principales
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            '${d['prenom']} ${d['nom']}',
                            style: GoogleFonts.poppins(
                              fontSize: 16, fontWeight: FontWeight.w700,
                              color: VitalColors.textPrimary,
                            ),
                          ),
                          const SizedBox(width: 10),
                          // Badge statut
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: (statutConfig['color'] as Color)
                                  .withOpacity(0.1),
                              borderRadius: BorderRadius.circular(
                                VitalRadius.full,
                              ),
                              border: Border.all(
                                color: (statutConfig['color'] as Color)
                                    .withOpacity(0.3),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  statutConfig['icon'] as IconData,
                                  size: 12,
                                  color: statutConfig['color'] as Color,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  statutConfig['label'] as String,
                                  style: GoogleFonts.poppins(
                                    fontSize: 11, fontWeight: FontWeight.w600,
                                    color: statutConfig['color'] as Color,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 4),

                      Text(
                        '${d['role']} · ${d['specialite']}',
                        style: GoogleFonts.poppins(
                          fontSize: 13, color: VitalColors.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),

                      const SizedBox(height: 8),

                      // Informations de contact
                      Wrap(
                        spacing: 16,
                        runSpacing: 4,
                        children: [
                          _infoItem(Icons.email_outlined, d['email']),
                          _infoItem(Icons.phone_outlined, d['tel']),
                          _infoItem(Icons.badge_outlined, d['numero']),
                          _infoItem(Icons.calendar_today_rounded, d['date']),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Justificatif ───────────────────────────────
          Container(
            margin: const EdgeInsets.fromLTRB(20, 0, 20, 16),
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
                  Icons.attach_file_rounded,
                  size: 18, color: VitalColors.primary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Justificatif professionnel',
                        style: GoogleFonts.poppins(
                          fontSize: 11, fontWeight: FontWeight.w600,
                          color: VitalColors.primaryDark,
                        ),
                      ),
                      Text(
                        d['justificatif'],
                        style: GoogleFonts.poppins(
                          fontSize: 12, color: VitalColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                // Bouton voir justificatif
                GestureDetector(
                  onTap: () => _showJustificatif(d),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: VitalColors.primary,
                      borderRadius: BorderRadius.circular(VitalRadius.md),
                    ),
                    child: Text(
                      'Voir',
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

          // ── Actions (uniquement si en attente) ─────────
          if (isAttente)
            Container(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Row(
                children: [

                  // Info délai
                  const Icon(
                    Icons.access_time_rounded,
                    size: 14, color: VitalColors.textHint,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'En attente depuis le ${d['date']}',
                    style: GoogleFonts.poppins(
                      fontSize: 11, color: VitalColors.textHint,
                    ),
                  ),

                  const Spacer(),

                  // Bouton rejeter
                  GestureDetector(
                    onTap: () => _confirmRejet(d),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 11,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(VitalRadius.lg),
                        border: Border.all(
                          color: VitalColors.danger.withOpacity(0.4),
                          width: 1.5,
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

                  const SizedBox(width: 12),

                  // Bouton approuver
                  GestureDetector(
                    onTap: () => _confirmApprobation(d),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 11,
                      ),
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
                            color: VitalColors.primary.withOpacity(0.35),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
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
            ),

          // Si déjà traité — affiche l'action effectuée
          if (!isAttente)
            Container(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Row(
                children: [
                  Icon(
                    statutConfig['icon'] as IconData,
                    size: 14,
                    color: statutConfig['color'] as Color,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    statut == 'approuve'
                        ? 'Compte activé — médecin peut se connecter'
                        : 'Demande archivée — notification envoyée',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      color: statutConfig['color'] as Color,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Spacer(),
                  // Bouton annuler décision (si approuvé)
                  if (statut == 'approuve')
                    GestureDetector(
                      onTap: () => _remettreEnAttente(d),
                      child: Text(
                        'Annuler l\'approbation',
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: VitalColors.textSecondary,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    )
    .animate(delay: Duration(milliseconds: 80 * index))
    .fadeIn(duration: 400.ms)
    .slideY(begin: 0.05, end: 0);
  }

  Widget _infoItem(IconData icon, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13, color: VitalColors.textSecondary),
        const SizedBox(width: 4),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 12, color: VitalColors.textSecondary,
          ),
        ),
      ],
    );
  }

  // ══════════════════════════════════════════════════════════
  //  Config visuelle par statut
  // ══════════════════════════════════════════════════════════
  Map<String, dynamic> _getStatutConfig(String statut) {
    switch (statut) {
      case 'attente':
        return {
          'icon': Icons.hourglass_empty_rounded,
          'color': VitalColors.warning,
          'label': 'En attente',
        };
      case 'approuve':
        return {
          'icon': Icons.check_circle_rounded,
          'color': VitalColors.success,
          'label': 'Approuvé',
        };
      case 'rejete':
        return {
          'icon': Icons.cancel_rounded,
          'color': VitalColors.danger,
          'label': 'Rejeté',
        };
      default:
        return {
          'icon': Icons.help_outline_rounded,
          'color': VitalColors.textSecondary,
          'label': 'Inconnu',
        };
    }
  }

  // ══════════════════════════════════════════════════════════
  //  Actions
  // ══════════════════════════════════════════════════════════
  void _confirmApprobation(Map<String, dynamic> d) {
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
                Icons.person_add_rounded,
                size: 32, color: VitalColors.primary,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Approuver la demande ?',
              style: GoogleFonts.poppins(
                fontSize: 17, fontWeight: FontWeight.w700,
                color: VitalColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${d['prenom']} ${d['nom']} aura accès à VitalCare en tant que ${d['role']}. Un email d\'activation lui sera envoyé.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 13, color: VitalColors.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 44),
                      side: const BorderSide(
                        color: VitalColors.primary,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(VitalRadius.lg),
                      ),
                    ),
                    child: Text(
                      'Annuler',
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
                      _approuver(d);
                    },
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 44),
                      backgroundColor: VitalColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(VitalRadius.lg),
                      ),
                    ),
                    child: Text(
                      'Approuver',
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

  void _confirmRejet(Map<String, dynamic> d) {
    final raisonController = TextEditingController();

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
                color: const Color(0xFFFFEBEE),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.person_off_rounded,
                size: 32, color: VitalColors.danger,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Rejeter la demande ?',
              style: GoogleFonts.poppins(
                fontSize: 17, fontWeight: FontWeight.w700,
                color: VitalColors.textPrimary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${d['prenom']} ${d['nom']} sera notifié du refus de sa demande.',
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 13, color: VitalColors.textSecondary,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 16),
            // Raison du rejet (optionnel)
            TextFormField(
              controller: raisonController,
              maxLines: 3,
              style: GoogleFonts.poppins(
                fontSize: 13, color: VitalColors.textPrimary,
              ),
              decoration: InputDecoration(
                hintText: 'Raison du rejet (optionnel)...',
                hintStyle: GoogleFonts.poppins(
                  fontSize: 13, color: VitalColors.textHint,
                ),
              ),
            ),
            const SizedBox(height: 20),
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
                      _rejeter(d);
                    },
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 44),
                      backgroundColor: VitalColors.danger,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(VitalRadius.lg),
                      ),
                    ),
                    child: Text(
                      'Rejeter',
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

  void _approuver(Map<String, dynamic> d) {
    setState(() {
      final index = _demandes.indexWhere((m) => m['id'] == d['id']);
      if (index != -1) _demandes[index]['statut'] = 'approuve';
    });
    _showSnack(
      'Demande de ${d['prenom']} ${d['nom']} approuvée. Email envoyé.',
      VitalColors.success,
      Icons.check_circle_rounded,
    );
  }

  void _rejeter(Map<String, dynamic> d) {
    setState(() {
      final index = _demandes.indexWhere((m) => m['id'] == d['id']);
      if (index != -1) _demandes[index]['statut'] = 'rejete';
    });
    _showSnack(
      'Demande de ${d['prenom']} ${d['nom']} rejetée.',
      VitalColors.danger,
      Icons.cancel_rounded,
    );
  }

  void _remettreEnAttente(Map<String, dynamic> d) {
    setState(() {
      final index = _demandes.indexWhere((m) => m['id'] == d['id']);
      if (index != -1) _demandes[index]['statut'] = 'attente';
    });
    _showSnack(
      'Demande remise en attente.',
      VitalColors.warning,
      Icons.hourglass_empty_rounded,
    );
  }

  void _showJustificatif(Map<String, dynamic> d) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(VitalRadius.xl),
        ),
        title: Row(
          children: [
            const Icon(
              Icons.attach_file_rounded,
              color: VitalColors.primary, size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              'Justificatif professionnel',
              style: GoogleFonts.poppins(
                fontSize: 15, fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _justifRow('Médecin', '${d['prenom']} ${d['nom']}'),
            _justifRow('Spécialité', d['specialite']),
            _justifRow('N° Ordinal', d['numero']),
            _justifRow('Type', d['justificatif']),
            const SizedBox(height: 16),
            // Zone affichage document
            Container(
              width: double.infinity,
              height: 120,
              decoration: BoxDecoration(
                color: VitalColors.primaryLight,
                borderRadius: BorderRadius.circular(VitalRadius.lg),
                border: Border.all(
                  color: VitalColors.primary.withOpacity(0.2),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.description_rounded,
                    size: 40, color: VitalColors.primary,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Document téléversé',
                    style: GoogleFonts.poppins(
                      fontSize: 13, color: VitalColors.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    'd\'inscription_${d['nom'].toLowerCase()}.pdf',
                    style: GoogleFonts.poppins(
                      fontSize: 11, color: VitalColors.textSecondary,
                    ),
                  ),
                ],
              ),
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

  Widget _justifRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Text(
            '$label : ',
            style: GoogleFonts.poppins(
              fontSize: 12, color: VitalColors.textSecondary,
            ),
          ),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 12, fontWeight: FontWeight.w600,
              color: VitalColors.textPrimary,
            ),
          ),
        ],
      ),
    );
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