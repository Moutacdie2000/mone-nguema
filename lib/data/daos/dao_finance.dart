part of '../local_db.dart';

/// Accès aux périodes financières mensuelles.
@DriftAccessor(tables: [PeriodesFinance])
class DaoFinance extends DatabaseAccessor<BaseLocale> with _$DaoFinanceMixin {
  DaoFinance(super.db);

  /// Toutes les périodes, triées par mois croissant.
  Future<List<PeriodesFinanceData>> lister() => (select(periodesFinance)
        ..orderBy([(p) => OrderingTerm(expression: p.mois)]))
      .get();

  /// Une période par identifiant, ou `null`.
  Future<PeriodesFinanceData?> obtenir(String id) =>
      (select(periodesFinance)..where((p) => p.id.equals(id)))
          .getSingleOrNull();

  /// Insère une période ; renvoie l'identifiant du compagnon.
  Future<int> inserer(PeriodesFinanceCompanion compagnon) =>
      into(periodesFinance).insert(compagnon);

  /// Remplace intégralement une période (par sa clé primaire).
  Future<bool> modifier(PeriodesFinanceCompanion compagnon) =>
      update(periodesFinance).replace(compagnon);

  /// Suppression définitive.
  Future<int> supprimer(String id) =>
      (delete(periodesFinance)..where((p) => p.id.equals(id))).go();
}
