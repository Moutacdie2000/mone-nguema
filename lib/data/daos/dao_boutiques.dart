part of '../local_db.dart';

/// Accès aux boutiques / points de vente.
@DriftAccessor(tables: [Boutiques])
class DaoBoutiques extends DatabaseAccessor<BaseLocale>
    with _$DaoBoutiquesMixin {
  DaoBoutiques(super.db);

  /// Toutes les boutiques, triées par nom.
  Future<List<Boutique>> lister() =>
      (select(boutiques)..orderBy([(b) => OrderingTerm(expression: b.nom)]))
          .get();

  /// Une boutique par identifiant, ou `null`.
  Future<Boutique?> obtenir(String id) =>
      (select(boutiques)..where((b) => b.id.equals(id))).getSingleOrNull();

  /// Insère une boutique ; renvoie l'identifiant du compagnon.
  Future<int> inserer(BoutiquesCompanion compagnon) =>
      into(boutiques).insert(compagnon);

  /// Remplace intégralement une boutique (par sa clé primaire).
  Future<bool> modifier(BoutiquesCompanion compagnon) =>
      update(boutiques).replace(compagnon);

  /// Suppression définitive (hard-delete).
  Future<int> supprimer(String id) =>
      (delete(boutiques)..where((b) => b.id.equals(id))).go();
}
