import 'dart:async';

import 'package:flutter/material.dart';

import '../data/api_client.dart';
import '../data/repositories/chat_repository.dart';
import '../models.dart';
import '../services/chat_service.dart';
import '../theme.dart';
import '../widgets/shared.dart';

/// Fil de discussion d'un canal.
///
/// En [ApiClient.localMode] (défaut) : les messages sont lus et insérés dans la
/// base Drift via [chatRepository] (lecture à l'ouverture, ajout local à
/// l'envoi). Sinon, le fil s'abonne au flux temps réel de [chatService]
/// (amorçage mock ou WebSocket réel) avec accusés de lecture et indicateur de
/// saisie. Le canal écouté est reçu en argument de route (son identifiant).
class ChatThreadScreen extends StatefulWidget {
  const ChatThreadScreen({super.key});

  @override
  State<ChatThreadScreen> createState() => _ChatThreadScreenState();
}

class _ChatThreadScreenState extends State<ChatThreadScreen> {
  /// Identifiant du canal affiché, reçu en argument de route.
  late String _canalId;

  /// Nom lisible du canal (résolu en mode local), à défaut son identifiant.
  String _nomCanal = '';

  /// Garde-fou : l'initialisation n'a lieu qu'une seule fois.
  bool _initialise = false;

  /// Messages accumulés, du plus ancien au plus récent.
  final List<ChatMessage> _messages = [];

  /// Indique si un correspondant est en train d'écrire (mode temps réel).
  bool _saisieEnCours = false;

  /// Chargement initial en cours (mode local).
  bool _chargement = true;

  final TextEditingController _champ = TextEditingController();
  final ScrollController _defilement = ScrollController();

  StreamSubscription<ChatMessage>? _abonnementMessages;
  StreamSubscription<bool>? _abonnementSaisie;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // L'argument de route n'est lisible qu'ici (pas dans initState). On
    // récupère l'id du canal choisi, puis on initialise une seule fois.
    if (_initialise) return;
    final argument = ModalRoute.of(context)?.settings.arguments;
    _canalId = argument is String && argument.isNotEmpty ? argument : '';
    _nomCanal = _canalId;
    _initialise = true;

    if (ApiClient.localMode) {
      _chargerMessagesLocaux();
    } else {
      _chargement = false;
      _abonnementMessages =
          chatService.connectChannel(_canalId).listen(_recevoirMessage);
      _abonnementSaisie = chatService.typing(_canalId).listen((actif) {
        if (!mounted) return;
        setState(() => _saisieEnCours = actif);
        if (actif) _defilerEnBas();
      });
    }
  }

  /// Charge les messages réels du canal depuis Drift (mode local) et résout le
  /// nom du canal pour l'en-tête.
  Future<void> _chargerMessagesLocaux() async {
    final nom = await _resoudreNomCanal();
    final messages = await chatRepository.messages(_canalId);
    if (!mounted) return;
    setState(() {
      _nomCanal = nom;
      _messages
        ..clear()
        ..addAll(messages);
      _chargement = false;
    });
    _defilerEnBas();
  }

  /// Retrouve le nom du canal parmi la liste des canaux ; repli sur l'id.
  Future<String> _resoudreNomCanal() async {
    final canaux = await chatRepository.canaux();
    for (final canal in canaux) {
      if (canal.id == _canalId) return canal.name;
    }
    return _canalId;
  }

  @override
  void dispose() {
    _abonnementMessages?.cancel();
    _abonnementSaisie?.cancel();
    if (!ApiClient.localMode) chatService.disposeCanal(_canalId);
    _champ.dispose();
    _defilement.dispose();
    super.dispose();
  }

  /// Intègre un message reçu : remplace s'il existe déjà (accusé de lecture),
  /// sinon l'ajoute à la fin. Puis défile vers le bas.
  void _recevoirMessage(ChatMessage message) {
    if (!mounted) return;
    setState(() {
      final index = _messages.indexWhere((m) => m.id == message.id);
      if (index >= 0) {
        _messages[index] = message;
      } else {
        _messages.add(message);
      }
    });
    _defilerEnBas();
  }

  /// Envoie le contenu du champ puis le vide.
  ///
  /// En mode local : insère le message via [chatRepository] puis l'ajoute au
  /// fil. Sinon : délègue au flux temps réel de [chatService].
  Future<void> _envoyer() async {
    final texte = _champ.text.trim();
    if (texte.isEmpty) return;
    _champ.clear();

    if (ApiClient.localMode) {
      final message = await chatRepository.envoyer(_canalId, texte);
      if (!mounted) return;
      setState(() => _messages.add(message));
      _defilerEnBas();
      return;
    }
    chatService.sendMessage(_canalId, texte);
  }

  /// Défile en douceur jusqu'au dernier message (après le rendu).
  void _defilerEnBas() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_defilement.hasClients) return;
      _defilement.animateTo(
        _defilement.position.maxScrollExtent,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
  }

  /// Formate l'heure d'envoi en `HH:mm`.
  String _heure(DateTime quand) {
    final h = quand.hour.toString().padLeft(2, '0');
    final m = quand.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  /// Séparateur de date du jour, ex. « ── AUJOURD'HUI · 27 MAI ── ».
  String _bandeauJour() {
    const mois = [
      'JANV', 'FÉVR', 'MARS', 'AVR', 'MAI', 'JUIN',
      'JUIL', 'AOÛT', 'SEPT', 'OCT', 'NOV', 'DÉC',
    ];
    final maintenant = DateTime.now();
    return '── AUJOURD\'HUI · ${maintenant.day} ${mois[maintenant.month - 1]} ──';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MoneTokens.ink,
      body: MoneBackground(
        child: SafeArea(
          child: Column(
            children: [
              _entete(context),
              Expanded(
                child: _chargement
                    ? const MoneLoading()
                    : ListView(
                        controller: _defilement,
                        padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                        children: [
                          Center(
                            child: Text(_bandeauJour(),
                                style: MoneFonts.sans(
                                    size: 9,
                                    color: MoneTokens.steel,
                                    letterSpacing: 2)),
                          ),
                          const SizedBox(height: 12),
                          if (_messages.isEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 40),
                              child: Center(
                                child: Text('Aucun message — démarrez la conversation.',
                                    textAlign: TextAlign.center,
                                    style: MoneFonts.sans(
                                        size: 12, color: MoneTokens.steel)),
                              ),
                            ),
                          ..._messages.map(_bulle),
                          if (_saisieEnCours) _indicateurSaisie(),
                        ],
                      ),
              ),
              _barreSaisie(),
            ],
          ),
        ),
      ),
    );
  }

  /// En-tête du fil (retour, titre du canal, statut chiffré).
  Widget _entete(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.white.withOpacity(0.06))),
      ),
      child: Row(children: [
        IconButton(
          onPressed: () => Navigator.maybePop(context),
          icon: const Icon(Icons.arrow_back, color: MoneTokens.light),
        ),
        Expanded(
          child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: MoneTokens.gold.withOpacity(0.15),
              ),
              child: const Center(
                  child: Text('◉',
                      style: TextStyle(color: MoneTokens.gold, fontSize: 16))),
            ),
            const SizedBox(width: 10),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_nomCanal, style: MoneFonts.sans(size: 13)),
              Text('● MESSAGERIE CHIFFRÉE · E2E',
                  style: MoneFonts.sans(
                      size: 9,
                      color: MoneTokens.greenSoft,
                      letterSpacing: 1)),
            ]),
          ]),
        ),
        const SizedBox(width: 48),
      ]),
    );
  }

  /// Bulle de message : dorée et alignée à droite si [ChatMessage.deMoi],
  /// translucide et alignée à gauche sinon.
  Widget _bulle(ChatMessage m) {
    final couleurTexte =
        m.deMoi ? const Color(0xFF1A1305) : MoneTokens.light;
    return Align(
      alignment: m.deMoi ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.78),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: m.deMoi ? null : Colors.white.withOpacity(0.07),
          gradient: m.deMoi
              ? const LinearGradient(
                  colors: [MoneTokens.gold, MoneTokens.goldDark])
              : null,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(m.deMoi ? 18 : 4),
            topRight: Radius.circular(m.deMoi ? 4 : 18),
            bottomLeft: const Radius.circular(18),
            bottomRight: const Radius.circular(18),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!m.deMoi)
              Text(m.auteur,
                  style: MoneFonts.sans(
                      size: 9,
                      color: MoneTokens.gold,
                      letterSpacing: 1)),
            Text(m.texte,
                style: MoneFonts.sans(
                    size: 13, color: couleurTexte, height: 1.4)),
            Row(mainAxisSize: MainAxisSize.min, children: [
              Text(_heure(m.envoyeLe),
                  style: MoneFonts.sans(
                      size: 9,
                      color: couleurTexte.withOpacity(0.6),
                      letterSpacing: 1)),
              if (m.deMoi) ...[
                const SizedBox(width: 4),
                // ✓ à l'envoi, ✓✓ doré une fois lu.
                Text(m.lu ? '✓✓' : '✓',
                    style: MoneFonts.sans(
                        size: 9,
                        color: m.lu
                            ? MoneTokens.goldSoft
                            : couleurTexte.withOpacity(0.6),
                        letterSpacing: 1)),
              ],
            ]),
          ],
        ),
      ),
    );
  }

  /// Bulle « Quelqu'un écrit… » avec trois points.
  Widget _indicateurSaisie() {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.07),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(4),
            topRight: Radius.circular(18),
            bottomLeft: Radius.circular(18),
            bottomRight: Radius.circular(18),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(mainAxisSize: MainAxisSize.min, children: [
              for (var i = 0; i < 3; i++) ...[
                Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: MoneTokens.steel.withOpacity(0.6),
                      shape: BoxShape.circle,
                    )),
                if (i < 2) const SizedBox(width: 3),
              ],
            ]),
            const SizedBox(height: 4),
            Text('Quelqu\'un écrit…',
                style: MoneFonts.sans(
                    size: 9, color: MoneTokens.steel, letterSpacing: 1)),
          ],
        ),
      ),
    );
  }

  /// Barre de saisie en bas (champ + bouton d'envoi doré).
  Widget _barreSaisie() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 16),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 4, 4, 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(100),
          color: Colors.black.withOpacity(0.3),
          border: Border.all(color: Colors.white.withOpacity(0.08)),
        ),
        child: Row(children: [
          Expanded(
            child: TextField(
              controller: _champ,
              style: MoneFonts.sans(size: 13),
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _envoyer(),
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: 'Votre message…',
                hintStyle: MoneFonts.sans(size: 13, color: MoneTokens.steel),
                isDense: true,
              ),
            ),
          ),
          GestureDetector(
            onTap: _envoyer,
            child: Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient:
                    LinearGradient(colors: [MoneTokens.gold, MoneTokens.goldDark]),
              ),
              child: const Icon(Icons.send, size: 16, color: Color(0xFF1A1305)),
            ),
          ),
        ]),
      ),
    );
  }
}
