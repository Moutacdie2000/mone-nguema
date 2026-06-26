import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import 'package:mone_nguema/data/api_client.dart';
import 'package:mone_nguema/models.dart';

/// Service de chat temps réel — Jalon 7.
///
/// Fournit un flux de messages par canal. En [ApiClient.mockMode] (par défaut),
/// le flux est simulé en mémoire : quelques messages d'amorçage, puis un
/// message entrant toutes les ~6 s, plus un indicateur de saisie occasionnel.
///
/// En mode réel, la connexion s'appuie sur un WebSocket
/// (`wss://…/chat/<canalId>?token=…`) dont les trames JSON sont converties en
/// [ChatMessage]. Cette branche reste fonctionnelle mais ne s'exécute pas en
/// mode mock.
///
/// Voir `docs/ARCHITECTURE.md` §État et `docs/API_CONTRACTS.md` pour le
/// contrat des trames.
class ChatService {
  /// État interne d'un canal connecté (mock ou réel).
  final Map<String, _CanalRuntime> _canaux = {};

  /// Jeton de session, armé après connexion (utilisé en mode réel).
  String? _token;

  /// Définit le jeton transmis au WebSocket en mode réel.
  /// Appelé après login, à l'image de [ApiClient.setToken].
  void setToken(String? token) {
    _token = token;
  }

  /// Ouvre (ou réutilise) le canal [canalId] et renvoie son flux de messages.
  ///
  /// En mode mock, le flux émet d'abord les messages d'amorçage, puis un
  /// message entrant simulé toutes les ~6 s. En mode réel, il relaie les
  /// trames WebSocket de type `message`.
  Stream<ChatMessage> connectChannel(String canalId) {
    final runtime = _canaux.putIfAbsent(
      canalId,
      () => ApiClient.mockMode
          ? _demarrerMock(canalId)
          : _demarrerReel(canalId),
    );
    return runtime.messages.stream;
  }

  /// Flux indiquant si quelqu'un est en train d'écrire dans [canalId].
  ///
  /// En mode mock, passe occasionnellement à `true` puis revient à `false`.
  /// En mode réel, reflète les trames `typing` reçues.
  Stream<bool> typing(String canalId) {
    final runtime = _canaux.putIfAbsent(
      canalId,
      () => ApiClient.mockMode
          ? _demarrerMock(canalId)
          : _demarrerReel(canalId),
    );
    return runtime.saisie.stream;
  }

  /// Envoie [texte] dans le canal [canalId].
  ///
  /// En mode mock : pousse immédiatement un message `deMoi` (non lu) dans le
  /// flux, puis le marque comme lu après ~1 s en ré-émettant une version
  /// mise à jour. En mode réel : sérialise une trame `send` vers le socket.
  Future<void> sendMessage(String canalId, String texte) async {
    final propre = texte.trim();
    if (propre.isEmpty) return;

    final runtime = _canaux.putIfAbsent(
      canalId,
      () => ApiClient.mockMode
          ? _demarrerMock(canalId)
          : _demarrerReel(canalId),
    );

    if (ApiClient.mockMode) {
      final id = 'm-${DateTime.now().microsecondsSinceEpoch}';
      final message = ChatMessage(
        id: id,
        canalId: canalId,
        auteur: 'Vous',
        texte: propre,
        envoyeLe: DateTime.now(),
        deMoi: true,
        lu: false,
      );
      runtime.messages.add(message);

      // Simule l'accusé de lecture : le même message réapparaît marqué « lu ».
      runtime.minuteurs.add(Timer(const Duration(seconds: 1), () {
        if (runtime.messages.isClosed) return;
        runtime.messages.add(ChatMessage(
          id: id,
          canalId: canalId,
          auteur: 'Vous',
          texte: propre,
          envoyeLe: message.envoyeLe,
          deMoi: true,
          lu: true,
        ));
      }));
      return;
    }

    // Mode réel — émission d'une trame `send` vers le WebSocket.
    runtime.socket?.sink.add(jsonEncode({
      'type': 'send',
      'channel_id': canalId,
      'text': propre,
    }));
  }

  /// Ferme le canal [canalId] : arrête les minuteurs/sockets et libère le flux.
  void disposeCanal(String canalId) {
    final runtime = _canaux.remove(canalId);
    runtime?.fermer();
  }

  /// Ferme tous les canaux ouverts (utile au nettoyage global).
  void disposeTout() {
    for (final id in _canaux.keys.toList()) {
      disposeCanal(id);
    }
  }

  // --- Mode mock -----------------------------------------------------------

  /// Crée un canal simulé : amorçage immédiat puis trafic périodique.
  _CanalRuntime _demarrerMock(String canalId) {
    final runtime = _CanalRuntime();
    final maintenant = DateTime.now();

    // Messages d'amorçage (émis dès qu'un abonné écoute le flux broadcast).
    runtime.messages.onListen = () {
      final amorce = <ChatMessage>[
        ChatMessage(
          id: 's1',
          canalId: canalId,
          auteur: 'Sylvie',
          texte: 'Salut chef, la cuisson vanille est terminée. '
              'Rendement nominal.',
          envoyeLe: maintenant.subtract(const Duration(minutes: 8)),
        ),
        ChatMessage(
          id: 's2',
          canalId: canalId,
          auteur: 'Léa',
          texte: '◉ Lot V-118 emballé et étiqueté.',
          envoyeLe: maintenant.subtract(const Duration(minutes: 6)),
        ),
        ChatMessage(
          id: 's3',
          canalId: canalId,
          auteur: 'Vous',
          texte: 'Parfait. Lancez la série dorée — finition couronne, '
              '120 unités.',
          envoyeLe: maintenant.subtract(const Duration(minutes: 5)),
          deMoi: true,
          lu: true,
        ),
      ];
      for (final m in amorce) {
        if (!runtime.messages.isClosed) runtime.messages.add(m);
      }
    };

    // Trafic entrant simulé toutes les ~6 s.
    var compteur = 0;
    const repliques = <(String, String)>[
      ('Léa', '◉ Lot prêt — qualité validée par l\'atelier. ✦'),
      ('Atelier', 'Conditionnement en cours, livraison 16h confirmée.'),
      ('Bernard', 'Je prends le relais sur l\'étiquetage.'),
      ('Léa', 'Stock vanille suffisant pour la série suivante.'),
    ];
    runtime.minuteurs.add(Timer.periodic(const Duration(seconds: 6), (_) {
      if (runtime.messages.isClosed) return;

      // Bref indicateur de saisie avant le message.
      if (!runtime.saisie.isClosed) runtime.saisie.add(true);
      runtime.minuteurs.add(Timer(const Duration(milliseconds: 1500), () {
        if (!runtime.saisie.isClosed) runtime.saisie.add(false);
        if (runtime.messages.isClosed) return;
        final (auteur, texte) = repliques[compteur % repliques.length];
        compteur++;
        runtime.messages.add(ChatMessage(
          id: 'mock-${DateTime.now().microsecondsSinceEpoch}',
          canalId: canalId,
          auteur: auteur,
          texte: texte,
          envoyeLe: DateTime.now(),
        ));
      }));
    }));

    return runtime;
  }

  // --- Mode réel -----------------------------------------------------------

  /// Crée un canal réel adossé à un WebSocket. Convertit chaque trame JSON
  /// `{type, id, from, text, at}` en [ChatMessage] (type `message`) ou met à
  /// jour l'indicateur de saisie (type `typing`).
  _CanalRuntime _demarrerReel(String canalId) {
    final runtime = _CanalRuntime();
    final uri = Uri.parse('${_wsBase()}/chat/$canalId?token=${_token ?? ''}');
    final socket = WebSocketChannel.connect(uri);
    runtime.socket = socket;

    runtime.abonnement = socket.stream.listen(
      (donnee) {
        try {
          final trame = jsonDecode(donnee as String) as Map<String, dynamic>;
          switch (trame['type']) {
            case 'message':
              if (runtime.messages.isClosed) return;
              runtime.messages.add(_depuisTrame(trame, canalId));
            case 'typing':
              if (runtime.saisie.isClosed) return;
              runtime.saisie.add(trame['active'] == true);
          }
        } catch (e) {
          debugPrint('Trame de chat invalide sur $canalId : $e');
        }
      },
      onError: (Object e) =>
          debugPrint('Erreur WebSocket sur le canal $canalId : $e'),
    );

    return runtime;
  }

  /// Convertit une trame `message` reçue du serveur en [ChatMessage].
  ChatMessage _depuisTrame(Map<String, dynamic> trame, String canalId) {
    final auteur = trame['from'] as String? ?? 'Inconnu';
    final horodatage = DateTime.tryParse(trame['at'] as String? ?? '') ??
        DateTime.now();
    return ChatMessage(
      id: trame['id'] as String? ??
          'srv-${DateTime.now().microsecondsSinceEpoch}',
      canalId: canalId,
      auteur: auteur,
      texte: trame['text'] as String? ?? '',
      envoyeLe: horodatage,
      deMoi: trame['mine'] == true,
      lu: trame['read'] == true,
    );
  }

  /// Dérive l'URL WebSocket (`wss`/`ws`) à partir de [ApiClient.baseUrl],
  /// ou d'un `--dart-define=WS_BASE_URL` explicite s'il est fourni.
  String _wsBase() {
    if (_wsBaseDefini.isNotEmpty) return _wsBaseDefini;
    final base = ApiClient.baseUrl;
    if (base.startsWith('https://')) {
      return base.replaceFirst('https://', 'wss://');
    }
    if (base.startsWith('http://')) {
      return base.replaceFirst('http://', 'ws://');
    }
    return base;
  }

  /// Override optionnel de l'URL WebSocket via `--dart-define`.
  static const String _wsBaseDefini = String.fromEnvironment(
    'WS_BASE_URL',
    defaultValue: '',
  );
}

/// État d'exécution d'un canal : flux, minuteurs et socket éventuel.
class _CanalRuntime {
  final StreamController<ChatMessage> messages =
      StreamController<ChatMessage>.broadcast();
  final StreamController<bool> saisie = StreamController<bool>.broadcast();
  final List<Timer> minuteurs = [];

  WebSocketChannel? socket;
  StreamSubscription<dynamic>? abonnement;

  /// Arrête tout (minuteurs, socket, abonnement) et ferme les flux.
  void fermer() {
    for (final t in minuteurs) {
      t.cancel();
    }
    minuteurs.clear();
    abonnement?.cancel();
    socket?.sink.close();
    if (!messages.isClosed) messages.close();
    if (!saisie.isClosed) saisie.close();
  }
}

/// Instance unique partagée par les écrans de chat.
final chatService = ChatService();
