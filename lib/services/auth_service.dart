import 'package:drift/drift.dart' show Value;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../app_state.dart';
import '../data/api_client.dart';
import '../data/local_db.dart';
import '../models.dart';
import 'hash_password.dart';
import 'local_store.dart';

/// Identifiants du compte administrateur amorcé au premier lancement (A2-AUTH).
///
/// Partagés entre l'amorçage ([AuthService.assurerAdminParDefaut]) et l'écran
/// de connexion (pré-remplissage + affichage). Mot de passe à changer en prod.
class AdminParDefaut {
  AdminParDefaut._();

  static const String email = 'admin@mone-app.cm';
  static const String motDePasse = 'mone2026';
  static const String nom = 'Administrateur';
  static const String initiales = 'AD';
}

/// Service de session — Jalon 1 + Jalon 3.
///
/// Centralise la restauration, la connexion et la déconnexion.
/// La persistance du profil s'appuie sur [LocalStore] (SharedPreferences).
/// Le jeton JWT, lui, est conservé dans le coffre sécurisé
/// ([FlutterSecureStorage]) — voir le Jalon 3 dans `docs/HANDOFF.md`.
class AuthService {
  LocalStore? _magasinCache;

  /// Coffre sécurisé pour le jeton JWT (Keystore / Keychain).
  final FlutterSecureStorage _coffre = const FlutterSecureStorage();

  /// Clé de stockage du jeton dans le coffre.
  static const _kJwt = 'mone.jwt';

  /// Comptes de démonstration — mode mock, avant le backend réel.
  ///
  /// Mot de passe partagé `mone2026`. Permet de tester chaque rôle sans API.
  static const comptesDemo = <String,
      ({String motDePasse, UserRole role, String nom, String initiales})>{
    'm.nguema@mone-app.cm': (motDePasse: 'mone2026', role: UserRole.admin,    nom: 'M. Nguema',  initiales: 'MN'),
    'e.obiang@mone-app.cm': (motDePasse: 'mone2026', role: UserRole.manager,  nom: 'E. Obiang',  initiales: 'EO'),
    'ondo.k@mone-app.cm':   (motDePasse: 'mone2026', role: UserRole.employee, nom: 'Ondo K.',     initiales: 'OK'),
  };

  Future<LocalStore> get _magasin async => _magasinCache ??= await LocalStore.open();

  /// Recharge la session persistée dans [AppState].
  ///
  /// Renvoie `true` si une session existait — l'utilisateur reste donc
  /// connecté après un redémarrage de l'application.
  Future<bool> restaurerSession() async {
    final magasin = await _magasin;
    final role = magasin.loadRole();
    if (role == null) {
      AppState.connecte = false;
      return false;
    }
    AppState.role = role;
    final utilisateur = magasin.loadUser();
    if (utilisateur != null) {
      AppState.userName = utilisateur.name;
      AppState.userInitials = utilisateur.initials;
    }
    AppState.userId = await magasin.loadUserId();
    // Restaure le jeton sécurisé et l'arme sur le client API (synchro).
    final jeton = await _coffre.read(key: _kJwt);
    if (jeton != null) apiClient.setToken(jeton);
    AppState.connecte = true;
    return true;
  }

  /// Connecte l'utilisateur : met à jour [AppState] et persiste localement.
  ///
  /// [userId] (optionnel) est l'identifiant du compte en base locale ; il est
  /// persisté pour la future synchronisation (A2-AUTH).
  Future<void> connecter({
    required UserRole role,
    required String name,
    required String initials,
    String? userId,
  }) async {
    AppState.role = role;
    AppState.userName = name;
    AppState.userInitials = initials;
    AppState.userId = userId;
    AppState.connecte = true;
    final magasin = await _magasin;
    await magasin.saveRole(role);
    await magasin.saveUser(name: name, initials: initials);
    await magasin.saveUserId(userId);
  }

  /// Amorce un compte administrateur au premier lancement (A2-AUTH).
  ///
  /// Idempotent : n'insère l'admin que si la base ne contient encore aucun
  /// administrateur actif. Le compte est marqué `dirty: false` (purement local,
  /// pas à pousser vers le serveur).
  Future<void> assurerAdminParDefaut() async {
    if (await baseLocale.daoUtilisateurs.compterAdmins() > 0) return;
    final sel = HashMotDePasse.genererSel();
    await baseLocale.daoUtilisateurs.inserer(UtilisateursCompanion.insert(
      id: 'U-admin',
      email: AdminParDefaut.email.toLowerCase(),
      motDePasseHash: HashMotDePasse.derive(AdminParDefaut.motDePasse, sel),
      sel: sel,
      role: 'admin',
      nom: AdminParDefaut.nom,
      initiales: const Value(AdminParDefaut.initiales),
      dirty: const Value(false),
      updatedAt: Value(DateTime.now()),
    ));
  }

  /// Renvoie le jeton de session courant (JWT réel ou marqueur local), ou
  /// `null` s'il n'y en a pas. Exposé pour la future synchronisation.
  Future<String?> getToken() => _coffre.read(key: _kJwt);

  /// Authentifie via e-mail + mot de passe (Jalon 3).
  ///
  /// En [ApiClient.mockMode] (par défaut) : valide contre [comptesDemo].
  /// En mode réel : appelle `POST /auth/login` et lit le jeton + l'utilisateur.
  /// Renvoie `true` si la connexion réussit, `false` sinon (sans connecter).
  Future<bool> login(String email, String motDePasse) async {
    final identifiant = email.trim().toLowerCase();

    // Mode local-first (A2-AUTH) : authentification hors-ligne contre la
    // base Drift. Le « jeton » est un marqueur local en attendant la synchro.
    if (ApiClient.localMode) {
      final u = await baseLocale.daoUtilisateurs.parEmail(identifiant);
      if (u == null || !u.actif) return false;
      final empreinte = HashMotDePasse.derive(motDePasse, u.sel);
      if (!HashMotDePasse.egal(empreinte, u.motDePasseHash)) return false;
      await _enregistrerJeton('LOCAL-${u.id}');
      await connecter(
        role: _roleDepuis(u.role),
        name: u.nom,
        initials: u.initiales,
        userId: u.id,
      );
      return true;
    }

    if (ApiClient.mockMode) {
      final compte = comptesDemo[identifiant];
      if (compte != null && compte.motDePasse == motDePasse) {
        await _enregistrerJeton('JWT-MOCK-${compte.role.name}-${compte.initiales}');
        await connecter(
          role: compte.role,
          name: compte.nom,
          initials: compte.initiales,
        );
        return true;
      }
      // Tolérance de test : tout e-mail dont le mot de passe est `mone2026`
      // est accepté comme employé, pour faciliter les essais.
      if (motDePasse == 'mone2026' && identifiant.isNotEmpty) {
        await _enregistrerJeton('JWT-MOCK-employee-$identifiant');
        await connecter(
          role: UserRole.employee,
          name: identifiant,
          initials: _initialesDepuisEmail(identifiant),
        );
        return true;
      }
      return false;
    }

    // Mode réel — backend JWT.
    try {
      final json = await apiClient.post('/auth/login', body: {
        'email': email,
        'password': motDePasse,
      });
      final token = json['token'] as String?;
      final utilisateur = json['user'] as Map<String, dynamic>?;
      if (token == null || utilisateur == null) return false;
      await _enregistrerJeton(token);
      await connecter(
        role: _roleDepuisJson(utilisateur['role']),
        name: utilisateur['name'] as String? ?? 'Utilisateur',
        initials: utilisateur['initials'] as String? ?? '',
      );
      return true;
    } on ApiException {
      return false;
    }
  }

  /// Rafraîchit le jeton JWT (Jalon 3).
  ///
  /// En mode mock : aucune opération. En mode réel : `POST /auth/refresh`.
  Future<void> refreshToken() async {
    if (ApiClient.mockMode) return;
    try {
      final json = await apiClient.post('/auth/refresh', body: {});
      final token = json['token'] as String?;
      if (token != null) await _enregistrerJeton(token);
    } on ApiException {
      // Échec silencieux : la prochaine requête 401 déclenchera la reconnexion.
    }
  }

  /// Déconnecte : efface la session locale, le jeton sécurisé et [AppState].
  Future<void> deconnecter() async {
    final magasin = await _magasin;
    await magasin.clearAll();
    await _coffre.delete(key: _kJwt);
    apiClient.setToken(null);
    AppState.role = UserRole.admin;
    AppState.userName = 'M. Nguema';
    AppState.userInitials = 'MN';
    AppState.userId = null;
    AppState.connecte = false;
  }

  /// Persiste le jeton dans le coffre et l'arme sur le client API.
  Future<void> _enregistrerJeton(String token) async {
    await _coffre.write(key: _kJwt, value: token);
    apiClient.setToken(token);
  }

  /// Construit des initiales lisibles à partir d'un e-mail (fallback démo).
  String _initialesDepuisEmail(String email) {
    final local = email.split('@').first;
    final lettres = local.replaceAll(RegExp(r'[^a-zA-Z]'), '');
    if (lettres.isEmpty) return '··';
    return lettres.substring(0, lettres.length >= 2 ? 2 : 1).toUpperCase();
  }

  /// Traduit le rôle reçu de l'API (chaîne) vers [UserRole].
  UserRole _roleDepuisJson(Object? brut) => _roleDepuis(brut as String? ?? '');

  /// Traduit un rôle textuel (base locale ou API) vers [UserRole].
  /// Valeur inconnue → [UserRole.employee] (rôle le moins privilégié).
  UserRole _roleDepuis(String brut) {
    final nom = brut.toLowerCase();
    return UserRole.values.firstWhere(
      (r) => r.name == nom,
      orElse: () => UserRole.employee,
    );
  }
}

/// Singleton — accessible depuis main, login et settings.
final authService = AuthService();
