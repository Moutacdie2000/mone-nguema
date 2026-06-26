import 'package:flutter/material.dart';
import '../data/repositories/stock_repository.dart';
import '../data/repositories/types_repository.dart';
import '../models.dart';
import '../services/permission.dart';
import '../services/push_service.dart';
import '../theme.dart';
import '../widgets/app_shell.dart';
import '../widgets/form_entite.dart';
import '../widgets/shared.dart';

class StockDetailScreen extends StatefulWidget {
  const StockDetailScreen({super.key});

  @override
  State<StockDetailScreen> createState() => _StockDetailScreenState();
}

class _StockDetailScreenState extends State<StockDetailScreen> {
  late final String _id;
  late Future<StockDetail> _futur;
  bool _initialise = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // L'identifiant de la matière est passé par la route (cf. routes.dart).
    if (_initialise) return;
    _id = ModalRoute.of(context)!.settings.arguments as String;
    _futur = stockRepository.get(_id);
    _initialise = true;
  }

  void _recharger() => setState(() => _futur = stockRepository.get(_id));

  /// Ouvre un dialogue de saisie de quantité puis crée une commande de
  /// réapprovisionnement pour la matière [matiere].
  Future<void> _receptionner(RawMaterial matiere) async {
    final controleurQte = TextEditingController();
    final quantite = await showDialog<double>(
      context: context,
      builder: (contexteDialogue) {
        return AlertDialog(
          backgroundColor: MoneTokens.ink,
          title: Text('Réceptionner ${matiere.nom}',
            style: MoneFonts.serif(size: 18, color: Colors.white)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Quantité à commander (${matiere.unite})'.toUpperCase(),
                style: MoneFonts.sans(size: 10, color: MoneTokens.steel, letterSpacing: 1)),
              const SizedBox(height: 8),
              TextField(
                controller: controleurQte,
                autofocus: true,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                style: MoneFonts.mono(size: 16, color: Colors.white),
                decoration: InputDecoration(
                  hintText: '0',
                  suffixText: matiere.unite,
                  hintStyle: MoneFonts.mono(size: 16, color: MoneTokens.steel),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(contexteDialogue),
              child: Text('Annuler', style: MoneFonts.sans(size: 13, color: MoneTokens.steel)),
            ),
            TextButton(
              onPressed: () {
                final saisie = double.tryParse(controleurQte.text.replaceAll(',', '.'));
                if (saisie != null && saisie > 0) Navigator.pop(contexteDialogue, saisie);
              },
              child: Text('Commander', style: MoneFonts.sans(size: 13, color: MoneTokens.gold)),
            ),
          ],
        );
      },
    );
    if (quantite == null || !mounted) return;
    try {
      final commande = await stockRepository.reorder(matiere.id, quantity: quantite);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Commande ${commande.orderId} · '
              '${quantite.toStringAsFixed(0)} ${matiere.unite} · livraison sous ${commande.etaDays} j'),
        ),
      );
      _recharger();
    } catch (err) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(messageErreurApi(err))),
      );
    }
  }

  /// Charge les options d'un menu déroulant depuis le référentiel typé.
  Future<List<OptionMenu>> _optionsType(String categorie) async {
    final refs = await typeRepository.parCategorie(categorie);
    return [
      for (final r in refs) OptionMenu(valeur: r.code, libelle: r.libelle),
    ];
  }

  /// Parse un nombre décimal tolérant (virgule ou point), 0 par défaut.
  double _nombre(String? texte) =>
      double.tryParse((texte ?? '').replaceAll(',', '.')) ?? 0;

  /// Ouvre le formulaire d'édition pré-rempli de la matière [detail].
  Future<void> _modifier(StockDetail detail) async {
    final matiere = detail.item;
    final categories = await _optionsType(CategoriesType.categorieStock);
    final unites = await _optionsType(CategoriesType.uniteStock);
    if (!mounted) return;
    final ok = await ouvrirFormulaireEntite(
      context: context,
      eyebrow: 'Édition de la matière',
      titre: matiere.nom,
      labelBouton: 'Enregistrer',
      champs: [
        const ChampTexte(
          cle: 'nom',
          label: 'Nom de la matière',
          icone: Icons.science_outlined,
          requis: true,
        ),
        ChampMenu(
          cle: 'categorie',
          label: 'Catégorie',
          icone: Icons.category_outlined,
          options: categories,
        ),
        ChampMenu(
          cle: 'unite',
          label: 'Unité',
          icone: Icons.straighten,
          options: unites,
          requis: true,
        ),
        const ChampNombre(
          cle: 'prixUnitaire',
          label: 'Prix unitaire (FCFA)',
          icone: Icons.payments_outlined,
          requis: true,
        ),
        const ChampNombre(cle: 'actif', label: 'Quantité active'),
        const ChampNombre(cle: 'reserve', label: 'Quantité en réserve'),
        const ChampNombre(cle: 'seuilCritique', label: 'Seuil critique (%)'),
      ],
      valeursInitiales: {
        'nom': matiere.nom,
        if (detail.categorie != null) 'categorie': detail.categorie!,
        'unite': matiere.unite,
        'prixUnitaire':
            matiere.prixUnitaire == 0 ? '' : matiere.prixUnitaire.toStringAsFixed(0),
        'actif': matiere.actif == 0 ? '' : matiere.actif.toStringAsFixed(0),
        'reserve': matiere.reserve == 0 ? '' : matiere.reserve.toStringAsFixed(0),
        'seuilCritique': matiere.seuilCritique.toStringAsFixed(0),
      },
      onSubmit: (v) => stockRepository.modifier(
        id: matiere.id,
        nom: v['nom'] ?? '',
        categorie: v['categorie'],
        unite: v['unite'] ?? '',
        prixUnitaire: _nombre(v['prixUnitaire']),
        actif: _nombre(v['actif']),
        reserve: _nombre(v['reserve']),
        seuilCritique: (v['seuilCritique'] ?? '').trim().isEmpty
            ? 25
            : _nombre(v['seuilCritique']),
      ),
    );
    if (ok == true && mounted) {
      _recharger();
      messageSucces(context, 'Matière mise à jour');
    }
  }

  /// Message générique pour les actions non encore disponibles.
  void _bientotDisponible() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Bientôt disponible')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      ctx: 'Module 02 · Détail',
      child: SafeArea(
        top: false,
        child: FutureBuilder<StockDetail>(
          future: _futur,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const MoneLoading();
            }
            if (snap.hasError) {
              return MoneErrorView(message: messageErreurApi(snap.error), onRetry: _recharger);
            }
            final detail = snap.data!;
            final matiere = detail.item;
            final critique = matiere.status == StockStatus.low || matiere.status == StockStatus.out;
            final couleurAccent = critique ? MoneTokens.redSoft : MoneTokens.gold;
            final peutEditer = Permission.canEdit('stock');

            return ListView(
              padding: const EdgeInsets.only(top: 100, bottom: 24),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      eyebrow(critique ? 'Alerte stock critique' : 'Matière première',
                        color: couleurAccent),
                      const SizedBox(height: 6),
                      Text(matiere.nom,
                        style: MoneFonts.serif(size: 28, weight: FontWeight.w600, color: Colors.white)),
                      const SizedBox(height: 2),
                      Text('RATIO RÉSERVE ${matiere.ratio.toStringAsFixed(1)}% · '
                          '${critique ? "SOUS LE SEUIL ${matiere.seuilCritique.toStringAsFixed(0)}%" : "NOMINAL"}',
                        style: MoneFonts.sans(size: 11, color: MoneTokens.steel, letterSpacing: 1)),
                      const SizedBox(height: 14),
                      MoneCard(
                        goldEdge: !critique,
                        child: Row(
                          children: [
                            Container(
                              width: 70, height: 70,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(18),
                                color: critique
                                    ? MoneTokens.loss.withOpacity(0.18)
                                    : MoneTokens.gold.withOpacity(0.15),
                              ),
                              child: Center(
                                child: Text(matiere.icon,
                                  style: MoneFonts.serif(size: 36, color: couleurAccent)),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Row(
                                children: [
                                  Expanded(child: KpiTile(
                                    label: 'Total',
                                    value: matiere.total.toStringAsFixed(0),
                                    sub: matiere.unite)),
                                  Expanded(child: KpiTile(
                                    label: 'Valeur',
                                    value: formatFCFA(matiere.valeur),
                                    valueColor: MoneTokens.gold,
                                    valueSize: 16)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text('ÉVOLUTION 7 JOURS',
                        style: MoneFonts.sans(size: 10, color: MoneTokens.gold, letterSpacing: 2)),
                      const SizedBox(height: 8),
                      MoneCard(
                        child: detail.history7d.isEmpty
                            ? SizedBox(
                                height: 70,
                                child: Center(
                                  child: Text('Aucun historique disponible.',
                                    style: MoneFonts.sans(size: 12, color: MoneTokens.steel)),
                                ),
                              )
                            : Sparkline(data: detail.history7d, color: couleurAccent, height: 70),
                      ),
                      const SizedBox(height: 18),
                      Text('MOUVEMENTS RÉCENTS',
                        style: MoneFonts.sans(size: 10, color: MoneTokens.gold, letterSpacing: 2)),
                      const SizedBox(height: 8),
                      MoneCard(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: detail.movements.isEmpty
                            ? Padding(
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                child: Text('Aucun mouvement récent.',
                                  style: MoneFonts.sans(size: 12, color: MoneTokens.steel)),
                              )
                            : Column(
                                children: [
                                  for (var i = 0; i < detail.movements.length; i++)
                                    _Mvt(
                                      detail.movements[i],
                                      matiere.unite,
                                      last: i == detail.movements.length - 1,
                                    ),
                                ],
                              ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(child: MoneButton(
                            label: peutEditer ? 'Modifier' : 'Historique',
                            icon: peutEditer ? Icons.edit_outlined : null,
                            primary: false,
                            onPressed:
                                peutEditer ? () => _modifier(detail) : _bientotDisponible,
                          )),
                          const SizedBox(width: 8),
                          Expanded(flex: 2, child: MoneButton(
                            label: 'Réceptionner',
                            icon: Icons.add,
                            onPressed: () => _receptionner(matiere),
                          )),
                        ],
                      ),
                      const SizedBox(height: 10),
                      // Déclenche une notification push locale d'alerte stock (Jalon 6).
                      MoneButton(
                        label: 'Tester l\'alerte stock',
                        icon: Icons.notifications_active,
                        primary: false,
                        onPressed: () async {
                          await pushService.notifyStockAlert(matiere);
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Notification envoyée')),
                          );
                        },
                      ),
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

class _Mvt extends StatelessWidget {
  final StockMovement mouvement;
  final String unite;
  final bool last;
  const _Mvt(this.mouvement, this.unite, {this.last = false});

  @override
  Widget build(BuildContext context) {
    final couleur = mouvement.kind == 'in'
        ? MoneTokens.greenSoft
        : (mouvement.kind == 'out' ? MoneTokens.redSoft : MoneTokens.steel);
    final signe = mouvement.quantity > 0 ? '+' : '';
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: last ? null : Border(bottom: BorderSide(color: Colors.white.withOpacity(0.06))),
      ),
      child: Row(
        children: [
          const Icon(Icons.local_shipping_outlined, size: 18, color: MoneTokens.gold),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(mouvement.label, style: MoneFonts.sans(size: 13)),
                const SizedBox(height: 2),
                Text(_formaterDate(mouvement.at),
                  style: MoneFonts.sans(size: 11, color: MoneTokens.steel)),
              ],
            ),
          ),
          Text('$signe${mouvement.quantity.toStringAsFixed(1)} $unite',
            style: MoneFonts.mono(size: 12, color: couleur, weight: FontWeight.w600)),
        ],
      ),
    );
  }

  /// Formate une date ISO 8601 en « JJ/MM · HHhMM » (sans dépendance externe).
  String _formaterDate(String iso) {
    final date = DateTime.tryParse(iso);
    if (date == null) return iso;
    final local = date.toLocal();
    String deuxChiffres(int n) => n.toString().padLeft(2, '0');
    return '${deuxChiffres(local.day)}/${deuxChiffres(local.month)} · '
        '${deuxChiffres(local.hour)}h${deuxChiffres(local.minute)}';
  }
}
