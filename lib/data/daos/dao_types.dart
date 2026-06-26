part of '../local_db.dart';

/// Accès au référentiel typé (listes de valeurs paramétrables).
@DriftAccessor(tables: [TypeItems])
class DaoTypes extends DatabaseAccessor<BaseLocale> with _$DaoTypesMixin {
  DaoTypes(super.db);

  /// Items actifs d'une catégorie, triés par ordre croissant.
  Future<List<TypeItem>> parCategorie(String categorie) =>
      (select(typeItems)
            ..where((t) => t.categorie.equals(categorie) & t.actif.equals(true))
            ..orderBy([(t) => OrderingTerm(expression: t.ordre)]))
          .get();

  /// Tous les items (toutes catégories, actifs et inactifs), triés par
  /// catégorie puis ordre.
  Future<List<TypeItem>> lister() => (select(typeItems)
        ..orderBy([
          (t) => OrderingTerm(expression: t.categorie),
          (t) => OrderingTerm(expression: t.ordre),
        ]))
      .get();

  /// Insère un item ; renvoie l'identifiant du compagnon.
  Future<int> inserer(TypeItemsCompanion compagnon) =>
      into(typeItems).insert(compagnon);

  /// Remplace intégralement un item (par sa clé primaire).
  Future<bool> modifier(TypeItemsCompanion compagnon) =>
      update(typeItems).replace(compagnon);

  /// Suppression définitive.
  Future<int> supprimer(String id) =>
      (delete(typeItems)..where((t) => t.id.equals(id))).go();
}
