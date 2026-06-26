part of '../local_db.dart';

/// Accès aux comptes utilisateurs / fiches employé.
@DriftAccessor(tables: [Utilisateurs])
class DaoUtilisateurs extends DatabaseAccessor<BaseLocale>
    with _$DaoUtilisateursMixin {
  DaoUtilisateurs(super.db);

  /// Tous les utilisateurs (y compris désactivés), triés par nom.
  Future<List<Utilisateur>> lister() =>
      (select(utilisateurs)..orderBy([(u) => OrderingTerm(expression: u.nom)]))
          .get();

  /// Un utilisateur par identifiant, ou `null` s'il n'existe pas.
  Future<Utilisateur?> obtenir(String id) =>
      (select(utilisateurs)..where((u) => u.id.equals(id)))
          .getSingleOrNull();

  /// Un utilisateur par email (clé d'authentification), ou `null`.
  Future<Utilisateur?> parEmail(String email) =>
      (select(utilisateurs)..where((u) => u.email.equals(email)))
          .getSingleOrNull();

  /// Insère un utilisateur ; renvoie l'identifiant du compagnon.
  Future<int> inserer(UtilisateursCompanion compagnon) =>
      into(utilisateurs).insert(compagnon);

  /// Remplace intégralement un utilisateur (par sa clé primaire).
  Future<bool> modifier(UtilisateursCompanion compagnon) =>
      update(utilisateurs).replace(compagnon);

  /// Soft-delete : marque le compte comme inactif sans le supprimer.
  Future<int> desactiver(String id) =>
      (update(utilisateurs)..where((u) => u.id.equals(id)))
          .write(const UtilisateursCompanion(actif: Value(false)));

  /// Nombre d'administrateurs actifs (garde-fou pour l'auth).
  Future<int> compterAdmins() async {
    final compte = utilisateurs.id.count();
    final requete = selectOnly(utilisateurs)
      ..addColumns([compte])
      ..where(utilisateurs.role.equals('admin') &
          utilisateurs.actif.equals(true));
    final ligne = await requete.getSingle();
    return ligne.read(compte) ?? 0;
  }
}
