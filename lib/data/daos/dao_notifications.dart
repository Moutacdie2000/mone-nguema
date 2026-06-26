part of '../local_db.dart';

/// Accès aux notifications applicatives.
@DriftAccessor(tables: [Notifications])
class DaoNotifications extends DatabaseAccessor<BaseLocale>
    with _$DaoNotificationsMixin {
  DaoNotifications(super.db);

  /// Toutes les notifications, de la plus récente à la plus ancienne.
  Future<List<Notification>> lister() => (select(notifications)
        ..orderBy([
          (n) => OrderingTerm(expression: n.le, mode: OrderingMode.desc),
        ]))
      .get();

  /// Insère une notification ; renvoie l'identifiant du compagnon.
  Future<int> inserer(NotificationsCompanion compagnon) =>
      into(notifications).insert(compagnon);

  /// Suppression définitive.
  Future<int> supprimer(String id) =>
      (delete(notifications)..where((n) => n.id.equals(id))).go();

  /// Marque toutes les notifications comme lues.
  Future<int> marquerToutLu() => update(notifications)
      .write(const NotificationsCompanion(lu: Value(true)));

  /// Nombre de notifications non lues.
  Future<int> compterNonLues() async {
    final compte = notifications.id.count();
    final requete = selectOnly(notifications)
      ..addColumns([compte])
      ..where(notifications.lu.equals(false));
    final ligne = await requete.getSingle();
    return ligne.read(compte) ?? 0;
  }
}
