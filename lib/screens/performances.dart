import 'package:flutter/material.dart';

import '../data/local_db.dart';
import '../data/repositories/performance_repository.dart';
import '../routes.dart';
import '../theme.dart';
import '../widgets/app_shell.dart';
import '../widgets/shared.dart';

/// Détail des ventes encaissées par un caissier — type renvoyé par
/// `daoVentes.detailCaissier` (signature figée par le contrat de données).
typedef DetailCaissier = ({
  int nombre,
  double total,
  double aujourdhui,
  double semaine,
  double mois,
});

class PerformancesScreen extends StatefulWidget {
  const PerformancesScreen({super.key});

  @override
  State<PerformancesScreen> createState() => _PerformancesScreenState();
}

class _PerformancesScreenState extends State<PerformancesScreen> {
  late Future<List<LigneClassement>> _futurClassement;

  /// Distinctions proposées dans la boîte de dialogue « Décerner ».
  static const _badgesDisponibles = [
    ('excellence_x6', 'Excellence x6'),
    ('mentor_or', 'Mentor Or'),
    ('qualite_parfaite', 'Qualité parfaite'),
    ('objectif_mois', 'Objectif du mois'),
    ('esprit_equipe', 'Esprit d\'équipe'),
  ];

  @override
  void initState() {
    super.initState();
    _futurClassement = performanceRepository.classement();
  }

  void _recharger() =>
      setState(() => _futurClassement = performanceRepository.classement());

  /// Boîte de dialogue d'attribution : choix d'un employé du classement puis
  /// d'une distinction, avant d'appeler [PerformanceRepository.decerner].
  Future<void> _decerner(List<LigneClassement> classement) async {
    if (classement.isEmpty) return;
    var employeChoisi = classement.first;
    var badgeChoisi = _badgesDisponibles.first.$1;

    final confirme = await showDialog<bool>(
      context: context,
      builder: (contexteDialogue) {
        return StatefulBuilder(
          builder: (contexteEtat, majEtat) {
            return AlertDialog(
              backgroundColor: MoneTokens.ink,
              title: Text('Décerner une distinction',
                style: MoneFonts.serif(size: 18, color: Colors.white)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Employé'.toUpperCase(),
                    style: MoneFonts.sans(
                      size: 10, color: MoneTokens.steel, letterSpacing: 1)),
                  const SizedBox(height: 8),
                  DropdownButton<LigneClassement>(
                    value: employeChoisi,
                    isExpanded: true,
                    dropdownColor: MoneTokens.ink,
                    style: MoneFonts.sans(size: 14, color: Colors.white),
                    items: [
                      for (final ligne in classement)
                        DropdownMenuItem(
                          value: ligne,
                          child: Text('${ligne.nom} · ${formatFCFA(ligne.balance)}',
                            style: MoneFonts.sans(size: 14, color: Colors.white)),
                        ),
                    ],
                    onChanged: (valeur) {
                      if (valeur != null) majEtat(() => employeChoisi = valeur);
                    },
                  ),
                  const SizedBox(height: 16),
                  Text('Distinction'.toUpperCase(),
                    style: MoneFonts.sans(
                      size: 10, color: MoneTokens.steel, letterSpacing: 1)),
                  const SizedBox(height: 8),
                  DropdownButton<String>(
                    value: badgeChoisi,
                    isExpanded: true,
                    dropdownColor: MoneTokens.ink,
                    style: MoneFonts.sans(size: 14, color: Colors.white),
                    items: [
                      for (final badge in _badgesDisponibles)
                        DropdownMenuItem(
                          value: badge.$1,
                          child: Text(badge.$2,
                            style: MoneFonts.sans(size: 14, color: Colors.white)),
                        ),
                    ],
                    onChanged: (valeur) {
                      if (valeur != null) majEtat(() => badgeChoisi = valeur);
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(contexteDialogue, false),
                  child: Text('Annuler',
                    style: MoneFonts.sans(size: 13, color: MoneTokens.steel)),
                ),
                TextButton(
                  onPressed: () => Navigator.pop(contexteDialogue, true),
                  child: Text('Décerner',
                    style: MoneFonts.sans(size: 13, color: MoneTokens.gold)),
                ),
              ],
            );
          },
        );
      },
    );
    if (confirme != true || !mounted) return;
    try {
      await performanceRepository.decerner(
        employeId: employeChoisi.employeId,
        badge: badgeChoisi,
      );
      if (!mounted) return;
      final libelle = _badgesDisponibles
          .firstWhere((b) => b.$1 == badgeChoisi)
          .$2;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('« $libelle » décernée à ${employeChoisi.nom}')),
      );
      _recharger();
    } catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(messageErreurApi(err))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      currentRoute: AppRoutes.performances,
      child: SafeArea(
        top: false,
        child: FutureBuilder<List<LigneClassement>>(
          future: _futurClassement,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const MoneLoading();
            }
            if (snap.hasError) {
              return MoneErrorView(
                message: messageErreurApi(snap.error), onRetry: _recharger);
            }
            final classement = snap.data ?? const <LigneClassement>[];

            // Aucun employé en base → aucun classement possible. On affiche
            // l'état vide plein écran (jamais de podium / score en dur).
            if (classement.isEmpty) {
              return const Padding(
                padding: EdgeInsets.only(top: 100, bottom: 110),
                child: MoneEmptyState(
                  icone: Icons.groups_outlined,
                  titre: 'Aucun employé',
                  sousTitre: 'Créez des comptes dans Administration',
                ),
              );
            }

            return ListView(
              padding: const EdgeInsets.only(top: 100, bottom: 110),
              children: [
                const PageHeader(
                  eyebrowText: 'Module 06',
                  title: 'Performances',
                  subtitle: 'Mérite · gamification · classement mensuel',
                ),
                const SectionHeader('Classement'),
                ...classement.map((ligne) => Padding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
                  child: MoneCard(
                    goldEdge: ligne.rang <= 3,
                    onTap: () => Navigator.pushNamed(
                      context, AppRoutes.profile, arguments: ligne.employeId),
                    padding: const EdgeInsets.all(12),
                    child: Row(children: [
                      SizedBox(
                        width: 28,
                        child: Text('${ligne.rang}',
                          textAlign: TextAlign.center,
                          style: MoneFonts.serif(size: 22, weight: FontWeight.w600,
                            color: ligne.rang == 1 ? MoneTokens.gold : MoneTokens.steel)),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 38, height: 38,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(colors: [MoneTokens.blueSoft, MoneTokens.blue]),
                        ),
                        child: Center(child: Text(ligne.initiales,
                          style: MoneFonts.sans(size: 13, weight: FontWeight.w600, color: Colors.white))),
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: Text(ligne.nom, style: MoneFonts.sans(size: 14))),
                      _BalanceEtVentes(employeId: ligne.employeId, balance: ligne.balance),
                    ]),
                  ),
                )),
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: SizedBox(
                    width: double.infinity,
                    child: MoneButton(
                      label: 'Décerner une distinction',
                      onPressed: () => _decerner(classement),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Affiche, pour une ligne du classement, la balance encaissée surmontant le
/// nombre de ventes qui la composent (ex. « 1 250 000 FCFA » · « 47 ventes »).
///
/// Le nombre est chargé à la volée par ligne via `daoVentes.detailCaissier`.
/// Pendant le chargement (ou en cas d'erreur), on retombe sur le sous-texte
/// neutre « cumul des ventes » plutôt que d'afficher un nombre inventé.
class _BalanceEtVentes extends StatefulWidget {
  final String employeId;
  final double balance;
  const _BalanceEtVentes({required this.employeId, required this.balance});

  @override
  State<_BalanceEtVentes> createState() => _BalanceEtVentesState();
}

class _BalanceEtVentesState extends State<_BalanceEtVentes> {
  late final Future<DetailCaissier> _futurDetail =
      baseLocale.daoVentes.detailCaissier(widget.employeId);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(formatFCFA(widget.balance),
          style: MoneFonts.mono(
            size: 13, color: MoneTokens.gold, weight: FontWeight.w600)),
        const SizedBox(height: 2),
        FutureBuilder<DetailCaissier>(
          future: _futurDetail,
          builder: (context, snap) {
            final sousTexte = _libelleSousTexte(snap);
            return Text(sousTexte,
              style: MoneFonts.sans(size: 10, color: MoneTokens.steel));
          },
        ),
      ],
    );
  }

  /// Sous-texte : nombre de ventes une fois le détail chargé, sinon mention
  /// neutre du cumul (aucun chiffre n'est affiché tant qu'il n'est pas connu).
  String _libelleSousTexte(AsyncSnapshot<DetailCaissier> snap) {
    if (snap.connectionState != ConnectionState.done ||
        snap.hasError ||
        !snap.hasData) {
      return 'cumul des ventes';
    }
    final nombre = snap.data!.nombre;
    return nombre > 1 ? '$nombre ventes' : '$nombre vente';
  }
}
