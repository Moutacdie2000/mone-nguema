import 'package:flutter/material.dart';

import '../app_state.dart';
import '../data/local_db.dart';
import '../data/repositories/types_repository.dart';
import '../models.dart';
import '../routes.dart';
import '../services/sales_service.dart';
import '../theme.dart';
import '../widgets/app_shell.dart';
import '../widgets/shared.dart';

class CaisseScreen extends StatefulWidget {
  const CaisseScreen({super.key});
  @override
  State<CaisseScreen> createState() => _CaisseScreenState();
}

/// Article mutable du panier de caisse (état local de l'écran).
/// [produitId] référence la matière vendue (clé de déstockage en caisse).
class _Article {
  final String produitId;
  final String nom;
  final double prixUnitaire;

  /// Quantité de la ligne — démarre à 1, ajustée par les boutons +/−.
  int quantite = 1;

  _Article({
    required this.produitId,
    required this.nom,
    required this.prixUnitaire,
  });
}

class _CaisseScreenState extends State<CaisseScreen> {
  /// Panier mutable — vide au départ, alimenté par les produits rapides.
  final List<_Article> _cart = [];

  /// Aucune remise automatique : on n'invente pas de réduction sur la vente.
  /// La ligne « Remise fidélité » n'est affichée que si une remise est saisie.
  static const _remise = 0.0;

  /// Matières vendables (produits rapides) chargées depuis le stock local.
  List<Matiere> _matieres = const [];

  /// Moyen de paiement sélectionné (enum attendu par [SalesService]).
  MoyenPaiement _moyen = MoyenPaiement.mobileMoney;

  /// Boutiques disponibles (référentiel local) et boutique encaissante.
  List<Boutique> _boutiques = const [];
  String? _boutiqueId;

  /// Moyens de paiement issus du référentiel typé (catégorie `moyen_paiement`).
  List<TypeRef> _moyens = const [];

  /// Indicateur réel du jour : total encaissé et nombre de ventes.
  double _totalJour = 0;
  int _nbJour = 0;

  /// Horodatage d'ouverture de la caisse : sert d'heure et de numéro de ticket.
  final DateTime _ouvertureLe = DateTime.now();

  @override
  void initState() {
    super.initState();
    _chargerReferentiels();
    _rafraichirIndicateurs();
  }

  /// Charge les boutiques, les moyens de paiement et les matières vendables
  /// depuis la base locale.
  Future<void> _chargerReferentiels() async {
    final boutiques = await baseLocale.daoBoutiques.lister();
    final moyens =
        await typeRepository.parCategorie(CategoriesType.moyenPaiement);
    final matieres = await baseLocale.daoMatieres.lister();
    if (!mounted) return;
    setState(() {
      _boutiques = boutiques;
      _boutiqueId ??= boutiques.isNotEmpty ? boutiques.first.id : null;
      _moyens = moyens;
      _matieres = matieres;
      // Aligne le moyen sélectionné sur le premier moyen connu, si besoin.
      final codesConnus =
          moyens.map(_moyenDepuisCode).whereType<MoyenPaiement>();
      if (codesConnus.isNotEmpty && !codesConnus.contains(_moyen)) {
        _moyen = codesConnus.first;
      }
    });
  }

  /// Numéro de ticket dérivé de l'horodatage d'ouverture (séquence du jour),
  /// ex. `#T-1442` (HHmm) → unique sur la journée et lisible.
  String get _numeroTicket {
    final hh = _ouvertureLe.hour.toString().padLeft(2, '0');
    final mm = _ouvertureLe.minute.toString().padLeft(2, '0');
    final ss = _ouvertureLe.second.toString().padLeft(2, '0');
    return '#T-$hh$mm$ss';
  }

  /// Heure d'ouverture formatée `HH:mm` pour le sous-titre de l'en-tête.
  String get _heureOuverture {
    final hh = _ouvertureLe.hour.toString().padLeft(2, '0');
    final mm = _ouvertureLe.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  /// Recalcule le total encaissé et le nombre de ventes du jour (réel).
  Future<void> _rafraichirIndicateurs() async {
    final total = await baseLocale.daoVentes.totalDuJour();
    final nb = await baseLocale.daoVentes.nombreDuJour();
    if (!mounted) return;
    setState(() {
      _totalJour = total;
      _nbJour = nb;
    });
  }

  /// Construit le panier à partir des lignes affichées (l'identifiant produit
  /// est celui de la matière, ce qui permet le déstockage à l'encaissement).
  Panier _construirePanier() => Panier(
        lignes: [
          for (final article in _cart)
            LignePanier(
              produitId: article.produitId,
              nom: article.nom,
              quantite: article.quantite,
              prixUnitaire: article.prixUnitaire,
            ),
        ],
        remise: _remise,
      );

  /// Ajoute une matière au panier — incrémente la ligne si elle y figure déjà.
  void _ajouterProduit(Matiere matiere) {
    setState(() {
      final index = _cart.indexWhere((a) => a.produitId == matiere.id);
      if (index >= 0) {
        _cart[index].quantite++;
      } else {
        _cart.add(_Article(
          produitId: matiere.id,
          nom: matiere.nom,
          prixUnitaire: matiere.prixUnitaire,
        ));
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('${matiere.nom} ajouté au panier'),
        duration: const Duration(milliseconds: 900)));
  }

  /// Modifie la quantité d'une ligne ; retire la ligne si elle tombe à 0.
  void _ajusterQuantite(int index, int delta) {
    setState(() {
      final nouvelleQuantite = _cart[index].quantite + delta;
      if (nouvelleQuantite <= 0) {
        _cart.removeAt(index);
      } else {
        _cart[index].quantite = nouvelleQuantite;
      }
    });
  }

  /// Mappe le code d'un moyen de paiement (référentiel) vers l'enum métier.
  /// Renvoie `null` pour un code inconnu (moyen ignoré dans la sélection).
  MoyenPaiement? _moyenDepuisCode(TypeRef ref) {
    switch (ref.code) {
      case 'cash':
        return MoyenPaiement.especes;
      case 'card':
        return MoyenPaiement.carte;
      case 'mobile_money':
        return MoyenPaiement.mobileMoney;
      case 'credit':
        return MoyenPaiement.credit;
      default:
        return null;
    }
  }

  /// Encaisse le panier courant : attribue la vente à l'employé connecté et à
  /// la boutique sélectionnée, persiste localement (avec déstockage), puis vide
  /// le panier et rafraîchit indicateurs et stock.
  Future<void> _encaisser() async {
    if (_cart.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Ajoutez un produit avant d\'encaisser')));
      return;
    }
    final boutiqueId = _boutiqueId;
    if (boutiqueId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Sélectionnez une boutique avant d\'encaisser')));
      return;
    }
    await salesService.recordSale(
      _construirePanier(),
      _moyen,
      boutiqueId: boutiqueId,
      caissierId: AppState.userId ?? '(inconnu)',
    );
    // Le déstockage a modifié les quantités : on recharge le référentiel.
    await _chargerReferentiels();
    await _rafraichirIndicateurs();
    if (!mounted) return;
    setState(_cart.clear);
    messageSucces(context, 'Vente encaissée');
  }

  @override
  Widget build(BuildContext context) {
    final panier = _construirePanier();
    final sousTotal = panier.sousTotal;
    final aPayer = panier.total;
    // Moyens connus (code mappable) à proposer ; repli sur l'enum complet.
    final moyensProposes = [
      for (final ref in _moyens)
        if (_moyenDepuisCode(ref) case final m?)
          (moyen: m, libelle: ref.libelle),
    ];
    return AppShell(
      currentRoute: AppRoutes.caisse,
      child: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.only(top: 100, bottom: 24),
          children: [
            PageHeader(
              eyebrowText: 'Nouvelle vente · Ticket $_numeroTicket',
              title: 'Caisse',
              subtitle: '${AppState.userName} · $_heureOuverture',
            ),
            _indicateurJour(),
            _selecteurBoutique(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.white.withOpacity(0.05),
                  border: Border.all(color: Colors.white.withOpacity(0.08)),
                ),
                child: Row(children: [
                  const Icon(Icons.search, size: 16, color: MoneTokens.gold),
                  const SizedBox(width: 8),
                  Expanded(
                      child: Text('Scanner ou rechercher un produit…',
                          style:
                              MoneFonts.sans(size: 13, color: Colors.white))),
                  const Icon(Icons.qr_code_scanner,
                      size: 18, color: MoneTokens.gold),
                ]),
              ),
            ),
            const SectionHeader('Produits rapides'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: _matieres.isEmpty
                  ? Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: Colors.white.withOpacity(0.04),
                        border:
                            Border.all(color: Colors.white.withOpacity(0.08)),
                      ),
                      child: Row(children: [
                        const Icon(Icons.inventory_2_outlined,
                            size: 16, color: MoneTokens.steel),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text('Ajoutez des matières au stock',
                              style: MoneFonts.sans(
                                  size: 12, color: MoneTokens.steel)),
                        ),
                      ]),
                    )
                  : GridView.count(
                      crossAxisCount: 3,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.1,
                      children: [
                        for (final matiere in _matieres)
                          _Quick(
                            matiere.icon,
                            matiere.nom,
                            formatFCFA(matiere.prixUnitaire),
                            onTap: () => _ajouterProduit(matiere),
                          ),
                      ],
                    ),
            ),
            SectionHeader('Panier (${_cart.length})'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: MoneCard(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: _cart.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: Center(
                          child: Text('Panier vide · ajoutez un produit',
                              style: MoneFonts.sans(
                                  size: 12, color: MoneTokens.steel)),
                        ),
                      )
                    : Column(children: [
                        for (var i = 0; i < _cart.length; i++)
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              border: i < _cart.length - 1
                                  ? Border(
                                      bottom: BorderSide(
                                          color:
                                              Colors.white.withOpacity(0.06)))
                                  : null,
                            ),
                            child: Row(children: [
                              Expanded(
                                flex: 3,
                                child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(_cart[i].nom,
                                          style: MoneFonts.sans(size: 12)),
                                      Text(
                                          '${formatFCFA(_cart[i].prixUnitaire)} · unité',
                                          style: MoneFonts.mono(
                                              size: 10,
                                              color: MoneTokens.steel)),
                                    ]),
                              ),
                              Row(children: [
                                _qbtn(
                                    '−', false, () => _ajusterQuantite(i, -1)),
                                SizedBox(
                                    width: 22,
                                    child: Center(
                                        child: Text('${_cart[i].quantite}',
                                            style: MoneFonts.mono(
                                                size: 12,
                                                color: Colors.white)))),
                                _qbtn('+', true, () => _ajusterQuantite(i, 1)),
                              ]),
                              SizedBox(
                                width: 92,
                                child: Text(
                                    formatFCFA(_cart[i].quantite *
                                        _cart[i].prixUnitaire),
                                    textAlign: TextAlign.right,
                                    style: MoneFonts.mono(
                                        size: 12,
                                        color: MoneTokens.gold,
                                        weight: FontWeight.w600)),
                              ),
                            ]),
                          ),
                      ]),
              ),
            ),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: MoneCard(
                goldEdge: true,
                child: Column(children: [
                  Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Sous-total',
                            style: MoneFonts.sans(
                                size: 11, color: MoneTokens.steel)),
                        Text(formatFCFA(sousTotal),
                            style:
                                MoneFonts.mono(size: 11, color: Colors.white)),
                      ]),
                  // La remise fidélité n'apparaît que si une remise s'applique.
                  if (_remise > 0) ...[
                    const SizedBox(height: 6),
                    Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Remise fidélité',
                              style: MoneFonts.sans(
                                  size: 11, color: MoneTokens.steel)),
                          Text('−${formatFCFA(_remise)}',
                              style: MoneFonts.mono(
                                  size: 11, color: MoneTokens.greenSoft)),
                        ]),
                  ],
                  const Padding(
                      padding: EdgeInsets.only(top: 8), child: Divider()),
                  const SizedBox(height: 10),
                  Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text('Total à payer', style: MoneFonts.serif(size: 18)),
                        Text(formatFCFA(aPayer),
                            style: MoneFonts.serif(
                                size: 24,
                                weight: FontWeight.w600,
                                color: MoneTokens.gold)),
                      ]),
                ]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(18),
              child: Column(children: [
                if (moyensProposes.isEmpty)
                  Text('Aucun moyen de paiement configuré',
                      style: MoneFonts.sans(size: 11, color: MoneTokens.steel))
                else
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final m in moyensProposes)
                        _pillPaiement(m.moyen, m.libelle),
                    ],
                  ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: MoneButton(
                      label: 'Encaisser ${formatFCFA(aPayer)}',
                      onPressed: _encaisser),
                ),
              ]),
            ),
          ],
        ),
      ),
    );
  }

  /// Indicateur réel du jour (total encaissé + nombre de ventes), sans file
  /// de synchronisation simulée. La synchro réelle viendra en Phase S.
  Widget _indicateurJour() {
    final pluriel = _nbJour > 1 ? 's' : '';
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: MoneTokens.gold.withOpacity(0.08),
          border: Border.all(color: MoneTokens.gold.withOpacity(0.25)),
        ),
        child: Row(children: [
          const Icon(Icons.point_of_sale, size: 16, color: MoneTokens.gold),
          const SizedBox(width: 8),
          Expanded(
            child: Text('$_nbJour vente$pluriel aujourd\'hui',
                style: MoneFonts.sans(size: 11, color: Colors.white)),
          ),
          Text(formatFCFA(_totalJour),
              style: MoneFonts.mono(
                  size: 12, color: MoneTokens.gold, weight: FontWeight.w600)),
        ]),
      ),
    );
  }

  /// Sélecteur de boutique encaissante (référentiel local).
  Widget _selecteurBoutique() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Colors.white.withOpacity(0.05),
          border: Border.all(color: Colors.white.withOpacity(0.08)),
        ),
        child: Row(children: [
          const Icon(Icons.storefront, size: 16, color: MoneTokens.gold),
          const SizedBox(width: 8),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _boutiqueId,
                isExpanded: true,
                dropdownColor: MoneTokens.ink,
                iconEnabledColor: MoneTokens.steel,
                hint: Text('Choisir une boutique…',
                    style: MoneFonts.sans(size: 13, color: MoneTokens.steel)),
                style: MoneFonts.sans(size: 13, color: Colors.white),
                items: [
                  for (final boutique in _boutiques)
                    DropdownMenuItem<String>(
                      value: boutique.id,
                      child: Text('${boutique.nom} · ${boutique.ville}',
                          style: MoneFonts.sans(size: 13, color: Colors.white)),
                    ),
                ],
                onChanged: (valeur) => setState(() => _boutiqueId = valeur),
              ),
            ),
          ),
        ]),
      ),
    );
  }

  /// Pastille de moyen de paiement sélectionnable.
  Widget _pillPaiement(MoyenPaiement moyen, String label) {
    final actif = _moyen == moyen;
    return GestureDetector(
      onTap: () => setState(() => _moyen = moyen),
      child: actif
          ? MonePill(
              label: label,
              color: MoneTokens.gold,
              bg: const Color(0x1AC5A059),
              border: const Color(0x73C5A059))
          : MonePill(label: label),
    );
  }

  Widget _qbtn(String label, bool primary, VoidCallback onTap) =>
      GestureDetector(
        onTap: onTap,
        child: Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            color: primary
                ? MoneTokens.gold.withOpacity(0.15)
                : Colors.black.withOpacity(0.2),
            border: Border.all(
                color: primary
                    ? MoneTokens.gold.withOpacity(0.4)
                    : Colors.white.withOpacity(0.1)),
          ),
          child: Center(
              child: Text(label,
                  style: MoneFonts.sans(
                      size: 13,
                      color: primary ? MoneTokens.gold : Colors.white))),
        ),
      );
}

class _Quick extends StatelessWidget {
  final String i;
  final String n;
  final String p;
  final VoidCallback? onTap;
  const _Quick(this.i, this.n, this.p, {this.onTap});
  @override
  Widget build(BuildContext context) => MoneCard(
        onTap: onTap,
        padding: const EdgeInsets.all(8),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(i, style: const TextStyle(fontSize: 22, color: MoneTokens.gold)),
          const SizedBox(height: 4),
          Text(n, style: MoneFonts.sans(size: 11)),
          const SizedBox(height: 2),
          Text(p, style: MoneFonts.mono(size: 10, color: MoneTokens.steel)),
        ]),
      );
}
