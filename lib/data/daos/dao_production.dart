part of '../local_db.dart';

/// Accès aux lots de production de l'atelier.
@DriftAccessor(tables: [LotsProduction])
class DaoProduction extends DatabaseAccessor<BaseLocale>
    with _$DaoProductionMixin {
  DaoProduction(super.db);

  /// Tous les lots, triés par libellé.
  Future<List<LotsProductionData>> lister() => (select(lotsProduction)
        ..orderBy([(l) => OrderingTerm(expression: l.libelle)]))
      .get();

  /// Un lot par identifiant, ou `null`.
  Future<LotsProductionData?> obtenir(String id) =>
      (select(lotsProduction)..where((l) => l.id.equals(id)))
          .getSingleOrNull();

  /// Insère un lot ; renvoie l'identifiant du compagnon.
  Future<int> inserer(LotsProductionCompanion compagnon) =>
      into(lotsProduction).insert(compagnon);

  /// Remplace intégralement un lot (par sa clé primaire).
  Future<bool> modifier(LotsProductionCompanion compagnon) =>
      update(lotsProduction).replace(compagnon);

  /// Suppression définitive.
  Future<int> supprimer(String id) =>
      (delete(lotsProduction)..where((l) => l.id.equals(id))).go();
}
