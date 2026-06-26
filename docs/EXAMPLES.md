# Recettes — Widgets MONE Nguema

Modèles de code à copier-coller pour rester fidèle à la charte.

---

## 1. En-tête d'écran standard

```dart
const PageHeader(
  eyebrowText: 'Module 02',
  title: 'Stock Réserve',
  subtitle: 'Matières premières · répartition Actif / Réserve',
),
```

---

## 2. Card KPI (cellule de tableau de bord)

```dart
MoneCard(
  padding: const EdgeInsets.all(14),
  child: KpiTile(
    label: 'Solde Mai',
    value: '+4 600 €',
    sub: '8 900 € revenu · 4 300 € dépenses',
    valueColor: MoneTokens.gold,
    valueSize: 24,
  ),
)
```

---

## 3. Card « hero » (avec bordure dorée + sparkline)

```dart
MoneCard(
  goldEdge: true,
  padding: const EdgeInsets.all(18),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: KpiTile(
              label: 'Solde Mai',
              value: '+4 600 €',
              sub: '8 900 € revenu · 4 300 € dépenses',
              valueSize: 36,
            ),
          ),
          MonePill.green('▲ Vert Réussi'),
        ],
      ),
      const SizedBox(height: 14),
      const Sparkline(data: [6500, 8500, 7800, 6500, 9200, 8900, 10500]),
    ],
  ),
)
```

---

## 4. Grille 3 colonnes (mini-KPI)

```dart
Padding(
  padding: const EdgeInsets.symmetric(horizontal: 18),
  child: Row(
    children: [
      Expanded(child: MoneCard(
        padding: const EdgeInsets.all(12),
        child: KpiTile(label: 'Total', value: '1 285',
          align: TextAlign.center, valueSize: 22))),
      const SizedBox(width: 12),
      Expanded(child: MoneCard(/* ... */)),
      const SizedBox(width: 12),
      Expanded(child: MoneCard(/* ... */)),
    ],
  ),
)
```

---

## 5. Ligne d'activité (avec icône colorée)

```dart
Container(
  padding: const EdgeInsets.symmetric(vertical: 12),
  decoration: BoxDecoration(
    border: Border(bottom: BorderSide(color: Colors.white.withOpacity(0.06))),
  ),
  child: Row(children: [
    Container(
      width: 38, height: 38,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: Colors.white.withOpacity(0.05),
      ),
      child: const Icon(Icons.local_shipping_outlined,
        size: 18, color: MoneTokens.greenSoft),
    ),
    const SizedBox(width: 12),
    Expanded(child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Livraison reçue', style: MoneFonts.sans(size: 13)),
        Text('il y a 12 min · 320 boîtes',
          style: MoneFonts.sans(size: 11, color: MoneTokens.steel)),
      ],
    )),
    const Icon(Icons.arrow_forward_ios, size: 12, color: MoneTokens.steel),
  ]),
)
```

---

## 6. Section header avec dégradé doré

```dart
SectionHeader('Activité du jour')
```

(Le widget est déjà fourni — il ajoute le dégradé `gold → transparent` à droite du titre.)

---

## 7. Boutons primaire et ghost

```dart
// Primaire (dégradé doré)
MoneButton(
  label: 'Encaisser 30 €',
  onPressed: () { /* ... */ },
)

// Ghost (transparent avec bordure)
MoneButton(
  label: 'Annuler',
  primary: false,
  onPressed: () { /* ... */ },
)

// Avec icône
MoneButton(
  label: 'Nouveau lot',
  icon: Icons.add,
  onPressed: () { /* ... */ },
)
```

---

## 8. Pills de statut

```dart
MonePill.green('Actif')           // Vert — état nominal
MonePill.red('Stock bas')         // Rouge — alerte
MonePill.gold('★ Préféré')        // Doré — prestige

// Custom
MonePill(
  label: 'Hors-ligne',
  color: MoneTokens.blueLight,
  bg: MoneTokens.blueSoft.withOpacity(0.15),
  border: MoneTokens.blueSoft.withOpacity(0.4),
  leading: Icons.cloud_off,
)
```

---

## 9. Anneau de progression (ProgressRing)

```dart
ProgressRing(
  percent: 78,
  label: '78%',
  sub: 'Mensuel',
  size: 80,
  color: MoneTokens.gold,
)
```

---

## 10. Sparkline (mini courbe)

```dart
Sparkline(
  data: [85, 92, 105, 118, 125, 132],
  color: MoneTokens.gold,
  height: 60,
  fill: true,
)
```

Pour afficher des labels mois sous la courbe :

```dart
Column(children: [
  Sparkline(data: data),
  const SizedBox(height: 6),
  Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: ['Déc','Jan','Fév','Mar','Avr','Mai'].map(
      (m) => Text(m, style: MoneFonts.mono(size: 9, color: MoneTokens.steel))).toList(),
  ),
])
```

---

## 11. Carte Cameroun avec pins boutiques

```dart
CameroonMap(
  height: 300,
  showLabels: true,
  pins: stores.map((s) => CameroonPin(
    city: s.ville,
    x: s.mapX,
    y: s.mapY,
    color: s.statut == StoreStatus.low
      ? MoneTokens.redSoft
      : s.statut == StoreStatus.closed
        ? MoneTokens.steel
        : MoneTokens.gold,
  )).toList(),
)
```

Coordonnées normalisées des villes principales (viewBox 100×150) :

| Ville       | x    | y    |
|-------------|------|------|
| Maroua      | 56   | 14   |
| Garoua      | 56   | 38   |
| Ngaoundéré  | 58   | 68   |
| Bamenda     | 24   | 90   |
| Bafoussam   | 30   | 102  |
| Bertoua     | 72   | 122  |
| Yaoundé     | 50   | 128  |
| Douala      | 26   | 130  |
| Limbé       | 18   | 122  |
| Kribi       | 34   | 140  |

---

## 12. Drawer + bottom nav (déjà géré par AppShell)

Quand tu crées un nouvel écran qui fait partie des 8 modules principaux :

```dart
return AppShell(
  currentRoute: AppRoutes.maRoute,
  child: SafeArea(
    top: false,
    child: ListView(
      padding: const EdgeInsets.only(top: 100, bottom: 110), // 100 pour topbar, 110 pour bottom nav
      children: [
        // ton contenu
      ],
    ),
  ),
);
```

Pour un écran de détail (avec back button) :

```dart
return DetailScaffold(
  ctx: 'Module 07 · Boutique',
  child: SafeArea(
    top: false,
    child: ListView(
      padding: const EdgeInsets.only(top: 100, bottom: 24),
      children: [ /* ... */ ],
    ),
  ),
);
```

---

## 13. Navigation entre écrans

```dart
// Aller à un module (remplace l'écran actuel)
Navigator.pushReplacementNamed(context, AppRoutes.dashboard);

// Ouvrir un détail (empile, garde la possibilité de revenir)
Navigator.pushNamed(context, AppRoutes.stockDetail);

// Revenir en arrière
Navigator.maybePop(context);

// Aller à un écran avec arguments
Navigator.pushNamed(
  context,
  AppRoutes.payslip,
  arguments: {'employeeId': 'A', 'month': '2026-05'},
);
// Réception côté écran :
final args = ModalRoute.of(context)!.settings.arguments as Map<String, String>;
final id = args['employeeId']!;
```

---

## 14. Formulaire (input dans une carte)

```dart
TextField(
  style: MoneFonts.sans(size: 14),
  decoration: InputDecoration(
    filled: true,
    fillColor: Colors.white.withOpacity(0.04),
    hintText: 'Rechercher matière…',
    hintStyle: MoneFonts.sans(size: 13, color: MoneTokens.steel),
    prefixIcon: const Icon(Icons.search, color: MoneTokens.steel, size: 18),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: Colors.white.withOpacity(0.10)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: MoneTokens.gold),
    ),
  ),
)
```

---

## 15. Toggle / Switch dans une liste

```dart
Switch(
  value: notificationsEnabled,
  activeColor: MoneTokens.gold,
  inactiveThumbColor: MoneTokens.steel,
  inactiveTrackColor: Colors.white.withOpacity(0.1),
  onChanged: (v) => setState(() => notificationsEnabled = v),
)
```

---

## 16. État de chargement + erreur

À créer au Jalon 2 dans `lib/widgets/shared.dart` :

```dart
class MoneLoading extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        // CrownMark qui tourne lentement (RotationTransition)
        const CircularProgressIndicator(color: MoneTokens.gold),
        const SizedBox(height: 12),
        Text('Chargement…',
          style: MoneFonts.sans(size: 12, color: MoneTokens.steel, letterSpacing: 1)),
      ]),
    );
  }
}

class MoneErrorView extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;
  const MoneErrorView({super.key, required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const Icon(Icons.error_outline, color: MoneTokens.redSoft, size: 48),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center,
            style: MoneFonts.sans(size: 13, color: MoneTokens.steel)),
          if (onRetry != null) ...[
            const SizedBox(height: 16),
            MoneButton(label: 'Réessayer', icon: Icons.refresh, onPressed: onRetry),
          ],
        ]),
      ),
    );
  }
}
```

Usage :

```dart
FutureBuilder<List<RawMaterial>>(
  future: ref.read(stockRepositoryProvider).list(),
  builder: (ctx, snap) {
    if (snap.connectionState != ConnectionState.done) {
      return const MoneLoading();
    }
    if (snap.hasError) {
      return MoneErrorView(message: '${snap.error}', onRetry: () => setState(() {}));
    }
    return ListView(/* ... */);
  },
)
```

---

*Recettes — Maison MONE Nguema · v2.6.1*
