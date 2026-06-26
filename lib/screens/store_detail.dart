import 'package:flutter/material.dart';
import '../data/repositories/store_repository.dart';
import '../models.dart';
import '../services/permission.dart';
import '../theme.dart';
import '../widgets/app_shell.dart';
import '../widgets/cameroon_map.dart';
import '../widgets/form_entite.dart';
import '../widgets/shared.dart';

class StoreDetailScreen extends StatefulWidget {
  const StoreDetailScreen({super.key});

  @override
  State<StoreDetailScreen> createState() => _StoreDetailScreenState();
}

class _StoreDetailScreenState extends State<StoreDetailScreen> {
  late final String _id;
  late Future<StoreDetail> _futur;
  bool _initialise = false;

  /// Dernière boutique chargée — sert à pré-remplir le formulaire « Modifier »
  /// depuis les actions de l'AppBar (construites hors du `FutureBuilder`).
  Store? _boutique;

  /// Options fixes du menu « Statut » (cf. modèle `StoreStatus`).
  static const _optionsStatut = <OptionMenu>[
    OptionMenu(
        valeur: 'open', libelle: 'Ouverte', couleur: MoneTokens.greenSoft),
    OptionMenu(
        valeur: 'low', libelle: 'Stock bas', couleur: MoneTokens.redSoft),
    OptionMenu(valeur: 'closed', libelle: 'Fermée', couleur: MoneTokens.steel),
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialise) return;
    _id = ModalRoute.of(context)!.settings.arguments as String;
    _futur = storeRepository.detail(_id);
    _initialise = true;
  }

  void _recharger() => setState(() => _futur = storeRepository.detail(_id));

  /// Parse un nombre décimal tolérant (virgule ou point), 0 par défaut.
  double _nombre(String? texte) =>
      double.tryParse((texte ?? '').replaceAll(',', '.')) ?? 0;

  /// Parse un entier tolérant, [defaut] par défaut.
  int _entier(String? texte, {int defaut = 0}) =>
      int.tryParse((texte ?? '').trim()) ?? defaut;

  /// Ouvre le formulaire d'édition pré-rempli puis enregistre les changements.
  Future<void> _modifier(Store boutique) async {
    final ok = await ouvrirFormulaireEntite(
      context: context,
      eyebrow: 'Module 07',
      titre: boutique.nom,
      labelBouton: 'Enregistrer',
      champs: const [
        ChampTexte(
          cle: 'nom',
          label: 'Nom de la boutique',
          icone: Icons.storefront_outlined,
          requis: true,
        ),
        ChampTexte(
          cle: 'ville',
          label: 'Ville',
          icone: Icons.location_city_outlined,
          requis: true,
        ),
        ChampTexte(
          cle: 'region',
          label: 'Région',
          icone: Icons.map_outlined,
          requis: true,
        ),
        ChampNombre(
          cle: 'caMois',
          label: 'CA mensuel (FCFA)',
          icone: Icons.payments_outlined,
        ),
        ChampMenu(
          cle: 'statut',
          label: 'Statut',
          icone: Icons.flag_outlined,
          options: _optionsStatut,
          requis: true,
        ),
        ChampNombre(
          cle: 'stockRatio',
          label: 'Ratio de stock (%)',
          icone: Icons.inventory_2_outlined,
          entier: true,
        ),
      ],
      valeursInitiales: {
        'nom': boutique.nom,
        'ville': boutique.ville,
        'region': boutique.region,
        'caMois':
            boutique.caMois == 0 ? '' : boutique.caMois.toStringAsFixed(0),
        'statut': boutique.statut.name,
        'stockRatio': '${boutique.stockRatio}',
      },
      onSubmit: (v) => storeRepository.modifier(
        id: boutique.id,
        nom: v['nom'] ?? '',
        ville: v['ville'] ?? '',
        region: v['region'] ?? '',
        caMois: _nombre(v['caMois']),
        statut: (v['statut'] ?? 'open').isEmpty ? 'open' : v['statut']!,
        stockRatio: _entier(v['stockRatio'], defaut: 100),
      ),
    );
    if (ok == true && mounted) {
      _recharger();
      messageSucces(context, 'Boutique mise à jour');
    }
  }

  /// Supprime la boutique après confirmation puis revient à la liste.
  Future<void> _supprimer(Store boutique) async {
    final confirme = await confirmerSuppression(
      context,
      libelle: 'la boutique ${boutique.nom}',
    );
    if (!confirme || !mounted) return;
    await storeRepository.supprimer(boutique.id);
    if (!mounted) return;
    Navigator.pop(context);
    messageSucces(context, 'Boutique supprimée');
  }

  /// Actions de l'AppBar : « Modifier » (édition) et, pour l'administrateur,
  /// « Supprimer ». Désactivées tant que la boutique n'est pas chargée.
  List<Widget> _actions() {
    final boutique = _boutique;
    return [
      if (Permission.canEdit('stores'))
        IconButton(
          icon: const Icon(Icons.edit_outlined, color: MoneTokens.gold),
          tooltip: 'Modifier',
          onPressed: boutique == null ? null : () => _modifier(boutique),
        ),
      if (Permission.canDelete('stores'))
        IconButton(
          icon: const Icon(Icons.delete_outline, color: MoneTokens.redSoft),
          tooltip: 'Supprimer',
          onPressed: boutique == null ? null : () => _supprimer(boutique),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      ctx: 'Module 07 · Boutique',
      actions: _actions(),
      child: SafeArea(
        top: false,
        child: FutureBuilder<StoreDetail>(
          future: _futur,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const MoneLoading();
            }
            if (snap.hasError) {
              return MoneErrorView(
                  message: messageErreurApi(snap.error), onRetry: _recharger);
            }
            final detail = snap.data!;
            final boutique = detail.store;
            // Mémorise la boutique chargée pour les actions de l'AppBar. Au
            // premier chargement, on déclenche un rebuild pour activer les
            // boutons (Modifier / Supprimer) après la frame courante.
            if (_boutique?.id != boutique.id ||
                _boutique?.nom != boutique.nom ||
                _boutique?.statut != boutique.statut) {
              final premierChargement = _boutique == null;
              _boutique = boutique;
              if (premierChargement) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) setState(() {});
                });
              }
            }
            // Ticket moyen estimé : CA du mois / total des articles vendus.
            final totalVendus =
                detail.inventory.fold<int>(0, (s, l) => s + l.soldMonth);
            final ticketMoyen =
                totalVendus > 0 ? boutique.caMois / totalVendus : 0.0;

            return ListView(
              padding: const EdgeInsets.fromLTRB(18, 100, 18, 24),
              children: [
                PageHeader(
                  eyebrowText: 'Performance',
                  title: boutique.nom,
                  subtitle: '${boutique.ville} · Région ${boutique.region}',
                ),
                CameroonMap(
                  height: 160,
                  showLabels: false,
                  pins: [
                    CameroonPin(
                      city: boutique.ville,
                      x: boutique.mapX,
                      y: boutique.mapY,
                      color: boutique.statut == StoreStatus.low
                          ? MoneTokens.redSoft
                          : boutique.statut == StoreStatus.closed
                              ? MoneTokens.steel
                              : MoneTokens.greenSoft,
                    )
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                    '${boutique.ville.toUpperCase()} · RÉGION ${boutique.region.toUpperCase()}',
                    textAlign: TextAlign.right,
                    style: MoneFonts.mono(
                        size: 9, color: MoneTokens.gold, letterSpacing: 1.5)),
                const SizedBox(height: 16),
                Row(children: [
                  Expanded(
                      child: MoneCard(
                          padding: const EdgeInsets.all(10),
                          child: KpiTile(
                              label: 'CA Mois',
                              value: formatFCFA(boutique.caMois),
                              valueColor: MoneTokens.gold,
                              align: TextAlign.center,
                              valueSize: 13))),
                  const SizedBox(width: 12),
                  Expanded(
                      child: MoneCard(
                          padding: const EdgeInsets.all(10),
                          child: KpiTile(
                              label: 'Ticket M.',
                              value: formatFCFA(ticketMoyen),
                              align: TextAlign.center,
                              valueSize: 13))),
                  const SizedBox(width: 12),
                  Expanded(
                      child: MoneCard(
                          padding: const EdgeInsets.all(10),
                          child: KpiTile(
                              label: 'Stock',
                              value: '${boutique.stockRatio}%',
                              align: TextAlign.center,
                              valueSize: 18))),
                ]),
                const SectionHeader('Ventes 7 jours'),
                MoneCard(
                  child: detail.sales7d.isEmpty
                      ? Center(
                          child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 24),
                          child: Text('Aucune vente enregistrée',
                              style: MoneFonts.sans(
                                  size: 12, color: MoneTokens.steel)),
                        ))
                      : Sparkline(
                          data: detail.sales7d,
                          color: MoneTokens.gold,
                          height: 70),
                ),
                const SectionHeader('Équipe sur place'),
                MoneCard(
                  child: detail.teamOnDuty.isEmpty
                      ? Text('Personne en poste',
                          style:
                              MoneFonts.sans(size: 12, color: MoneTokens.steel))
                      : Wrap(
                          spacing: 14,
                          runSpacing: 12,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            for (final membre in detail.teamOnDuty)
                              _MembreEquipe(membre: membre),
                          ],
                        ),
                ),
                const SectionHeader('Inventaire boutique'),
                if (detail.inventory.isEmpty)
                  MoneCard(
                    child: Text('Inventaire vide',
                        style:
                            MoneFonts.sans(size: 12, color: MoneTokens.steel)),
                  )
                else
                  MoneCard(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Column(children: [
                      for (var i = 0; i < detail.inventory.length; i++)
                        _Prod(
                          detail.inventory[i],
                          last: i == detail.inventory.length - 1,
                        ),
                    ]),
                  ),
                // Boutons « Réapprovisionner » / « Voir rapport » retirés : ils
                // étaient sans action. Les actions réelles (Modifier / Supprimer)
                // figurent dans l'en-tête du `DetailScaffold`.
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Avatar + statut d'un membre de l'équipe de service.
class _MembreEquipe extends StatelessWidget {
  final EquipeService membre;
  const _MembreEquipe({required this.membre});

  @override
  Widget build(BuildContext context) {
    // Initiales dérivées de l'identifiant employé (2 premiers caractères).
    final initiales = membre.employeeId.length >= 2
        ? membre.employeeId.substring(0, 2).toUpperCase()
        : membre.employeeId.toUpperCase();
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                  colors: [MoneTokens.blueSoft, MoneTokens.blue])),
          child: Center(
              child: Text(initiales,
                  style: MoneFonts.sans(
                      size: 12, weight: FontWeight.w600, color: Colors.white))),
        ),
        const SizedBox(width: 6),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(membre.shift.isEmpty ? '● EN POSTE' : membre.shift,
              style: MoneFonts.sans(size: 12)),
          Text('● EN POSTE',
              style: MoneFonts.sans(
                  size: 9, color: MoneTokens.greenSoft, letterSpacing: 1)),
        ]),
      ],
    );
  }
}

/// Ligne d'inventaire : produit, prix, quantité vendue ce mois et stock.
class _Prod extends StatelessWidget {
  final LigneInventaire ligne;
  final bool last;
  const _Prod(this.ligne, {this.last = false});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          border: last
              ? null
              : Border(
                  bottom: BorderSide(color: Colors.white.withOpacity(0.06))),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Expanded(child: Text(ligne.name, style: MoneFonts.sans(size: 12))),
            Text(formatFCFA(ligne.price),
                style: MoneFonts.mono(size: 11, color: MoneTokens.gold)),
          ]),
          const SizedBox(height: 6),
          Row(children: [
            Text('Vendus ',
                style: MoneFonts.mono(size: 10, color: MoneTokens.steel)),
            Text('${ligne.soldMonth}',
                style: MoneFonts.mono(size: 10, color: MoneTokens.greenSoft)),
            const SizedBox(width: 14),
            Text('Stock ',
                style: MoneFonts.mono(size: 10, color: MoneTokens.steel)),
            Text('${ligne.stock}',
                style: MoneFonts.mono(size: 10, color: Colors.white)),
          ]),
        ]),
      );
}
