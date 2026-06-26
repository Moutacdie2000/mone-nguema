# Repositories — couche d'accès aux données

Un fichier par module métier. Chaque repository :

1. Reçoit `ApiClient` par injection (par défaut le singleton)
2. Expose des méthodes typées (pas de `Map<String, dynamic>` qui fuit dans les écrans)
3. Bascule entre mode mock (`Seed`) et mode réseau via `ApiClient.mockMode`
4. Désérialise le JSON en modèles définis dans `lib/models.dart` (ou enrichis ici)

## Repositories à créer (Jalon 2)

| Fichier                       | Endpoints utilisés                                | Statut    |
|-------------------------------|---------------------------------------------------|-----------|
| `stock_repository.dart`       | `GET /stock`, `GET /stock/{id}`, `POST /stock/{id}/reorder` | ✅ exemple complet |
| `dashboard_repository.dart`   | `GET /dashboard/summary`                          | ⬜ à faire |
| `finance_repository.dart`     | `GET /finances/period`                            | ✅ fait (Jalon 2) |
| `event_repository.dart`       | `GET /events`, `POST /events/{id}/whatsapp/resend`| ✅ fait (Jalon 2) |
| `employee_repository.dart`    | `GET /employees`, `GET /employees/{id}/payslip`   | ✅ fait (Jalon 2) |
| `performance_repository.dart` | `GET /performance/leaderboard`, `GET /employees/{id}/profile` | ⬜ à faire |
| `store_repository.dart`       | `GET /stores`, `GET /stores/{id}`                 | ✅ fait (Jalon 2) |
| `sales_repository.dart`       | `POST /stores/{id}/sales`                         | ✅ fait (Jalon 8) |
| `chat_repository.dart`        | `GET /chat/channels` + WebSocket                  | ✅ liste faite (WS → Jalon 7) |
| `production_repository.dart`  | `GET /production/batches`                         | ⬜ à faire |
| `search_repository.dart`      | `GET /search`                                     | ⬜ à faire |
| `notification_repository.dart`| `GET /notifications`                              | ⬜ à faire |

## Pattern recommandé

```dart
class XxxRepository {
  final ApiClient _api;
  XxxRepository({ApiClient? api}) : _api = api ?? apiClient;

  Future<Xxx> get(String id) async {
    if (ApiClient.mockMode) {
      await Future.delayed(const Duration(milliseconds: 200));
      return Seed.xxx.firstWhere((x) => x.id == id);
    }
    final json = await _api.get('/xxx/$id');
    return _fromJson(json);
  }

  // ...
  Xxx _fromJson(Map<String, dynamic> j) => Xxx(/* ... */);
}

final xxxRepository = XxxRepository();
```

## Tests à écrire

`test/repositories/<nom>_test.dart` :

```dart
test('list() en mode mock renvoie Seed.stock', () async {
  // ApiClient.mockMode est const true par défaut
  final repo = StockRepository();
  final items = await repo.list();
  expect(items, equals(Seed.stock));
});

test('list() en mode réseau parse correctement', () async {
  final mockHttp = MockClient((req) async {
    expect(req.url.path, '/v1/stock');
    return http.Response('{"items":[{"id":"m-1","nom":"Sucre","unite":"kg",...}]}', 200);
  });
  final api = ApiClient(httpClient: mockHttp);
  final repo = StockRepository(api: api);
  final items = await repo.list();
  expect(items, hasLength(1));
  expect(items.first.nom, 'Sucre');
});
```
