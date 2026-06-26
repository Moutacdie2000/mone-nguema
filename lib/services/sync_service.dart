import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../app_state.dart';
import '../data/api_client.dart';
import '../data/local_db.dart';
import 'auth_service.dart';
import 'sales_service.dart';

/// Service de synchronisation réelle — draine l'Outbox vers le backend
/// lorsque l'appareil est en ligne, expose l'état connecté / hors-ligne et le
/// nombre d'opérations restant à pousser.
///
/// La connexion réelle (et non plus le drapeau de démonstration
/// [AppState.horsLigne]) décide si l'on tente une synchronisation. L'état est
/// publié via [etat] pour alimenter l'indicateur du header.
class SyncService {
  SyncService({BaseLocale? db, ApiClient? api, SalesService? sales})
      : _db = db ?? baseLocale,
        _api = api ?? apiClient,
        _sales = sales ?? salesService;

  final BaseLocale _db;
  final ApiClient _api;
  final SalesService _sales;

  /// État courant publié au header : en ligne ou non + opérations en attente.
  final ValueNotifier<({bool enLigne, int enAttente})> etat =
      ValueNotifier((enLigne: false, enAttente: 0));

  /// Minuteur de la passe périodique (toutes les 20 s).
  Timer? _minuteur;

  /// Vrai si un jeton backend a déjà été obtenu durant cette session.
  bool _jetonBackendObtenu = false;

  /// Évite le chevauchement de deux passes de synchronisation.
  bool _enCours = false;

  /// Routage `Outbox.entite` → ressource REST du backend (CONTRAT).
  static const Map<String, String> _ressources = {
    'utilisateur': '/users',
    'boutique': '/stores',
    'matiere': '/stock',
    'type': '/types',
    'evenement': '/events',
    'periode_finance': '/finances/period',
    'lot_production': '/production/batches',
    'canal': '/chat/channels',
    'message_chat': '/chat/channels',
  };

  /// Vérifie la connexion au backend via `GET /health` (timeout 4 s).
  /// Met à jour [AppState.enLigne] et le champ `enLigne` de [etat].
  Future<bool> verifierConnexion() async {
    var enLigne = false;
    try {
      await _api.get('/health').timeout(const Duration(seconds: 4));
      enLigne = true;
    } catch (_) {
      // Toute erreur (réseau, timeout, statut HTTP) ⇒ considéré hors-ligne.
      enLigne = false;
    }
    AppState.enLigne = enLigne;
    etat.value = (enLigne: enLigne, enAttente: etat.value.enAttente);
    return enLigne;
  }

  /// S'assure d'un jeton backend valide pour pousser les opérations.
  ///
  /// Le login local ne délivre pas de JWT serveur : on s'authentifie une fois
  /// avec le compte administrateur par défaut puis on met le jeton en cache via
  /// [ApiClient.setToken]. Renvoie `false` si le serveur est absent / refuse.
  Future<bool> _assurerJetonBackend() async {
    if (_jetonBackendObtenu) return true;
    try {
      final json = await _api.post('/auth/login', body: {
        'email': AdminParDefaut.email,
        'password': AdminParDefaut.motDePasse,
      }).timeout(const Duration(seconds: 4));
      final token = json['token'] as String?;
      if (token == null) return false;
      _api.setToken(token);
      _jetonBackendObtenu = true;
      return true;
    } catch (e) {
      debugPrint('Synchro : login backend impossible — $e');
      return false;
    }
  }

  /// Lance une passe complète de synchronisation :
  ///  1. vérifie la connexion ; si hors-ligne, ne pousse rien ;
  ///  2. s'assure d'un jeton backend ;
  ///  3. draine l'Outbox dans l'ordre d'arrivée (route chaque op vers le
  ///     backend selon le CONTRAT) ; succès ⇒ suppression, échec récupérable
  ///     ⇒ l'opération reste en file ([DaoOutbox.marquerEchec]) ;
  ///  4. délègue ensuite la synchro des ventes à [SalesService.syncPending] ;
  ///  5. recalcule le nombre d'opérations en attente publié dans [etat].
  Future<void> synchroniser() async {
    if (_enCours) return;
    _enCours = true;
    try {
      final enLigne = await verifierConnexion();
      if (enLigne && await _assurerJetonBackend()) {
        await _drainerOutbox();
        await _sales.syncPending();
      }
      await _rafraichirCompteur();
    } finally {
      _enCours = false;
    }
  }

  /// Draine la file Outbox : pousse chaque opération dans l'ordre puis la
  /// supprime en cas de succès ; sinon la conserve via [DaoOutbox.marquerEchec].
  Future<void> _drainerOutbox() async {
    final operations = await _db.daoOutbox.enAttente();
    for (final op in operations) {
      try {
        await _pousser(op);
        await _db.daoOutbox.supprimer(op.id);
      } catch (e) {
        // Échec récupérable (réseau, 404/501 d'un endpoint pas encore prêt,
        // erreur serveur) : l'opération reste en file pour un prochain essai.
        await _db.daoOutbox.marquerEchec(op.id, e.toString());
        debugPrint('Synchro : échec ${op.entite}/${op.entiteId} — $e');
      }
    }
  }

  /// Pousse une opération unique vers le backend selon le CONTRAT.
  ///
  /// `create`/`update` ⇒ `POST <ressource>` (upsert par id côté serveur) avec
  /// le payload décodé comme corps. `delete` ⇒ `DELETE <ressource>/<entiteId>`.
  /// Les messages de chat sont rattachés à leur canal :
  /// `/chat/channels/<canalId>/messages`.
  Future<void> _pousser(OutboxData op) async {
    final ressource = _ressources[op.entite];
    if (ressource == null) {
      // Entité inconnue : on la retire de la file (rien à router).
      throw StateError('Entité non routée : ${op.entite}');
    }

    final estMessage = op.entite == 'message_chat';

    if (op.operation == 'delete') {
      if (estMessage) {
        final canalId = _canalDuMessage(op.payloadJson);
        await _api.delete('$ressource/$canalId/messages/${op.entiteId}');
      } else {
        await _api.delete('$ressource/${op.entiteId}');
      }
      return;
    }

    // create / update : upsert par id côté serveur.
    final corps = jsonDecode(op.payloadJson) as Map<String, dynamic>;
    if (estMessage) {
      final canalId = _canalDuMessage(op.payloadJson, corps: corps);
      await _api.post('$ressource/$canalId/messages', body: corps);
    } else {
      await _api.post(ressource, body: corps);
    }
  }

  /// Extrait l'identifiant de canal d'un message depuis son payload JSON.
  /// Tolère plusieurs clés possibles (`canalId`, `canal_id`, `channel_id`).
  String _canalDuMessage(String payloadJson, {Map<String, dynamic>? corps}) {
    final map = corps ?? jsonDecode(payloadJson) as Map<String, dynamic>;
    final canal = map['canalId'] ?? map['canal_id'] ?? map['channel_id'];
    if (canal == null) {
      throw StateError('Message de chat sans canalId dans le payload');
    }
    return canal.toString();
  }

  /// Recalcule et publie le nombre total d'opérations en attente :
  /// file Outbox générique + ventes POS en attente.
  Future<void> _rafraichirCompteur() async {
    final enAttente =
        await _db.daoOutbox.compter() + await _sales.nombreEnAttente();
    etat.value = (enLigne: AppState.enLigne, enAttente: enAttente);
  }

  /// Démarre la synchronisation périodique (toutes les 20 s) avec une première
  /// passe immédiate. Idempotent : un second appel ne crée pas de doublon.
  void demarrer() {
    if (_minuteur != null) return;
    // Passe immédiate (sans bloquer l'amorçage de l'application).
    unawaited(synchroniser());
    _minuteur = Timer.periodic(const Duration(seconds: 20), (_) {
      unawaited(synchroniser());
    });
  }

  /// Arrête la synchronisation périodique (libère le minuteur).
  void arreter() {
    _minuteur?.cancel();
    _minuteur = null;
  }
}

/// Instance unique partagée par le header, `main` et les écrans.
final syncService = SyncService();
