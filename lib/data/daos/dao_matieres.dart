part of '../local_db.dart';

/// Accès aux matières premières (stock) et à leurs mouvements.
@DriftAccessor(tables: [Matieres, MouvementsStock])
class DaoMatieres extends DatabaseAccessor<BaseLocale>
    with _$DaoMatieresMixin {
  DaoMatieres(super.db);

  /// Matières actives uniquement (les archivées sont masquées), triées par nom.
  Future<List<Matiere>> lister() => (select(matieres)
        ..where((m) => m.estActif.equals(true))
        ..orderBy([(m) => OrderingTerm(expression: m.nom)]))
      .get();

  /// Une matière par identifiant, ou `null`.
  Future<Matiere?> obtenir(String id) =>
      (select(matieres)..where((m) => m.id.equals(id))).getSingleOrNull();

  /// Insère une matière ; renvoie l'identifiant du compagnon.
  Future<int> inserer(MatieresCompanion compagnon) =>
      into(matieres).insert(compagnon);

  /// Remplace intégralement une matière (par sa clé primaire).
  Future<bool> modifier(MatieresCompanion compagnon) =>
      update(matieres).replace(compagnon);

  /// Soft-delete : archive la matière (pas de suppression physique).
  Future<int> desactiver(String id) =>
      (update(matieres)..where((m) => m.id.equals(id)))
          .write(const MatieresCompanion(estActif: Value(false)));

  /// Mouvements d'une matière, du plus récent au plus ancien.
  Future<List<MouvementsStockData>> mouvements(String matiereId) =>
      (select(mouvementsStock)
            ..where((mv) => mv.matiereId.equals(matiereId))
            ..orderBy([
              (mv) => OrderingTerm(
                    expression: mv.faitLe,
                    mode: OrderingMode.desc,
                  ),
            ]))
          .get();

  /// Enregistre un mouvement de stock ; renvoie l'identifiant du compagnon.
  Future<int> ajouterMouvement(MouvementsStockCompanion compagnon) =>
      into(mouvementsStock).insert(compagnon);
}
