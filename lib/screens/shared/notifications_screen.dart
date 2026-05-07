//  VitalCare — Écran Notifications
//  Partagé : Médecin Spécialiste + Médecin Anesthésiste

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants.dart';

class NotificationsScreen extends StatefulWidget {
  // Le rôle détermine quelles notifications afficher
  final String role; // 'specialiste' ou 'anesthesiste'
  const NotificationsScreen({super.key, required this.role});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {

  int _selectedFilter = 0; // 0=Toutes 1=Non lues 2=Lues

  // Données de test 
  late List<Map<String, dynamic>> _notifications;

  @override
  void initState() {
    super.initState();
    _notifications = widget.role == 'specialiste'
        ? _specialisteNotifications
        : _anesthesisteNotifications;
  }

  // Notifications Médecin Spécialiste
  final List<Map<String, dynamic>> _specialisteNotifications = [
    {
      'id': '1',
      'titre': 'Dossier validé',
      'message': 'Dr. Bannou Imen a validé le dossier d\'Ahmed Ben Salah pour le bloc opératoire.',
      'type': 'valide',
      'date': 'Aujourd\'hui, 22:15',
      'lu': false,
      'dossier': '2024-0847',
      'patient': 'Ahmed Ben Salah',
    },
    {
      'id': '2',
      'titre': 'Consultation requise',
      'message': 'Dr. Bannou Imen a demandé une consultation préanesthésique pour Fatma Trabelsi.',
      'type': 'consultation',
      'date': 'Aujourd\'hui, 20:30',
      'lu': false,
      'dossier': '2024-0851',
      'patient': 'Fatma Trabelsi',
    },
    {
      'id': '3',
      'titre': 'Rapport modifié',
      'message': 'Le rapport IA de Karim Boughanmi a été modifié par l\'anesthésiste avant validation.',
      'type': 'modifie',
      'date': 'Hier, 14:20',
      'lu': true,
      'dossier': '2024-0855',
      'patient': 'Karim Boughanmi',
    },
    {
      'id': '4',
      'titre': 'Dossier validé',
      'message': 'Dr. Bannou Imen a validé le dossier de Mohamed Haddad pour le bloc opératoire.',
      'type': 'valide',
      'date': 'Hier, 11:05',
      'lu': true,
      'dossier': '2024-0863',
      'patient': 'Mohamed Haddad',
    },
    {
      'id': '5',
      'titre': 'Photos insuffisantes',
      'message': 'La photo Mallampati de Leila Chaabane est floue. Veuillez recapturer.',
      'type': 'erreur',
      'date': '30/03/2025, 09:00',
      'lu': true,
      'dossier': '2024-0867',
      'patient': 'Leila Chaabane',
    },
  ];

  // Notifications Médecin Anesthésiste
  final List<Map<String, dynamic>> _anesthesisteNotifications = [
    {
      'id': '1',
      'titre': 'Nouveau dossier à évaluer',
      'message': 'Dr. Karim Boughanmi a soumis le dossier d\'Ahmed Ben Salah pour analyse anesthésique.',
      'type': 'nouveau',
      'date': 'Aujourd\'hui, 21:45',
      'lu': false,
      'dossier': '2024-0847',
      'patient': 'Ahmed Ben Salah',
    },
    {
      'id': '2',
      'titre': 'Nouveau dossier urgent',
      'message': 'Dr. Sonia Mansouri a soumis le dossier de Fatma Trabelsi — Risque élevé détecté par l\'IA.',
      'type': 'urgent',
      'date': 'Aujourd\'hui, 19:10',
      'lu': false,
      'dossier': '2024-0851',
      'patient': 'Fatma Trabelsi',
    },
    {
      'id': '3',
      'titre': 'Dossier modifié',
      'message': 'Dr. Leila Chaabane a modifié le dossier de Sonia Mansouri. L\'analyse IA a été relancée.',
      'type': 'modifie',
      'date': 'Hier, 16:30',
      'lu': true,
      'dossier': '2024-0860',
      'patient': 'Sonia Mansouri',
    },
    {
      'id': '4',
      'titre': 'Rappel — Dossier en attente',
      'message': 'Le dossier de Leila Chaabane attend votre validation depuis plus de 24 heures.',
      'type': 'rappel',
      'date': 'Hier, 08:00',
      'lu': true,
      'dossier': '2024-0867',
      'patient': 'Leila Chaabane',
    },
  ];

  // Filtrage
  List<Map<String, dynamic>> get _filtered {
    switch (_selectedFilter) {
      case 1: return _notifications.where((n) => !n['lu']).toList();
      case 2: return _notifications.where((n) => n['lu']).toList();
      default: return _notifications;
    }
  }

  int get _unreadCount =>
      _notifications.where((n) => !n['lu']).length;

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

  
  // Top Bar
  
  Widget _buildTopBar() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // Ligne 1 : retour + titre + action
          Row(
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

              // Titre + badge non lus
              Row(
                children: [
                  Text(
                    'Notifications',
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: VitalColors.textPrimary,
                    ),
                  ),
                  if (_unreadCount > 0) ...[
                    const SizedBox(width: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: VitalColors.primary,
                        borderRadius: BorderRadius.circular(
                          VitalRadius.full,
                        ),
                      ),
                      child: Text(
                        '$_unreadCount non lue${_unreadCount > 1 ? 's' : ''}',
                        style: GoogleFonts.poppins(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ],
              ),

              const Spacer(),

              // Bouton tout marquer comme lu
              if (_unreadCount > 0)
                GestureDetector(
                  onTap: _markAllAsRead,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 8,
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
                          Icons.done_all_rounded,
                          size: 16,
                          color: VitalColors.primary,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Tout marquer comme lu',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: VitalColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),

          const SizedBox(height: 16),

          // Ligne 2 : filtres
          _buildFilters(),

          const SizedBox(height: 0),
        ],
      ),
    );
  }

  
  // Filtres
  
  Widget _buildFilters() {
    final filters = [
      ('Toutes', _notifications.length),
      ('Non lues', _unreadCount),
      ('Lues', _notifications.where((n) => n['lu']).length),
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
                    borderRadius: BorderRadius.circular(
                      VitalRadius.full,
                    ),
                  ),
                  child: Text(
                    '${e.value.$2}',
                    style: GoogleFonts.poppins(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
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

  
  // Contenu — liste notifications
  
  Widget _buildContent() {
    if (_filtered.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.separated(
      padding: const EdgeInsets.all(24),
      itemCount: _filtered.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, index) =>
          _buildNotificationCard(_filtered[index], index),
    );
  }

  
  // Carte notification
  
  Widget _buildNotificationCard(
    Map<String, dynamic> notif,
    int index,
  ) {
    final typeConfig = _getTypeConfig(notif['type']);
    final isUnread = !notif['lu'];

    return GestureDetector(
      onTap: () => _markAsRead(notif),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(VitalRadius.xl),
          border: Border(
            left: BorderSide(
              color: isUnread
                  ? typeConfig['color'] as Color
                  : Colors.transparent,
              width: 4,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(
                isUnread ? 0.06 : 0.03,
              ),
              blurRadius: isUnread ? 16 : 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // Icône type
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: (typeConfig['color'] as Color).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  typeConfig['icon'] as IconData,
                  size: 22,
                  color: typeConfig['color'] as Color,
                ),
              ),

              const SizedBox(width: 14),

              // Contenu
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    // Ligne 1 : titre + badge non lu
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notif['titre'],
                            style: GoogleFonts.poppins(
                              fontSize: 14,
                              fontWeight: isUnread
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                              color: VitalColors.textPrimary,
                            ),
                          ),
                        ),
                        if (isUnread)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: typeConfig['color'] as Color,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),

                    const SizedBox(height: 5),

                    // Message
                    Text(
                      notif['message'],
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        color: isUnread
                            ? VitalColors.textPrimary
                            : VitalColors.textSecondary,
                        height: 1.5,
                      ),
                    ),

                    const SizedBox(height: 10),

                    // Ligne bas : dossier + date + statut
                    Row(
                      children: [

                        // Badge dossier
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: VitalColors.primaryLight,
                            borderRadius: BorderRadius.circular(
                              VitalRadius.full,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.folder_outlined,
                                size: 11,
                                color: VitalColors.primary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                'N° ${notif['dossier']}',
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w500,
                                  color: VitalColors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(width: 8),

                        // Badge patient
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(
                              VitalRadius.full,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.person_outline_rounded,
                                size: 11,
                                color: VitalColors.textSecondary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                notif['patient'],
                                style: GoogleFonts.poppins(
                                  fontSize: 10,
                                  color: VitalColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const Spacer(),

                        // Date
                        Row(
                          children: [
                            const Icon(
                              Icons.access_time_rounded,
                              size: 12,
                              color: VitalColors.textHint,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              notif['date'],
                              style: GoogleFonts.poppins(
                                fontSize: 11,
                                color: VitalColors.textHint,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(width: 12),

                        // Statut lu/non lu
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: isUnread
                                ? (typeConfig['color'] as Color)
                                    .withOpacity(0.1)
                                : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(
                              VitalRadius.full,
                            ),
                          ),
                          child: Text(
                            isUnread ? 'Non lue' : 'Lue',
                            style: GoogleFonts.poppins(
                              fontSize: 10,
                              fontWeight: FontWeight.w500,
                              color: isUnread
                                  ? typeConfig['color'] as Color
                                  : VitalColors.textHint,
                            ),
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
      )
      .animate(delay: Duration(milliseconds: 60 * index))
      .fadeIn(duration: 400.ms)
      .slideY(begin: 0.05, end: 0),
    );
  }

  
  // État vide
  
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 80, height: 80,
            decoration: BoxDecoration(
              color: VitalColors.primaryLight,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.notifications_off_outlined,
              size: 40,
              color: VitalColors.primary,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Aucune notification',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: VitalColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _selectedFilter == 1
                ? 'Toutes vos notifications sont lues'
                : 'Vous n\'avez aucune notification pour le moment',
            style: GoogleFonts.poppins(
              fontSize: 13,
              color: VitalColors.textSecondary,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms);
  }

  
  // Config visuelle par type
  
  Map<String, dynamic> _getTypeConfig(String type) {
    switch (type) {
      case 'valide':
        return {
          'icon': Icons.check_circle_rounded,
          'color': VitalColors.success,
        };
      case 'consultation':
        return {
          'icon': Icons.medical_services_rounded,
          'color': VitalColors.danger,
        };
      case 'nouveau':
        return {
          'icon': Icons.fiber_new_rounded,
          'color': VitalColors.primary,
        };
      case 'urgent':
        return {
          'icon': Icons.warning_rounded,
          'color': VitalColors.danger,
        };
      case 'modifie':
        return {
          'icon': Icons.edit_rounded,
          'color': VitalColors.warning,
        };
      case 'rappel':
        return {
          'icon': Icons.alarm_rounded,
          'color': const Color(0xFF8E44AD),
        };
      case 'erreur':
        return {
          'icon': Icons.error_outline_rounded,
          'color': VitalColors.danger,
        };
      default:
        return {
          'icon': Icons.notifications_rounded,
          'color': VitalColors.primary,
        };
    }
  }

  
  // Actions
  
  void _markAsRead(Map<String, dynamic> notif) {
    if (!notif['lu']) {
      setState(() {
        final index = _notifications.indexWhere(
          (n) => n['id'] == notif['id'],
        );
        if (index != -1) {
          _notifications[index]['lu'] = true;
        }
      });
    }
  }

  void _markAllAsRead() {
    setState(() {
      for (final n in _notifications) {
        n['lu'] = true;
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Toutes les notifications sont marquées comme lues',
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