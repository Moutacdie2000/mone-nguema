import 'package:flutter/material.dart';
import '../data/repositories/stock_repository.dart';
import '../data/repositories/types_repository.dart';
import '../models.dart';
import '../routes.dart';
import '../services/permission.dart';
import '../theme.dart';
import '../widgets/app_shell.dart';
import '../widgets/form_entite.dart';
import '../widgets/shared.dart';

class StockScreen extends StatefulWidget {
  const StockScreen({super.key});

  @override
  State<StockScreen> createState() => _StockScreenState();
}

class _StockScreenState extends State<StockScreen> {
  late Future<List<RawMaterial>> _futur;

  @override
  void initState() {
    super.initState();
    _futur = stockRepository.list();
  }

  void _recharger() => setState(() => _futur = stockRepository.list());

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

  /// Demande d'abord quelle matière réceptionner, puis enchaîne sur la saisie
  /// de quantité. Utilisé par le bouton global « Réceptionner une livraison ».
  Future<void> _choisirMatiereEtReceptionner(List<RawMaterial> items) async {
    if (items.isEmpty) return;
    final matiere = await showDialog<RawMaterial>(
      context: context,
      builder: (contexteDialogue) {
        return SimpleDialog(
          backgroundColor: MoneTokens.ink,
          title: Text('Quelle matière ?',
            style: MoneFonts.serif(size: 18, color: Colors.white)),
          children: [
            for (final it in items)
              SimpleDialogOption(
                onPressed: () => Navigator.pop(contexteDialogue, it),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(it.nom, style: MoneFonts.sans(size: 14, color: Colors.white)),
                ),
              ),
          ],
        );
      },
    );
    if (matiere == null || !mounted) return;
    await _receptionner(matiere);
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

  /// Ouvre le formulaire de création d'une nouvelle matière première.
  Future<void> _creer() async {
    final categories = await _optionsType(CategoriesType.categorieStock);
    final unites = await _optionsType(CategoriesType.uniteStock);
    if (!mounted) return;
    final ok = await ouvrirFormulaireEntite(
      context: context,
      eyebrow: 'Nouvelle matière',
      titre: 'Créer une matière',
      labelBouton: 'Créer la matière',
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
      onSubmit: (v) => stockRepository.creer(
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
      messageSucces(context, 'Matière créée');
    }
  }

  @override
  Widget build(BuildContext context) {
    final peutEditer = Permission.canEdit('stock');
    return AppShell(
      currentRoute: AppRoutes.stock,
      child: SafeArea(
        top: false,
        child: FutureBuilder<List<RawMaterial>>(
          future: _futur,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const MoneLoading();
            }
            if (snap.hasError) {
              return MoneErrorView(message: messageErreurApi(snap.error), onRetry: _recharger);
            }
            final items = snap.data ?? const <RawMaterial>[];

            if (items.isEmpty) {
              return MoneEmptyState(
                icone: Icons.inventory_2_outlined,
                titre: 'Aucune matière',
                sousTitre: peutEditer
                    ? 'Créez votre première matière première.'
                    : 'Aucune matière première enregistrée.',
                labelAction: peutEditer ? 'Nouvelle matière' : null,
                onAction: peutEditer ? _creer : null,
              );
            }

            final totalValue = items.fold<double>(0, (s, i) => s + i.valeur);
            final alertes = items.where((i) => i.status == StockStatus.low).length;

            return ListView(
              padding: const EdgeInsets.only(top: 100, bottom: 110),
              children: [
                const PageHeader(
                  eyebrowText: 'Module 02',
                  title: 'Stock Réserve',
                  subtitle: 'Matières premières · répartition Actif / Réserve',
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Row(
                    children: [
                      Expanded(child: MoneCard(padding: const EdgeInsets.all(12),
                        child: KpiTile(label: 'Total', value: '${items.length}', align: TextAlign.center, valueSize: 22))),
                      const SizedBox(width: 12),
                      Expanded(child: MoneCard(padding: const EdgeInsets.all(12),
                        child: KpiTile(label: 'Valeur', value: formatFCFA(totalValue), valueColor: MoneTokens.gold, align: TextAlign.center, valueSize: 14))),
                      const SizedBox(width: 12),
                      Expanded(child: MoneCard(padding: const EdgeInsets.all(12),
                        child: KpiTile(label: 'Alertes', value: '$alertes', valueColor: MoneTokens.redSoft, align: TextAlign.center, valueSize: 22))),
                    ],
                  ),
                ),
                const SectionHeader('Matières premières'),
                ...items.map((it) => Padding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
                  child: MoneCard(
                    onTap: () => Navigator.pushNamed(context, AppRoutes.stockDetail, arguments: it.id),
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 44, height: 44,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                color: it.status == StockStatus.low
                                    ? MoneTokens.loss.withOpacity(0.18)
                                    : MoneTokens.gold.withOpacity(0.15),
                              ),
                              child: Center(
                                child: Text(it.icon,
                                  style: MoneFonts.serif(
                                    size: 24,
                                    color: it.status == StockStatus.low ? MoneTokens.redSoft : MoneTokens.gold,
                                  )),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(it.nom, style: MoneFonts.serif(size: 18, color: Colors.white)),
                                      Text('${formatFCFA(it.prixUnitaire)}/${it.unite}',
                                        style: MoneFonts.mono(size: 11, color: MoneTokens.gold)),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text('Ratio réserve ${it.ratio.toStringAsFixed(1)}% · ${it.status == StockStatus.low ? "Seuil critique" : "Nominal"}'.toUpperCase(),
                                    style: MoneFonts.sans(
                                      size: 10,
                                      letterSpacing: 1,
                                      color: it.status == StockStatus.low ? MoneTokens.redSoft : MoneTokens.greenSoft,
                                    )),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(100),
                          child: Row(
                            children: [
                              Expanded(
                                flex: (it.actif * 10).toInt(),
                                child: Container(height: 6, color: MoneTokens.blueSoft),
                              ),
                              Expanded(
                                flex: (it.reserve * 10).toInt(),
                                child: Container(height: 6, color: MoneTokens.gold),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('● Actif ${it.actif.toStringAsFixed(0)} ${it.unite}', style: MoneFonts.mono(size: 10, color: MoneTokens.blueLight)),
                            Text('● Réserve ${it.reserve.toStringAsFixed(0)} ${it.unite}', style: MoneFonts.mono(size: 10, color: MoneTokens.gold)),
                            Text('Total ${it.total.toStringAsFixed(0)} ${it.unite}', style: MoneFonts.mono(size: 10, color: MoneTokens.steel)),
                          ],
                        ),
                      ],
                    ),
                  ),
                )),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 8),
                  child: Column(
                    children: [
                      if (peutEditer) ...[
                        SizedBox(
                          width: double.infinity,
                          child: MoneButton(
                            label: 'Nouvelle matière',
                            icon: Icons.add,
                            onPressed: _creer,
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                      SizedBox(
                        width: double.infinity,
                        child: MoneButton(
                          label: 'Réceptionner une livraison',
                          icon: Icons.local_shipping_outlined,
                          primary: !peutEditer,
                          onPressed: () => _choisirMatiereEtReceptionner(items),
                        ),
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
