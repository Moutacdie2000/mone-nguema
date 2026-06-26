import 'package:flutter/material.dart';
import '../app_state.dart';
import '../theme.dart';
import '../routes.dart';
import '../data/repositories/dashboard_repository.dart';
import '../widgets/app_shell.dart';
import '../widgets/crown_mark.dart';
import '../widgets/shared.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<DashboardSummary> _futur;

  @override
  void initState() {
    super.initState();
    _futur = dashboardRepository.resume();
  }

  void _recharger() => setState(() => _futur = dashboardRepository.resume());

  /// Jours de la semaine en français (index 1..7 ; DateTime.weekday : Lun=1).
  static const _joursFr = [
    '', 'LUNDI', 'MARDI', 'MERCREDI', 'JEUDI', 'VENDREDI', 'SAMEDI', 'DIMANCHE',
  ];

  /// Mois en français (index 1..12).
  static const _moisFr = [
    '', 'JANVIER', 'FÉVRIER', 'MARS', 'AVRIL', 'MAI', 'JUIN',
    'JUILLET', 'AOÛT', 'SEPTEMBRE', 'OCTOBRE', 'NOVEMBRE', 'DÉCEMBRE',
  ];

  /// Salutation selon l'heure courante (« Bonjour » le matin, sinon « Bonsoir »).
  String get _salutation => DateTime.now().hour < 18 ? 'Bonjour' : 'Bonsoir';

  /// Date du jour formatée en français (ex. « MARDI 26 MAI »).
  String get _dateDuJour {
    final n = DateTime.now();
    return '${_joursFr[n.weekday]} ${n.day} ${_moisFr[n.month]}';
  }

  /// Pastille d'indicateur selon le code backend ('green'|'blue'|'red').
  Widget _pastilleIndicateur(String indicateur) {
    switch (indicateur) {
      case 'red':
        return MonePill.red('▼ Rouge Vigilance');
      case 'blue':
        // Pas de fabrique bleue dans shared.dart : on reproduit le style
        // des autres pastilles avec les jetons bleus du thème.
        return MonePill(
          label: '◆ Bleu Stable',
          color: MoneTokens.blueLight,
          bg: MoneTokens.profitMid.withOpacity(0.15),
          border: MoneTokens.profitMid.withOpacity(0.45),
        );
      case 'green':
      default:
        return MonePill.green('▲ Vert Réussi');
    }
  }

  /// Pourcentage d'avancement production du jour (borné 0..1).
  double _progressionProduction(DashboardSummary s) {
    if (s.objectifJour <= 0) return 0;
    return (s.productionJour / s.objectifJour).clamp(0.0, 1.0);
  }

  /// Icône d'un élément d'activité selon son type.
  IconData _iconeActivite(String kind) {
    switch (kind) {
      case 'payslip':
        return Icons.payments_outlined;
      case 'stock_alert':
        return Icons.inventory_2_outlined;
      case 'whatsapp':
        return Icons.chat_outlined;
      case 'delivery':
      default:
        return Icons.local_shipping_outlined;
    }
  }

  /// Couleur d'accent d'un élément d'activité selon son type.
  Color _couleurActivite(String kind) {
    switch (kind) {
      case 'payslip':
        return MoneTokens.gold;
      case 'stock_alert':
        return MoneTokens.redSoft;
      case 'delivery':
      case 'whatsapp':
      default:
        return MoneTokens.greenSoft;
    }
  }

  /// Horodatage relatif lisible (« il y a … ») à partir d'une date ISO 8601.
  String _horodatageLisible(String iso) {
    final date = DateTime.tryParse(iso);
    if (date == null) return '';
    final ecart = DateTime.now().difference(date.toLocal());
    if (ecart.inSeconds < 60) return "à l'instant";
    if (ecart.inMinutes < 60) return 'il y a ${ecart.inMinutes} min';
    if (ecart.inHours < 24) return 'il y a ${ecart.inHours} h';
    if (ecart.inDays < 7) return 'il y a ${ecart.inDays} j';
    return 'il y a ${(ecart.inDays / 7).floor()} sem';
  }

  /// Sous-titre d'activité : préfixe l'horodatage si le backend ne l'a pas déjà.
  String _sousTitreActivite(ElementActivite e) {
    final horodatage = _horodatageLisible(e.le);
    if (e.sousTitre.isEmpty) return horodatage;
    if (e.sousTitre.toLowerCase().startsWith('il y a') ||
        e.sousTitre.toLowerCase().startsWith("à l'instant")) {
      return e.sousTitre;
    }
    return horodatage.isEmpty ? e.sousTitre : '$horodatage · ${e.sousTitre}';
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      currentRoute: AppRoutes.dashboard,
      child: SafeArea(
        top: false,
        child: FutureBuilder<DashboardSummary>(
          future: _futur,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const MoneLoading();
            }
            if (snap.hasError) {
              return MoneErrorView(
                message: messageErreurApi(snap.error),
                onRetry: _recharger,
              );
            }
            final summary = snap.data!;
            return _contenu(context, summary);
          },
        ),
      ),
    );
  }

  Widget _contenu(BuildContext context, DashboardSummary summary) {
    // Production du jour : pourcentage d'objectif atteint.
    final progression = _progressionProduction(summary);
    final hintProduction = '${(progression * 100).round()}% DE L\'OBJECTIF';

    // Stock critique : valeur + libellé éventuel.
    final aStockCritique = summary.stockCritiqueCount > 0;

    // Liste des éléments d'activité (peut être vide).
    final activites = summary.activite;

    return ListView(
      padding: const EdgeInsets.only(top: 100, bottom: 110),
      children: [
        // Page header
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              eyebrow('$_salutation, ${AppState.userName}'),
              const SizedBox(height: 6),
              Text("Vue d'ensemble",
                style: MoneFonts.serif(size: 28, weight: FontWeight.w600, color: Colors.white)),
              const SizedBox(height: 2),
              Text(_dateDuJour,
                style: MoneFonts.sans(size: 11, color: MoneTokens.steel, letterSpacing: 1)),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Hero KPI
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: MoneCard(
            goldEdge: true,
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          eyebrow(summary.derniereLabel.isEmpty
                              ? 'Solde du mois'
                              : 'Solde · ${summary.derniereLabel}'),
                          const SizedBox(height: 6),
                          Text(formatFCFASigne(summary.soldeMois),
                            style: MoneFonts.serif(size: 36, weight: FontWeight.w600, color: Colors.white)),
                          const SizedBox(height: 6),
                          Text(
                            '${formatFCFA(summary.revenuMois)} revenu · '
                            '${formatFCFA(summary.depenseMois)} dépenses',
                            style: MoneFonts.sans(size: 11, color: MoneTokens.light.withOpacity(0.7))),
                        ],
                      ),
                    ),
                    _pastilleIndicateur(summary.indicateur),
                  ],
                ),
                const SizedBox(height: 14),
                Sparkline(data: summary.revenuMensuel, color: MoneTokens.gold, height: 56),
              ],
            ),
          ),
        ),

        const SizedBox(height: 12),

        // KPI grid 2x2
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.4,
            children: [
              _MiniKpi(
                label: 'Production J',
                value: summary.productionJour.round().toString(),
                unit: 'pcs',
                progress: progression,
                hint: hintProduction,
              ),
              _MiniKpi(
                label: 'Stock Critique',
                value: summary.stockCritiqueCount.toString(),
                valueColor: aStockCritique ? MoneTokens.redSoft : Colors.white,
                sub: summary.stockCritiqueLabel,
              ),
              _MiniKpi(
                label: 'Équipe Active',
                value: summary.equipeActive.toString(),
                unit: '/${summary.equipeTotal}',
              ),
              _MiniKpi(
                label: 'Points de Vente',
                value: summary.boutiquesCount.toString(),
                sub: 'Cameroun · ${summary.boutiquesCount} villes',
              ),
            ],
          ),
        ),

        // Quick actions
        const SectionHeader('Accès rapide'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.05,
            children: [
              _QuickAction(icon: Icons.inventory_2_outlined, label: 'Stock',     onTap: () => Navigator.pushNamed(context, AppRoutes.stock)),
              _QuickAction(icon: Icons.factory_outlined,     label: 'Production',onTap: () => Navigator.pushNamed(context, AppRoutes.production)),
              _QuickAction(icon: Icons.shopping_cart_outlined,label:'Caisse',     onTap: () => Navigator.pushNamed(context, AppRoutes.caisse)),
              _QuickAction(icon: Icons.payments_outlined,    label: 'Finances',  onTap: () => Navigator.pushNamed(context, AppRoutes.finances)),
              _QuickAction(icon: Icons.calendar_month_outlined,label:'Agenda',    onTap: () => Navigator.pushNamed(context, AppRoutes.calendar)),
              _QuickAction(icon: Icons.location_on_outlined, label: 'Boutiques', onTap: () => Navigator.pushNamed(context, AppRoutes.pdv)),
            ],
          ),
        ),

        // Activity
        const SectionHeader('Activité du jour'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: MoneCard(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: activites.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    child: Text('Aucune activité récente.',
                      style: MoneFonts.sans(size: 12, color: MoneTokens.steel)),
                  )
                : Column(
                    children: [
                      for (var i = 0; i < activites.length; i++)
                        _ActivityRow(
                          icon: _iconeActivite(activites[i].kind),
                          color: _couleurActivite(activites[i].kind),
                          title: activites[i].titre,
                          sub: _sousTitreActivite(activites[i]),
                          isLast: i == activites.length - 1,
                        ),
                    ],
                  ),
          ),
        ),

        const SizedBox(height: 24),
        // Heritage strip
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: MoneCard(
            goldEdge: true,
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                const CrownMark(size: 56),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      eyebrow('Patrimoine Mone Nguema'),
                      const SizedBox(height: 6),
                      Text('« Le bonbon comme un héritage — l\'artisanat d\'Afrique mis en lumière. »',
                        style: MoneFonts.serif(size: 15, height: 1.3, color: Colors.white)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MiniKpi extends StatelessWidget {
  final String label;
  final String value;
  final String? unit;
  final String? sub;
  final double? progress;
  final String? hint;
  final Color? valueColor;
  const _MiniKpi({
    required this.label, required this.value,
    this.unit, this.sub, this.progress, this.hint, this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return MoneCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label.toUpperCase(), style: MoneFonts.label()),
          const SizedBox(height: 4),
          RichText(
            text: TextSpan(
              text: value,
              style: MoneFonts.serif(size: 24, weight: FontWeight.w600, color: valueColor ?? Colors.white),
              children: unit != null
                  ? [TextSpan(
                      text: unit,
                      style: MoneFonts.sans(size: 12, color: MoneTokens.steel))]
                  : null,
            ),
          ),
          if (progress != null) ...[
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(100),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 6,
                backgroundColor: Colors.white.withOpacity(0.07),
                valueColor: const AlwaysStoppedAnimation(MoneTokens.gold),
              ),
            ),
            const SizedBox(height: 4),
            Text(hint ?? '', style: MoneFonts.mono(size: 9, color: MoneTokens.steel, letterSpacing: 1)),
          ] else if (sub != null) ...[
            const SizedBox(height: 6),
            Text(sub!, style: MoneFonts.sans(size: 11, color: MoneTokens.light.withOpacity(0.7))),
          ],
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _QuickAction({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return MoneCard(
      onTap: onTap,
      padding: const EdgeInsets.all(12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 36, height: 36,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: MoneTokens.gold.withOpacity(0.15),
            ),
            child: Icon(icon, size: 18, color: MoneTokens.gold),
          ),
          const SizedBox(height: 6),
          Text(label, style: MoneFonts.sans(size: 11, letterSpacing: 0.5)),
        ],
      ),
    );
  }
}

class _ActivityRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String sub;
  final bool isLast;
  const _ActivityRow({required this.icon, required this.color, required this.title, required this.sub, this.isLast = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: isLast ? null : Border(bottom: BorderSide(color: Colors.white.withOpacity(0.06), style: BorderStyle.solid)),
      ),
      child: Row(
        children: [
          Container(
            width: 38, height: 38,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              color: Colors.white.withOpacity(0.05),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: MoneFonts.sans(size: 13)),
                const SizedBox(height: 2),
                Text(sub, style: MoneFonts.sans(size: 11, color: MoneTokens.steel)),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios, size: 12, color: MoneTokens.steel),
        ],
      ),
    );
  }
}
