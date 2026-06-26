# Documentation MONE Nguema

| Document                  | Contenu                                              |
|---------------------------|------------------------------------------------------|
| `../CLAUDE.md`            | Instructions pour Claude Code (point d'entrée)       |
| `../README.md`            | Vue d'ensemble + commandes de build APK              |
| `HANDOFF.md`              | Feuille de route en 9 jalons (≈ 12 jours)            |
| `ARCHITECTURE.md`         | Couches du code, conventions, performance, sécurité  |
| `API_CONTRACTS.md`        | Endpoints REST + JSON + codes d'erreur               |
| `DESIGN_TOKENS.md`        | Charte graphique stricte (couleurs, fonts, radius)   |
| `RBAC.md`                 | Matrice des permissions admin / manager / employé    |
| `WHATSAPP.md`             | Intégration Twilio WhatsApp Business                 |
| `EXAMPLES.md`             | Recettes copier-coller pour widgets MONE             |

## Pour démarrer

**Tu es Claude Code ou un dev qui prend le relais ?** Lis dans cet ordre :

1. `../CLAUDE.md`         (5 min)
2. `../README.md`         (5 min)
3. `HANDOFF.md`           (15 min)
4. `ARCHITECTURE.md`      (10 min)
5. `DESIGN_TOKENS.md`     (skim — référence)
6. Le jalon que tu attaques + ses docs liés

**Tu es PM / designer ?** Lis :

1. `../README.md`
2. `RBAC.md`
3. `DESIGN_TOKENS.md`

**Tu es l'ops / DevOps ?** Lis :

1. `../README.md` §3 (build APK) + §5 (signing)
2. `WHATSAPP.md`
3. `API_CONTRACTS.md` §codes d'erreur

## Convention de versionnage

`vX.Y.Z+B` où :

- `X` = changement majeur de spec (cahier des charges révisé)
- `Y` = nouveau jalon livré
- `Z` = correctif
- `B` = `versionCode` Android (incrément monotone)

Actuel : **`v2.6.1+261`** (post-Jalon initial).
