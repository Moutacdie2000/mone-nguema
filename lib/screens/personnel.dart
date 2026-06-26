import 'package:flutter/material.dart';
import '../theme.dart';
import '../routes.dart';
import '../models.dart';
import '../data/repositories/employee_repository.dart';
import '../services/payroll.dart';
import '../services/permission.dart';
import '../widgets/app_shell.dart';
import '../widgets/shared.dart';

class PersonnelScreen extends StatefulWidget {
  const PersonnelScreen({super.key});

  @override
  State<PersonnelScreen> createState() => _PersonnelScreenState();
}

class _PersonnelScreenState extends State<PersonnelScreen> {
  late Future<List<Employee>> _futur;

  /// Mois courant au format 'AAAA-MM' (utilisé pour la génération des fiches).
  String get _moisCourant {
    final maintenant = DateTime.now();
    return '${maintenant.year.toString().padLeft(4, '0')}-'
        '${maintenant.month.toString().padLeft(2, '0')}';
  }

  /// Libellé du mois courant en français (p. ex. « Mai »), dérivé du mois réel.
  String get _libelleMoisCourant {
    const moisFr = [
      'Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin',
      'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre',
    ];
    return moisFr[DateTime.now().month - 1];
  }

  @override
  void initState() {
    super.initState();
    _futur = employeeRepository.liste();
  }

  void _recharger() => setState(() => _futur = employeeRepository.liste());

  /// Génère les fiches de paie du mois courant pour tout le personnel.
  Future<void> _genererToutesLesFiches() async {
    try {
      final nombre = await employeeRepository.genererFiches(mois: _moisCourant);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$nombre fiches générées')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(messageErreurApi(e))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      currentRoute: AppRoutes.personnel,
      child: SafeArea(
        top: false,
        child: FutureBuilder<List<Employee>>(
          future: _futur,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const MoneLoading();
            }
            if (snap.hasError) {
              return MoneErrorView(message: messageErreurApi(snap.error), onRetry: _recharger);
            }
            final employees = snap.data ?? const <Employee>[];

            // Bouton d'accès à la gestion des comptes (admin uniquement),
            // réutilisé aussi bien dans l'état vide que dans le registre.
            final lienComptes = Permission.canEdit('users')
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(18, 4, 18, 8),
                    child: SizedBox(
                      width: double.infinity,
                      child: MoneButton(
                        label: 'Gérer les comptes',
                        icon: Icons.manage_accounts_outlined,
                        primary: false,
                        onPressed: () => Navigator.pushNamed(
                            context, AppRoutes.utilisateurs),
                      ),
                    ),
                  )
                : null;

            // Aucun employé en base → état vide (les KPI et fiches n'ont pas de
            // sens sans personnel réel). On conserve l'accès aux comptes.
            if (employees.isEmpty) {
              return ListView(
                padding: const EdgeInsets.only(top: 100, bottom: 110),
                children: [
                  const PageHeader(
                    eyebrowText: 'Module 05',
                    title: 'Personnel & Paies',
                    subtitle: 'Registre RH · Édition automatique des fiches',
                  ),
                  if (lienComptes != null) lienComptes,
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 12),
                    child: MoneEmptyState(
                      icone: Icons.badge_outlined,
                      titre: 'Aucun employé',
                      sousTitre: 'Créez des comptes dans Administration',
                    ),
                  ),
                ],
              );
            }

            // KPI calculés sur le personnel réel : masse salariale = somme des
            // nets à payer, prime du mois = somme des bonus (calcul de paie).
            final paies = [
              for (final e in employees)
                PayrollService.compute(
                    base: e.salaireBase, performance: e.performanceMois),
            ];
            final masseSalariale =
                paies.fold<double>(0, (somme, p) => somme + p.net);
            final bonusTotal =
                paies.fold<double>(0, (somme, p) => somme + p.bonus);

            return ListView(
              padding: const EdgeInsets.only(top: 100, bottom: 110),
              children: [
                const PageHeader(
                  eyebrowText: 'Module 05',
                  title: 'Personnel & Paies',
                  subtitle: 'Registre RH · Édition automatique des fiches',
                ),
                if (lienComptes != null) lienComptes,
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Row(children: [
                    Expanded(child: MoneCard(padding: const EdgeInsets.all(12),
                      child: KpiTile(label: 'Effectif', value: '${employees.length}', align: TextAlign.center, valueSize: 22))),
                    const SizedBox(width: 12),
                    Expanded(child: MoneCard(padding: const EdgeInsets.all(12),
                      child: KpiTile(label: 'Masse Sal.', value: formatFCFA(masseSalariale), valueColor: MoneTokens.gold, align: TextAlign.center, valueSize: 18))),
                    const SizedBox(width: 12),
                    Expanded(child: MoneCard(padding: const EdgeInsets.all(12),
                      child: KpiTile(label: 'Bonus M.', value: formatFCFASigne(bonusTotal), align: TextAlign.center, valueSize: 18))),
                  ]),
                ),
                const SectionHeader('Algorithme de paie'),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: MoneCard(
                    goldEdge: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(children: [
                          const Icon(Icons.lock_outline, size: 14, color: MoneTokens.gold),
                          const SizedBox(width: 6),
                          eyebrow('Validation Administrateur'),
                        ]),
                        const SizedBox(height: 10),
                        Text(
                          '// si Perf > 100%\nbonus = (perf − 100) × 10 FCFA\n// sinon bonus = 0 FCFA\ncotisations = base × 15%\nnet = (base + bonus) − cotisations',
                          style: MoneFonts.mono(size: 11, color: MoneTokens.goldSoft, letterSpacing: 0.3),
                        ),
                      ],
                    ),
                  ),
                ),
                const SectionHeader('Registre du personnel'),
                ...employees.map((e) {
                  final p = PayrollService.compute(base: e.salaireBase, performance: e.performanceMois);
                  final isTemoin = e.id == 'A' || e.id == 'B';
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
                    child: MoneCard(
                      child: Column(
                        children: [
                          Row(children: [
                            Container(
                              width: 42, height: 42,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(colors: [MoneTokens.blueSoft, MoneTokens.blue]),
                              ),
                              child: Center(child: Text(e.initiales, style: MoneFonts.sans(size: 13, weight: FontWeight.w600, color: Colors.white))),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(e.nom, style: MoneFonts.serif(size: 17, color: Colors.white)),
                                      if (isTemoin) MonePill.gold('Témoin ${e.id}'),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(e.poste.toUpperCase(),
                                    style: MoneFonts.sans(size: 10, color: MoneTokens.steel, letterSpacing: 1)),
                                ],
                              ),
                            ),
                          ]),
                          const SizedBox(height: 12),
                          const Divider(),
                          const SizedBox(height: 8),
                          Row(children: [
                            Expanded(child: _Cell('Base', formatFCFA(p.base))),
                            Expanded(child: _Cell('Perf', '${p.performance.toStringAsFixed(0)}%',
                              color: p.performance > 100 ? MoneTokens.greenSoft : MoneTokens.redSoft)),
                            Expanded(child: _Cell('Bonus', formatFCFA(p.bonus),
                              color: p.bonus > 0 ? MoneTokens.gold : MoneTokens.steel)),
                            Expanded(child: _Cell('Net', formatFCFA(p.net),
                              color: MoneTokens.gold, bold: true)),
                          ]),
                          const SizedBox(height: 8),
                          Row(children: [
                            Expanded(child: MoneButton(
                              label: 'Détails', primary: false,
                              onPressed: () => Navigator.pushNamed(
                                context, AppRoutes.profile, arguments: e.id))),
                            const SizedBox(width: 6),
                            Expanded(child: MoneButton(
                              label: 'Fiche de paie', icon: Icons.download,
                              onPressed: () => Navigator.pushNamed(
                                context, AppRoutes.payslip, arguments: e.id))),
                          ]),
                        ],
                      ),
                    ),
                  );
                }),
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: SizedBox(width: double.infinity,
                    child: MoneButton(
                      label: 'Générer toutes les fiches ($_libelleMoisCourant)',
                      onPressed: _genererToutesLesFiches)),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Cell extends StatelessWidget {
  final String label;
  final String value;
  final Color? color;
  final bool bold;
  const _Cell(this.label, this.value, {this.color, this.bold = false});
  @override
  Widget build(BuildContext context) => Column(
    children: [
      Text(label.toUpperCase(),
        style: MoneFonts.sans(size: 8, color: MoneTokens.steel, letterSpacing: 1.5)),
      const SizedBox(height: 2),
      Text(value, style: MoneFonts.mono(size: 12, color: color ?? Colors.white, weight: bold ? FontWeight.w600 : FontWeight.w400)),
    ],
  );
}
