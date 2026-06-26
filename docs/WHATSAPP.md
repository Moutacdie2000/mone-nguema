# Intégration WhatsApp Business — Twilio

## 1. Pré-requis (côté Twilio)

1. Créer un compte Twilio : <https://www.twilio.com/try-twilio>
2. Activer le **WhatsApp Business Sandbox** :
   <https://console.twilio.com/us1/develop/sms/try-it-out/whatsapp-learn>
3. Approuver les templates de message MONE Nguema auprès de Twilio + Meta
4. Récupérer :
   - `Account SID` (commence par `AC...`)
   - `Auth Token`
   - Numéro émetteur (format `whatsapp:+33XXXXXXXXX`)

---

## 2. Configuration dans l'app

Trois variables `--dart-define` à passer au build :

```bash
flutter run \
  --dart-define=TWILIO_SID=ACxxx \
  --dart-define=TWILIO_TOKEN=xxxxx \
  --dart-define=TWILIO_FROM=whatsapp:+33123456789
```

Si `TWILIO_SID` est vide, le service bascule en **mode `simulate`** (logs console, pas d'envoi réseau). C'est le comportement par défaut pour le développement.

Lecture dans le code :

```dart
final svc = WhatsAppService.fromEnv();
```

---

## 3. Template officiel approuvé MONE

Exactement la formule du cahier des charges §5 :

```
Rappel Automatique MONE Nguema : {event_label}.
```

**Exemples concrets :**

```
Rappel Automatique MONE Nguema : Réunion mensuelle équipe — 26/05 14:30, atelier Yaoundé.
Rappel Automatique MONE Nguema : Fiche de paie Mai 2026 disponible — net 2 125 €.
Rappel Automatique MONE Nguema : Livraison Beurre Lot #B-422 — 16:00 Quai B.
```

**À approuver côté Meta pour passer en production :**

- Soumettre le template via Twilio Console → WhatsApp → Senders → Templates
- Catégorie : `UTILITY` (rappels professionnels)
- Langue principale : `fr` (français)
- Variables : `{{1}}` = `event_label`

---

## 4. Utilisation dans le code

### Envoi simple

```dart
final svc = WhatsAppService.fromEnv();
final sid = await svc.sendReminder(
  employeePhone: '+237699020812',
  eventLabel: 'Réunion mensuelle équipe — 26/05 14:30, atelier Yaoundé',
);
debugPrint('Message envoyé : $sid');
```

### Envoi groupé (cas du Calendrier)

```dart
Future<List<String>> sendToTeam(CalendarEvent evt, List<Employee> recipients) async {
  final svc = WhatsAppService.fromEnv();
  final sids = <String>[];
  for (final emp in recipients) {
    try {
      final sid = await svc.sendReminder(
        employeePhone: emp.telephone,
        eventLabel: '${evt.titre} — ${evt.quand}',
      );
      sids.add(sid);
    } on Exception catch (e) {
      debugPrint('Échec envoi à ${emp.nom}: $e');
      // continuer avec les autres
    }
  }
  return sids;
}
```

⚠️ **Twilio Sandbox limite à ~5 msg/jour gratuits.** Pour 14 destinataires, prévoir un compte payant.

---

## 5. Statuts de livraison

Twilio renvoie un `message_sid` immédiat — la livraison est **asynchrone**. Pour suivre :

1. Configurer un **webhook Twilio** : `https://api.mone-nguema.cm/v1/twilio/status-callback`
2. Au moment de l'envoi, passer `StatusCallback=<url>` dans le body POST
3. Le serveur reçoit des callbacks avec `MessageStatus` : `queued`, `sent`, `delivered`, `read`, `failed`
4. Le serveur stocke par `MessageSid` et expose `GET /events/{id}` avec le champ `recipients[].delivery`

Côté Flutter, on lit l'état depuis l'API — pas besoin de gérer les webhooks directement.

---

## 6. Cas d'erreur à gérer

| Code Twilio | Message              | Action côté app                              |
|-------------|----------------------|----------------------------------------------|
| 21211       | Invalid To Number    | Marquer le destinataire « ⚠ Numéro invalide » |
| 21610       | Unsubscribed         | Retirer le destinataire de la liste WhatsApp |
| 20429       | Too Many Requests    | Retry exponentiel (1s, 2s, 4s, abandon)      |
| 63016       | Outside 24h window   | Utiliser un template approuvé seulement      |
| 63007       | Template not found   | Vérifier l'approbation Meta du template      |

---

## 7. Évènements déclencheurs (à brancher)

Selon le cahier des charges §5 :

- **Réunion / événement** : 30 min avant `event.starts_at` (côté serveur cron)
- **Livraison reçue** : à la création du mouvement de stock entrant → notif au chef d'équipe
- **Fiche de paie générée** : après calcul mensuel → notif à l'employé concerné
- **Stock critique** : ratio < seuil → notif à l'admin

Tous ces déclencheurs sont **côté serveur** — l'app Flutter expose juste un bouton « Renvoyer rappel manuellement » dans `EventDetailScreen`.

---

## 8. Tests

`test/whatsapp_service_test.dart` :

```dart
test('Mode simulate retourne un SID factice', () async {
  final svc = WhatsAppService(
    accountSid: '', authToken: '', fromNumber: 'whatsapp:+33000', simulate: true,
  );
  final sid = await svc.sendReminder(
    employeePhone: '+237699020812',
    eventLabel: 'Test',
  );
  expect(sid, startsWith('SM_SIMULATED_'));
});
```

Pour tester en mode réel : mock `http.Client` avec `mocktail` et vérifier le body POST.

---

## 9. Conformité

- **RGPD :** consentement explicite requis pour envoyer des messages WhatsApp à un employé (clause à intégrer au contrat de travail)
- **Données :** ne jamais inclure de net à payer, mot de passe, ou données médicales dans un message WhatsApp
- **Audit :** chaque envoi est journalisé côté serveur (`GET /audit/whatsapp?from=...&to=...`)

---

*Spec WhatsApp — Maison MONE Nguema · v2.6.1*
