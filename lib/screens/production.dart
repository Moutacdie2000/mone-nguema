import 'package:flutter/material.dart';
import '../data/repositories/production_repository.dart';
import '../data/repositories/types_repository.dart';
import '../routes.dart';
import '../services/permission.dart';
import '../theme.dart';
import '../widgets/app_shell.dart';
import '../widgets/form_entite.dart';
import '../widgets/shared.dart';

class ProductionScreen extends StatefulWidget {
  const ProductionScreen({super.key});

  @override
  State<ProductionScreen> createState() => _ProductionScreenState();
}

/// Données agrégées de l'écran Production : lots + consommation matières,
/// toutes deux issues de la base Drift en mode local.
typedef _DonneesProduction = ({
  List<Batch> lots,
  List<({String nom, double quantite, String unite})> consommation,
});

class _ProductionScreenState extends State<ProductionScreen> {
  /// Abréviations françaises des mois, indexées sur `month - 1` (janv → déc).
  static const List<String> _moisCourtFr = [
    'janv',
    'févr',
    'mars',
    'avr',
    'mai',
    'juin',
    'juil',
    'août',
    'sept',
    'oct',
    'nov',
    'déc',
  ];

  late Future<_DonneesProduction> _futur;

  @override
  void initState() {
    super.initState();
    _futur = _charger();
  }

  /// Charge en parallèle les lots et la consommation matières réelle (Drift).
  Future<_DonneesProduction> _charger() async {
    final resultats = await Future.wait([
      productionRepository.lots(),
      productionRepository.consommationMatieres(),
    ]);
    return (
      lots: resultats[0] as List<Batch>,
      consommation:
          resultats[1] as List<({String nom, double quantite, String unite})>,
    );
  }

  void _recharger() => setState(() => _futur = _charger());

  /// Couleur d'accent d'un lot selon son statut.
  Color _couleurStatut(String statut) {
    switch (statut) {
      case 'done':
        return MoneTokens.greenSoft;
      case 'planned':
        return MoneTokens.steel;
      case 'in_progress':
      default:
        return MoneTokens.gold;
    }
  }

  /// Libellé français d'un statut de lot.
  String _libelleStatut(String statut) {
    switch (statut) {
      case 'done':
        return 'terminé';
      case 'planned':
        return 'planifié';
      case 'in_progress':
      default:
        return 'en cours';
    }
  }

  /// Pastille colorée selon le statut du lot.
  Widget _pastilleStatut(String statut) {
    final libelle = _libelleStatut(statut);
    switch (statut) {
      case 'done':
        return MonePill.green(libelle);
      case 'planned':
        return MonePill(label: libelle);
      case 'in_progress':
      default:
        return MonePill.gold(libelle);
    }
  }

  /// Identifiant court affiché dans la pastille « LOT » (sans le préfixe).
  String _codeLot(String id) {
    final tiret = id.indexOf('-');
    return tiret >= 0 && tiret < id.length - 1 ? id.substring(tiret + 1) : id;
  }

  /// Formate l'ETA d'un lot pour l'affichage compact (heure locale ou date).
  ///
  /// Les lots terminés sont préfixés d'une coche ; un lot sans ETA affiche « — ».
  String _formaterEta(Batch lot) {
    if (lot.eta == null || lot.eta!.isEmpty) {
      return lot.status == 'done' ? '✓' : '—';
    }
    final date = DateTime.tryParse(lot.eta!);
    if (date == null) return lot.eta!;
    final locale = date.toLocal();
    final heure = '${locale.hour.toString().padLeft(2, '0')}'
        ':${locale.minute.toString().padLeft(2, '0')}';
    final maintenant = DateTime.now();
    final memeJour = locale.year == maintenant.year &&
        locale.month == maintenant.month &&
        locale.day == maintenant.day;
    final prefixe = lot.status == 'done' ? '✓ ' : '';
    if (memeJour) return '$prefixe$heure';
    final demain = maintenant.add(const Duration(days: 1));
    final estDemain = locale.year == demain.year &&
        locale.month == demain.month &&
        locale.day == demain.day;
    if (estDemain) return 'demain';
    return '$prefixe${locale.day.toString().padLeft(2, '0')}'
        '/${locale.month.toString().padLeft(2, '0')} $heure';
  }

  /// Options du déroulant « statut » depuis le référentiel typé.
  Future<List<OptionMenu>> _optionsStatut() async {
    final refs =
        await typeRepository.parCategorie(CategoriesType.statutProduction);
    return [
      for (final r in refs)
        OptionMenu(valeur: r.code, libelle: r.libelle, couleur: _couleurStatut(r.code)),
    ];
  }

  /// Options du déroulant « responsable » depuis l'annuaire des employés.
  Future<List<OptionMenu>> _optionsResponsable() async {
    final employes = await productionRepository.employes();
    return [
      for (final e in employes) OptionMenu(valeur: e.id, libelle: e.nom),
    ];
  }

  /// Parse un entier tolérant (vide → 0).
  int _entier(String? texte) => int.tryParse((texte ?? '').trim()) ?? 0;

  /// Ouvre la feuille de saisie d'un nouveau lot, puis le crée via le repo.
  Future<void> _creerLot() async {
    final statuts = await _optionsStatut();
    final responsables = await _optionsResponsable();
    if (!mounted) return;
    final ok = await ouvrirFormulaireEntite(
      context: context,
      eyebrow: 'Atelier · Production',
      titre: 'Nouveau lot',
      labelBouton: 'Créer le lot',
      champs: [
        const ChampTexte(
          cle: 'produit',
          label: 'Produit / libellé',
          icone: Icons.label_outline,
          requis: true,
        ),
        const ChampNombre(
          cle: 'cible',
          label: 'Quantité cible',
          icone: Icons.flag_outlined,
          entier: true,
          requis: true,
        ),
        ChampMenu(
          cle: 'statut',
          label: 'Statut',
          icone: Icons.timelapse,
          options: statuts,
          requis: true,
        ),
        ChampMenu(
          cle: 'responsable',
          label: 'Responsable',
          icone: Icons.person_outline,
          options: responsables,
        ),
      ],
      valeursInitiales: const {'statut': 'planned'},
      onSubmit: (v) => productionRepository.creerLot(
        produit: v['produit'] ?? '',
        quantite: _entier(v['cible']),
        statut: (v['statut'] ?? '').isEmpty ? 'planned' : v['statut']!,
        responsableId: v['responsable'],
      ),
    );
    if (ok == true && mounted) {
      _recharger();
      messageSucces(context, 'Lot créé');
    }
  }

  /// Ouvre la feuille d'édition d'un lot (avancement + statut + responsable).
  Future<void> _modifierLot(Batch lot) async {
    final statuts = await _optionsStatut();
    final responsables = await _optionsResponsable();
    if (!mounted) return;
    final ok = await ouvrirFormulaireEntite(
      context: context,
      eyebrow: 'Atelier · Lot ${_codeLot(lot.id)}',
      titre: 'Modifier le lot',
      labelBouton: 'Enregistrer',
      champs: [
        const ChampTexte(
          cle: 'produit',
          label: 'Produit / libellé',
          icone: Icons.label_outline,
          requis: true,
        ),
        const ChampNombre(
          cle: 'cible',
          label: 'Quantité cible',
          icone: Icons.flag_outlined,
          entier: true,
          requis: true,
        ),
        const ChampNombre(
          cle: 'produitFait',
          label: 'Avancement (unités produites)',
          icone: Icons.precision_manufacturing_outlined,
        ),
        ChampMenu(
          cle: 'statut',
          label: 'Statut',
          icone: Icons.timelapse,
          options: statuts,
          requis: true,
        ),
        ChampMenu(
          cle: 'responsable',
          label: 'Responsable',
          icone: Icons.person_outline,
          options: responsables,
        ),
      ],
      valeursInitiales: {
        'produit': lot.label,
        'cible': '${lot.cible}',
        'produitFait': '${lot.produit}',
        'statut': lot.status,
        if (lot.responsableId != null) 'responsable': lot.responsableId!,
      },
      onSubmit: (v) => productionRepository.modifier(
        id: lot.id,
        produit: v['produit'] ?? '',
        cible: _entier(v['cible']),
        produitFait: _entier(v['produitFait']),
        statut: (v['statut'] ?? '').isEmpty ? lot.status : v['statut']!,
        responsableId: v['responsable'],
      ),
    );
    if (ok == true && mounted) {
      _recharger();
      messageSucces(context, 'Lot mis à jour');
    }
  }

  /// Demande confirmation puis supprime le lot.
  Future<void> _supprimerLot(Batch lot) async {
    final confirme = await confirmerSuppression(context, libelle: lot.label);
    if (!confirme || !mounted) return;
    try {
      await productionRepository.supprimer(lot.id);
      if (!mounted) return;
      _recharger();
      messageSucces(context, 'Lot supprimé');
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
      currentRoute: AppRoutes.production,
      child: SafeArea(
        top: false,
        child: FutureBuilder<_DonneesProduction>(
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
            final donnees = snap.data ??
                (lots: const <Batch>[], consommation: const []);
            return _contenu(context, donnees.lots, donnees.consommation);
          },
        ),
      ),
    );
  }

  Widget _contenu(
    BuildContext context,
    List<Batch> lots,
    List<({String nom, double quantite, String unite})> consommation,
  ) {
    final peutEditer = Permission.canEdit('production');

    // Aucun lot : état vide réutilisable (action réservée aux éditeurs).
    if (lots.isEmpty) {
      return MoneEmptyState(
        icone: Icons.precision_manufacturing_outlined,
        titre: 'Aucun lot',
        sousTitre: peutEditer
            ? 'Planifiez votre premier lot de production.'
            : 'Aucun lot de production en cours.',
        labelAction: peutEditer ? 'Nouveau lot' : null,
        onAction: peutEditer ? _creerLot : null,
      );
    }

    // KPI jour calculés depuis les lots réels (objectif/produit cumulés).
    final actifs = lots.where((l) => l.status == 'in_progress').length;
    final totalProduit = lots.fold<int>(0, (s, l) => s + l.produit);
    final totalCible = lots.fold<int>(0, (s, l) => s + l.cible);
    final pourcentageJour =
        totalCible > 0 ? ((totalProduit / totalCible) * 100).round() : 0;

    return ListView(
      padding: const EdgeInsets.only(top: 100, bottom: 24),
      children: [
        PageHeader(
          eyebrowText: 'Suivi atelier · '
              '${DateTime.now().day} ${_moisCourtFr[DateTime.now().month - 1]}',
          title: 'Production',
          subtitle: '$actifs lots actifs · $totalProduit unités jour',
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: MoneCard(
            goldEdge: true,
            child: Row(children: [
              ProgressRing(
                  percent: pourcentageJour.toDouble(),
                  label: '$pourcentageJour%',
                  sub: 'Objectif jour',
                  size: 90),
              const SizedBox(width: 16),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    eyebrow('Production jour'),
                    const SizedBox(height: 4),
                    RichText(
                        text: TextSpan(
                      text: '$totalProduit',
                      style: MoneFonts.serif(
                          size: 30,
                          weight: FontWeight.w600,
                          color: Colors.white),
                      children: [
                        TextSpan(
                            text: ' / $totalCible pcs',
                            style: MoneFonts.sans(
                                size: 13, color: MoneTokens.steel))
                      ],
                    )),
                    const SizedBox(height: 4),
                    Text('$actifs lots en cours',
                        style: MoneFonts.sans(
                            size: 11, color: MoneTokens.greenSoft)),
                  ])),
            ]),
          ),
        ),
        const SectionHeader('Lots du jour'),
        ...lots.map((lot) => _carteLot(lot, peutEditer)),
        const SectionHeader('Consommation atelier'),
        _consommation(consommation),
        Padding(
          padding: const EdgeInsets.all(18),
          child: Row(children: [
            Expanded(
                child: MoneButton(
                    label: 'Rapport jour',
                    primary: false,
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content:
                                Text('Rapport du jour bientôt disponible'))))),
            const SizedBox(width: 8),
            Expanded(
                child: MoneButton(
                    label: 'Nouveau lot',
                    icon: Icons.add,
                    // Création réservée aux rôles habilités (admin/manager).
                    onPressed: peutEditer ? _creerLot : null)),
          ]),
        ),
      ],
    );
  }

  /// Met en forme une quantité consommée (sans décimale superflue).
  /// Ex. `24.0` → « 24 », `9.5` → « 9.5 ».
  String _formaterQuantite(double valeur) {
    if (valeur == valeur.roundToDouble()) return valeur.toStringAsFixed(0);
    return valeur.toStringAsFixed(1);
  }

  /// Section « Consommation atelier » : sorties de stock de production (`out`,
  /// ventes en caisse exclues) agrégées par matière depuis Drift, ou état vide
  /// si aucune sortie atelier.
  Widget _consommation(
    List<({String nom, double quantite, String unite})> consommation,
  ) {
    if (consommation.isEmpty) {
      return const MoneEmptyState(
        icone: Icons.inventory_2_outlined,
        titre: 'Aucune consommation enregistrée',
        sousTitre: 'Les sorties de matières en atelier apparaîtront ici dès la '
            'première sortie de production.',
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 18),
      child: MoneCard(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: Column(children: [
          for (final ligne in consommation)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(children: [
                const Icon(Icons.inventory_2_outlined,
                    size: 18, color: MoneTokens.gold),
                const SizedBox(width: 12),
                Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text(ligne.nom, style: MoneFonts.sans(size: 13)),
                      Text('Sorties production',
                          style: MoneFonts.mono(
                              size: 10, color: MoneTokens.steel)),
                    ])),
                Text('−${_formaterQuantite(ligne.quantite)} ${ligne.unite}',
                    style: MoneFonts.mono(
                        size: 12,
                        color: MoneTokens.redSoft,
                        weight: FontWeight.w600)),
              ]),
            ),
        ]),
      ),
    );
  }

  /// Carte d'un lot. Tap → modifier, appui long → supprimer (si habilité).
  Widget _carteLot(Batch lot, bool peutEditer) {
    final couleur = _couleurStatut(lot.status);
    final peutSupprimer = Permission.canDelete('production');
    // Un lot en cours avec responsable est « en production » : indice visuel.
    final enProduction =
        lot.status == 'in_progress' && lot.responsable != null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
      // `MoneCard` ne gère que `onTap` ; l'appui long (suppression) passe par
      // un GestureDetector englobant.
      child: GestureDetector(
        onLongPress: peutSupprimer ? () => _supprimerLot(lot) : null,
        child: MoneCard(
          onTap: peutEditer ? () => _modifierLot(lot) : null,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.white.withOpacity(0.04),
                  border: Border.all(color: couleur.withOpacity(0.4)),
                ),
                child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('LOT',
                          style: MoneFonts.mono(
                              size: 10, color: couleur, letterSpacing: 1)),
                      Text(_codeLot(lot.id),
                          style: MoneFonts.serif(
                              size: 14,
                              weight: FontWeight.w600,
                              color: Colors.white)),
                    ]),
              ),
              const SizedBox(width: 12),
              Expanded(
                  child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Expanded(
                        child: Text(lot.label,
                            style: MoneFonts.sans(
                                size: 12, weight: FontWeight.w500))),
                    _pastilleStatut(lot.status),
                  ]),
                  const SizedBox(height: 6),
                  Row(children: [
                    Text('Cible ',
                        style: MoneFonts.mono(
                            size: 10, color: MoneTokens.steel)),
                    Text('${lot.cible}', style: MoneFonts.mono(size: 10)),
                    const SizedBox(width: 12),
                    Text('Produit ',
                        style: MoneFonts.mono(
                            size: 10, color: MoneTokens.steel)),
                    Text('${lot.produit}',
                        style: MoneFonts.mono(size: 10, color: couleur)),
                    const SizedBox(width: 12),
                    Text('ETA ',
                        style: MoneFonts.mono(
                            size: 10, color: MoneTokens.steel)),
                    Text(_formaterEta(lot), style: MoneFonts.mono(size: 10)),
                  ]),
                  // Ligne responsable : « ◉ <nom> produit » si en production,
                  // sinon mention discrète de l'assigné (ou « non assigné »).
                  const SizedBox(height: 4),
                  if (enProduction)
                    Text('◉ ${lot.responsable} produit',
                        style: MoneFonts.sans(
                            size: 10,
                            weight: FontWeight.w600,
                            color: MoneTokens.gold))
                  else
                    Text(
                        lot.responsable != null
                            ? 'Responsable · ${lot.responsable}'
                            : 'Responsable · non assigné',
                        style: MoneFonts.sans(
                            size: 10, color: MoneTokens.steel)),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(100),
                    child: LinearProgressIndicator(
                      value: (lot.progressionPct / 100).clamp(0.0, 1.0),
                      minHeight: 6,
                      backgroundColor: Colors.white.withOpacity(0.07),
                      valueColor: AlwaysStoppedAnimation(couleur),
                    ),
                  ),
                ],
              )),
            ]),
        ),
      ),
    );
  }
}
