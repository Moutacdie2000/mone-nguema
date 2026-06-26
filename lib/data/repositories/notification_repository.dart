import '../api_client.dart';
import '../local_db.dart';

/// Accès aux notifications (module Notifications).
///
/// En [ApiClient.localMode] (défaut) : persistance local-first sur la base
/// Drift via `baseLocale.daoNotifications`, regroupée par jour relatif côté
/// repository. En mode `API_MOCK=true` : groupes construits en dur. En mode
/// réel, appelle :
///   - `GET /notifications` → groupes par jour relatif,
///   - `POST /notifications/mark-all-read` → marque tout comme lu (204).
class NotificationRepository {
  final ApiClient _api;
  NotificationRepository({ApiClient? api}) : _api = api ?? apiClient;

  /// Liste des notifications groupées par jour relatif.
  ///
  /// Le backend renvoie `{ total, unread, groups }` où chaque groupe
  /// `{ label, items }` regroupe les notifications d'un même jour. On n'expose
  /// ici que la liste `groups`.
  Future<List<GroupeNotif>> liste() async {
    if (ApiClient.localMode) {
      final lignes = await baseLocale.daoNotifications.lister();
      final items = lignes.map(_versItemNotif).toList();
      return _regrouperParJour(items);
    }
    if (ApiClient.mockMode) {
      await Future.delayed(const Duration(milliseconds: 200));
      return const [
        GroupeNotif(
          label: "Aujourd'hui",
          items: [
            ItemNotif(
              id: 'n-1',
              kind: 'stock_alert',
              titre: 'Stock critique — Vanille',
              sousTitre: 'Ratio de réserve sous le seuil',
              tag: 'STOCK',
              lu: false,
              le: '2026-05-26T08:30:00Z',
            ),
            ItemNotif(
              id: 'n-2',
              kind: 'delivery',
              titre: 'Réapprovisionnement reçu',
              sousTitre: 'Réception Antalaha · 3 L',
              tag: 'LIVRAISON',
              lu: false,
              le: '2026-05-26T10:00:00Z',
            ),
          ],
        ),
        GroupeNotif(
          label: 'Hier',
          items: [
            ItemNotif(
              id: 'n-3',
              kind: 'whatsapp',
              titre: 'Réunion mensuelle confirmée',
              sousTitre: '14 destinataires notifiés',
              tag: 'WHATSAPP',
              lu: true,
              le: '2026-05-25T14:30:00Z',
            ),
          ],
        ),
      ];
    }
    final json = await _api.get('/notifications');
    final groupes = (json['groups'] as List? ?? const []).cast<Map<String, dynamic>>();
    return groupes.map(GroupeNotif.depuisJson).toList();
  }

  /// Marque toutes les notifications comme lues.
  Future<void> toutMarquerLu() async {
    if (ApiClient.localMode) {
      await baseLocale.daoNotifications.marquerToutLu();
      return;
    }
    if (ApiClient.mockMode) {
      await Future.delayed(const Duration(milliseconds: 200));
      return;
    }
    await _api.post('/notifications/mark-all-read');
  }

  /// Convertit une notification Drift en [ItemNotif] (le champ Drift `genre`
  /// devient `kind`, et `le` est sérialisé en ISO 8601 attendu par l'écran).
  ItemNotif _versItemNotif(Notification n) => ItemNotif(
        id: n.id,
        kind: n.genre,
        titre: n.titre,
        sousTitre: n.sousTitre,
        tag: n.tag,
        lu: n.lu,
        le: n.le.toIso8601String(),
      );

  /// Regroupe des notifications (déjà triées de la plus récente à la plus
  /// ancienne) par jour relatif : « Aujourd'hui », « Hier » ou « Plus tôt ».
  /// Les groupes sont produits dans l'ordre de première apparition, ce qui
  /// place naturellement « Aujourd'hui » avant « Hier » avant « Plus tôt ».
  List<GroupeNotif> _regrouperParJour(List<ItemNotif> items) {
    final ordre = <String>[];
    final parLabel = <String, List<ItemNotif>>{};
    for (final item in items) {
      final label = _libelleJour(item.le);
      if (!parLabel.containsKey(label)) {
        ordre.add(label);
        parLabel[label] = <ItemNotif>[];
      }
      parLabel[label]!.add(item);
    }
    return [
      for (final label in ordre)
        GroupeNotif(label: label, items: parLabel[label]!),
    ];
  }

  /// Libellé de jour relatif d'une date ISO 8601 [iso] par rapport à
  /// aujourd'hui : « Aujourd'hui », « Hier », sinon « Plus tôt ».
  String _libelleJour(String iso) {
    final quand = DateTime.tryParse(iso)?.toLocal();
    if (quand == null) return 'Plus tôt';
    final maintenant = DateTime.now();
    final aujourdHui = DateTime(maintenant.year, maintenant.month, maintenant.day);
    final jourNotif = DateTime(quand.year, quand.month, quand.day);
    final ecartJours = aujourdHui.difference(jourNotif).inDays;
    if (ecartJours <= 0) return "Aujourd'hui";
    if (ecartJours == 1) return 'Hier';
    return 'Plus tôt';
  }
}

/// Un groupe de notifications partageant le même jour relatif.
class GroupeNotif {
  final String label; // "Aujourd'hui" | 'Hier' | 'Plus tôt'
  final List<ItemNotif> items;

  const GroupeNotif({
    required this.label,
    required this.items,
  });

  factory GroupeNotif.depuisJson(Map<String, dynamic> json) => GroupeNotif(
        label: json['label'] as String,
        items: (json['items'] as List? ?? const [])
            .cast<Map<String, dynamic>>()
            .map(ItemNotif.depuisJson)
            .toList(),
      );
}

/// Une notification unitaire.
class ItemNotif {
  final String id;
  final String kind; // 'delivery' | 'payslip' | 'stock_alert' | 'whatsapp'
  final String titre;
  final String? sousTitre;
  final String? tag;
  final bool lu;
  final String le; // ISO 8601

  const ItemNotif({
    required this.id,
    required this.kind,
    required this.titre,
    required this.sousTitre,
    required this.tag,
    required this.lu,
    required this.le,
  });

  factory ItemNotif.depuisJson(Map<String, dynamic> json) => ItemNotif(
        id: json['id'] as String,
        kind: json['kind'] as String,
        titre: json['title'] as String,
        sousTitre: json['subtitle'] as String?,
        tag: json['tag'] as String?,
        lu: json['read'] as bool? ?? false,
        le: json['at'] as String,
      );
}

/// Singleton — accessible depuis les écrans sans injection.
final notificationRepository = NotificationRepository();
