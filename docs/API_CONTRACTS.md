# Contrats API — MONE Nguema Backend

Base URL : `https://api.mone-nguema.cm/v1` (à configurer via `--dart-define=API_BASE_URL=...`)

Tous les endpoints requièrent `Authorization: Bearer <jwt>` sauf `/auth/login`.

Format de réponse : JSON UTF-8.
Format d'erreur uniforme :

```json
{
  "error": {
    "code": "STOCK_NOT_FOUND",
    "message": "Matière première introuvable",
    "details": { "id": "m-vanille" }
  }
}
```

---

## 1. Auth

### POST `/auth/login`

```json
// Requête
{ "email": "m.nguema@mone-app.cm", "password": "..." }

// Réponse 200
{
  "token": "eyJhbGc...",
  "refresh_token": "rt_abc...",
  "expires_in": 3600,
  "user": {
    "id": "U001",
    "name": "M. Nguema",
    "initials": "MN",
    "role": "admin",          // admin | manager | employee
    "phone": "+237699020812"
  }
}
```

### POST `/auth/refresh`

```json
{ "refresh_token": "rt_abc..." }
// → mêmes champs token/expires_in
```

### POST `/auth/logout`

Vide. 204 No Content.

---

## 2. Dashboard

### GET `/dashboard/summary`

```json
{
  "solde_mois": 4600,
  "revenu_mois": 8900,
  "depense_mois": 4300,
  "indicateur": "green",        // green | blue | red
  "production_jour": 1240,
  "objectif_jour": 1600,
  "stock_critique_count": 1,
  "stock_critique_label": "Vanille · ratio 23.1%",
  "equipe_active": 14,
  "equipe_total": 16,
  "boutiques_count": 7,
  "monthly_revenue": [6500, 8500, 7800, 6500, 9200, 8900, 10500],
  "activity": [
    {
      "kind": "delivery",       // delivery | payslip | stock_alert | whatsapp
      "title": "Livraison Centre-Ville reçue",
      "subtitle": "il y a 12 min · 320 boîtes",
      "at": "2026-05-26T14:20:00Z"
    }
  ]
}
```

---

## 3. Stock

### GET `/stock`

```json
{
  "items": [
    {
      "id": "m-sucre",
      "nom": "Sucre",
      "unite": "kg",
      "actif": 500,
      "reserve": 200,
      "prix_unitaire": 2.50,
      "seuil_critique": 25
    }
  ]
}
```

### GET `/stock/{id}` — détail + mouvements

```json
{
  "item": { /* idem ci-dessus */ },
  "movements": [
    {
      "id": "mv-1",
      "kind": "out",            // in | out | adjustment
      "quantity": -1.2,
      "label": "Sortie production — Lot V-118",
      "at": "2026-05-26T09:30:00Z"
    }
  ],
  "supplier": {
    "id": "s-antalaha",
    "name": "Coopérative Antalaha",
    "country": "MG",
    "lead_time_days": 8,
    "price_per_unit": 180.0
  },
  "history_7d": [12.4, 13.2, 11.8, 11.0, 10.4, 10.2, 13.0]
}
```

### POST `/stock/{id}/reorder`

```json
// Requête
{ "quantity": 10 }
// Réponse 201
{ "order_id": "ORD-2206", "eta_days": 8 }
```

---

## 4. Finances

### GET `/finances/period?months=6`

```json
{
  "periods": [
    { "label": "Jan",  "month": "2026-01", "revenu": 8500,  "depenses": 4200, "solde": 4300,  "indicateur": "green" },
    { "label": "Fév",  "month": "2026-02", "revenu": 7800,  "depenses": 4500, "solde": 3300,  "indicateur": "blue" },
    { "label": "Mar",  "month": "2026-03", "revenu": 6500,  "depenses": 5200, "solde": 1300,  "indicateur": "red" },
    { "label": "Avr",  "month": "2026-04", "revenu": 9200,  "depenses": 4100, "solde": 5100,  "indicateur": "green" },
    { "label": "Mai",  "month": "2026-05", "revenu": 8900,  "depenses": 4300, "solde": 4600,  "indicateur": "green" },
    { "label": "Juin", "month": "2026-06", "revenu": 10500, "depenses": 4000, "solde": 6500,  "indicateur": "green" }
  ],
  "marge_nette": 41,
  "total_solde": 25100
}
```

**NB :** le champ `indicateur` est calculé côté serveur d'après la charte logique impérative :
- `solde > 4000` → `green`
- `2000 ≤ solde ≤ 4000` → `blue`
- `solde < 2000` → `red`

---

## 5. Calendrier / Événements

### GET `/events?month=2026-05`

```json
{
  "events": [
    {
      "id": "E-001",
      "day": 26,
      "starts_at": "2026-05-26T14:30:00Z",
      "ends_at":   "2026-05-26T16:00:00Z",
      "title": "Réunion mensuelle équipe",
      "where": "Atelier · salle nord",
      "kind": "meeting",        // meeting | delivery | demo | audit | closing
      "agenda": [
        "Bilan production Mai · 1 240 unités",
        "Performances individuelles & primes"
      ],
      "recipients": [
        { "employee_id": "E", "delivery": "read",      "read_at": "2026-05-26T14:31:00Z" },
        { "employee_id": "A", "delivery": "delivered", "read_at": null }
      ],
      "whatsapp_message_sid": "SMabc...",
      "whatsapp_sent_at": "2026-05-26T14:30:00Z"
    }
  ]
}
```

### POST `/events/{id}/whatsapp/resend`

Renvoie le rappel à tous les destinataires. 202 Accepted.

---

## 6. Personnel / Paies

### GET `/employees`

```json
{
  "employees": [
    {
      "id": "A",
      "nom": "Eyene Mendome",
      "initials": "EM",
      "poste": "Confiseuse Senior",
      "role": "employee",
      "salaire_base": 2500,
      "performance_mois": 95,
      "phone": "+237699020812",
      "points": 940,
      "badges": ["confiseuse_senior", "qualite_5"]
    }
  ]
}
```

### GET `/employees/{id}/payslip?month=2026-05`

```json
{
  "employee": { /* idem */ },
  "period": { "from": "2026-05-01", "to": "2026-05-31", "label": "Mai 2026" },
  "base": 2500,
  "performance": 95,
  "bonus": 0,
  "cotisations": 375,
  "net": 2125,
  "ref": "MONE-PAY-202605-001",
  "signature_sha256": "a7f3...b29c",
  "scenario_temoin": "A"        // null | "A" | "B"
}
```

**Validation impérative :**
- Si `performance > 100` alors `bonus = (performance - 100) * 10`, sinon `bonus = 0`
- `cotisations = base * 0.15`
- `net = (base + bonus) - cotisations`

### POST `/employees/{id}/payslip/send-whatsapp`

```json
{ "month": "2026-05" }
// → 202 Accepted, message envoyé via Twilio
```

---

## 7. Performances

### GET `/performance/leaderboard?period=2026-05`

```json
{
  "podium": [
    { "rank": 1, "employee_id": "E", "points": 1840 },
    { "rank": 2, "employee_id": "C", "points": 1610 },
    { "rank": 3, "employee_id": "B", "points": 1320 }
  ],
  "all": [ /* tous les employés triés par points desc */ ]
}
```

### GET `/employees/{id}/profile`

```json
{
  "employee": { /* idem */ },
  "history": [85, 92, 105, 118, 125, 132],
  "badges_acquired": ["maitre", "top1_x3", "qualite", "mentor", "production"],
  "badges_locked": [
    { "id": "excellence_x6", "label": "Excellence x6", "progress": 4, "target": 6 }
  ],
  "activities": [
    { "label": "Lot V-118 validé · qualité parfaite", "delta_points": 20, "at": "2026-05-26T..." }
  ]
}
```

### POST `/employees/{id}/award`

```json
{ "badge_id": "qualite_or", "note": "Trio de tête trois mois consécutifs" }
```

---

## 8. Points de Vente

### GET `/stores`

```json
{
  "stores": [
    {
      "id": "s-1",
      "nom": "Boutique Centre",
      "ville": "Yaoundé",
      "region": "Centre · Capitale",
      "lat": 3.8480, "lng": 11.5021,
      "map_x": 50, "map_y": 128,
      "statut": "open",         // open | low | closed
      "stock_ratio": 92,
      "ca_mois": 4820
    }
  ]
}
```

### GET `/stores/{id}`

```json
{
  "store": { /* idem */ },
  "sales_7d": [610, 720, 540, 880, 950, 720, 400],
  "team_on_duty": [
    { "employee_id": "C", "shift": "9h — 19h" }
  ],
  "inventory": [
    { "product_id": "p-miel-18", "name": "Bonbons miel forestier · Boîte 18",
      "sold_month": 124, "stock": 42, "price": 12.00 }
  ]
}
```

### POST `/stores/{id}/sales` — POS / Caisse

```json
// Requête
{
  "lines": [
    { "product_id": "p-miel-18", "qty": 2, "unit_price": 12.00 },
    { "product_id": "p-caramel-12", "qty": 1, "unit_price": 8.50 }
  ],
  "discount": 2.50,
  "payment_method": "mobile_money",     // cash | card | mobile_money | credit
  "cashier_id": "C",
  "client_id": null
}

// Réponse 201
{
  "sale_id": "T-4825",
  "total": 32.50,
  "discount": 2.50,
  "paid": 30.00,
  "receipt_url": "https://api.mone-nguema.cm/receipts/T-4825.pdf"
}
```

---

## 9. Chat

### GET `/chat/channels`

```json
{
  "channels": [
    {
      "id": "c-atelier",
      "name": "Atelier · Production",
      "kind": "group",          // group | dm
      "last_message": { "text": "Léa : Lot vanille prêt à 16h ✦", "at": "..." },
      "unread": 3,
      "members_count": 6
    }
  ]
}
```

### WS `/chat/{channel_id}` (WebSocket)

Connexion : `wss://api.mone-nguema.cm/v1/chat/c-atelier?token=<jwt>`

Messages serveur → client :

```json
{ "type": "message", "id": "msg-123",
  "channel_id": "c-atelier", "from": "E",
  "text": "Lot V-118 prêt", "at": "2026-05-26T14:32:00Z" }

{ "type": "typing", "channel_id": "c-atelier", "from": "C", "at": "..." }

{ "type": "read", "channel_id": "c-atelier", "by": "U001", "up_to_msg_id": "msg-123" }
```

Messages client → serveur :

```json
{ "type": "send", "channel_id": "c-atelier", "text": "Reçu, merci." }
{ "type": "typing", "channel_id": "c-atelier" }
{ "type": "mark_read", "channel_id": "c-atelier", "up_to_msg_id": "msg-123" }
```

---

## 10. Production

### GET `/production/batches`

```json
{
  "kpi": {
    "produced_today": 1240,
    "objective_today": 1600,
    "delta_vs_last_month_pct": 18
  },
  "batches": [
    {
      "id": "V-118",
      "label": "Lot Vanille — boîte cadeau prestige",
      "status": "in_progress",  // planned | in_progress | done | aborted
      "target": 120,
      "produced": 94,
      "progress_pct": 78,
      "eta": "2026-05-26T15:40:00Z"
    }
  ],
  "consumption": [
    { "material_id": "m-sucre",  "label": "Sucre",  "delta": -24,  "yield_pct": 96 }
  ]
}
```

### POST `/production/batches`

```json
// Requête
{ "label": "Lot Praline — coffret 24", "target": 80, "starts_at": "2026-05-27T08:00:00Z" }
// Réponse 201 : objet batch créé
```

---

## 11. Recherche globale

### GET `/search?q=<query>&kind=all`

```json
{
  "total": 6,
  "groups": [
    {
      "kind": "stock",
      "items": [
        { "kind": "stock", "id": "m-vanille", "title": "Vanille de Madagascar",
          "subtitle": "Stock critique · 13 L · ratio 23.1%", "tag": "MATIÈRE" }
      ]
    }
  ]
}
```

---

## 12. Notifications

### GET `/notifications`

```json
{
  "total": 23,
  "unread": 7,
  "groups": [
    {
      "label": "Aujourd'hui",
      "items": [
        { "id": "N001", "kind": "stock_alert",
          "title": "Vanille — stock sous le seuil critique",
          "subtitle": "il y a 18 min · ratio 23.1%",
          "tag": "STOCK", "read": false, "at": "..." }
      ]
    }
  ]
}
```

### POST `/notifications/mark-all-read`

204 No Content.

---

## Codes d'erreur

| Code                  | HTTP | Quand                                          |
|-----------------------|------|------------------------------------------------|
| `AUTH_INVALID`        | 401  | Token expiré ou inexistant                     |
| `AUTH_FORBIDDEN`      | 403  | RBAC : rôle insuffisant                        |
| `STOCK_NOT_FOUND`     | 404  | Matière première inexistante                   |
| `STOCK_BELOW_ZERO`    | 422  | Mouvement de sortie qui crée un solde négatif  |
| `PAYROLL_INVALID`     | 422  | Performance hors plage 0..200                  |
| `WHATSAPP_RATE_LIMIT` | 429  | Twilio rate limit                              |
| `WHATSAPP_INVALID_TO` | 400  | Numéro WhatsApp invalide                       |
| `INTERNAL`            | 500  | Erreur serveur                                 |

---

## Pagination (collections)

Tous les endpoints `GET` qui renvoient une liste supportent :

- `?page=1&limit=50` (défaut : page=1, limit=20)
- Réponse :

```json
{
  "items": [...],
  "page": 1,
  "limit": 50,
  "total": 213
}
```

---

*Spec figée — v1.0 · Mai 2026*
