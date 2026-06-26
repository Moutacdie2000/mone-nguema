import 'dart:convert';

import 'package:drift/drift.dart' show Value;

import '../../models.dart';
import '../../services/whatsapp_launcher.dart';
import '../api_client.dart';
import '../local_db.dart';
import '../seed.dart';
import 'types_repository.dart';

/// Accès au calendrier / événements.
///
/// En [ApiClient.localMode] (défaut) : persistance local-first sur la base
/// Drift via `baseLocale.daoEvenements`, chaque mutation déposant une opération
/// dans l'outbox de synchronisation. En mode `API_MOCK=true` : données `Seed`.
/// Sinon : appelle l'API REST (`GET /events`, …).
class EventRepository {
  final ApiClient _api;
  EventRepository({ApiClient? api}) : _api = api ?? apiClient;

  /// Correspondance type d'événement → code couleur (repli quand le référentiel
  /// typé ne fournit pas de couleur explicite).
  static const Map<String, String> _couleursParType = {
    'meeting': 'gold',
    'delivery': 'blue',
    'demo': 'gold',
    'audit': 'red',
    'closing': 'gold',
  };

  /// Événements à venir pour un mois (`YYYY-MM`). Défaut : mois courant côté
  /// serveur. En mode local, tous les événements persistés sont renvoyés (le
  /// regroupement par mois est assuré par l'écran à partir du `jour`).
  Future<List<CalendarEvent>> aVenir({String? mois}) async {
    if (ApiClient.localMode) {
      final lignes = await baseLocale.daoEvenements.lister();
      // Couleurs par type résolues une fois via le référentiel typé.
      final couleursType = await _couleursReferentiel();
      return lignes.map((e) => _versCalendarEvent(e, couleursType)).toList();
    }
    if (ApiClient.mockMode) {
      await Future.delayed(const Duration(milliseconds: 200));
      return Seed.upcomingEvents;
    }
    final json = await _api.get('/events', query: mois == null ? null : {'month': mois});
    final evts = (json['events'] as List).cast<Map<String, dynamic>>();
    return evts.map(_depuisJson).toList();
  }

  /// Crée un événement de calendrier.
  ///
  /// En mode local : insert `dirty` + outbox `create` ; renvoie le
  /// [CalendarEvent] tel qu'il sera affiché. En mode mock : objet synthétique.
  /// En mode HTTP : POST /events.
  /// Corps (snake_case) : `{title, starts_at?, where?, kind?, day?, agenda?}`
  /// (les nulls sont omis). Réponse `{event: {...}}` → `CalendarEvent` parsé.
  Future<CalendarEvent> creer({
    required String titre,
    String? debutIso,
    String? lieu,
    String? type,
    int? jour,
    List<String>? agenda,
  }) async {
    if (ApiClient.localMode) {
      final maintenant = DateTime.now();
      final id = 'E-${maintenant.microsecondsSinceEpoch}';
      final debut = debutIso == null ? null : DateTime.tryParse(debutIso);
      final jourEffectif = jour ?? debut?.day ?? maintenant.day;
      final lieuNet = _texteOuNull(lieu);
      final typeNet = _texteOuNull(type);
      final agendaLignes = _agendaPropre(agenda);
      final couleur = (await _couleursReferentiel())[typeNet] ??
          _couleursParType[typeNet] ??
          'gold';
      final quand = _composerQuand(debut, lieuNet);

      await baseLocale.daoEvenements.inserer(EvenementsCompanion.insert(
        id: id,
        jour: jourEffectif,
        titre: titre.trim(),
        quand: Value(quand),
        via: const Value('Push automatique'),
        couleur: Value(couleur),
        typeEvenement: Value(typeNet),
        debut: Value(debut),
        lieu: Value(lieuNet),
        agenda: Value(agendaLignes.join('\n')),
        updatedAt: Value(maintenant),
        dirty: const Value(true),
      ));
      await _journaliser('create', id, _payload(
        id: id,
        titre: titre.trim(),
        debutIso: debut?.toUtc().toIso8601String(),
        lieu: lieuNet,
        type: typeNet,
        jour: jourEffectif,
        agenda: agendaLignes,
      ));

      return CalendarEvent(
        id: id,
        day: jourEffectif,
        titre: titre.trim(),
        quand: quand,
        via: 'Push automatique',
        couleur: couleur,
        agenda: agendaLignes,
      );
    }
    if (ApiClient.mockMode) {
      await Future.delayed(const Duration(milliseconds: 200));
      final debut = DateTime.tryParse(debutIso ?? '');
      final agendaLignes = _agendaPropre(agenda);
      return CalendarEvent(
        id: 'E-mock-${DateTime.now().millisecondsSinceEpoch % 100000}',
        day: jour ?? debut?.day ?? DateTime.now().day,
        titre: titre,
        quand: _composerQuand(debut, _texteOuNull(lieu)),
        via: 'Push automatique',
        couleur: _couleursParType[type] ?? 'gold',
        agenda: agendaLignes,
      );
    }
    final json = await _api.post('/events', body: {
      'title': titre,
      if (debutIso != null) 'starts_at': debutIso,
      if (lieu != null) 'where': lieu,
      if (type != null) 'kind': type,
      if (jour != null) 'day': jour,
      if (agenda != null) 'agenda': agenda,
    });
    return _depuisJson(json['event'] as Map<String, dynamic>);
  }

  /// Modifie un événement existant.
  ///
  /// En mode local : `replace` complet (en repartant de l'état persisté) +
  /// outbox `update`. Recompose `quand` et la couleur comme à la création.
  Future<CalendarEvent> modifier({
    required String id,
    required String titre,
    String? debutIso,
    String? lieu,
    String? type,
    int? jour,
    List<String>? agenda,
  }) async {
    if (ApiClient.localMode) {
      final existant = await baseLocale.daoEvenements.obtenir(id);
      if (existant == null) {
        throw ApiException(
          statusCode: 404,
          code: 'NOT_FOUND',
          message: 'Événement introuvable.',
        );
      }

      final maintenant = DateTime.now();
      final debut = debutIso == null ? null : DateTime.tryParse(debutIso);
      final jourEffectif = jour ?? debut?.day ?? existant.jour;
      final lieuNet = _texteOuNull(lieu);
      final typeNet = _texteOuNull(type);
      final agendaLignes = _agendaPropre(agenda);
      final couleur = (await _couleursReferentiel())[typeNet] ??
          _couleursParType[typeNet] ??
          'gold';
      final quand = _composerQuand(debut, lieuNet);

      // `replace` exige la ligne complète : on repart de l'existant et on
      // n'écrase que les champs éditables (le canal `via` reste celui d'origine).
      final compagnon = existant.toCompanion(false).copyWith(
            jour: Value(jourEffectif),
            titre: Value(titre.trim()),
            quand: Value(quand),
            couleur: Value(couleur),
            typeEvenement: Value(typeNet),
            debut: Value(debut),
            lieu: Value(lieuNet),
            agenda: Value(agendaLignes.join('\n')),
            dirty: const Value(true),
            updatedAt: Value(maintenant),
          );
      await baseLocale.daoEvenements.modifier(compagnon);
      await _journaliser('update', id, _payload(
        id: id,
        titre: titre.trim(),
        debutIso: debut?.toUtc().toIso8601String(),
        lieu: lieuNet,
        type: typeNet,
        jour: jourEffectif,
        agenda: agendaLignes,
      ));

      return CalendarEvent(
        id: id,
        day: jourEffectif,
        titre: titre.trim(),
        quand: quand,
        via: existant.via,
        couleur: couleur,
        agenda: agendaLignes,
      );
    }
    if (ApiClient.mockMode) {
      await Future.delayed(const Duration(milliseconds: 200));
      final debut = DateTime.tryParse(debutIso ?? '');
      return CalendarEvent(
        id: id,
        day: jour ?? debut?.day ?? DateTime.now().day,
        titre: titre,
        quand: _composerQuand(debut, _texteOuNull(lieu)),
        via: 'Push automatique',
        couleur: _couleursParType[type] ?? 'gold',
        agenda: _agendaPropre(agenda),
      );
    }
    final json = await _api.put('/events/$id', body: {
      'title': titre,
      if (debutIso != null) 'starts_at': debutIso,
      if (lieu != null) 'where': lieu,
      if (type != null) 'kind': type,
      if (jour != null) 'day': jour,
      if (agenda != null) 'agenda': agenda,
    });
    return _depuisJson(json['event'] as Map<String, dynamic>);
  }

  /// Supprime définitivement un événement (mode local : delete + outbox
  /// `delete` ; mode HTTP : DELETE /events/{id}).
  Future<void> supprimer(String id) async {
    if (ApiClient.localMode) {
      await baseLocale.daoEvenements.supprimer(id);
      await _journaliser('delete', id, {'id': id});
      return;
    }
    if (ApiClient.mockMode) {
      await Future.delayed(const Duration(milliseconds: 200));
      return;
    }
    await _api.delete('/events/$id');
  }

  /// Renvoie le rappel WhatsApp d'un événement à ses destinataires.
  ///
  /// En mode local : si l'événement référence un canal WhatsApp avec un numéro
  /// exploitable, bascule vers WhatsApp (lien `wa.me` pré-rempli) ; sinon
  /// l'opération est un no-op silencieux (rappel géré par la synchro serveur).
  /// En mode HTTP : POST /events/{id}/whatsapp/resend.
  Future<void> renvoyerWhatsapp(String id) async {
    if (ApiClient.localMode) {
      final evt = await baseLocale.daoEvenements.obtenir(id);
      if (evt == null) return;
      final telephone = _telephoneDestinataire(evt.via);
      if (telephone == null) return;
      await lancerWhatsApp(
        telephone: telephone,
        message: 'Rappel automatique MONE Nguema :\n'
            '${evt.titre}${evt.quand.isEmpty ? '' : ' — ${evt.quand}'}.',
      );
      return;
    }
    if (ApiClient.mockMode) {
      await Future.delayed(const Duration(milliseconds: 300));
      return;
    }
    await _api.post('/events/$id/whatsapp/resend');
  }

  // ────────────────────────────── Helpers privés ─────────────────────────────

  /// Mappe une ligne Drift [Evenement] vers le modèle de présentation.
  /// [couleursType] fournit la couleur issue du référentiel typé (prioritaire
  /// sur la couleur déjà persistée, elle-même prioritaire sur la table interne).
  CalendarEvent _versCalendarEvent(
    Evenement e,
    Map<String, String> couleursType,
  ) {
    final couleur = (e.typeEvenement != null
            ? (couleursType[e.typeEvenement] ?? _couleursParType[e.typeEvenement])
            : null) ??
        (e.couleur.isNotEmpty ? e.couleur : 'gold');
    return CalendarEvent(
      id: e.id,
      day: e.jour,
      titre: e.titre,
      // Recompose `quand` depuis debut/lieu si possible, sinon valeur stockée.
      quand: e.debut != null || e.lieu != null
          ? _composerQuand(e.debut, _texteOuNull(e.lieu))
          : e.quand,
      via: e.via,
      couleur: couleur,
      agenda: _agendaDepuisTexte(e.agenda),
    );
  }

  /// Couleurs des types d'événement issues du référentiel typé, indexées par
  /// code. Vide hors mode local ou si la catégorie est absente.
  Future<Map<String, String>> _couleursReferentiel() async {
    final refs = await typeRepository.parCategorie(CategoriesType.typeEvenement);
    return {
      for (final r in refs)
        if (r.couleur != null && r.couleur!.isNotEmpty) r.code: r.couleur!,
    };
  }

  /// Compose le libellé « HH:mm · Lieu » à partir de l'heure et du lieu.
  String _composerQuand(DateTime? debut, String? lieu) {
    final heure = _heure(debut);
    return [heure, lieu ?? ''].where((s) => s.isNotEmpty).join(' · ');
  }

  /// Normalise une liste d'agenda : retire les lignes vides après trim.
  List<String> _agendaPropre(List<String>? agenda) {
    if (agenda == null) return const [];
    return agenda.map((l) => l.trim()).where((l) => l.isNotEmpty).toList();
  }

  /// Reconstitue les lignes d'agenda depuis le texte stocké (séparé par '\n').
  List<String> _agendaDepuisTexte(String agenda) {
    if (agenda.trim().isEmpty) return const [];
    return agenda
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
  }

  /// Renvoie le texte trimé, ou `null` s'il est vide.
  String? _texteOuNull(String? texte) {
    final net = texte?.trim() ?? '';
    return net.isEmpty ? null : net;
  }

  /// Extrait un numéro de téléphone exploitable du libellé de canal [via]
  /// (ex. « WhatsApp · +237699020812 »). Renvoie `null` si aucun numéro.
  String? _telephoneDestinataire(String via) {
    final correspondance = RegExp(r'\+?\d[\d\s\-]{6,}').firstMatch(via);
    final brut = correspondance?.group(0)?.trim();
    if (brut == null) return null;
    return brut;
  }

  /// Dépose une opération de mutation dans la file de synchronisation (outbox).
  Future<void> _journaliser(
    String operation,
    String id,
    Map<String, dynamic> payload,
  ) {
    return baseLocale.daoOutbox.enregistrer(
      entite: 'evenement',
      entiteId: id,
      operation: operation,
      payloadJson: jsonEncode(payload),
    );
  }

  /// Construit la charge utile JSON d'un événement pour l'outbox.
  Map<String, dynamic> _payload({
    required String id,
    required String titre,
    String? debutIso,
    String? lieu,
    String? type,
    required int jour,
    required List<String> agenda,
  }) =>
      {
        'id': id,
        'title': titre,
        'starts_at': debutIso,
        'where': lieu,
        'kind': type,
        'day': jour,
        'agenda': agenda,
      };

  CalendarEvent _depuisJson(Map<String, dynamic> j) {
    final lieu = (j['where'] as String?) ?? '';
    final heure = _heure(DateTime.tryParse((j['starts_at'] as String?) ?? ''));
    final agenda = (j['agenda'] as List?)?.cast<String>() ?? const <String>[];
    return CalendarEvent(
      id: j['id'] as String,
      day: (j['day'] as num).toInt(),
      titre: j['title'] as String,
      quand: [heure, lieu].where((s) => s.isNotEmpty).join(' · '),
      via: j['whatsapp_message_sid'] != null ? 'WhatsApp' : 'Push automatique',
      couleur: _couleursParType[j['kind']] ?? 'gold',
      agenda: _agendaPropre(agenda),
    );
  }

  /// Extrait 'HH:mm' d'une date ; chaîne vide si absente.
  String _heure(DateTime? dt) {
    if (dt == null) return '';
    final local = dt.toLocal();
    return '${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}';
  }
}

/// Singleton — accessible depuis les écrans sans injection.
final eventRepository = EventRepository();
