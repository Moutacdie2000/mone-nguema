import 'package:flutter/material.dart';

import '../data/local_db.dart';
import '../data/repositories/finance_repository.dart';
import '../models.dart';
import '../routes.dart';
import '../services/permission.dart';
import '../theme.dart';
import '../widgets/app_shell.dart';
import '../widgets/form_entite.dart';
import '../widgets/shared.dart';

class FinancesScreen extends StatefulWidget {
  const FinancesScreen({super.key});

  @override
  State<FinancesScreen> createState() => _FinancesScreenState();
}

class _FinancesScreenState extends State<FinancesScreen> {
  late Future<List<FinancePeriod>> _futur;

  @override
  void initState() {
    super.initState();
    _futur = financeRepository.periode();
  }

  void _recharger() => setState(() => _futur = financeRepository.periode());

  /// Parse un montant décimal tolérant (virgule ou point), 0 par défaut.
  double _nombre(String? texte) =>
      double.tryParse((texte ?? '').replaceAll(',', '.')) ?? 0;

  /// Champs du formulaire d'une écriture (réutilisés en création et édition).
  List<ChampForm> _champsEcriture() => const [
        ChampTexte(
          cle: 'mois',
          label: 'Mois (AAAA-MM)',
          icone: Icons.event_outlined,
          requis: true,
          validateur: _validerMois,
        ),
        ChampTexte(
          cle: 'label',
          label: 'Libellé',
          icone: Icons.label_outline,
          requis: true,
        ),
        ChampNombre(
          cle: 'revenu',
          label: 'Revenu (FCFA)',
          icone: Icons.trending_up,
          requis: true,
        ),
        ChampNombre(
          cle: 'depenses',
          label: 'Dépenses (FCFA)',
          icone: Icons.trending_down,
          requis: true,
        ),
      ];

  /// Valide le format du mois (AAAA-MM).
  static String? _validerMois(String? v) {
    final saisie = (v ?? '').trim();
    if (saisie.isEmpty) return 'Champ requis';
    if (!RegExp(r'^\d{4}-\d{2}$').hasMatch(saisie)) {
      return 'Format attendu : AAAA-MM';
    }
    return null;
  }

  /// Ouvre le formulaire de saisie d'une nouvelle écriture mensuelle puis
  /// crée la période via le dépôt (upsert par mois) et rafraîchit l'aperçu.
  Future<void> _nouvelleEcriture() async {
    final ok = await ouvrirFormulaireEntite(
      context: context,
      eyebrow: 'Nouvelle écriture',
      titre: 'Nouvelle écriture',
      labelBouton: 'Enregistrer',
      champs: _champsEcriture(),
      onSubmit: (v) => financeRepository.creer(
        mois: (v['mois'] ?? '').trim(),
        label: (v['label'] ?? '').trim(),
        revenu: _nombre(v['revenu']),
        depenses: _nombre(v['depenses']),
      ),
    );
    if (ok == true && mounted) {
      _recharger();
      messageSucces(context, 'Écriture enregistrée');
    }
  }

  /// Retrouve la ligne Drift correspondant à une période affichée afin d'en
  /// récupérer l'identifiant et le mois (absents du modèle [FinancePeriod]).
  /// Renvoie `null` hors mode local ou si aucune ligne ne correspond.
  Future<PeriodesFinanceData?> _ligneLocale(FinancePeriod periode) async {
    final lignes = await baseLocale.daoFinance.lister();
    for (final ligne in lignes) {
      if (ligne.moisLabel == periode.moisLabel &&
          ligne.revenuBrut == periode.revenuBrut &&
          ligne.depenses == periode.depenses) {
        return ligne;
      }
    }
    return null;
  }

  /// Ouvre le formulaire pré-rempli pour modifier une période existante.
  Future<void> _modifierEcriture(FinancePeriod periode) async {
    final ligne = await _ligneLocale(periode);
    if (!mounted) return;
    if (ligne == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Période introuvable en local')),
      );
      return;
    }
    final ok = await ouvrirFormulaireEntite(
      context: context,
      eyebrow: 'Modifier l\'écriture',
      titre: ligne.moisLabel,
      labelBouton: 'Enregistrer',
      champs: _champsEcriture(),
      valeursInitiales: {
        'mois': ligne.mois,
        'label': ligne.moisLabel,
        'revenu': ligne.revenuBrut.toStringAsFixed(0),
        'depenses': ligne.depenses.toStringAsFixed(0),
      },
      onSubmit: (v) => financeRepository.modifier(
        id: ligne.id,
        mois: (v['mois'] ?? '').trim(),
        label: (v['label'] ?? '').trim(),
        revenu: _nombre(v['revenu']),
        depenses: _nombre(v['depenses']),
      ),
    );
    if (ok == true && mounted) {
      _recharger();
      messageSucces(context, 'Écriture mise à jour');
    }
  }

  /// Confirme puis supprime une période existante.
  Future<void> _supprimerEcriture(FinancePeriod periode) async {
    final ligne = await _ligneLocale(periode);
    if (!mounted) return;
    if (ligne == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Période introuvable en local')),
      );
      return;
    }
    final confirme = await confirmerSuppression(
      context,
      libelle: 'l\'écriture « ${ligne.moisLabel} »',
    );
    if (!confirme || !mounted) return;
    try {
      await financeRepository.supprimer(ligne.id);
      if (!mounted) return;
      _recharger();
      messageSucces(context, 'Écriture supprimée');
    } catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(messageErreurApi(err))),
      );
    }
  }

  /// Propose les actions d'écriture (modifier / supprimer) sur une période.
  /// Réservé aux rôles autorisés (admin pour les finances).
  Future<void> _actionsEcriture(FinancePeriod periode) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: MoneTokens.ink,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (contexteFeuille) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(100),
                ),
              ),
              const SizedBox(height: 8),
              ListTile(
                leading: const Icon(Icons.edit_outlined, color: MoneTokens.gold),
                title: Text('Modifier',
                  style: MoneFonts.sans(size: 14, color: Colors.white)),
                onTap: () => Navigator.pop(contexteFeuille, 'modifier'),
              ),
              ListTile(
                leading: const Icon(Icons.delete_outline, color: MoneTokens.redSoft),
                title: Text('Supprimer',
                  style: MoneFonts.sans(size: 14, color: MoneTokens.redSoft)),
                onTap: () => Navigator.pop(contexteFeuille, 'supprimer'),
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
    if (!mounted) return;
    if (action == 'modifier') {
      await _modifierEcriture(periode);
    } else if (action == 'supprimer') {
      await _supprimerEcriture(periode);
    }
  }

  @override
  Widget build(BuildContext context) {
    final peutEditer = Permission.canEdit('finances');
    return AppShell(
      currentRoute: AppRoutes.finances,
      child: SafeArea(
        top: false,
        child: FutureBuilder<List<FinancePeriod>>(
          future: _futur,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const MoneLoading();
            }
            if (snap.hasError) {
              return MoneErrorView(message: messageErreurApi(snap.error), onRetry: _recharger);
            }
            final months = snap.data ?? const <FinancePeriod>[];

            if (months.isEmpty) {
              return MoneEmptyState(
                icone: Icons.bar_chart_outlined,
                titre: 'Aucune écriture',
                sousTitre: peutEditer
                    ? 'Enregistrez votre première écriture mensuelle.'
                    : 'Aucun bilan financier enregistré.',
                labelAction: peutEditer ? 'Nouvelle écriture' : null,
                onAction: peutEditer ? _nouvelleEcriture : null,
              );
            }

            final totalSolde = months.fold<double>(0, (s, m) => s + m.solde);
            final totalRevenu = months.fold<double>(0, (s, m) => s + m.revenuBrut);
            // Marge nette réelle = profit cumulé / revenu cumulé (0 si pas de revenu).
            final margeNette =
                totalRevenu <= 0 ? 0 : (totalSolde / totalRevenu) * 100;
            final margePct = margeNette.round();
            // Plage réelle des périodes affichées (du plus ancien au plus récent).
            final plagePeriodes = months.length == 1
                ? months.first.moisLabel
                : '${months.first.moisLabel} – ${months.last.moisLabel}';

            return ListView(
              padding: const EdgeInsets.only(top: 100, bottom: 110),
              children: [
                PageHeader(
                  eyebrowText: 'Module 03',
                  title: "Chiffre d'Affaires",
                  subtitle: 'Bilans · ${months.length} '
                      '${months.length > 1 ? 'périodes' : 'période'}',
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: MoneCard(
                    goldEdge: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  eyebrow('Profit Net Cumulé'),
                                  const SizedBox(height: 6),
                                  Text(formatFCFASigne(totalSolde),
                                    style: MoneFonts.serif(size: 36, weight: FontWeight.w600, color: Colors.white)),
                                  const SizedBox(height: 4),
                                  Text('$plagePeriodes · marge nette $margePct%',
                                    style: MoneFonts.sans(size: 11, color: MoneTokens.light.withValues(alpha: 0.7))),
                                ],
                              ),
                            ),
                            ProgressRing(
                              percent: margeNette.toDouble(),
                              label: '$margePct%',
                              sub: 'Marge',
                              size: 70,
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        SizedBox(
                          height: 100,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: months.map((m) {
                              final maxV = months.map((e) => e.revenuBrut).reduce((a, b) => a > b ? a : b);
                              final hR = maxV == 0 ? 0.0 : (m.revenuBrut / maxV) * 80;
                              final hD = maxV == 0 ? 0.0 : (m.depenses / maxV) * 80;
                              return Expanded(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 2),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      Row(
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          Expanded(child: Container(height: hR, margin: const EdgeInsets.only(right: 1),
                                            decoration: BoxDecoration(color: MoneTokens.gold, borderRadius: BorderRadius.circular(2)))),
                                          Expanded(child: Container(height: hD,
                                            decoration: BoxDecoration(color: MoneTokens.blueSoft.withValues(alpha: 0.8), borderRadius: BorderRadius.circular(2)))),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(m.moisLabel, style: MoneFonts.mono(size: 9, color: MoneTokens.steel)),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('■ Revenu', style: MoneFonts.sans(size: 10, color: MoneTokens.gold, letterSpacing: 1)),
                            const SizedBox(width: 16),
                            Text('■ Dépense', style: MoneFonts.sans(size: 10, color: MoneTokens.blueSoft, letterSpacing: 1)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SectionHeader('Charte logique'),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Row(
                    children: [
                      for (final t in [
                        (const Color(0xFF006D4E), 'Profit Élevé', '> ${formatFCFA(4000)}'),
                        (const Color(0xFF3B69B9), 'Gestion Stable', '${formatFCFA(2000)} – ${formatFCFA(4000)}'),
                        (const Color(0xFF8B1F2D), 'Alerte Perte', '< ${formatFCFA(2000)}'),
                      ])
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: MoneCard(
                              padding: const EdgeInsets.all(10),
                              child: Column(
                                children: [
                                  Container(height: 32, decoration: BoxDecoration(
                                    color: t.$1, borderRadius: BorderRadius.circular(8))),
                                  const SizedBox(height: 8),
                                  Text(t.$2, style: MoneFonts.sans(size: 11, weight: FontWeight.w600)),
                                  const SizedBox(height: 2),
                                  Text(t.$3, style: MoneFonts.mono(size: 9, color: MoneTokens.steel)),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                const SectionHeader('Registre de validation'),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: MoneCard(
                    child: Column(
                      children: months.map((m) {
                        final c = MoneTokens.soldeColor(m.solde);
                        final ligne = Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Row(
                            children: [
                              Container(width: 8, height: 8, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
                              const SizedBox(width: 10),
                              Expanded(flex: 3, child: Text(m.moisLabel, style: MoneFonts.serif(size: 14))),
                              Expanded(flex: 4, child: Text(formatFCFA(m.revenuBrut),
                                textAlign: TextAlign.right,
                                style: MoneFonts.mono(size: 11))),
                              const SizedBox(width: 6),
                              Expanded(flex: 4, child: Text(formatFCFA(m.depenses),
                                textAlign: TextAlign.right,
                                style: MoneFonts.mono(size: 11, color: MoneTokens.steel))),
                              const SizedBox(width: 6),
                              Expanded(flex: 4, child: Text(formatFCFASigne(m.solde),
                                textAlign: TextAlign.right,
                                style: MoneFonts.mono(size: 11, color: c, weight: FontWeight.w600))),
                            ],
                          ),
                        );
                        // Édition / suppression réservées aux rôles autorisés
                        // (admin) : tap ou appui long ouvre les actions.
                        if (!peutEditer) return ligne;
                        return InkWell(
                          borderRadius: BorderRadius.circular(8),
                          onTap: () => _actionsEcriture(m),
                          onLongPress: () => _actionsEcriture(m),
                          child: ligne,
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Row(
                    children: [
                      Expanded(
                        child: MoneButton(
                          label: 'Export PDF',
                          icon: Icons.download,
                          primary: false,
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Export PDF bientôt disponible')),
                            );
                          },
                        ),
                      ),
                      if (peutEditer) ...[
                        const SizedBox(width: 8),
                        Expanded(
                          child: MoneButton(
                            label: 'Nouvelle écriture',
                            onPressed: _nouvelleEcriture,
                          ),
                        ),
                      ],
                    ],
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
