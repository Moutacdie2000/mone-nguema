
# Feuille de route — Implémentation MONE Nguema

Cette feuille de route est conçue pour un agent de codage (Claude Code) ou un développeur Flutter qui prend le relais du prototype. Chaque jalon est **autonome, testable, et livre une valeur visible**.

---

## État initial (déjà livré)

✅ Charte graphique complète (`lib/theme.dart`)
✅ 21 écrans navigables avec données seed (`lib/screens/`)
✅ Drawer + topbar + bottom nav (`lib/widgets/app_shell.dart`)
✅ Carte du Cameroun en CustomPaint (`lib/widgets/cameroon_map.dart`)
✅ Algorithme paie + tests témoins A et B (`lib/services/payroll.dart`)
✅ Stub WhatsApp Twilio (`lib/services/whatsapp.dart`)
✅ Modèles métier (`lib/models.dart`) et seed (`lib/data/seed.dart`)
✅ RBAC visuel (cadenas sur Finances/Personnel pour employé)
✅ AppState global minimaliste (`lib/app_state.dart`)
✅ Configuration Android (manifest, build.gradle)

---

## Jalon 1 — Persistance locale (1 jour)

**Objectif :** survivre à un redémarrage de l'app sans reperdre la session.

- [x] Créer `lib/services/local_store.dart` — wrapper `shared_preferences`
  - `Future<void> saveRole(UserRole role)`
  - `Future<UserRole?> loadRole()`
  - `Future<void> saveUser({required String name, required String initials})`
  - `Future<({String name, String initials})?> loadUser()`
- [x] Charger `AppState.role` au démarrage dans `main.dart`
- [x] Persister via `local_store` quand `LoginScreen` valide le rôle
- [x] Ajouter `lib/services/auth_service.dart` avec `logout()`/`deconnecter()` qui efface tout
- [x] Bouton « Se déconnecter » dans `SettingsScreen` → appelle `deconnecter()` → revient à login
- [x] Test : `test/local_store_test.dart` + `test/auth_service_test.dart` (mock SharedPreferences)

**Définition de fini :** killer + relancer l'app garde l'utilisateur connecté.

---

## Jalon 2 — Couche réseau (2 jours)

**Objectif :** brancher les écrans sur une vraie API REST.

- [x] `lib/data/api_client.dart` — voir `docs/API_CONTRACTS.md`
- [x] `lib/data/repositories/` — un fichier par module :
  - `stock_repository.dart`
  - `finance_repository.dart`
  - `employee_repository.dart`
  - `event_repository.dart`
  - `store_repository.dart`
  - `chat_repository.dart`
  - `production_repository.dart` _(reste à faire — l'écran Production utilise encore des données en dur)_
- [x] Remplacer `Seed.X` par appels repo dans les écrans (6 modules : stock, finances, personnel, calendrier, chat, points de vente)
- [x] Gestion d'erreur unifiée : widget `MoneErrorView` (état vide + bouton réessayer)
- [x] Indicateur de chargement : widget `MoneLoading` (animation de couronne dorée tournante)

> **Mode mock** : repos branchés sur `ApiClient.mockMode` (données `Seed`). Bascule réseau réelle via `--dart-define=API_MOCK=false`. Tests : `test/repositories/*_test.dart`.

**Définition de fini :** avec un backend mock (json-server par ex.), les 8 modules affichent des vraies données.

---

## Jalon 3 — Authentification (1.5 jour)

**Objectif :** vraie connexion JWT plutôt que sélecteur de rôle.

- [ ] `lib/screens/login.dart` : remplacer le sélecteur de rôle par username + password
- [ ] `lib/services/auth_service.dart` :
  - `Future<AuthSession> login(String email, String password)`
  - `Future<void> refreshToken()`
  - `Future<void> logout()`
- [ ] Stocker `AuthSession.token` dans `flutter_secure_storage` (NB : nouvelle dep)
- [ ] Intercepteur HTTP qui ajoute `Authorization: Bearer <token>` à chaque requête
- [ ] Gérer le 401 : refresh automatique puis logout si refresh échoue
- [ ] Garder le sélecteur de rôle comme **fallback de démonstration** (déclenchable par un flag de build)

**Définition de fini :** login email+password → JWT → toutes les requêtes API authentifiées.

---

## Jalon 4 — WhatsApp en production (1 jour)

**Objectif :** envoyer un vrai message WhatsApp via Twilio.

- [ ] Configurer un compte Twilio Sandbox (`docs/WHATSAPP.md`)
- [ ] Tester `WhatsAppService.sendReminder(...)` en mode `simulate: false`
- [ ] Brancher dans `EventDetailScreen` : bouton « Renvoyer rappel »
- [ ] Logger chaque envoi dans `Notifications` (via `notification_repository`)
- [ ] Gérer l'erreur 400 (numéro invalide) et 429 (rate limit)

**Définition de fini :** un clic sur « Renvoyer rappel » envoie un vrai message WhatsApp aux 14 destinataires de la réunion.

---

## Jalon 5 — Génération PDF des fiches de paie (1 jour)

**Objectif :** bouton PDF qui télécharge une vraie fiche.

- [x] Ajouter `pdf: ^3.10.8`, `printing: ^5.12.0` et `crypto: ^3.0.3` à `pubspec.yaml`
- [x] `lib/services/pdf_generator.dart` :
  - `Future<Uint8List> generatePayslip(Employee e, Payslip p)`
- [x] Maquette PDF identique à `PayslipScreen` (en-tête couronne, ligne par ligne, net à payer doré)
- [x] Bouton « PDF » dans `PayslipScreen` → `Printing.sharePdf(...)`
- [x] Signature numérique : SHA256 du contenu (champ pied de page)

**Définition de fini :** depuis la fiche de paie de l'employé, on télécharge un PDF identique au design.

---

## Jalon 6 — Notifications push (1 jour)

**Objectif :** alertes système Android pour les évènements critiques.

- [ ] Ajouter `flutter_local_notifications: ^17.0.0`
- [ ] `lib/services/push_service.dart` :
  - `Future<void> init()` (canal Android, permissions)
  - `Future<void> notifyStockAlert(RawMaterial m)`
  - `Future<void> notifyPayslipReady(Employee e)`
- [ ] Brancher dans la réception du WebSocket chat (Jalon 7) et les events
- [ ] Page `NotificationsScreen` : marquer comme lu + persister

**Définition de fini :** quand le stock vanille passe sous 25%, l'admin reçoit une notif Android.

---

## Jalon 7 — Chat temps réel (2 jours)

**Objectif :** messages instantanés via WebSocket.

- [ ] Ajouter `web_socket_channel: ^3.0.0`
- [ ] `lib/services/chat_service.dart` :
  - `Stream<ChatMessage> connectChannel(String channelId)`
  - `Future<void> sendMessage(String channelId, String text)`
- [ ] `ChatThreadScreen` consomme le stream, met à jour avec `setState`
- [ ] Indicateur de frappe (`typing` events serveur)
- [ ] Accusés de lecture (`✓` → `✓✓` au passage en lu)
- [ ] Chiffrement E2E : voir `docs/E2E.md` (à créer si besoin)

**Définition de fini :** deux téléphones, le message envoyé apparaît instantanément.

---

## Jalon 8 — POS hors-ligne (1.5 jour)

**Objectif :** le module Caisse fonctionne sans réseau.

- [x] Ajouter `drift: ^2.18.0` + `drift_flutter` (SQLite typé, codegen `build_runner`)
- [x] Schéma local (`lib/data/local_db.dart`) : `Ventes`, `LignesPanier`, `SyncEnAttente`
- [x] `lib/services/sales_service.dart` :
  - `Future<String> recordSale(Panier panier, MoyenPaiement moyen, {required String boutiqueId})` (offline OK)
  - `Future<void> syncPending()` (push les ventes en file d'attente)
- [x] Indicateur « ⚠ Hors-ligne · N ventes à synchroniser » en haut de la Caisse
- [x] Bouton « Synchroniser maintenant »

**Définition de fini :** mode avion + 3 ventes enregistrées + retour réseau = synchronisation auto.

> **Mode mock** : le mode hors-ligne est simulé via `AppState.horsLigne` (tap sur le bandeau de la Caisse). `syncPending()` pousse alors via `SalesRepository` (succès simulé). Test : `test/sales_service_test.dart`.

---

## Jalon 9 — Tests E2E + signing release (1 jour)

**Objectif :** APK signé prêt pour le Play Store.

- [ ] Tests intégration `integration_test/app_test.dart` :
  - Login → Dashboard
  - Stock list → détail Vanille → bouton commander
  - Personnel → fiche paie → vérifier 2 125 €
  - Caisse → ajouter au panier → encaisser
- [ ] Keystore release (voir `README.md` §5)
- [ ] `flutter build appbundle --release` (AAB pour Play Store)
- [ ] Versionner : `versionCode: 261`, `versionName: 2.6.1`
- [ ] Soumission Play Console : screenshots des 8 modules + description FR/EN

**Définition de fini :** AAB signé uploadé sur Play Console en review.

---

## Total estimé : 12 jours-développeur

| Phase    | Jours | Critique     |
|----------|-------|--------------|
| Jalon 1  | 1     | ⭐ Bloquant   |
| Jalon 2  | 2     | ⭐ Bloquant   |
| Jalon 3  | 1.5   | ⭐ Bloquant   |
| Jalon 4  | 1     | ✦ Spec       |
| Jalon 5  | 1     | ✦ Spec       |
| Jalon 6  | 1     | ★ Nice       |
| Jalon 7  | 2     | ✦ Spec       |
| Jalon 8  | 1.5   | ★ Nice       |
| Jalon 9  | 1     | ⭐ Bloquant   |

⭐ = obligatoire pour version 1.0
✦ = exigé par le cahier des charges
★ = amélioration utilisateur

---

## Risques identifiés

1. **Quota Twilio Sandbox** : 5 messages/jour gratuits — passer en paid pour la prod
2. **Performances CustomPaint Cameroon** sur appareils faibles — profiler avec `flutter run --profile`
3. **Google Fonts à froid** : 1ʳᵉ ouverture peut prendre 2-3 s — précharger au splash
4. **Migration de drift** : prévoir les `MigrationStrategy` dès le départ

---

*Dernière mise à jour : Mai 2026 — Maison MONE Nguema*
