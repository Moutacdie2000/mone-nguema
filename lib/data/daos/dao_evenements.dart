part of '../local_db.dart';

/// Accès aux évènements de l'agenda.
@DriftAccessor(tables: [Evenements])
class DaoEvenements extends DatabaseAccessor<BaseLocale>
    with _$DaoEvenementsMixin {
  DaoEvenements(super.db);

  /// Tous les évènements, triés par jour croissant.
  Future<List<Evenement>> lister() =>
      (select(evenements)..orderBy([(e) => OrderingTerm(expression: e.jour)]))
          .get();

  /// Un évènement par identifiant, ou `null`.
  Future<Evenement?> obtenir(String id) =>
      (select(evenements)..where((e) => e.id.equals(id))).getSingleOrNull();

  /// Insère un évènement ; renvoie l'identifiant du compagnon.
  Future<int> inserer(EvenementsCompanion compagnon) =>
      into(evenements).insert(compagnon);

  /// Remplace intégralement un évènement (par sa clé primaire).
  Future<bool> modifier(EvenementsCompanion compagnon) =>
      update(evenements).replace(compagnon);

  /// Suppression définitive.
  Future<int> supprimer(String id) =>
      (delete(evenements)..where((e) => e.id.equals(id))).go();
}
