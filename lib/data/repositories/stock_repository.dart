import 'dart:convert';

import 'package:drift/drift.dart' show Value;

import '../api_client.dart';
import '../local_db.dart';
import '../seed.dart';
import '../../models.dart';

/// Accès aux données du module Stock.
///
/// En [ApiClient.localMode] (défaut) : persistance local-first sur la base
/// Drift via `baseLocale.daoMatieres`, chaque mutation déposant une opération
/// dans l'outbox de synchronisation. En mode `API_MOCK=true` : données `Seed`.
/// Sinon : appelle l'API REST (`GET /stock`, …).
class StockRepository {
  final ApiClient _api;
  StockRepository({ApiClient? api}) : _api = api ?? apiClient;

  /// Liste des matières premières (actives uniquement en mode local).
  Future<List<RawMaterial>> list() async {
    if (ApiClient.localMode) {
      final lignes = await baseLocale.daoMatieres.lister();
      return lignes.map(_versRawMaterial).toList();
    }
    if (ApiClient.mockMode) {
      await Future.delayed(const Duration(milliseconds: 200));
      return Seed.stock;
    }
    final json = await _api.get('/stock');
    final items = (json['items'] as List).cast<Map<String, dynamic>>();
    return items.map(_fromJson).toList();
  }

  /// Détail d'une matière + ses mouvements + son fournisseur.
  Future<StockDetail> get(String id) async {
    if (ApiClient.localMode) {
      final matiere = await baseLocale.daoMatieres.obtenir(id);
      if (matiere == null) {
        throw ApiException(
          statusCode: 404,
          code: 'NOT_FOUND',
          message: 'Matière introuvable.',
        );
      }
      final mouvements = await baseLocale.daoMatieres.mouvements(id);
      return StockDetail(
        item: _versRawMaterial(matiere),
        categorie: matiere.categorie,
        movements: mouvements.map(_versMouvement).toList(),
        history7d: _historiqueDepuisMouvements(
          totalCourant: matiere.actif + matiere.reserve,
          mouvements: mouvements,
        ),
      );
    }
    if (ApiClient.mockMode) {
      await Future.delayed(const Duration(milliseconds: 200));
      final item = Seed.stock.firstWhere((m) => m.id == id);
      return StockDetail(
        item: item,
        movements: const [
          StockMovement(id: 'mv-1', kind: 'out', quantity: -1.2,
            label: 'Sortie production — Lot V-118', at: '2026-05-26T09:30:00Z'),
          StockMovement(id: 'mv-2', kind: 'out', quantity: -0.8,
            label: 'Sortie production — Lot V-117', at: '2026-05-25T14:00:00Z'),
          StockMovement(id: 'mv-3', kind: 'in', quantity: 3.0,
            label: 'Réception Antalaha', at: '2026-05-21T10:00:00Z'),
        ],
        history7d: const [12.4, 13.2, 11.8, 11.0, 10.4, 10.2, 13.0],
      );
    }
    final json = await _api.get('/stock/$id');
    return StockDetail.fromJson(json);
  }

  /// Crée une commande de réapprovisionnement.
  ///
  /// En mode local : enregistre un mouvement d'entrée (« Réception »),
  /// incrémente la quantité active de la matière et journalise l'opération
  /// dans l'outbox (`update`). Renvoie un identifiant de commande synthétique.
  Future<({String orderId, int etaDays})> reorder(String id, {required double quantity}) async {
    if (ApiClient.localMode) {
      final matiere = await baseLocale.daoMatieres.obtenir(id);
      if (matiere == null) {
        throw ApiException(
          statusCode: 404,
          code: 'NOT_FOUND',
          message: 'Matière introuvable.',
        );
      }

      final maintenant = DateTime.now();
      await baseLocale.daoMatieres.ajouterMouvement(MouvementsStockCompanion.insert(
        id: 'mv-${maintenant.microsecondsSinceEpoch}',
        matiereId: id,
        genre: 'in',
        quantite: quantity,
        libelle: const Value('Réception'),
        faitLe: Value(maintenant),
      ));

      // Met à jour la quantité active (réception immédiate en réserve active).
      final compagnon = matiere.toCompanion(false).copyWith(
            actif: Value(matiere.actif + quantity),
            dirty: const Value(true),
            updatedAt: Value(maintenant),
          );
      await baseLocale.daoMatieres.modifier(compagnon);
      await _journaliser('update', id, _payload(
        id: id,
        nom: matiere.nom,
        icon: matiere.icon,
        unite: matiere.unite,
        categorie: matiere.categorie,
        actif: matiere.actif + quantity,
        reserve: matiere.reserve,
        prixUnitaire: matiere.prixUnitaire,
        seuilCritique: matiere.seuilCritique,
      ));

      return (orderId: 'ORD-${maintenant.millisecondsSinceEpoch}', etaDays: 8);
    }
    if (ApiClient.mockMode) {
      await Future.delayed(const Duration(milliseconds: 400));
      return (orderId: 'ORD-MOCK-${DateTime.now().millisecondsSinceEpoch}', etaDays: 8);
    }
    final json = await _api.post('/stock/$id/reorder', body: {'quantity': quantity});
    return (orderId: json['order_id'] as String, etaDays: json['eta_days'] as int);
  }

  /// Crée une nouvelle matière première (mode local : insert `dirty` + outbox
  /// `create`). Le stock n'est jamais supprimé, seulement créé ou modifié.
  Future<void> creer({
    required String nom,
    String? categorie,
    required String unite,
    double actif = 0,
    double reserve = 0,
    required double prixUnitaire,
    double seuilCritique = 25,
    String icon = '◐',
  }) async {
    final id = 'm-${DateTime.now().microsecondsSinceEpoch}';
    final categorieNette = (categorie != null && categorie.trim().isEmpty)
        ? null
        : categorie?.trim();

    if (ApiClient.localMode) {
      await baseLocale.daoMatieres.inserer(MatieresCompanion.insert(
        id: id,
        nom: nom.trim(),
        icon: Value(icon),
        unite: unite,
        categorie: Value(categorieNette),
        actif: Value(actif),
        reserve: Value(reserve),
        prixUnitaire: Value(prixUnitaire),
        seuilCritique: Value(seuilCritique),
        dirty: const Value(true),
        updatedAt: Value(DateTime.now()),
      ));
      await _journaliser('create', id, _payload(
        id: id,
        nom: nom.trim(),
        icon: icon,
        unite: unite,
        categorie: categorieNette,
        actif: actif,
        reserve: reserve,
        prixUnitaire: prixUnitaire,
        seuilCritique: seuilCritique,
      ));
      return;
    }
    // Mode mock / HTTP : pas de persistance dédiée (création gérée côté API).
    throw UnsupportedError('Création de matière non disponible hors mode local.');
  }

  /// Modifie une matière existante (mode local : `replace` complet + outbox
  /// `update`). La quantité active/réserve reste éditable ; aucun mouvement
  /// n'est généré (utiliser `reorder` pour une réception).
  Future<void> modifier({
    required String id,
    required String nom,
    String? categorie,
    required String unite,
    double actif = 0,
    double reserve = 0,
    required double prixUnitaire,
    double seuilCritique = 25,
  }) async {
    final categorieNette = (categorie != null && categorie.trim().isEmpty)
        ? null
        : categorie?.trim();

    if (ApiClient.localMode) {
      final existant = await baseLocale.daoMatieres.obtenir(id);
      if (existant == null) return;

      // `replace` exige la ligne complète : on repart de l'existant et on
      // n'écrase que les champs éditables (l'icône reste celle d'origine).
      final compagnon = existant.toCompanion(false).copyWith(
            nom: Value(nom.trim()),
            unite: Value(unite),
            categorie: Value(categorieNette),
            actif: Value(actif),
            reserve: Value(reserve),
            prixUnitaire: Value(prixUnitaire),
            seuilCritique: Value(seuilCritique),
            dirty: const Value(true),
            updatedAt: Value(DateTime.now()),
          );
      await baseLocale.daoMatieres.modifier(compagnon);
      await _journaliser('update', id, _payload(
        id: id,
        nom: nom.trim(),
        icon: existant.icon,
        unite: unite,
        categorie: categorieNette,
        actif: actif,
        reserve: reserve,
        prixUnitaire: prixUnitaire,
        seuilCritique: seuilCritique,
      ));
      return;
    }
    throw UnsupportedError('Modification de matière non disponible hors mode local.');
  }

  // ────────────────────────────── Helpers privés ─────────────────────────────

  /// Mappe une ligne Drift [Matiere] vers le modèle de présentation.
  RawMaterial _versRawMaterial(Matiere m) => RawMaterial(
        id: m.id,
        nom: m.nom,
        icon: m.icon,
        unite: m.unite,
        actif: m.actif,
        reserve: m.reserve,
        prixUnitaire: m.prixUnitaire,
        seuilCritique: m.seuilCritique,
      );

  /// Mappe un mouvement Drift vers le modèle exposé aux écrans. Les sorties
  /// (`out`) sont affichées en négatif, les entrées/ajustements en positif.
  StockMovement _versMouvement(MouvementsStockData mv) {
    final signe = mv.genre == 'out' ? -1 : 1;
    return StockMovement(
      id: mv.id,
      kind: mv.genre,
      quantity: signe * mv.quantite.abs(),
      label: mv.libelle,
      at: mv.faitLe.toUtc().toIso8601String(),
    );
  }

  /// Série d'évolution du stock total sur les 7 derniers jours, reconstituée à
  /// partir des **mouvements réels** (aucun total quotidien n'est persisté).
  ///
  /// On part du total courant et on remonte le temps jour par jour : pour
  /// chaque jour, le total de la veille vaut le total du jour diminué de l'effet
  /// net des mouvements de ce jour (`in`/`adjustment` ajoutent, `out` retire).
  /// Renvoie une liste vide si aucun mouvement n'existe (l'écran affiche alors
  /// une courbe neutre, jamais une tendance inventée).
  List<double> _historiqueDepuisMouvements({
    required double totalCourant,
    required List<MouvementsStockData> mouvements,
  }) {
    if (mouvements.isEmpty) return const [];

    // Effet net (signé) des mouvements regroupés par jour calendaire.
    final maintenant = DateTime.now();
    final aujourdhui =
        DateTime(maintenant.year, maintenant.month, maintenant.day);
    final effetParJour = <DateTime, double>{};
    for (final mv in mouvements) {
      final local = mv.faitLe.toLocal();
      final jour = DateTime(local.year, local.month, local.day);
      final signe = mv.genre == 'out' ? -1 : 1;
      effetParJour[jour] =
          (effetParJour[jour] ?? 0) + signe * mv.quantite.abs();
    }

    // Total à la fin de chaque jour, en remontant depuis aujourd'hui.
    final totauxDescendants = <double>[];
    var total = totalCourant;
    for (var i = 0; i < 7; i++) {
      final jour = aujourdhui.subtract(Duration(days: i));
      totauxDescendants
          .add(double.parse(total.clamp(0, double.infinity).toStringAsFixed(1)));
      // On retire l'effet du jour pour obtenir le total de la veille.
      total -= effetParJour[jour] ?? 0;
    }
    // Remis dans l'ordre chronologique (du plus ancien au plus récent).
    return totauxDescendants.reversed.toList();
  }

  /// Dépose une opération de mutation dans la file de synchronisation (outbox).
  Future<void> _journaliser(
    String operation,
    String id,
    Map<String, dynamic> payload,
  ) {
    return baseLocale.daoOutbox.enregistrer(
      entite: 'matiere',
      entiteId: id,
      operation: operation,
      payloadJson: jsonEncode(payload),
    );
  }

  /// Construit la charge utile JSON d'une matière pour l'outbox.
  Map<String, dynamic> _payload({
    required String id,
    required String nom,
    required String icon,
    required String unite,
    String? categorie,
    required double actif,
    required double reserve,
    required double prixUnitaire,
    required double seuilCritique,
  }) =>
      {
        'id': id,
        'nom': nom,
        'icon': icon,
        'unite': unite,
        'categorie': categorie,
        'actif': actif,
        'reserve': reserve,
        'prix_unitaire': prixUnitaire,
        'seuil_critique': seuilCritique,
      };

  RawMaterial _fromJson(Map<String, dynamic> j) => RawMaterial(
    id: j['id'] as String,
    nom: j['nom'] as String,
    icon: j['icon'] as String? ?? '◐',
    unite: j['unite'] as String,
    actif: (j['actif'] as num).toDouble(),
    reserve: (j['reserve'] as num).toDouble(),
    prixUnitaire: (j['prix_unitaire'] as num).toDouble(),
    seuilCritique: (j['seuil_critique'] as num?)?.toDouble() ?? 25,
  );
}

/// Modèle pour le détail d'une matière.
class StockDetail {
  final RawMaterial item;
  final List<StockMovement> movements;
  final List<double> history7d;
  // Catégorie (référentiel typé) — disponible en mode local pour pré-remplir le
  // formulaire d'édition ; `null` si non renseignée.
  final String? categorie;

  const StockDetail({
    required this.item,
    required this.movements,
    required this.history7d,
    this.categorie,
  });

  factory StockDetail.fromJson(Map<String, dynamic> j) => StockDetail(
    item: StockRepository()._fromJson(j['item'] as Map<String, dynamic>),
    categorie: j['categorie'] as String?,
    movements: (j['movements'] as List? ?? [])
        .cast<Map<String, dynamic>>()
        .map((m) => StockMovement.fromJson(m))
        .toList(),
    history7d: (j['history_7d'] as List? ?? []).cast<num>().map((n) => n.toDouble()).toList(),
  );
}

class StockMovement {
  final String id;
  final String kind; // in | out | adjustment
  final double quantity;
  final String label;
  final String at; // ISO 8601

  const StockMovement({
    required this.id,
    required this.kind,
    required this.quantity,
    required this.label,
    required this.at,
  });

  factory StockMovement.fromJson(Map<String, dynamic> j) => StockMovement(
    id: j['id'] as String,
    kind: j['kind'] as String,
    quantity: (j['quantity'] as num).toDouble(),
    label: j['label'] as String,
    at: j['at'] as String,
  );
}

/// Singleton — accessible depuis les écrans sans injection.
/// Pour migrer vers Riverpod plus tard : `final stockRepositoryProvider = Provider((_) => StockRepository());`
final stockRepository = StockRepository();
