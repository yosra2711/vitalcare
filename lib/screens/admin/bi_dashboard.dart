//  VitalCare — BI Dashboard
//  KPIs + Graphiques + Alertes analytiques

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/constants.dart';

class BIDashboard extends StatefulWidget {
  const BIDashboard({super.key});
  @override
  State<BIDashboard> createState() => _BIDashboardState();
}

class _BIDashboardState extends State<BIDashboard> {

  int _selectedPeriod = 1; // 0=Semaine 1=Mois 2=Trimestre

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
          _navItem(Icons.dashboard_rounded, false),
          _navItem(Icons.people_rounded, false),
          _navItem(Icons.security_rounded, false),
          _navItem(Icons.bar_chart_rounded, true),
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
        child: Icon(icon, size: 22,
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
                'Tableau de bord analytique',
                style: GoogleFonts.poppins(
                  fontSize: 20, fontWeight: FontWeight.w700,
                  color: VitalColors.textPrimary,
                ),
              ),
              Text(
                'Performance IA · EPS Taher Sfar Mahdia',
                style: GoogleFonts.poppins(
                  fontSize: 12, color: VitalColors.textSecondary,
                ),
              ),
            ],
          ),
          const Spacer(),

          // Sélecteur période
          Container(
            decoration: BoxDecoration(
              color: VitalColors.surface,
              borderRadius: BorderRadius.circular(VitalRadius.lg),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Row(
              children: [
                _periodBtn('Semaine', 0),
                _periodBtn('Mois', 1),
                _periodBtn('Trimestre', 2),
              ],
            ),
          ),

          const SizedBox(width: 16),

          Container(
            width: 40, height: 40,
            decoration: const BoxDecoration(
              color: VitalColors.primaryLight,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.admin_panel_settings_rounded,
              color: VitalColors.primary, size: 22,
            ),
          ),
        ],
      ),
    );
  }

  Widget _periodBtn(String label, int index) {
    final isActive = _selectedPeriod == index;
    return GestureDetector(
      onTap: () => setState(() => _selectedPeriod = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? VitalColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(VitalRadius.md),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 13, fontWeight: FontWeight.w500,
            color: isActive ? Colors.white : VitalColors.textSecondary,
          ),
        ),
      ),
    );
  }

  
  // Contenu
  
  Widget _buildContent() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // KPI Row
          _buildKPIRow()
          .animate().fadeIn(duration: 500.ms).slideY(begin: 0.1, end: 0),

          const SizedBox(height: 24),

          // Alertes BI
          _buildAlerts()
          .animate(delay: 150.ms).fadeIn(duration: 400.ms),

          const SizedBox(height: 24),

          // Graphiques row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // Graphique barres — répartition risques
              Expanded(
                flex: 6,
                child: _buildRiskBarChart()
                .animate(delay: 200.ms).fadeIn(duration: 400.ms),
              ),

              const SizedBox(width: 20),

              // Donut — distribution risques
              Expanded(
                flex: 4,
                child: _buildRiskDonut()
                .animate(delay: 300.ms).fadeIn(duration: 400.ms),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Graphiques row 2
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // Performance IA
              Expanded(
                flex: 5,
                child: _buildAIPerformance()
                .animate(delay: 350.ms).fadeIn(duration: 400.ms),
              ),

              const SizedBox(width: 20),

              // Temps validation
              Expanded(
                flex: 5,
                child: _buildValidationTime()
                .animate(delay: 400.ms).fadeIn(duration: 400.ms),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Tableau activité récente
          _buildRecentActivity()
          .animate(delay: 450.ms).fadeIn(duration: 400.ms),
        ],
      ),
    );
  }

  
  // KPI Cards
  
  Widget _buildKPIRow() {
    final kpis = [
      (
        label: 'Dossiers traités',
        value: '47',
        trend: '+12%',
        up: true,
        icon: Icons.folder_shared_rounded,
        color: VitalColors.primary,
        bg: VitalColors.primaryLight,
      ),
      (
        label: 'Précision IA',
        value: '89%',
        trend: '+3%',
        up: true,
        icon: Icons.psychology_rounded,
        color: VitalColors.success,
        bg: const Color(0xFFE8F5E9),
      ),
      (
        label: 'Corrections IA',
        value: '18%',
        trend: '-5%',
        up: false,
        icon: Icons.edit_rounded,
        color: VitalColors.warning,
        bg: const Color(0xFFFFF3E0),
      ),
      (
        label: 'Temps validation',
        value: '4.2h',
        trend: '-1.3h',
        up: false,
        icon: Icons.timer_rounded,
        color: const Color(0xFF8E44AD),
        bg: const Color(0xFFF3E5F5),
      ),
    ];

    return Row(
      children: kpis.map((k) => Expanded(
        child: Padding(
          padding: EdgeInsets.only(
            right: kpis.indexOf(k) < kpis.length - 1 ? 16 : 0,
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(
                        color: k.bg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(k.icon, color: k.color, size: 20),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: (k.up
                                ? VitalColors.success
                                : VitalColors.danger)
                            .withOpacity(0.1),
                        borderRadius: BorderRadius.circular(
                          VitalRadius.full,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            k.up
                                ? Icons.trending_up_rounded
                                : Icons.trending_down_rounded,
                            size: 12,
                            color: k.up
                                ? VitalColors.success
                                : VitalColors.danger,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            k.trend,
                            style: GoogleFonts.poppins(
                              fontSize: 10, fontWeight: FontWeight.w600,
                              color: k.up
                                  ? VitalColors.success
                                  : VitalColors.danger,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  k.value,
                  style: GoogleFonts.poppins(
                    fontSize: 28, fontWeight: FontWeight.w700,
                    color: VitalColors.textPrimary,
                  ),
                ),
                Text(
                  k.label,
                  style: GoogleFonts.poppins(
                    fontSize: 12, color: VitalColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      )).toList(),
    );
  }

  
  // Alertes BI
  
  Widget _buildAlerts() {
    final alerts = [
      (
        title: 'Taux de corrections IA élevé cette semaine',
        detail: '18% des décisions IA ont été modifiées — Réentraînement recommandé',
        color: VitalColors.warning,
        icon: Icons.warning_amber_rounded,
      ),
      (
        title: '3 dossiers en attente depuis plus de 24h',
        detail: 'Priorisation des dossiers critiques recommandée',
        color: VitalColors.danger,
        icon: Icons.access_time_rounded,
      ),
    ];

    return Row(
      children: alerts.map((a) => Expanded(
        child: Padding(
          padding: EdgeInsets.only(
            right: alerts.indexOf(a) == 0 ? 12 : 0,
          ),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(VitalRadius.lg),
              border: Border.all(color: a.color.withOpacity(0.25)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 10,
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 40, height: 40,
                  decoration: BoxDecoration(
                    color: a.color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(a.icon, color: a.color, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        a.title,
                        style: GoogleFonts.poppins(
                          fontSize: 13, fontWeight: FontWeight.w600,
                          color: VitalColors.textPrimary,
                        ),
                      ),
                      Text(
                        a.detail,
                        style: GoogleFonts.poppins(
                          fontSize: 11, color: VitalColors.textSecondary,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      )).toList(),
    );
  }

  
  // Graphique barres — risques par semaine
  
  Widget _buildRiskBarChart() {
    final weeks = ['S1', 'S2', 'S3', 'S4'];
    final facile    = [8, 12, 7, 10];
    final moyen     = [5, 4, 8, 6];
    final difficile = [2, 3, 1, 4];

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
          _chartHeader(
            'Répartition des risques',
            Icons.bar_chart_rounded,
            VitalColors.primary,
          ),

          const SizedBox(height: 20),

          // Légende
          Row(
            children: [
              _legend('Facile', VitalColors.success),
              const SizedBox(width: 16),
              _legend('Modéré', VitalColors.warning),
              const SizedBox(width: 16),
              _legend('Difficile', VitalColors.danger),
            ],
          ),

          const SizedBox(height: 16),

          // Barres
          SizedBox(
            height: 160,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(4, (i) {
                final total = facile[i] + moyen[i] + difficile[i];
                final maxTotal = 20.0;

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          '$total',
                          style: GoogleFonts.poppins(
                            fontSize: 11, fontWeight: FontWeight.w600,
                            color: VitalColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        // Barre empilée
                        Flexible(
                        child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                            _barSegment(
                                difficile[i] / maxTotal * 100,
                                VitalColors.danger,
                                isTop: true,
                            ),
                            _barSegment(
                                moyen[i] / maxTotal * 100,
                                VitalColors.warning,
                            ),
                            _barSegment(
                                facile[i] / maxTotal * 100,
                                VitalColors.success,
                                isBottom: true,
                            ),
                            ],
                        ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          weeks[i],
                          style: GoogleFonts.poppins(
                            fontSize: 12, color: VitalColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _barSegment(
    double height,
    Color color, {
    bool isTop = false,
    bool isBottom = false,
  }) {
    return AnimatedBuilder(
      animation: const AlwaysStoppedAnimation(1.0),
      builder: (_, __) => Container(
        height: height,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.only(
            topLeft: isTop
                ? const Radius.circular(6)
                : Radius.zero,
            topRight: isTop
                ? const Radius.circular(6)
                : Radius.zero,
            bottomLeft: isBottom
                ? const Radius.circular(6)
                : Radius.zero,
            bottomRight: isBottom
                ? const Radius.circular(6)
                : Radius.zero,
          ),
        ),
      ),
    );
  }

  
  // Donut chart — distribution risques
  
  Widget _buildRiskDonut() {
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
          _chartHeader(
            'Distribution globale',
            Icons.pie_chart_rounded,
            const Color(0xFF8E44AD),
          ),

          const SizedBox(height: 20),

          // Donut custom avec CustomPaint
          Center(
            child: SizedBox(
              width: 160,
              height: 160,
              child: CustomPaint(
                painter: _DonutPainter(),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '47',
                        style: GoogleFonts.poppins(
                          fontSize: 24, fontWeight: FontWeight.w700,
                          color: VitalColors.textPrimary,
                        ),
                      ),
                      Text(
                        'total',
                        style: GoogleFonts.poppins(
                          fontSize: 11, color: VitalColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
            .animate()
            .rotate(
              begin: -0.25,
              end: 0,
              duration: 1000.ms,
              curve: Curves.easeOutCubic,
            ),
          ),

          const SizedBox(height: 16),

          // Légendes avec valeurs
          _donutLegendRow('Facile', '37', VitalColors.success),
          const SizedBox(height: 8),
          _donutLegendRow('Modéré', '23', VitalColors.warning),
          const SizedBox(height: 8),
          _donutLegendRow('Difficile', '10', VitalColors.danger),
        ],
      ),
    );
  }

  Widget _donutLegendRow(String label, String value, Color color) {
    final total = 47;
    final val = int.parse(value);
    final pct = (val / total * 100).round();

    return Row(
      children: [
        Container(
          width: 10, height: 10,
          decoration: BoxDecoration(
            color: color, shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12, color: VitalColors.textSecondary,
            ),
          ),
        ),
        Text(
          '$value ($pct%)',
          style: GoogleFonts.poppins(
            fontSize: 12, fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
      ],
    );
  }

  
  // Performance IA
  
  Widget _buildAIPerformance() {
    final metrics = [
      ('Mallampati', 0.92, VitalColors.primary),
      ('Extension cervicale', 0.87, const Color(0xFF2980B9)),
      ('État dentaire', 0.94, VitalColors.success),
      ('Décision globale', 0.89, const Color(0xFF8E44AD)),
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
          _chartHeader(
            'Précision des modèles IA',
            Icons.psychology_rounded,
            VitalColors.success,
          ),

          const SizedBox(height: 20),

          ...metrics.map((m) => Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      m.$1,
                      style: GoogleFonts.poppins(
                        fontSize: 12, color: VitalColors.textPrimary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      '${(m.$2 * 100).round()}%',
                      style: GoogleFonts.poppins(
                        fontSize: 12, fontWeight: FontWeight.w700,
                        color: m.$3,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(VitalRadius.full),
                  child: LinearProgressIndicator(
                    value: m.$2,
                    backgroundColor: Colors.grey.shade100,
                    valueColor: AlwaysStoppedAnimation<Color>(m.$3),
                    minHeight: 8,
                  ),
                ),
              ],
            ),
          )
          .animate(delay: 100.ms * metrics.indexOf(m))
          .fadeIn(duration: 400.ms)),
        ],
      ),
    );
  }

  
  // Temps de validation
  
  Widget _buildValidationTime() {
    final days = ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim'];
    final times = [3.5, 5.2, 2.8, 6.1, 4.3, 1.5, 3.2];
    final maxTime = 8.0;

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
          _chartHeader(
            'Temps moyen de validation (heures)',
            Icons.timer_rounded,
            const Color(0xFF8E44AD),
          ),

          const SizedBox(height: 20),

          SizedBox(
            height: 160,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(7, (i) {
                final h = times[i] / maxTime * 130;
                final isHigh = times[i] > 5;

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          '${times[i]}h',
                          style: GoogleFonts.poppins(
                            fontSize: 9,
                            color: isHigh
                                ? VitalColors.danger
                                : VitalColors.textSecondary,
                            fontWeight: isHigh
                                ? FontWeight.w700
                                : FontWeight.w400,
                          ),
                        ),
                        const SizedBox(height: 3),
                        AnimatedContainer(
                          duration: Duration(
                            milliseconds: 600 + i * 100,
                          ),
                          height: h,
                          decoration: BoxDecoration(
                            color: isHigh
                                ? VitalColors.danger.withOpacity(0.8)
                                : const Color(0xFF8E44AD).withOpacity(0.7),
                            borderRadius: const BorderRadius.only(
                              topLeft: Radius.circular(6),
                              topRight: Radius.circular(6),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          days[i],
                          style: GoogleFonts.poppins(
                            fontSize: 10, color: VitalColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              _legend('Normal (< 5h)', const Color(0xFF8E44AD)),
              const SizedBox(width: 16),
              _legend('Délai élevé (> 5h)', VitalColors.danger),
            ],
          ),
        ],
      ),
    );
  }

  
  // Activité récente
  
  Widget _buildRecentActivity() {
    final activities = [
      (
        action: 'Dossier validé',
        patient: 'Ahmed Ben Salah — Cholécystectomie',
        user: 'Dr. Bannou Imen',
        time: 'Il y a 12 min',
        color: VitalColors.success,
        icon: Icons.check_circle_rounded,
      ),
      (
        action: 'Consultation requise',
        patient: 'Fatma Trabelsi — Appendicectomie',
        user: 'Dr. Bannou Imen',
        time: 'Il y a 45 min',
        color: VitalColors.danger,
        icon: Icons.medical_services_rounded,
      ),
      (
        action: 'Nouveau dossier',
        patient: 'Mohamed Haddad — Prostatectomie',
        user: 'Dr. Karim Boughanmi',
        time: 'Il y a 1h 20min',
        color: VitalColors.primary,
        icon: Icons.folder_rounded,
      ),
      (
        action: 'Modèle IA corrigé',
        patient: 'Sonia Mansouri — Thyroïdectomie',
        user: 'Dr. Bannou Imen',
        time: 'Il y a 2h',
        color: VitalColors.warning,
        icon: Icons.edit_rounded,
      ),
      (
        action: 'Inscription approuvée',
        patient: 'Dr. Rania Hammami — Médecin Spécialiste',
        user: 'Administrateur',
        time: 'Il y a 3h',
        color: const Color(0xFF8E44AD),
        icon: Icons.person_add_rounded,
      ),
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
          _chartHeader(
            'Activité récente',
            Icons.history_rounded,
            VitalColors.primary,
          ),

          const SizedBox(height: 16),

          ...activities.asMap().entries.map((e) => Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    Container(
                      width: 36, height: 36,
                      decoration: BoxDecoration(
                        color: e.value.color.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        e.value.icon,
                        size: 18, color: e.value.color,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            e.value.action,
                            style: GoogleFonts.poppins(
                              fontSize: 13, fontWeight: FontWeight.w600,
                              color: VitalColors.textPrimary,
                            ),
                          ),
                          Text(
                            e.value.patient,
                            style: GoogleFonts.poppins(
                              fontSize: 11, color: VitalColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          e.value.user,
                          style: GoogleFonts.poppins(
                            fontSize: 11, fontWeight: FontWeight.w500,
                            color: e.value.color,
                          ),
                        ),
                        Text(
                          e.value.time,
                          style: GoogleFonts.poppins(
                            fontSize: 10, color: VitalColors.textHint,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (e.key < activities.length - 1)
                const Divider(height: 1),
            ],
          )
          .animate(delay: Duration(milliseconds: 60 * e.key))
          .fadeIn(duration: 350.ms)),
        ],
      ),
    );
  }

  
  // Widgets helpers
  
  Widget _chartHeader(String title, IconData icon, Color color) {
    return Row(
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
    );
  }

  Widget _legend(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 10, height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 11, color: VitalColors.textSecondary,
          ),
        ),
      ],
    );
  }
}


// CustomPainter — Donut Chart

class _DonutPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    const strokeWidth = 24.0;

    final segments = [
      (0.47, VitalColors.success),  // Facile 37/47 ≈ 79% → 47%
      (0.32, VitalColors.warning),  // Moyen  23/47 ≈ 49% → 32%
      (0.21, VitalColors.danger),   // Difficile 10/47 ≈ 21%
    ];

    double startAngle = -1.5708; // -90° en radians

    for (final seg in segments) {
      final paint = Paint()
        ..color = seg.$2
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.butt;

      final sweepAngle = seg.$1 * 2 * 3.14159;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius - strokeWidth / 2),
        startAngle,
        sweepAngle - 0.05,
        false,
        paint,
      );

      startAngle += sweepAngle;
    }
  }

  @override
  bool shouldRepaint(_) => false;
}