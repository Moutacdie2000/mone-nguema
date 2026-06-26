import 'package:shared_preferences/shared_preferences.dart';
import '../models.dart';

/// Persistance locale légère (SharedPreferences).
///
/// Pour les données sensibles (JWT, refresh token), utiliser plutôt
/// `flutter_secure_storage` au Jalon 3 — voir `docs/HANDOFF.md`.
class LocalStore {
  static const _kRole = 'mone.session.role';
  static const _kUserName = 'mone.session.user_name';
  static const _kUserInitials = 'mone.session.user_initials';
  static const _kUserId = 'mone.session.user_id';

  final SharedPreferences _prefs;
  LocalStore._(this._prefs);

  static Future<LocalStore> open() async {
    final prefs = await SharedPreferences.getInstance();
    return LocalStore._(prefs);
  }

  // ── Rôle ────────────────────────────────────────────────────

  Future<void> saveRole(UserRole role) =>
      _prefs.setString(_kRole, role.name);

  UserRole? loadRole() {
    final raw = _prefs.getString(_kRole);
    if (raw == null) return null;
    return UserRole.values.firstWhere(
      (r) => r.name == raw,
      orElse: () => UserRole.admin,
    );
  }

  // ── User ────────────────────────────────────────────────────

  Future<void> saveUser({required String name, required String initials}) async {
    await _prefs.setString(_kUserName, name);
    await _prefs.setString(_kUserInitials, initials);
  }

  ({String name, String initials})? loadUser() {
    final n = _prefs.getString(_kUserName);
    final i = _prefs.getString(_kUserInitials);
    if (n == null || i == null) return null;
    return (name: n, initials: i);
  }

  // ── Identifiant de compte (synchro) ─────────────────────────

  /// Persiste l'identifiant du compte connecté (UUID local). `null` l'efface.
  Future<void> saveUserId(String? userId) async {
    if (userId == null) {
      await _prefs.remove(_kUserId);
    } else {
      await _prefs.setString(_kUserId, userId);
    }
  }

  /// Relit l'identifiant du compte persisté, ou `null` s'il est absent.
  Future<String?> loadUserId() async => _prefs.getString(_kUserId);

  // ── Logout ──────────────────────────────────────────────────

  Future<void> clearAll() async {
    await _prefs.remove(_kRole);
    await _prefs.remove(_kUserName);
    await _prefs.remove(_kUserInitials);
    await _prefs.remove(_kUserId);
  }
}
