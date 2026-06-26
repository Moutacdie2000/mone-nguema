import 'dart:convert';

import 'package:drift/drift.dart' show Value;

import '../../app_state.dart';
import '../../models.dart';
import '../api_client.dart';
import '../local_db.dart';
import '../seed.dart';

/// Accès aux canaux de discussion et à leurs messages.
///
/// En [ApiClient.localMode] (défaut) : persistance local-first sur la base
/// Drift via `baseLocale.daoChat`, chaque mutation déposant une opération dans
/// l'outbox de synchronisation. Base vide → aucun canal (pas de données seed).
/// En mode `API_MOCK=true` : données `Seed`. Sinon : appelle l'API REST.
class ChatRepository {
  final ApiClient _api;
  ChatRepository({ApiClient? api}) : _api = api ?? apiClient;

  /// Liste des canaux (groupes + messages directs).
  ///
  /// En mode local, `last` / `time` / `unread` sont dérivés des messages réels
  /// de chaque canal (chaîne vide et 0 si le canal n'a aucun message).
  Future<List<Channel>> canaux() async {
    if (ApiClient.localMode) {
      final canaux = await baseLocale.daoChat.listerCanaux();
      final resultat = <Channel>[];
      for (final canal in canaux) {
        final messages = await baseLocale.daoChat.messages(canal.id);
        final dernier = messages.isNotEmpty ? messages.last : null;
        final nonLus =
            messages.where((m) => !m.deMoi && !m.lu).length;
        resultat.add(Channel(
          id: canal.id,
          name: canal.nom,
          last: _apercu(dernier),
          time: dernier != null ? _heureDepuis(dernier.envoyeLe) : '',
          unread: nonLus,
          iconGlyph: canal.iconGlyph,
          dm: canal.dm,
          avatarInitiales: canal.avatarInitiales,
        ));
      }
      return resultat;
    }
    if (ApiClient.mockMode) {
      await Future.delayed(const Duration(milliseconds: 200));
      return Seed.channels;
    }
    final json = await _api.get('/chat/channels');
    final canaux = (json['channels'] as List).cast<Map<String, dynamic>>();
    return canaux.map(_depuisJson).toList();
  }

  /// Crée un canal de discussion.
  ///
  /// En mode local : insert `dirty` + outbox `create`. Renvoie l'identifiant
  /// du canal créé. Hors mode local : non disponible.
  Future<String> creerCanal({required String nom}) async {
    final id = 'c-${DateTime.now().microsecondsSinceEpoch}';
    final nomNet = nom.trim();

    if (ApiClient.localMode) {
      await baseLocale.daoChat.insererCanal(CanauxCompanion.insert(
        id: id,
        nom: nomNet,
        dirty: const Value(true),
        updatedAt: Value(DateTime.now()),
      ));
      await baseLocale.daoOutbox.enregistrer(
        entite: 'canal',
        entiteId: id,
        operation: 'create',
        payloadJson: jsonEncode({'id': id, 'nom': nomNet}),
      );
      return id;
    }
    throw UnsupportedError('Création de canal non disponible hors mode local.');
  }

  /// Messages d'un canal, du plus ancien au plus récent.
  ///
  /// En mode local : lus depuis Drift puis le canal est marqué « lu ». Hors
  /// mode local : non disponible (le temps réel passe par `chat_service`).
  Future<List<ChatMessage>> messages(String canalId) async {
    if (ApiClient.localMode) {
      final lignes = await baseLocale.daoChat.messages(canalId);
      await baseLocale.daoChat.marquerCanalLu(canalId);
      return lignes.map(_versMessage).toList();
    }
    throw UnsupportedError('Lecture des messages non disponible hors mode local.');
  }

  /// Envoie (insère) un message dans le canal [canalId].
  ///
  /// En mode local : insert (`deMoi = true`, auteur = utilisateur connecté) +
  /// outbox `create`. Renvoie le message inséré. Hors mode local : non
  /// disponible (l'envoi temps réel passe par `chat_service`).
  Future<ChatMessage> envoyer(String canalId, String texte) async {
    final propre = texte.trim();
    final id = 'msg-${DateTime.now().microsecondsSinceEpoch}';
    final maintenant = DateTime.now();
    final auteur = AppState.userName;

    if (ApiClient.localMode) {
      await baseLocale.daoChat.envoyerMessage(MessagesChatCompanion.insert(
        id: id,
        canalId: canalId,
        auteur: auteur,
        texte: propre,
        envoyeLe: Value(maintenant),
        deMoi: const Value(true),
        lu: const Value(true),
      ));
      await baseLocale.daoOutbox.enregistrer(
        entite: 'message_chat',
        entiteId: id,
        operation: 'create',
        payloadJson: jsonEncode({
          'id': id,
          'canal_id': canalId,
          'auteur': auteur,
          'texte': propre,
          'envoye_le': maintenant.toUtc().toIso8601String(),
        }),
      );
      return ChatMessage(
        id: id,
        canalId: canalId,
        auteur: auteur,
        texte: propre,
        envoyeLe: maintenant,
        deMoi: true,
        lu: true,
      );
    }
    throw UnsupportedError('Envoi de message non disponible hors mode local.');
  }

  // ────────────────────────────── Helpers privés ─────────────────────────────

  /// Mappe une ligne Drift [MessagesChatData] vers le modèle exposé aux écrans.
  ChatMessage _versMessage(MessagesChatData m) => ChatMessage(
        id: m.id,
        canalId: m.canalId,
        auteur: m.auteur,
        texte: m.texte,
        envoyeLe: m.envoyeLe,
        deMoi: m.deMoi,
        lu: m.lu,
      );

  /// Aperçu du dernier message pour la liste des canaux (auteur : texte).
  String _apercu(MessagesChatData? dernier) {
    if (dernier == null) return '';
    final prefixe = dernier.deMoi ? 'Vous' : dernier.auteur;
    return '$prefixe : ${dernier.texte}';
  }

  /// Heure courte d'un message : `HH:mm` si aujourd'hui, sinon `JJ/MM`.
  String _heureDepuis(DateTime quand) {
    final maintenant = DateTime.now();
    final memeJour = quand.year == maintenant.year &&
        quand.month == maintenant.month &&
        quand.day == maintenant.day;
    if (memeJour) {
      final h = quand.hour.toString().padLeft(2, '0');
      final m = quand.minute.toString().padLeft(2, '0');
      return '$h:$m';
    }
    final j = quand.day.toString().padLeft(2, '0');
    final mois = quand.month.toString().padLeft(2, '0');
    return '$j/$mois';
  }

  Channel _depuisJson(Map<String, dynamic> j) {
    final dernier = j['last_message'] as Map<String, dynamic>?;
    final estDm = j['kind'] == 'dm';
    return Channel(
      id: j['id'] as String,
      name: j['name'] as String,
      last: dernier?['text'] as String? ?? '',
      time: _heure(dernier?['at'] as String?),
      unread: (j['unread'] as num?)?.toInt() ?? 0,
      dm: estDm,
      avatarInitiales: estDm ? _initiales(j['name'] as String) : null,
    );
  }

  String _heure(String? iso) {
    if (iso == null) return '';
    final dt = DateTime.tryParse(iso);
    if (dt == null) return '';
    return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }

  /// Initiales (2 lettres max) pour l'avatar d'un message direct.
  String _initiales(String nom) {
    final parts = nom.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return (parts.first.substring(0, 1) + parts[1].substring(0, 1)).toUpperCase();
  }
}

/// Singleton — accessible depuis les écrans sans injection.
final chatRepository = ChatRepository();
