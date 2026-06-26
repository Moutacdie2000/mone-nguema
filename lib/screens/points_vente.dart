import 'package:flutter/material.dart';
import '../theme.dart';
import '../models.dart';
import '../routes.dart';
import '../data/repositories/store_repository.dart';
import '../widgets/app_shell.dart';
import '../widgets/cameroon_map.dart';
import '../widgets/shared.dart';

class PointsVenteScreen extends StatefulWidget {
  const PointsVenteScreen({super.key});

  @override
  State<PointsVenteScreen> createState() => _PointsVenteScreenState();
}

class _PointsVenteScreenState extends State<PointsVenteScreen> {
  late Future<List<Store>> _futur;

  @override
  void initState() {
    super.initState();
    _futur = storeRepository.liste();
  }

  void _recharger() => setState(() => _futur = storeRepository.liste());

  /// Ouvre le formulaire de création d'une boutique dans une feuille modale.
  /// Recharge la liste et affiche un retour à l'utilisateur en cas de succès.
  Future<void> _ouvrirFormulaireCreation() async {
    final cree = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _FormulaireBoutique(),
    );
    if (cree == true && mounted) {
      _recharger();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Boutique créée',
            style: MoneFonts.sans(size: 13, color: Colors.white)),
          backgroundColor: MoneTokens.profitHigh,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      currentRoute: AppRoutes.pdv,
      child: SafeArea(
        top: false,
        child: FutureBuilder<List<Store>>(
          future: _futur,
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const MoneLoading();
            }
            if (snap.hasError) {
              return MoneErrorView(message: messageErreurApi(snap.error), onRetry: _recharger);
            }
            final stores = snap.data ?? const <Store>[];
            // KPI dérivés de la liste réelle des boutiques.
            // Le modèle ne fournit que le CA mensuel : on agrège ce cumul réel
            // (pas de donnée hebdomadaire disponible hors-ligne).
            final caTotal = stores.fold<double>(0, (s, b) => s + b.caMois);
            final stockBas =
                stores.where((b) => b.statut == StoreStatus.low).length;
            final pins = stores.map((s) => CameroonPin(
              city: s.ville,
              x: s.mapX,
              y: s.mapY,
              color: s.statut == StoreStatus.low
                ? MoneTokens.redSoft
                : s.statut == StoreStatus.closed ? MoneTokens.steel
                : MoneTokens.gold,
            )).toList();

            return ListView(
              padding: const EdgeInsets.only(top: 100, bottom: 110),
              children: [
                PageHeader(
                  eyebrowText: 'Module 07',
                  title: 'Points de Vente',
                  subtitle: stores.isEmpty
                      ? 'République du Cameroun'
                      : '${stores.length} '
                          '${stores.length > 1 ? 'boutiques' : 'boutique'} · '
                          'République du Cameroun',
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Column(
                    children: [
                      CameroonMap(height: 300, pins: pins),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          _Legend(MoneTokens.gold, 'Active'),
                          const SizedBox(width: 10),
                          _Legend(MoneTokens.redSoft, 'Stock bas'),
                          const SizedBox(width: 10),
                          _Legend(MoneTokens.steel, 'Fermée'),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Row(children: [
                    Expanded(child: MoneCard(padding: const EdgeInsets.all(10),
                      child: KpiTile(label: 'CA Mois', value: formatFCFA(caTotal), valueColor: MoneTokens.gold, align: TextAlign.center, valueSize: 13))),
                    const SizedBox(width: 12),
                    Expanded(child: MoneCard(padding: const EdgeInsets.all(10),
                      child: KpiTile(label: 'Boutiques', value: '${stores.length}', align: TextAlign.center, valueSize: 16))),
                    const SizedBox(width: 12),
                    Expanded(child: MoneCard(padding: const EdgeInsets.all(10),
                      child: KpiTile(label: 'Stock Bas', value: '$stockBas', valueColor: MoneTokens.redSoft, align: TextAlign.center, valueSize: 16))),
                  ]),
                ),
                const SectionHeader('Boutiques'),
                if (stores.isEmpty)
                  MoneEmptyState(
                    icone: Icons.storefront_outlined,
                    titre: 'Aucune boutique',
                    sousTitre: 'Ajoutez votre premier point de vente.',
                    labelAction: 'Ajouter un point de vente',
                    onAction: _ouvrirFormulaireCreation,
                  ),
                ...stores.map((s) {
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
                    child: MoneCard(
                      onTap: () => Navigator.pushNamed(
                        context, AppRoutes.storeDetail, arguments: s.id),
                      padding: const EdgeInsets.all(12),
                      child: Row(children: [
                        Container(
                          width: 38, height: 38,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            color: MoneTokens.gold.withOpacity(0.12),
                            border: Border.all(color: MoneTokens.gold.withOpacity(0.3)),
                          ),
                          child: const Icon(Icons.shopping_cart_outlined, size: 18, color: MoneTokens.gold),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(s.nom, style: MoneFonts.serif(size: 16, color: Colors.white)),
                              Text('${s.ville.toUpperCase()} · ${s.region.toUpperCase()}',
                                style: MoneFonts.sans(size: 10, color: MoneTokens.steel, letterSpacing: 1)),
                              const SizedBox(height: 6),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(100),
                                child: LinearProgressIndicator(
                                  value: s.stockRatio / 100,
                                  minHeight: 4,
                                  backgroundColor: Colors.white.withOpacity(0.07),
                                  valueColor: AlwaysStoppedAnimation(
                                    s.stockRatio < 30 ? MoneTokens.redSoft : MoneTokens.gold),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(formatFCFA(s.caMois),
                              style: MoneFonts.mono(size: 11, color: MoneTokens.gold)),
                            const SizedBox(height: 4),
                            s.statut == StoreStatus.low
                              ? MonePill.red('Stock bas')
                              : s.statut == StoreStatus.closed
                                ? const MonePill(label: 'Fermé')
                                : MonePill.green('Actif'),
                          ],
                        ),
                      ]),
                    ),
                  );
                }),
                Padding(
                  padding: const EdgeInsets.all(18),
                  child: SizedBox(width: double.infinity,
                    child: MoneButton(
                      label: 'Ajouter un point de vente',
                      icon: Icons.add,
                      onPressed: _ouvrirFormulaireCreation,
                    )),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  final Color c;
  final String label;
  const _Legend(this.c, this.label);
  @override
  Widget build(BuildContext context) => Row(children: [
    Container(width: 8, height: 8, decoration: BoxDecoration(color: c, shape: BoxShape.circle)),
    const SizedBox(width: 4),
    Text(label, style: MoneFonts.sans(size: 9, color: MoneTokens.steel, letterSpacing: 1)),
  ]);
}

/// Feuille modale de création d'une boutique (nom, ville, région requis ;
/// chiffre d'affaires mensuel optionnel). Renvoie `true` via `Navigator.pop`
/// si la boutique a bien été créée.
class _FormulaireBoutique extends StatefulWidget {
  const _FormulaireBoutique();

  @override
  State<_FormulaireBoutique> createState() => _FormulaireBoutiqueState();
}

class _FormulaireBoutiqueState extends State<_FormulaireBoutique> {
  final _cleFormulaire = GlobalKey<FormState>();
  final _nom = TextEditingController();
  final _ville = TextEditingController();
  final _region = TextEditingController();
  final _caMois = TextEditingController();

  bool _envoiEnCours = false;

  @override
  void dispose() {
    _nom.dispose();
    _ville.dispose();
    _region.dispose();
    _caMois.dispose();
    super.dispose();
  }

  /// Valide les champs requis puis crée la boutique via le repository.
  Future<void> _soumettre() async {
    if (!_cleFormulaire.currentState!.validate()) return;
    setState(() => _envoiEnCours = true);
    try {
      await storeRepository.creer(
        nom: _nom.text.trim(),
        ville: _ville.text.trim(),
        region: _region.text.trim(),
        caMois: double.tryParse(_caMois.text.trim().replaceAll(',', '.')),
      );
      if (mounted) Navigator.pop(context, true);
    } catch (err) {
      if (!mounted) return;
      setState(() => _envoiEnCours = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(messageErreurApi(err),
            style: MoneFonts.sans(size: 13, color: Colors.white)),
          backgroundColor: MoneTokens.loss,
        ),
      );
    }
  }

  /// Champ de saisie stylé MONE (cf. login.dart §_champ).
  Widget _champ({
    required TextEditingController controleur,
    required String label,
    required IconData icone,
    bool requis = false,
    TextInputType? clavier,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controleur,
        style: MoneFonts.sans(size: 14, color: Colors.white),
        cursorColor: MoneTokens.gold,
        keyboardType: clavier,
        validator: requis
            ? (v) => (v == null || v.trim().isEmpty) ? 'Champ requis' : null
            : null,
        decoration: InputDecoration(
          filled: true,
          fillColor: Colors.white.withOpacity(0.04),
          labelText: label,
          labelStyle: MoneFonts.sans(size: 13, color: MoneTokens.steel),
          prefixIcon: Icon(icone, color: MoneTokens.steel, size: 18),
          errorStyle: MoneFonts.sans(size: 11, color: MoneTokens.redSoft),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.white.withOpacity(0.10)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: Colors.white.withOpacity(0.10)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: MoneTokens.gold),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final basClavier = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: basClavier),
      child: Container(
        decoration: const BoxDecoration(
          color: MoneTokens.ink,
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 22),
        child: Form(
          key: _cleFormulaire,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(100),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              eyebrow('Module 07'),
              const SizedBox(height: 6),
              Text('Nouveau point de vente',
                style: MoneFonts.serif(size: 22, weight: FontWeight.w600, color: Colors.white)),
              const SizedBox(height: 18),
              _champ(controleur: _nom, label: 'Nom de la boutique',
                icone: Icons.storefront_outlined, requis: true),
              _champ(controleur: _ville, label: 'Ville',
                icone: Icons.location_city_outlined, requis: true),
              _champ(controleur: _region, label: 'Région',
                icone: Icons.map_outlined, requis: true),
              _champ(controleur: _caMois, label: 'CA mensuel (FCFA) · optionnel',
                icone: Icons.payments_outlined,
                clavier: const TextInputType.numberWithOptions(decimal: true)),
              const SizedBox(height: 6),
              SizedBox(
                width: double.infinity,
                child: MoneButton(
                  label: _envoiEnCours ? 'Création…' : 'Créer la boutique',
                  icon: Icons.add,
                  onPressed: _envoiEnCours ? null : _soumettre,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
