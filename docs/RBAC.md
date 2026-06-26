# RBAC — Matrice des permissions MONE Nguema

Les trois rôles sont définis dans `lib/models.dart` :

```dart
enum UserRole { admin, manager, employee }
```

Le rôle de la session est stocké dans `AppState.role` (et persisté via `LocalStore` au Jalon 1).

---

## Matrice complète

| Action / Module                         | Admin | Manager | Employé |
|------------------------------------------|:-----:|:-------:|:-------:|
| **Dashboard**                            |       |         |         |
| Voir KPIs globaux                        | ✅    | ✅      | ✅      |
| Voir solde du mois                       | ✅    | ✅      | 👁       |
| Voir activité (livraisons, paie, alertes)| ✅    | ✅      | 👁 partiel |
| **Stock Réserve**                        |       |         |         |
| Lister matières                          | ✅    | ✅      | 👁       |
| Voir détail matière                      | ✅    | ✅      | 👁       |
| Réceptionner livraison                   | ✅    | ✅      | ❌      |
| Commander réapprovisionnement            | ✅    | ✅      | ❌      |
| Modifier seuil critique                  | ✅    | ❌      | ❌      |
| **Chiffre d'Affaires**                   |       |         |         |
| Voir registre 6 mois                     | ✅    | 👁      | 🔒      |
| Modifier formules / charte logique       | ✅    | ❌      | ❌      |
| Créer nouvelle écriture                  | ✅    | ❌      | ❌      |
| Export PDF                               | ✅    | ✅      | ❌      |
| **Calendrier**                           |       |         |         |
| Voir événements équipe                   | ✅    | ✅      | 👁       |
| Créer / modifier événement               | ✅    | ✅      | ❌      |
| Déclencher rappel WhatsApp               | ✅    | ✅      | ❌      |
| **Personnel & Paies**                    |       |         |         |
| Lister tous les employés                 | ✅    | ✅      | 🔒      |
| Voir détail employé                      | ✅    | ✅      | ❌      |
| **Voir sa propre fiche de paie**         | ✅    | ✅      | ✅      |
| Voir toutes les fiches                   | ✅    | ✅      | ❌      |
| Modifier salaire base                    | ✅    | ❌      | ❌      |
| Modifier formules paie                   | ✅    | ❌      | ❌      |
| Générer fiches mensuelles                | ✅    | ✅      | ❌      |
| **Performances**                         |       |         |         |
| Voir classement général                  | ✅    | ✅      | ✅      |
| Voir profil employé                      | ✅    | ✅      | ❌      |
| Voir son propre profil                   | ✅    | ✅      | ✅      |
| Décerner badge / distinction             | ✅    | ✅      | ❌      |
| **Points de Vente**                      |       |         |         |
| Lister boutiques                         | ✅    | ✅      | 👁       |
| Voir détail boutique                     | ✅    | ✅      | 👁       |
| Ajouter / modifier boutique              | ✅    | ❌      | ❌      |
| Caisse / POS (encaisser une vente)       | ✅    | ✅      | ✅ (s'il est vendeur) |
| **Chat**                                 |       |         |         |
| Lire canaux d'équipe                     | ✅    | ✅      | ✅      |
| Envoyer message                          | ✅    | ✅      | ✅      |
| Créer canal                              | ✅    | ✅      | ❌      |
| Voir messagerie « Direction »            | ✅    | ✅      | ❌      |
| **Production**                           |       |         |         |
| Voir lots du jour                        | ✅    | ✅      | 👁       |
| Créer nouveau lot                        | ✅    | ✅      | ❌      |
| **Paramètres**                           |       |         |         |
| Modifier son profil                      | ✅    | ✅      | ✅      |
| Modifier devise, langue                  | ✅    | ✅      | ✅      |
| Modifier numéro WhatsApp business        | ✅    | ❌      | ❌      |

**Légende :**
- ✅ Autorisé
- 👁 Lecture seule
- 🔒 Verrouillé (visible mais inaccessible — affiche SnackBar « Accès restreint »)
- ❌ Caché (l'élément n'apparaît pas dans l'UI)

---

## Implémentation côté code

### 1. Côté UI (déjà partiellement fait)

`lib/widgets/app_shell.dart` → `AppDrawer._itemTile()` :

```dart
final isLocked = AppState.role == UserRole.employee &&
    (m.route == AppRoutes.finances || m.route == AppRoutes.personnel);
```

Étendre ce pattern à tous les autres modules selon la matrice.

### 2. Helper centralisé (à créer — Jalon 1)

`lib/services/permission.dart` :

```dart
class Permission {
  static bool canAccess(String route) {
    final role = AppState.role;
    switch (route) {
      case AppRoutes.finances:
      case AppRoutes.personnel:
        return role != UserRole.employee;
      // …
      default:
        return true;
    }
  }

  static bool canEdit(String resource) { … }
  static bool canDelete(String resource) { … }
}
```

Utilisation :

```dart
if (Permission.canAccess(AppRoutes.finances)) { … }

if (!Permission.canEdit('stock')) {
  // griser le bouton "Réceptionner livraison"
}
```

### 3. Côté serveur (renforcement)

Le RBAC client n'est qu'une amélioration UX — **le serveur doit valider** chaque requête. Voir `docs/API_CONTRACTS.md` § codes d'erreur : un 403 `AUTH_FORBIDDEN` doit être géré globalement (redirection vers Dashboard + SnackBar).

---

## Tests à écrire

`test/permission_test.dart` :

```dart
test('Employé ne peut pas accéder à Finances', () {
  AppState.role = UserRole.employee;
  expect(Permission.canAccess(AppRoutes.finances), isFalse);
});

test('Manager peut accéder à Finances en lecture', () {
  AppState.role = UserRole.manager;
  expect(Permission.canAccess(AppRoutes.finances), isTrue);
  expect(Permission.canEdit('finances'), isFalse);
});
```

---

*Spec RBAC — issue du cahier des charges §2*
