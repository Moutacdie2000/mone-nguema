import 'dart:convert';

import 'package:drift/drift.dart' show Value;

import '../../services/hash_password.dart';
import '../api_client.dart';
import '../local_db.dart';

/// Compte utilisateur exposé aux écrans (B2-USERS).
///
/// La table `Utilisateurs` fusionne le compte de connexion et la fiche employé.
/// Ce modèle de présentation n'expose **jamais** le hash ni le sel du mot de
/// passe — uniquement les champs affichables / éditables côté UI.
class CompteUtilisateur {
  final String id;
  final String nom;
  final String email;
  final String role; // 'admin' | 'manager' | 'employee'
  final String poste;
  final String telephone;
  final double salaireBase;
  final double performanceMois;
  final int points;
  final bool actif;

  const CompteUtilisateur({
    required this.id,
    required this.nom,
    required this.email,
    required this.role,
    required this.poste,
    required this.telephone,
    required this.salaireBase,
    required this.performanceMois,
    required this.points,
    required this.actif,
  });

  /// Initiales calculées à partir du nom (deux premières lettres des mots).
  String get initiales {
    final mots = nom.trim().split(RegExp(r'\s+')).where((m) => m.isNotEmpty);
    if (mots.isEmpty) return '??';
    if (mots.length == 1) {
      final seul = mots.first;
      return seul.substring(0, seul.length >= 2 ? 2 : 1).toUpperCase();
    }
    return '${mots.first[0]}${mots.elementAt(1)[0]}'.toUpperCase();
  }
}

/// Accès aux comptes utilisateurs (source des connexions).
///
/// En [ApiClient.localMode] (défaut) : lecture/écriture sur la base Drift via
/// `baseLocale.daoUtilisateurs`, chaque mutation déposant une opération dans
/// l'outbox de synchronisation (sans jamais y inscrire le hash). Sinon : mock
/// minimal en mémoire (aucune persistance).
class UserRepository {
  /// Cache mémoire utilisé uniquement hors mode local (mock simple).
  final List<CompteUtilisateur> _mock = [];

  /// Liste de tous les comptes actifs, triés par nom.
  Future<List<CompteUtilisateur>> liste() async {
    if (ApiClient.localMode) {
      final lignes = await baseLocale.daoUtilisateurs.lister();
      return lignes.where((u) => u.actif).map(_versCompte).toList();
    }
    await Future.delayed(const Duration(milliseconds: 120));
    return List.unmodifiable(_mock);
  }

  /// Crée un compte : tire un sel, dérive le hash, insère (`dirty: true`) puis
  /// enregistre une opération `create` dans l'outbox (sans le hash).
  Future<void> creer({
    required String nom,
    required String email,
    required String motDePasse,
    required String role,
    String poste = '',
    String telephone = '',
    double salaireBase = 0,
    double performanceMois = 0,
  }) async {
    final id = 'u-${DateTime.now().microsecondsSinceEpoch}';
    final courriel = email.trim().toLowerCase();
    final sel = HashMotDePasse.genererSel();
    final hash = HashMotDePasse.derive(motDePasse, sel);

    if (ApiClient.localMode) {
      await baseLocale.daoUtilisateurs.inserer(UtilisateursCompanion.insert(
        id: id,
        email: courriel,
        motDePasseHash: hash,
        sel: sel,
        role: role,
        nom: nom.trim(),
        poste: Value(poste.trim()),
        telephone: Value(telephone.trim()),
        salaireBase: Value(salaireBase),
        performanceMois: Value(performanceMois),
        dirty: const Value(true),
        updatedAt: Value(DateTime.now()),
      ));
      await _journaliser(
        entiteId: id,
        operation: 'create',
        nom: nom.trim(),
        email: courriel,
        role: role,
        poste: poste.trim(),
        telephone: telephone.trim(),
        salaireBase: salaireBase,
        performanceMois: performanceMois,
      );
      return;
    }

    _mock.add(CompteUtilisateur(
      id: id,
      nom: nom.trim(),
      email: courriel,
      role: role,
      poste: poste.trim(),
      telephone: telephone.trim(),
      salaireBase: salaireBase,
      performanceMois: performanceMois,
      points: 0,
      actif: true,
    ));
  }

  /// Modifie un compte existant. Si [motDePasse] est `null` ou vide, le hash et
  /// le sel actuels sont conservés ; sinon le mot de passe est re-haché avec un
  /// nouveau sel. Les champs hors-formulaire (points, badges, date de création)
  /// sont préservés.
  Future<void> modifier({
    required String id,
    required String nom,
    required String email,
    String? motDePasse,
    required String role,
    String poste = '',
    String telephone = '',
    double salaireBase = 0,
    double performanceMois = 0,
  }) async {
    final courriel = email.trim().toLowerCase();

    if (ApiClient.localMode) {
      final existant = await baseLocale.daoUtilisateurs.obtenir(id);
      if (existant == null) return;

      // Conserve le hash/sel sauf si un nouveau mot de passe est fourni.
      var hash = existant.motDePasseHash;
      var sel = existant.sel;
      if (motDePasse != null && motDePasse.isNotEmpty) {
        sel = HashMotDePasse.genererSel();
        hash = HashMotDePasse.derive(motDePasse, sel);
      }

      // `replace` exige la ligne complète : on repart de l'existant et on
      // n'écrase que les champs éditables.
      final compagnon = existant.toCompanion(false).copyWith(
            nom: Value(nom.trim()),
            email: Value(courriel),
            motDePasseHash: Value(hash),
            sel: Value(sel),
            role: Value(role),
            poste: Value(poste.trim()),
            telephone: Value(telephone.trim()),
            salaireBase: Value(salaireBase),
            performanceMois: Value(performanceMois),
            dirty: const Value(true),
            updatedAt: Value(DateTime.now()),
          );
      await baseLocale.daoUtilisateurs.modifier(compagnon);
      await _journaliser(
        entiteId: id,
        operation: 'update',
        nom: nom.trim(),
        email: courriel,
        role: role,
        poste: poste.trim(),
        telephone: telephone.trim(),
        salaireBase: salaireBase,
        performanceMois: performanceMois,
      );
      return;
    }

    final index = _mock.indexWhere((c) => c.id == id);
    if (index == -1) return;
    final ancien = _mock[index];
    _mock[index] = CompteUtilisateur(
      id: id,
      nom: nom.trim(),
      email: courriel,
      role: role,
      poste: poste.trim(),
      telephone: telephone.trim(),
      salaireBase: salaireBase,
      performanceMois: performanceMois,
      points: ancien.points,
      actif: ancien.actif,
    );
  }

  /// Désactive un compte (soft-delete) puis enregistre une opération `delete`
  /// dans l'outbox.
  Future<void> supprimer(String id) async {
    if (ApiClient.localMode) {
      await baseLocale.daoUtilisateurs.desactiver(id);
      await baseLocale.daoOutbox.enregistrer(
        entite: 'utilisateur',
        entiteId: id,
        operation: 'delete',
        payloadJson: jsonEncode({'id': id}),
      );
      return;
    }
    _mock.removeWhere((c) => c.id == id);
  }

  /// Dépose une opération de mutation dans l'outbox — **sans** le hash ni le
  /// sel, qui ne doivent jamais transiter en clair par la file de synchro.
  Future<void> _journaliser({
    required String entiteId,
    required String operation,
    required String nom,
    required String email,
    required String role,
    required String poste,
    required String telephone,
    required double salaireBase,
    required double performanceMois,
  }) async {
    await baseLocale.daoOutbox.enregistrer(
      entite: 'utilisateur',
      entiteId: entiteId,
      operation: operation,
      payloadJson: jsonEncode({
        'id': entiteId,
        'nom': nom,
        'email': email,
        'role': role,
        'poste': poste,
        'telephone': telephone,
        'salaire_base': salaireBase,
        'performance_mois': performanceMois,
      }),
    );
  }

  /// Mappe une ligne Drift [Utilisateur] vers le modèle de présentation.
  CompteUtilisateur _versCompte(Utilisateur u) => CompteUtilisateur(
        id: u.id,
        nom: u.nom,
        email: u.email,
        role: u.role,
        poste: u.poste,
        telephone: u.telephone,
        salaireBase: u.salaireBase,
        performanceMois: u.performanceMois,
        points: u.points,
        actif: u.actif,
      );
}

/// Singleton — accessible depuis les écrans sans injection.
final userRepository = UserRepository();
