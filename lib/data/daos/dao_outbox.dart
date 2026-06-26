part of '../local_db.dart';

/// Accès à la file de synchronisation générique (outbox pattern).
///
/// Le moteur de synchro :
///  1. lit les opérations en attente via [enAttente] (ordre d'arrivée) ;
///  2. les pousse vers l'API ;
///  3. supprime celles réussies via [supprimer] ;
///  4. reprogramme celles échouées via [marquerEchec] (back-off exponentiel).
@DriftAccessor(tables: [Outbox])
class DaoOutbox extends DatabaseAccessor<BaseLocale> with _$DaoOutboxMixin {
  DaoOutbox(super.db);

  /// Délai de base du back-off (doublé à chaque tentative).
  static const Duration _backoffBase = Duration(seconds: 30);

  /// Plafond du back-off pour éviter une attente indéfiniment longue.
  static const Duration _backoffMax = Duration(hours: 1);

  /// Dépose une opération de mutation dans la file ; renvoie son identifiant
  /// auto-incrémenté.
  Future<int> enregistrer({
    required String entite,
    required String entiteId,
    required String operation,
    required String payloadJson,
  }) =>
      into(outbox).insert(
        OutboxCompanion.insert(
          entite: entite,
          entiteId: entiteId,
          operation: operation,
          payloadJson: payloadJson,
        ),
      );

  /// Opérations à envoyer, de la plus ancienne à la plus récente.
  Future<List<OutboxData>> enAttente() =>
      (select(outbox)..orderBy([(o) => OrderingTerm(expression: o.enqueuedAt)]))
          .get();

  /// Supprime une opération (typiquement après un envoi réussi).
  Future<int> supprimer(int id) =>
      (delete(outbox)..where((o) => o.id.equals(id))).go();

  /// Marque une opération en échec : incrémente le compteur de tentatives,
  /// enregistre l'erreur et reprogramme `prochaineTentative` selon un back-off
  /// exponentiel plafonné. Renvoie le nombre de lignes affectées.
  Future<int> marquerEchec(int id, String erreur) async {
    final ligne =
        await (select(outbox)..where((o) => o.id.equals(id))).getSingleOrNull();
    if (ligne == null) return 0;

    final tentatives = ligne.tentatives + 1;
    final delai = _delaiBackoff(tentatives);
    return (update(outbox)..where((o) => o.id.equals(id))).write(
      OutboxCompanion(
        tentatives: Value(tentatives),
        derniereErreur: Value(erreur),
        prochaineTentative: Value(DateTime.now().add(delai)),
      ),
    );
  }

  /// Nombre d'opérations en attente dans la file.
  Future<int> compter() async {
    final compte = outbox.id.count();
    final requete = selectOnly(outbox)..addColumns([compte]);
    final ligne = await requete.getSingle();
    return ligne.read(compte) ?? 0;
  }

  /// Back-off exponentiel : `base * 2^(tentatives-1)`, plafonné à [_backoffMax].
  Duration _delaiBackoff(int tentatives) {
    final facteur = 1 << (tentatives - 1).clamp(0, 30);
    final millis = _backoffBase.inMilliseconds * facteur;
    if (millis >= _backoffMax.inMilliseconds || millis <= 0) {
      return _backoffMax;
    }
    return Duration(milliseconds: millis);
  }
}
