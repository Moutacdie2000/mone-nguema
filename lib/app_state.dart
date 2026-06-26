import 'models.dart';

/// État global minimaliste — rôle de la session.
/// Mis à jour par l'écran de connexion ; lu par les écrans (drawer, etc.).
/// Pour la production, remplacer par Provider / Riverpod / Bloc.
class AppState {
  static UserRole role = UserRole.admin;
  static String userName = 'M. Nguema';
  static String userInitials = 'MN';

  /// Identifiant du compte connecté (UUID local Drift), pour la future synchro.
  /// `null` tant qu'aucune session locale n'est active.
  static String? userId;

  /// Vrai si une session est active (connexion ou restauration locale — Jalon 1).
  static bool connecte = false;

  /// Connectivité réelle au backend, mise à jour par [SyncService].
  /// Reflète le résultat du dernier `GET /health` ; alimente l'indicateur
  /// connecté / hors-ligne du header.
  static bool enLigne = false;

  /// Mode hors-ligne simulé pour la caisse (Jalon 8) — bascule manuelle de démo.
  /// N'est plus utilisé pour bloquer la synchronisation (la connexion réelle
  /// décide) ; conservé pour l'interrupteur de démonstration des paramètres.
  static bool horsLigne = false;
}
