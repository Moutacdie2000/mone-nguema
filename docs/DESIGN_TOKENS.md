# Charte graphique stricte — MONE Nguema

> Source unique de vérité : `lib/theme.dart` (`MoneTokens` + `MoneFonts`).
> Ne **jamais** hardcoder une couleur ou une taille dans un écran sans passer par ces tokens.

---

## 1. Palette

### Identité (couronne d'épines)

| Token           | Hex        | Aperçu | Usage                                       |
|-----------------|------------|--------|---------------------------------------------|
| `blue`          | `#102A6F`  | 🟦     | Fond principal — bleu roi                   |
| `blueDeep`      | `#0A1B4A`  | 🟦     | Bas du dégradé                              |
| `blueMid`       | `#1B3A8A`  | 🟦     | Variante intermédiaire                      |
| `blueSoft`      | `#3B69B9`  | 🟦     | Charte logique « gestion stable » + data viz|
| `gold`          | `#C5A059`  | 🟨     | Accents prestige (badges, icônes, boutons)  |
| `goldSoft`      | `#D9BE82`  | 🟨     | Hover / highlight doré                      |
| `goldDark`      | `#8E6F33`  | 🟫     | Bordures dorées profondes, dégradé bas      |
| `light`         | `#E0E0E0`  | ⬜     | Titres + texte primaire                     |
| `steel`         | `#A0A0A0`  | ⬜     | Texte secondaire, labels                    |
| `ink`           | `#0A1330`  | ⬛     | Fond app / surface foncée                   |
| `paper`         | `#F4F1EA`  | 📄     | Crème — uniquement pour exports PDF         |

### Charte logique finance (impérative)

| Token        | Hex        | Condition                  | Label                           |
|--------------|------------|----------------------------|---------------------------------|
| `profitHigh` | `#006D4E`  | `solde > 4 000 €`          | Vert · Profit Élevé             |
| `profitMid`  | `#3B69B9`  | `2 000 ≤ solde ≤ 4 000 €`  | Bleu · Gestion Stable           |
| `loss`       | `#8B1F2D`  | `solde < 2 000 €`          | Rouge · Alerte Perte            |

**Helper :** `MoneTokens.soldeColor(double) → Color` — toujours utiliser ce helper, jamais d'`if` à la main.

### Dérivés UI

| Token       | Hex        | Usage                              |
|-------------|------------|------------------------------------|
| `greenSoft` | `#5CD9A0`  | Pills/badges « actif », « validé » |
| `redSoft`   | `#EF7A86`  | Pills « stock bas », « alerte »    |
| `blueLight` | `#9BB6E8`  | Liens, données « actif »           |

---

## 2. Typographie

Trois familles, chacune avec un rôle clair :

| Famille                | Token method            | Usage                          |
|------------------------|-------------------------|--------------------------------|
| **Cormorant Garamond** | `MoneFonts.serif(...)`  | Titres, valeurs KPI, héritage  |
| **Inter Tight**        | `MoneFonts.sans(...)`   | Corps de texte, UI, boutons    |
| **JetBrains Mono**     | `MoneFonts.mono(...)`   | Chiffres, codes, timestamps    |

### Échelle typographique

| Token              | Size | Weight     | Famille  | Usage typique                |
|--------------------|------|------------|----------|------------------------------|
| display            | 38   | w600       | serif    | Solde du mois, hero KPI      |
| title-xl           | 28   | w600       | serif    | Titre d'écran                |
| title-lg           | 22   | w600       | serif    | Section header               |
| title-md           | 18   | w600       | serif    | Nom d'employé / matière      |
| body-md            | 14   | w500       | sans     | Texte standard               |
| body-sm            | 12   | w400       | sans     | Sous-titre                   |
| caption            | 11   | w400       | sans     | Légende                      |
| label              | 10   | w500/w600  | sans     | Eyebrow, label KPI (letterSpacing 1.5–3) |
| mono-md            | 12   | w500       | mono     | Chiffres KPI                 |
| mono-sm            | 10   | w400       | mono     | Métadonnées, timestamps      |
| mono-xs            | 9    | w400       | mono     | Référence, signature SHA256  |

**Règles :**
- Eyebrow toujours en **UPPERCASE** avec `letterSpacing: 2–3`
- Chiffres dans des cartes KPI → **toujours** en `MoneFonts.mono`
- Titres en serif → letterSpacing peut être négatif (-0.5) pour resserrer

---

## 3. Espacements

Pas de tokens dédiés — utiliser les valeurs suivantes par convention :

| Valeur | Usage                              |
|--------|------------------------------------|
| 4      | Entre icône et label tight         |
| 6      | Petite séparation horizontale      |
| 8      | Espacement entre items d'une row   |
| 10–12  | Padding interne carte              |
| 14     | Padding carte large                |
| 16     | Padding défaut MoneCard            |
| 18     | Padding horizontal page (gauche/droite uniforme) |
| 24     | Espace entre sections              |

---

## 4. Rayons (border-radius)

| Valeur | Usage                       |
|--------|-----------------------------|
| 6      | Boutons inline / tags       |
| 8      | Mini-cartes, swatches       |
| 10     | Avatars carrés, ico tiles   |
| 12     | Bouton primaire, input      |
| 14     | Petite carte                |
| 18     | `MoneCard` par défaut       |
| 28     | Bottom nav floating         |
| 100    | Pills + progress bars       |
| `BoxShape.circle` | Avatars ronds    |

---

## 5. Élévation / ombres

```dart
// Cards : pas d'ombre, juste bordure subtile + dégradé fond
border: Border.all(color: Colors.white.withOpacity(0.08))

// Bottom nav floating
boxShadow: [BoxShadow(
  color: Colors.black.withOpacity(0.4),
  blurRadius: 30,
  offset: const Offset(0, 12),
)]

// Bouton or actif
boxShadow: [BoxShadow(
  color: MoneTokens.gold.withOpacity(0.3),
  blurRadius: 20,
  offset: const Offset(0, 8),
)]
```

**Jamais** d'ombre noire dure (`elevation: 8`) sur les cartes — préférer la bordure subtile + le dégradé du fond.

---

## 6. Iconographie

- Material Icons **outlined** par défaut (`Icons.inventory_2_outlined`)
- Filled uniquement pour les notifications actives et accents
- Taille standard : 16 (inline texte), 18 (drawer / tab), 22 (AppBar)
- Couleur : `MoneTokens.gold` pour primaires, `MoneTokens.steel` pour neutres

**Glyphs décoratifs MONE** (utilisés dans les cartes matière, badges) :

`◉ ◐ ◑ ◇ ◈ ✦ ★ ⌇ ▥` — toujours dans une famille serif (Cormorant) pour l'élégance.

---

## 7. Composants de base obligatoires

| Widget               | Quand l'utiliser                                  |
|----------------------|---------------------------------------------------|
| `MoneCard`           | Toute zone surélevée — cartes KPI, listes        |
| `MoneCard(goldEdge: true)` | Cartes importantes (hero, fiche de paie)    |
| `MonePill`           | Tags inline (status, métadonnée)                  |
| `MonePill.green/red/gold` | Status colorés                              |
| `KpiTile`            | Couple label + valeur dans une mini-card          |
| `Sparkline`          | Courbe simple (production, ventes, score)         |
| `ProgressRing`       | Pourcentage avec label central                    |
| `PageHeader`         | En-tête de chaque écran (eyebrow + titre + sub)   |
| `SectionHeader`      | Séparateur de section (avec dégradé doré)         |
| `MoneButton`         | Bouton primaire ou ghost                          |
| `MoneBackground`     | Fond bleu MONE — wrap tous les Scaffold           |

---

## 8. Anti-patterns

❌ Hardcoder une couleur : `Color(0xFFC5A059)` → utiliser `MoneTokens.gold`
❌ Mixer Material AppBar avec couleur opaque → casse l'effet edge-to-edge
❌ Utiliser `Theme.of(context).primaryColor` → cette app ne suit pas Material color scheme par défaut
❌ Ajouter `elevation: 8` aux Cards
❌ Mettre du gras (`weight: w700`) sur du texte courant — réservé aux nombres et titres serif
❌ Émojis dans la UI sauf l'étoile ★ et les glyphs décoratifs (◉ ◐ etc.)
❌ Faire un widget Stateful pour juste mémoriser une valeur — préférer le ValueNotifier

---

## 9. Adaptation thème clair (futur)

L'app est **dark only** par décision design (cahier des charges + identité couronne). Pour ajouter le thème clair :

- Inverser `ink ↔ paper`, `light ↔ ink`, `gold` inchangé
- Tester chaque écran — les ombres et opacités sont calibrées pour fond foncé
- **Estimation :** 2 jours-développeur

À éviter sauf demande client explicite.

---

*Charte figée — v2.6.1*
