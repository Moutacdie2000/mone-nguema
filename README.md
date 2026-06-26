# MONE Nguema — Application Flutter (APK Android)

Code source Flutter / Dart de l'application **MONE Nguema** — Maison de confiserie.

> Repris ligne par ligne du prototype HTML — même charte graphique (couronne d'épines · bleu roi · doré), mêmes 21 écrans, mêmes algorithmes (paie, charte logique finance).

---

## 1. Pré-requis

- **Flutter SDK** `≥ 3.19.0` ([installation](https://docs.flutter.dev/get-started/install))
- **Android Studio** + Android SDK `34` (ou Command-line tools)
- **JDK 17** (livré avec Android Studio)
- Un appareil ou émulateur Android `API 21+`

```bash
flutter doctor
```

Tous les checks doivent être verts pour les sections « Flutter », « Android toolchain ».

---

## 2. Premier setup

```bash
cd flutter_app
# Le dossier android/ est inclus — sinon, ré-initialiser avec :
# flutter create . --platforms=android --org=com.mone
flutter pub get
flutter run               # lance sur l'appareil/émulateur connecté
```

---

## 3. Compiler l'APK

```bash
# APK debug (signé avec la clé debug)
flutter build apk --debug

# APK release (signé avec la clé debug par défaut — voir §5 pour le keystore prod)
flutter build apk --release

# APK séparé par architecture (réduit la taille)
flutter build apk --split-per-abi --release
```

Les APK sont produits dans `build/app/outputs/flutter-apk/`.

Pour l'envoyer sur un téléphone branché en USB :

```bash
flutter install
```

---

## 4. Tests unitaires

```bash
flutter test
```

Le test `test/payroll_test.dart` valide impérativement les deux scénarios témoins du cahier des charges :

- **Témoin A** — Base 2 500€ · Perf 95 %  → Net **2 125 €** ✓
- **Témoin B** — Base 1 800€ · Perf 110 % · Bonus 100€ → Net **1 630 €** ✓

---

## 5. Signing release (production)

1. Générer une clé :

```bash
keytool -genkey -v -keystore ~/mone-release.jks \
  -keyalg RSA -keysize 2048 -validity 10000 -alias mone
```

2. Créer `android/key.properties` (ne pas committer) :

```properties
storeFile=/Users/votreuser/mone-release.jks
storePassword=...
keyAlias=mone
keyPassword=...
```

3. Mettre à jour `android/app/build.gradle` (section `signingConfigs`) — voir la doc officielle :  
   <https://docs.flutter.dev/deployment/android#signing-the-app>

---

## 6. Architecture du code

```
flutter_app/
├── pubspec.yaml
├── analysis_options.yaml
├── lib/
│   ├── main.dart                        Entrée — edge-to-edge + Material 3
│   ├── theme.dart                       Tokens (couleurs / fonts / soldeColor)
│   ├── routes.dart                      21 routes nommées
│   ├── models.dart                      RawMaterial, Employee, FinancePeriod, Store, …
│   ├── data/
│   │   └── seed.dart                    Données de démo (stock, employés, finances, boutiques)
│   ├── services/
│   │   ├── payroll.dart                 Algorithme paie (formules + scénarios témoins)
│   │   └── whatsapp.dart                Twilio WhatsApp Business (avec mode simulate)
│   ├── widgets/
│   │   ├── crown_mark.dart              Monogramme « couronne d'épines » (CustomPaint)
│   │   ├── cameroon_map.dart            Carte Cameroun + pins (CustomPaint, viewBox 100×150)
│   │   ├── app_shell.dart               Scaffold + AppBar transparent + Drawer
│   │   └── shared.dart                  MoneCard, MonePill, KpiTile, Sparkline, ProgressRing,
│   │                                    PageHeader, SectionHeader, MoneButton, MoneBackground
│   └── screens/
│       ├── splash.dart                  00 — Splash (animation 2s)
│       ├── login.dart                   00 — Connexion (RBAC 3 rôles)
│       ├── dashboard.dart               01 — Tableau de bord
│       ├── stock.dart                   02 — Stock Réserve
│       ├── stock_detail.dart            02.D — Fiche matière (Vanille)
│       ├── finances.dart                03 — Chiffre d'Affaires
│       ├── calendrier.dart              04 — Calendrier
│       ├── event_detail.dart            04.D — Détail événement
│       ├── personnel.dart               05 — Personnel & Paies
│       ├── payslip.dart                 05.D — Fiche de paie (Témoin A)
│       ├── performances.dart            06 — Performances (podium + classement)
│       ├── profile.dart                 06.D — Profil employé (Sylvie Ondo)
│       ├── points_vente.dart            07 — Points de Vente (carte Cameroun + 7 boutiques)
│       ├── store_detail.dart            07.D — Boutique Centre Yaoundé
│       ├── caisse.dart                  07.F — Caisse / POS
│       ├── chat.dart                    08 — Chat (canaux + DM)
│       ├── chat_thread.dart             08.D — Conversation atelier
│       ├── production.dart              PRD — Production (4 lots)
│       ├── search.dart                  SRC — Recherche globale
│       ├── notifications.dart           NTF — Centre de notifications
│       ├── settings.dart                CFG — Paramètres
│       └── sitemap.dart                 DEV — Plan développeur (in-app)
└── test/
    └── payroll_test.dart                Tests témoins A et B
```

### Charte logique finance — `MoneTokens.soldeColor(double solde)`

| Solde         | Couleur               | Label                          |
|---------------|-----------------------|--------------------------------|
| `> 4 000 €`   | `#006D4E` (vert)      | Vert · Profit Élevé            |
| `2 000–4 000 €` | `#3B69B9` (bleu)    | Bleu · Gestion Stable          |
| `< 2 000 €`   | `#8B1F2D` (rouge)     | Rouge · Alerte Perte           |

### Algorithme paie — `PayrollService.compute(base, performance)`

```dart
if (performance > 100) bonus = (performance - 100) * 10;
cotisations = base * 0.15;
net = (base + bonus) - cotisations;
```

### Intégration WhatsApp (Twilio)

Configurer via `--dart-define` au build :

```bash
flutter build apk --release \
  --dart-define=TWILIO_SID=ACxxxx \
  --dart-define=TWILIO_TOKEN=xxxx \
  --dart-define=TWILIO_FROM=whatsapp:+33XXXXXXXXX
```

En l'absence de `TWILIO_SID`, `WhatsAppService` passe automatiquement en mode `simulate` (logs console).

---

## 7. Matrice RBAC

| Module          | Administrateur | Manager        | Employé        |
|-----------------|----------------|----------------|----------------|
| Dashboard       | Total          | Total          | Lecture        |
| Stock           | CRUD           | CRUD           | Lecture        |
| Finances        | CRUD + formules| Lecture        | 🔒 Verrouillé   |
| Calendrier      | CRUD + envois  | CRUD           | Lecture        |
| Personnel       | CRUD + paies   | Lecture + paies| 🔒 Sa fiche    |
| Performances    | Total + récomp.| Lecture        | Lecture        |
| Points Vente    | CRUD           | CRUD           | Lecture        |
| Chat            | Total          | Total          | Lecture/écrit. |

---

## 8. Checklist APK (extraite du cahier des charges)

- [ ] `flutter pub get` sans erreur
- [ ] `flutter test` — scénarios paie A et B passent
- [ ] `flutter analyze` — 0 warning critique
- [ ] `flutter build apk --release` produit l'APK
- [ ] Carte Cameroun rend correctement sur écran 360×640+
- [ ] Mode edge-to-edge : status bar transparente sur fond bleu MONE
- [ ] WhatsApp simulate log nominal en debug
- [ ] Stock initial Sucre = 700 kg ✓
- [ ] Téléphones internationaux (+237) ✓

---

## 9. Ressources

- Cahier des charges complet : `../uploads/cahier_des_charges_mone_complet.pdf`
- Prototype HTML interactif : `../MONE Nguema.html`
- Spec impression PDF : `../MONE Nguema-print.html`

---

*Build 2.6.1 · Mai 2026 · Maison MONE Nguema · Artisanat d'Afrique*
