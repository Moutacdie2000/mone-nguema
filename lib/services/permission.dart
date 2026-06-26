import '../app_state.dart';
import '../models.dart';
import '../routes.dart';

/// Helper centralisé pour le contrôle d'accès basé sur le rôle (RBAC).
///
/// La matrice complète est documentée dans `docs/RBAC.md`.
/// Le serveur reste la source de vérité — ce helper n'est qu'une amélioration UX.
class Permission {
  /// Une route est-elle accessible pour le rôle courant ?
  static bool canAccess(String route) {
    final role = AppState.role;
    switch (route) {
      case AppRoutes.finances:
      case AppRoutes.personnel:
        return role != UserRole.employee;
      default:
        return true;
    }
  }

  /// Le rôle courant peut-il modifier/créer une ressource donnée ?
  ///
  /// Resources reconnues : `stock`, `finances`, `events`, `personnel`,
  /// `performances`, `stores`, `production`, `notifications`, `settings`,
  /// `users`, `types`.
  static bool canEdit(String resource) {
    final role = AppState.role;
    if (role == UserRole.admin) return true;

    switch (resource) {
      // Manager peut éditer stock, events, performances, stores, production
      case 'stock':
      case 'events':
      case 'performances':
      case 'stores':
      case 'production':
        return role == UserRole.manager;
      // Réservé à l'administrateur : formules, plan comptable, comptes
      // utilisateurs et types de référence.
      case 'finances':
      case 'personnel':
      case 'settings':
      case 'users':
      case 'types':
        return false;
      default:
        return false;
    }
  }

  /// Le rôle courant peut-il supprimer une ressource ?
  static bool canDelete(String resource) =>
      AppState.role == UserRole.admin;

  /// Texte affiché dans la SnackBar « Accès restreint ».
  static String restrictionMessage() {
    return switch (AppState.role) {
      UserRole.admin    => 'Action restreinte',
      UserRole.manager  => 'Réservé à l\'administrateur',
      UserRole.employee => 'Accès restreint · Employé',
    };
  }
}
