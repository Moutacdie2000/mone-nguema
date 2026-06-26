import 'package:flutter/material.dart';

import '../data/repositories/types_repository.dart';
import '../services/permission.dart';
import '../theme.dart';
import '../widgets/app_shell.dart';
import '../widgets/form_entite.dart';
import '../widgets/shared.dart';

/// Écran « Paramètres → Types » : édition des taxonomies admin-définissables
/// qui alimentent les menus déroulants de l'application (moyens de paiement,
/// types d'évènement, unités de stock, postes, badges, etc.).
///
/// Sous-écran (présenté via [DetailScaffold]). Les actions d'écriture ne sont
/// visibles que pour un administrateur ([Permission.canEdit] sur `types`).
class TypesScreen extends StatefulWidget {
  const TypesScreen({super.key});

  @override
  State<TypesScreen> createState() => _TypesScreenState();
}

class _TypesScreenState extends State<TypesScreen> {
  /// Permet de forcer le rechargement de tous les [FutureBuilder] de sections
  /// après une mutation (la clé change → l'arbre est reconstruit).
  Key _cleListe = UniqueKey();

  bool get _peutEditer => Permission.canEdit('types');

  void _recharger() => setState(() => _cleListe = UniqueKey());

  /// Couleur d'accent associée au jeton de couleur stocké ([code]).
  Color _couleurDepuisCode(String? code) => switch (code) {
        'gold' => MoneTokens.gold,
        'blue' => MoneTokens.blueLight,
        'red' => MoneTokens.redSoft,
        'green' => MoneTokens.greenSoft,
        'steel' => MoneTokens.steel,
        _ => MoneTokens.steel,
      };

  /// Options de couleur proposées dans le formulaire (libellés français).
  List<OptionMenu> get _optionsCouleur => const [
        OptionMenu(valeur: 'gold', libelle: 'Or', couleur: MoneTokens.gold),
        OptionMenu(valeur: 'blue', libelle: 'Bleu', couleur: MoneTokens.blueLight),
        OptionMenu(valeur: 'red', libelle: 'Rouge', couleur: MoneTokens.redSoft),
        OptionMenu(valeur: 'green', libelle: 'Vert', couleur: MoneTokens.greenSoft),
        OptionMenu(valeur: 'steel', libelle: 'Gris acier', couleur: MoneTokens.steel),
      ];

  /// Champs du formulaire de création/édition d'une valeur de taxonomie.
  List<ChampForm> get _champs => [
        const ChampTexte(cle: 'libelle', label: 'Libellé', requis: true),
        ChampMenu(
          cle: 'couleur',
          label: 'Couleur (optionnel)',
          options: _optionsCouleur,
        ),
      ];

  /// Ouvre le formulaire de création d'une valeur dans la catégorie [cle].
  Future<void> _ouvrirCreation(String cle, String libelleCategorie) async {
    final cree = await ouvrirFormulaireEntite(
      context: context,
      eyebrow: libelleCategorie,
      titre: 'Nouvelle valeur',
      champs: _champs,
      onSubmit: (valeurs) => typeRepository.creer(
        categorie: cle,
        libelle: valeurs['libelle'] ?? '',
        couleur: (valeurs['couleur'] ?? '').isEmpty ? null : valeurs['couleur'],
      ),
    );
    if (cree == true && mounted) {
      _recharger();
      messageSucces(context, 'Valeur ajoutée');
    }
  }

  /// Ouvre le formulaire d'édition pré-rempli pour la valeur [ref].
  Future<void> _ouvrirEdition(
    String cle,
    String libelleCategorie,
    TypeRef ref,
  ) async {
    final modifie = await ouvrirFormulaireEntite(
      context: context,
      eyebrow: libelleCategorie,
      titre: 'Modifier la valeur',
      champs: _champs,
      valeursInitiales: {
        'libelle': ref.libelle,
        if (ref.couleur != null) 'couleur': ref.couleur!,
      },
      onSubmit: (valeurs) => typeRepository.modifier(
        id: ref.id,
        categorie: cle,
        libelle: valeurs['libelle'] ?? '',
        couleur: (valeurs['couleur'] ?? '').isEmpty ? null : valeurs['couleur'],
        ordre: ref.ordre,
      ),
    );
    if (modifie == true && mounted) {
      _recharger();
      messageSucces(context, 'Valeur modifiée');
    }
  }

  /// Demande confirmation puis supprime la valeur [ref].
  Future<void> _supprimer(TypeRef ref) async {
    final confirme = await confirmerSuppression(context, libelle: ref.libelle);
    if (!confirme) return;
    await typeRepository.supprimer(ref.id);
    if (!mounted) return;
    _recharger();
    messageSucces(context, 'Valeur supprimée');
  }

  /// Propose édition/suppression via une feuille d'actions (appui long).
  Future<void> _menuContextuel(
    String cle,
    String libelleCategorie,
    TypeRef ref,
  ) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: MoneTokens.ink,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (contexteFeuille) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(100),
              ),
            ),
            const SizedBox(height: 8),
            ListTile(
              leading: const Icon(Icons.edit_outlined, color: MoneTokens.gold),
              title: Text('Modifier',
                  style: MoneFonts.sans(size: 14, color: Colors.white)),
              onTap: () => Navigator.pop(contexteFeuille, 'edit'),
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, color: MoneTokens.redSoft),
              title: Text('Supprimer',
                  style: MoneFonts.sans(size: 14, color: MoneTokens.redSoft)),
              onTap: () => Navigator.pop(contexteFeuille, 'delete'),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (action == 'edit') {
      await _ouvrirEdition(cle, libelleCategorie, ref);
    } else if (action == 'delete') {
      await _supprimer(ref);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DetailScaffold(
      ctx: 'Paramètres · Types',
      child: SafeArea(
        top: false,
        child: ListView(
          key: _cleListe,
          padding: const EdgeInsets.only(top: 100, bottom: 32),
          children: [
            const PageHeader(
              eyebrowText: 'Taxonomies paramétrables',
              title: 'Types',
              subtitle: 'Valeurs des menus déroulants',
            ),
            for (final categorie in CategoriesType.toutes)
              _SectionType(
                cle: categorie.cle,
                libelle: categorie.libelle,
                peutEditer: _peutEditer,
                couleurDepuisCode: _couleurDepuisCode,
                onAjouter: () => _ouvrirCreation(categorie.cle, categorie.libelle),
                onMenu: (ref) =>
                    _menuContextuel(categorie.cle, categorie.libelle, ref),
              ),
          ],
        ),
      ),
    );
  }
}

/// Section d'une catégorie : en-tête + liste de ses valeurs (ou état vide).
class _SectionType extends StatelessWidget {
  final String cle;
  final String libelle;
  final bool peutEditer;
  final Color Function(String?) couleurDepuisCode;
  final VoidCallback onAjouter;
  final void Function(TypeRef ref) onMenu;

  const _SectionType({
    required this.cle,
    required this.libelle,
    required this.peutEditer,
    required this.couleurDepuisCode,
    required this.onAjouter,
    required this.onMenu,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(libelle),
        FutureBuilder<List<TypeRef>>(
          future: typeRepository.parCategorie(cle),
          builder: (context, snap) {
            if (snap.connectionState != ConnectionState.done) {
              return const MoneLoading(taille: 36, message: '');
            }
            if (snap.hasError) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: MoneErrorView(message: messageErreurApi(snap.error)),
              );
            }
            final valeurs = snap.data ?? const <TypeRef>[];
            if (valeurs.isEmpty) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18),
                child: MoneEmptyState(
                  titre: 'Aucune valeur',
                  sousTitre: 'Aucune entrée définie pour « $libelle ».',
                  labelAction: peutEditer ? 'Ajouter une valeur' : null,
                  onAction: peutEditer ? onAjouter : null,
                ),
              );
            }
            return Column(
              children: [
                ...valeurs.map((ref) => Padding(
                      padding: const EdgeInsets.fromLTRB(18, 0, 18, 8),
                      child: GestureDetector(
                        onLongPress: peutEditer ? () => onMenu(ref) : null,
                        child: MoneCard(
                        padding: const EdgeInsets.all(12),
                        onTap: peutEditer ? () => onMenu(ref) : null,
                        child: Row(children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: ref.couleur != null
                                  ? couleurDepuisCode(ref.couleur)
                                  : Colors.white.withOpacity(0.12),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.15),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(ref.libelle,
                                style: MoneFonts.sans(
                                    size: 14, color: Colors.white)),
                          ),
                          const SizedBox(width: 10),
                          Text(ref.code,
                              style: MoneFonts.mono(
                                  size: 11, color: MoneTokens.steel)),
                          if (peutEditer) ...[
                            const SizedBox(width: 8),
                            const Icon(Icons.more_horiz,
                                size: 16, color: MoneTokens.steel),
                          ],
                        ]),
                      ),
                      ),
                    )),
                if (peutEditer)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 2, 18, 4),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: MoneButton(
                        label: 'Ajouter',
                        icon: Icons.add,
                        primary: false,
                        onPressed: onAjouter,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
