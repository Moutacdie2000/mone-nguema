import 'dart:convert';

import 'package:drift/drift.dart' show Value;

import '../api_client.dart';
import '../local_db.dart';

/// Référence typée exposée aux écrans : valeur d'une taxonomie paramétrable
/// (moyen de paiement, type d'évènement, unité de stock, etc.).
///
/// [code] est le slug stable de la valeur (clé technique réutilisée dans les
/// menus déroulants) ; [libelle] est le texte affiché à l'utilisateur.
class TypeRef {
  final String id;
  final String code;
  final String libelle;
  final String? couleur;
  final int ordre;

  const TypeRef({
    required this.id,
    required this.code,
    required this.libelle,
    this.couleur,
    required this.ordre,
  });
}

/// Catégories de taxonomie connues du référentiel typé.
///
/// [toutes] énumère, dans l'ordre d'affichage, chaque catégorie avec son
/// libellé français — utilisé pour bâtir les sections de l'écran « Types ».
class CategoriesType {
  CategoriesType._();

  static const moyenPaiement = 'moyen_paiement';
  static const typeEvenement = 'type_evenement';
  static const categorieStock = 'categorie_stock';
  static const uniteStock = 'unite_stock';
  static const poste = 'poste';
  static const badge = 'badge';
  static const statutProduction = 'statut_production';

  /// Liste ordonnée des catégories (clé technique + libellé d'affichage).
  static const toutes = <({String cle, String libelle})>[
    (cle: moyenPaiement, libelle: 'Moyens de paiement'),
    (cle: typeEvenement, libelle: 'Types d\'événement'),
    (cle: categorieStock, libelle: 'Catégories de stock'),
    (cle: uniteStock, libelle: 'Unités de stock'),
    (cle: poste, libelle: 'Postes'),
    (cle: badge, libelle: 'Badges'),
    (cle: statutProduction, libelle: 'Statuts de production'),
  ];
}

/// Accès aux taxonomies admin-définissables (référentiel typé).
///
/// En [ApiClient.localMode] (défaut) : lecture/écriture sur la base Drift via
/// `baseLocale.daoTypes`, chaque mutation déposant une opération dans l'outbox
/// de synchronisation. Sinon : mock minimal en mémoire (aucune persistance).
class TypesRepository {
  /// Cache mémoire utilisé uniquement hors mode local (mock simple).
  final Map<String, List<TypeRef>> _mock = {};

  /// Valeurs actives d'une catégorie, triées par ordre croissant.
  Future<List<TypeRef>> parCategorie(String categorie) async {
    if (ApiClient.localMode) {
      final items = await baseLocale.daoTypes.parCategorie(categorie);
      return items.map(_versRef).toList();
    }
    await Future.delayed(const Duration(milliseconds: 120));
    return List.unmodifiable(_mock[categorie] ?? const <TypeRef>[]);
  }

  /// Toutes les valeurs, toutes catégories confondues.
  Future<List<TypeRef>> liste() async {
    if (ApiClient.localMode) {
      final items = await baseLocale.daoTypes.lister();
      return items.map(_versRef).toList();
    }
    await Future.delayed(const Duration(milliseconds: 120));
    return List.unmodifiable(_mock.values.expand((e) => e));
  }

  /// Crée une nouvelle valeur dans une catégorie.
  ///
  /// La clé technique ([TypeItem.valeur]) est dérivée automatiquement du
  /// [libelle] (slug). En cas de collision sur la clé unique
  /// {categorie, valeur}, un suffixe garantit l'unicité.
  Future<void> creer({
    required String categorie,
    required String libelle,
    String? couleur,
    int ordre = 0,
  }) async {
    final id = 't-${DateTime.now().microsecondsSinceEpoch}';
    final valeur = await _valeurUnique(categorie, _slug(libelle));

    if (ApiClient.localMode) {
      final maintenant = DateTime.now();
      await baseLocale.daoTypes.inserer(TypeItemsCompanion.insert(
        id: id,
        categorie: categorie,
        valeur: valeur,
        libelle: libelle,
        couleur: Value(couleur),
        ordre: Value(ordre),
        actif: const Value(true),
        updatedAt: Value(maintenant),
        dirty: const Value(true),
      ));
      await _journaliser('create', id, {
        'id': id,
        'categorie': categorie,
        'valeur': valeur,
        'libelle': libelle,
        'couleur': couleur,
        'ordre': ordre,
        'actif': true,
      });
      return;
    }

    final liste = _mock.putIfAbsent(categorie, () => <TypeRef>[]);
    liste.add(TypeRef(
      id: id,
      code: valeur,
      libelle: libelle,
      couleur: couleur,
      ordre: ordre,
    ));
  }

  /// Modifie une valeur existante (libellé, couleur, ordre).
  ///
  /// La clé technique est régénérée à partir du nouveau [libelle] tout en
  /// préservant l'unicité {categorie, valeur}.
  Future<void> modifier({
    required String id,
    required String categorie,
    required String libelle,
    String? couleur,
    int ordre = 0,
  }) async {
    if (ApiClient.localMode) {
      // `daoTypes.modifier` remplace intégralement la ligne : on reconstruit
      // donc un compagnon complet en repartant de l'état persisté.
      final existant =
          (await baseLocale.daoTypes.lister()).where((t) => t.id == id);
      final actuel = existant.isEmpty ? null : existant.first;
      final valeur = await _valeurUnique(
        categorie,
        _slug(libelle),
        idIgnore: id,
      );

      await baseLocale.daoTypes.modifier(TypeItemsCompanion(
        id: Value(id),
        categorie: Value(categorie),
        valeur: Value(valeur),
        libelle: Value(libelle),
        couleur: Value(couleur),
        ordre: Value(ordre),
        actif: Value(actuel?.actif ?? true),
        updatedAt: Value(DateTime.now()),
        dirty: const Value(true),
      ));
      await _journaliser('update', id, {
        'id': id,
        'categorie': categorie,
        'valeur': valeur,
        'libelle': libelle,
        'couleur': couleur,
        'ordre': ordre,
        'actif': actuel?.actif ?? true,
      });
      return;
    }

    final liste = _mock[categorie];
    if (liste == null) return;
    final index = liste.indexWhere((t) => t.id == id);
    if (index == -1) return;
    liste[index] = TypeRef(
      id: id,
      code: _slug(libelle),
      libelle: libelle,
      couleur: couleur,
      ordre: ordre,
    );
  }

  /// Supprime définitivement une valeur.
  Future<void> supprimer(String id) async {
    if (ApiClient.localMode) {
      await baseLocale.daoTypes.supprimer(id);
      await _journaliser('delete', id, {'id': id});
      return;
    }

    for (final liste in _mock.values) {
      liste.removeWhere((t) => t.id == id);
    }
  }

  // ────────────────────────────── Helpers privés ─────────────────────────────

  /// Convertit une ligne Drift en référence exposée aux écrans.
  TypeRef _versRef(TypeItem item) => TypeRef(
        id: item.id,
        code: item.valeur,
        libelle: item.libelle,
        couleur: item.couleur,
        ordre: item.ordre,
      );

  /// Dépose la mutation dans la file de synchronisation (outbox).
  Future<void> _journaliser(
    String operation,
    String id,
    Map<String, dynamic> payload,
  ) {
    return baseLocale.daoOutbox.enregistrer(
      entite: 'type',
      entiteId: id,
      operation: operation,
      payloadJson: jsonEncode(payload),
    );
  }

  /// Slug d'un libellé : minuscules, sans accents, espaces → `_`.
  /// Ex. « Mobile Money » → `mobile_money`, « Crédit » → `credit`.
  String _slug(String libelle) {
    final minuscule = libelle.trim().toLowerCase();
    final sansAccents = _retirerAccents(minuscule);
    final remplace = sansAccents.replaceAll(RegExp(r'[^a-z0-9]+'), '_');
    return remplace.replaceAll(RegExp(r'^_+|_+$'), '');
  }

  /// Remplace les caractères accentués courants par leur équivalent ASCII.
  String _retirerAccents(String texte) {
    const correspondances = {
      'à': 'a', 'â': 'a', 'ä': 'a', 'á': 'a', 'ã': 'a',
      'ç': 'c',
      'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e',
      'î': 'i', 'ï': 'i', 'í': 'i', 'ì': 'i',
      'ô': 'o', 'ö': 'o', 'ó': 'o', 'ò': 'o', 'õ': 'o',
      'ù': 'u', 'û': 'u', 'ü': 'u', 'ú': 'u',
      'ÿ': 'y',
      'ñ': 'n',
    };
    final tampon = StringBuffer();
    for (final caractere in texte.split('')) {
      tampon.write(correspondances[caractere] ?? caractere);
    }
    return tampon.toString();
  }

  /// Garantit l'unicité de [valeur] dans [categorie] (clé unique Drift).
  /// Ajoute un suffixe numérique en cas de collision ; [idIgnore] exclut la
  /// ligne en cours de modification. Repli sur un slug horodaté si vide.
  Future<String> _valeurUnique(
    String categorie,
    String slug, {
    String? idIgnore,
  }) async {
    var base = slug.isEmpty ? 't-${DateTime.now().microsecondsSinceEpoch}' : slug;
    if (!ApiClient.localMode) return base;

    final existants = (await baseLocale.daoTypes.lister())
        .where((t) => t.categorie == categorie && t.id != idIgnore)
        .map((t) => t.valeur)
        .toSet();

    if (!existants.contains(base)) return base;
    var suffixe = 2;
    while (existants.contains('${base}_$suffixe')) {
      suffixe++;
    }
    return '${base}_$suffixe';
  }
}

/// Singleton — accessible depuis les écrans sans injection.
final typeRepository = TypesRepository();
