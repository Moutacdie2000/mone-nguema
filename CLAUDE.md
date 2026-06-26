# Instructions pour Claude Code — MONE Nguema

> **Tu es Claude Code.** Tu vas terminer l'application Flutter MONE Nguema et produire un APK Android prêt pour la production.

## Comment travailler

1. **Lis dans l'ordre :**
   - `README.md` — vue d'ensemble + commandes de build
   - `docs/HANDOFF.md` — feuille de route détaillée (priorités, jalons)
   - `docs/ARCHITECTURE.md` — couches du code + flux de données
   - `docs/API_CONTRACTS.md` — endpoints REST + DTOs JSON
   - `docs/DESIGN_TOKENS.md` — charte graphique stricte (couleurs, fonts, espacements)
   - `docs/RBAC.md` — matrice des permissions
   - `docs/WHATSAPP.md` — intégration Twilio
   - Le cahier des charges PDF (`../uploads/cahier_des_charges_mone_complet.pdf`)

2. **Suis l'ordre des jalons** dans `HANDOFF.md`. Ne saute pas d'étape.

3. **Pour chaque jalon :**
   - Crée/modifie les fichiers listés
   - Lance `flutter test` et `flutter analyze` après chaque jalon
   - Coche la case dans `HANDOFF.md` (commit séparé)

4. **Règles strictes :**
   - **Ne change pas** la charte graphique (`lib/theme.dart` est figé)
   - **Ne change pas** les valeurs témoins du calcul de paie — les tests valident
   - **Respecte les noms de routes** de `lib/routes.dart` (l'app les utilise partout)
   - **Pas de nouvelle dépendance** sans justification — vérifie d'abord dans `pubspec.yaml`
   - **Pas de `print(...)`** en code production — utilise `debugPrint`
   - **Tout commentaire et nom de variable en français** — c'est le standard du projet

5. **Si tu es bloqué :**
   - Regarde `docs/EXAMPLES.md` pour des modèles de widgets
   - Tous les écrans existent déjà comme placeholder dans `lib/screens/` — utilise-les comme référence

## Style du code

```dart
// ✅ Bon : noms français, commentaire avant la fonction
/// Calcule le solde net après cotisations.
double calculerSolde({required double base, required double bonus}) {
  return (base + bonus) - (base * 0.15);
}

// ❌ Mauvais : noms anglais, logique magique
double calc(double b, double bn) => (b + bn) - b * 0.15;
```

- **Indentation** : 2 espaces
- **Largeur max** : 100 colonnes
- **Imports** : Dart core → Flutter → packages → relatifs (groupés, alphabétiques dans chaque groupe)
- **Préfère `const`** partout où c'est possible
- **`final` par défaut**, `var` seulement si la valeur change

## Points de friction connus

- **`fl_chart`** version 0.68 a une API qui change rapidement — épingle la version dans `pubspec.yaml`
- **`google_fonts`** charge les polices à la demande — pour la production, considère le téléchargement local
- **`shared_preferences`** est utilisé pour le rôle persisté — voir `docs/ARCHITECTURE.md` §État
- **Cameroon map** est en CustomPaint pur, pas un asset SVG — voir `lib/widgets/cameroon_map.dart`

## Build APK final

```bash
flutter clean
flutter pub get
flutter test                  # doit passer
flutter analyze               # 0 warning
flutter build apk --release \
  --dart-define=TWILIO_SID=ACxxx \
  --dart-define=TWILIO_TOKEN=xxx \
  --dart-define=TWILIO_FROM=whatsapp:+33XXXXXXXXX
```

APK dans `build/app/outputs/flutter-apk/app-release.apk`.

---

**Auteur :** Maison MONE Nguema · v2.6.1 · Mai 2026
