# Architecture — MONE Nguema Flutter

## Vue d'ensemble en couches

```
┌─────────────────────────────────────────────────────────────┐
│  Présentation                                                │
│  ─────────────                                               │
│  lib/screens/*.dart        — 21 écrans, 1 fichier par écran  │
│  lib/widgets/*.dart        — Shell, drawer, partagés         │
└──────────────────┬──────────────────────────────────────────┘
                   │ utilise
                   ▼
┌─────────────────────────────────────────────────────────────┐
│  État (UI state)                                             │
│  ───────────────                                             │
│  lib/app_state.dart        — Rôle session, user (singleton)  │
│  Future : Provider/Riverpod par écran                        │
└──────────────────┬──────────────────────────────────────────┘
                   │ utilise
                   ▼
┌─────────────────────────────────────────────────────────────┐
│  Services métier                                             │
│  ───────────────                                             │
│  lib/services/payroll.dart      — Algo paie (pur, testable)  │
│  lib/services/whatsapp.dart     — Twilio HTTP                │
│  lib/services/pdf_generator.dart [J5]                        │
│  lib/services/push_service.dart [J6]                         │
│  lib/services/chat_service.dart [J7]                         │
│  lib/services/sales_service.dart [J8]                        │
│  lib/services/auth_service.dart [J3]                         │
│  lib/services/local_store.dart  [J1]                         │
└──────────────────┬──────────────────────────────────────────┘
                   │ utilise
                   ▼
┌─────────────────────────────────────────────────────────────┐
│  Données (data layer)                                        │
│  ────────────────────                                        │
│  lib/data/api_client.dart       [J2] — HTTP + intercepteurs  │
│  lib/data/repositories/*.dart   [J2] — Un par module         │
│  lib/data/seed.dart                  — Fixtures de démo      │
│  lib/data/local_db.dart         [J8] — Drift SQLite          │
└──────────────────┬──────────────────────────────────────────┘
                   │ produit
                   ▼
┌─────────────────────────────────────────────────────────────┐
│  Modèles                                                     │
│  ────────                                                    │
│  lib/models.dart           — DTO + enums (UserRole, Status…) │
└─────────────────────────────────────────────────────────────┘
```

[J1]–[J9] = jalons dans `HANDOFF.md`. Les fichiers entre crochets n'existent pas encore et sont à créer.

---

## Flux de données type

**Cas : afficher le détail d'un employé**

```
EmployeeProfileScreen
    ↓ ref.read(employeeRepository).profile(id)
EmployeeRepository
    ↓ apiClient.get("/employees/$id/profile")
ApiClient
    ↓ http.get + auth interceptor
Backend
    ↑ JSON
ApiClient → décode en EmployeeProfile (modèle)
    ↑
EmployeeRepository renvoie Future<EmployeeProfile>
    ↑
EmployeeProfileScreen reconstruit avec setState ou FutureBuilder
```

---

## Conventions de nommage

| Catégorie       | Convention              | Exemple                     |
|-----------------|-------------------------|-----------------------------|
| Fichier         | snake_case              | `stock_repository.dart`     |
| Classe          | PascalCase              | `StockRepository`           |
| Fonction        | camelCase               | `calculerSolde()`           |
| Constante       | lowerCamelCase ou kMin  | `tauxCotisations` ou `kTva` |
| Enum            | PascalCase + snake vals | `StockStatus.ok`            |
| Route           | snake-case dans la chaîne | `/stock/detail`            |

---

## Choix techniques

### Pourquoi pas de Provider/Riverpod dès le départ ?

L'état est volontairement local pour le prototype. Quand un écran a besoin d'un état partagé entre widgets enfants, utiliser `StatefulWidget` + callbacks suffit pour 80% des cas.

**Quand passer à Riverpod (recommandé) :**

- Plus de 3 écrans partagent la même donnée
- Tu as besoin de cache + invalidation
- Tu veux des tests unitaires sur la couche état

```yaml
# pubspec.yaml — ajout futur
dependencies:
  flutter_riverpod: ^2.5.1
```

### Pourquoi `http` et pas `dio` ?

- `http` est officiel Flutter, plus léger
- Pour Jalon 2, on a juste besoin d'un client REST simple
- Si on a besoin d'intercepteurs avancés (logs, retry, cache HTTP), basculer vers `dio: ^5.4.0`

### Pourquoi CustomPaint pour la carte du Cameroun ?

- Pas de dépendance externe (vs `flutter_map` ou `mapbox_gl`)
- Rendu offline garanti
- Style 100% personnalisable (or, ombre, étoile capitale)
- **Limite :** pas de zoom/pan. Si besoin, basculer vers `flutter_map: ^7.0.0` avec tuile OSM offline.

### Pourquoi Material 3 + edge-to-edge ?

- Standard Android 14+
- Status bar transparente = look « moderne » demandé par le user
- `extendBodyBehindAppBar: true` + `SystemUiOverlayStyle` dans `main.dart`

---

## Internationalisation (à venir)

L'app est actuellement 100% en français. Pour ajouter EN/FANG :

1. Ajouter `flutter_localizations` au `pubspec.yaml`
2. Créer `lib/l10n/app_fr.arb`, `app_en.arb`, `app_fang.arb`
3. Référencer dans `MaterialApp(localizationsDelegates: ...)`
4. Remplacer toutes les chaînes en dur par `AppLocalizations.of(context).xxx`

**Volume :** ~200 chaînes à traduire — compter 1 jour-développeur.

---

## Performance

### Cibles

- **Démarrage à froid :** < 2 s sur Snapdragon 660
- **Render frame :** 60 fps sur tous les écrans
- **APK taille :** < 25 Mo (avec --split-per-abi)

### Surveiller

- `flutter run --profile` puis DevTools → Performance
- Le `CameroonMap` repaint à chaque scroll → vérifier `shouldRepaint`
- Les `Sparkline` (fl_chart) sont coûteux → utiliser `RepaintBoundary`

### Optimisations à faire si besoin

```dart
// Wrap les graphiques dans RepaintBoundary
RepaintBoundary(
  child: Sparkline(data: ...),
)

// Précharger les polices au splash
GoogleFonts.cormorantGaramond();
GoogleFonts.interTight();
GoogleFonts.jetBrainsMono();
```

---

## Sécurité

### Stockage

| Donnée                       | Endroit                       |
|------------------------------|-------------------------------|
| JWT token                    | `flutter_secure_storage` [J3] |
| Rôle, nom utilisateur        | `shared_preferences` [J1]     |
| Ventes hors-ligne            | `drift` SQLite [J8]           |
| Aucun mot de passe en clair  | N'importe où                  |

### Build release

- `proguard-rules.pro` pour minifier le code Dart
- `signingConfig` avec keystore externe (jamais committé)
- `--obfuscate --split-debug-info=symbols/` pour cacher les noms de symbole

### Permissions Android

| Permission                 | Justification                              |
|----------------------------|--------------------------------------------|
| `INTERNET`                 | API REST, WebSocket, Twilio                |
| `ACCESS_NETWORK_STATE`     | Détecter hors-ligne (Caisse)               |
| `ACCESS_COARSE_LOCATION`   | Optionnel — proximité boutique             |
| `POST_NOTIFICATIONS` [J6]  | Alertes stock, paie, événements            |

---

## Tests

### Pyramide

```
       ┌────────────────┐
       │  E2E (J9)      │   ~5 scénarios critiques
       ├────────────────┤
       │  Widget tests  │   ~10 (écrans clés)
       ├────────────────┤
       │  Unit tests    │   ~30 (services + repos)
       └────────────────┘
```

### Tests obligatoires

- `payroll_test.dart` : témoins A et B ✅
- `local_store_test.dart` [J1]
- `repositories/*_test.dart` [J2] avec mocks
- `auth_service_test.dart` [J3]
- `whatsapp_service_test.dart` [J4]
- `pdf_generator_test.dart` [J5] (au moins : génère sans throw)
- `sales_service_test.dart` [J8] (cas offline)
- `integration_test/app_test.dart` [J9]

### Mocks

Préférer `mocktail` (sans codegen) à `mockito`.

```yaml
dev_dependencies:
  mocktail: ^1.0.0
```

---

*Document vivant — à mettre à jour à chaque jalon livré.*
