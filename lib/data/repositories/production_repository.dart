import 'dart:convert';

import 'package:drift/drift.dart' show Value;

import '../api_client.dart';
import '../local_db.dart';

/// Accès aux données du module Production (lots de fabrication).
///
/// En [ApiClient.localMode] (défaut) : persistance local-first sur la base
/// Drift via `baseLocale.daoProduction`, chaque mutation déposant une opération
/// dans l'outbox de synchronisation. En mode `API_MOCK=true` : lots construits
/// en dur. Sinon : appelle l'API REST :
///   - `GET /production/batches` → KPI + lots + consommation,
///   - `POST /production/batches` → crée un lot et le renvoie.
class ProductionRepository {
  final ApiClient _api;
  ProductionRepository({ApiClient? api}) : _api = api ?? apiClient;

  /// Liste des lots de production.
  ///
  /// Le backend renvoie `{ kpi, batches, consumption }` ; on n'expose ici que
  /// la liste `batches` (les KPI/consommation relèvent d'un autre accès).
  Future<List<Batch>> lots() async {
    if (ApiClient.localMode) {
      final lignes = await baseLocale.daoProduction.lister();
      // Résout les noms d'employés en une seule passe pour habiller chaque lot.
      final employes = await baseLocale.daoUtilisateurs.lister();
      final nomParId = {for (final e in employes) e.id: e.nom};
      return [
        for (final ligne in lignes)
          _versBatch(ligne, nomParId[ligne.responsableId]),
      ];
    }
    if (ApiClient.mockMode) {
      await Future.delayed(const Duration(milliseconds: 200));
      return const [
        Batch(
          id: 'B-118',
          label: 'Lot Vanille — coffret 24',
          status: 'in_progress',
          cible: 600,
          produit: 420,
          progressionPct: 70,
          eta: '2026-05-26T16:00:00Z',
        ),
        Batch(
          id: 'B-117',
          label: 'Lot Praline — boîte 12',
          status: 'done',
          cible: 480,
          produit: 480,
          progressionPct: 100,
          eta: null,
        ),
        Batch(
          id: 'B-119',
          label: 'Lot Caramel beurre salé',
          status: 'planned',
          cible: 520,
          produit: 0,
          progressionPct: 0,
          eta: '2026-05-27T09:00:00Z',
        ),
      ];
    }
    final json = await _api.get('/production/batches');
    final batches = (json['batches'] as List? ?? const []).cast<Map<String, dynamic>>();
    return batches.map(Batch.depuisJson).toList();
  }

  /// Crée un nouveau lot de production.
  ///
  /// En mode local : insert `dirty` + outbox `create`. L'identifiant est généré
  /// localement (`L-<microsecondes>`).
  ///
  /// En mode HTTP (`POST /production/batches`), le corps attendu par
  /// `CreateBatchDto` utilise `label` (libellé) et `target` (objectif d'unités) :
  /// `produit` → `label`, `quantite` → `target`.
  Future<Batch> creerLot({
    required String produit,
    required int quantite,
    String? responsableId,
    String statut = 'planned',
  }) async {
    if (ApiClient.localMode) {
      final id = 'L-${DateTime.now().microsecondsSinceEpoch}';
      final maintenant = DateTime.now();
      final responsable = _nullSiVide(responsableId);
      await baseLocale.daoProduction.inserer(LotsProductionCompanion.insert(
        id: id,
        libelle: produit.trim(),
        statut: Value(statut),
        cible: Value(quantite),
        produit: const Value(0),
        responsableId: Value(responsable),
        updatedAt: Value(maintenant),
        dirty: const Value(true),
      ));
      await _journaliser('create', id, _payload(
        id: id,
        libelle: produit.trim(),
        statut: statut,
        cible: quantite,
        produit: 0,
        responsableId: responsable,
        eta: null,
      ));
      final progression = quantite > 0 ? (0 * 100 / quantite).round() : 0;
      final nom = await _nomResponsable(responsable);
      return Batch(
        id: id,
        label: produit.trim(),
        status: statut,
        cible: quantite,
        produit: 0,
        progressionPct: progression,
        eta: null,
        responsableId: responsable,
        responsable: nom,
      );
    }
    if (ApiClient.mockMode) {
      await Future.delayed(const Duration(milliseconds: 200));
      return Batch(
        id: 'B-${DateTime.now().millisecondsSinceEpoch % 10000}',
        label: produit,
        status: statut,
        cible: quantite,
        produit: 0,
        progressionPct: 0,
        eta: null,
        responsableId: _nullSiVide(responsableId),
      );
    }
    final json = await _api.post(
      '/production/batches',
      body: {'label': produit, 'target': quantite},
    );
    return Batch.depuisJson(json);
  }

  /// Modifie un lot existant (libellé/produit, cible, avancement, statut,
  /// responsable). En mode local : `replace` complet + outbox `update`.
  Future<void> modifier({
    required String id,
    required String produit,
    required int cible,
    required int produitFait,
    required String statut,
    String? responsableId,
  }) async {
    if (ApiClient.localMode) {
      final existant = await baseLocale.daoProduction.obtenir(id);
      if (existant == null) return;

      final responsable = _nullSiVide(responsableId);
      final maintenant = DateTime.now();
      // `replace` exige la ligne complète : on repart de l'existant et on
      // n'écrase que les champs éditables (l'ETA d'origine est conservée).
      final compagnon = existant.toCompanion(false).copyWith(
            libelle: Value(produit.trim()),
            statut: Value(statut),
            cible: Value(cible),
            produit: Value(produitFait),
            responsableId: Value(responsable),
            dirty: const Value(true),
            updatedAt: Value(maintenant),
          );
      await baseLocale.daoProduction.modifier(compagnon);
      await _journaliser('update', id, _payload(
        id: id,
        libelle: produit.trim(),
        statut: statut,
        cible: cible,
        produit: produitFait,
        responsableId: responsable,
        eta: existant.eta,
      ));
      return;
    }
    throw UnsupportedError('Modification de lot non disponible hors mode local.');
  }

  /// Supprime définitivement un lot. En mode local : suppression Drift +
  /// outbox `delete`.
  Future<void> supprimer(String id) async {
    if (ApiClient.localMode) {
      await baseLocale.daoProduction.supprimer(id);
      await _journaliser('delete', id, {'id': id});
      return;
    }
    throw UnsupportedError('Suppression de lot non disponible hors mode local.');
  }

  /// Employés disponibles pour le déroulant « responsable » (id + nom).
  Future<List<({String id, String nom})>> employes() async {
    if (ApiClient.localMode) {
      final lignes = await baseLocale.daoUtilisateurs.lister();
      return [for (final u in lignes) (id: u.id, nom: u.nom)];
    }
    // Hors mode local : aucun annuaire local à proposer.
    return const [];
  }

  /// Consommation de matières par l'atelier : agrège les mouvements de stock
  /// réels de type `out` (sorties production) par matière, depuis la base Drift.
  ///
  /// Les sorties générées par les ventes en caisse (libellé préfixé « Vente »,
  /// déposées par `sales_service`) sont **exclues** : elles relèvent de la
  /// caisse et non de la consommation atelier. Seules les vraies sorties de
  /// production sont donc comptabilisées.
  ///
  /// Renvoie, pour chaque matière ayant au moins une sortie atelier, la
  /// quantité totale consommée (valeur positive) avec son nom et son unité,
  /// triée de la plus consommée à la moins consommée. Liste vide si aucune
  /// sortie atelier n'est enregistrée (l'écran affiche alors un état vide).
  ///
  /// Hors mode local : aucune source locale, on renvoie une liste vide (la
  /// consommation relève alors de l'API).
  Future<List<({String nom, double quantite, String unite})>>
      consommationMatieres() async {
    if (!ApiClient.localMode) return const [];

    final matieres = await baseLocale.daoMatieres.lister();
    final consommation = <({String nom, double quantite, String unite})>[];
    for (final matiere in matieres) {
      final mouvements = await baseLocale.daoMatieres.mouvements(matiere.id);
      // Sorties de production uniquement : on retient les `out` dont le libellé
      // ne commence PAS par « Vente » (insensible à la casse), afin d'écarter
      // les sorties de stock provoquées par les ventes en caisse.
      final sorties = mouvements.where((mv) =>
          mv.genre == 'out' &&
          !mv.libelle.trimLeft().toLowerCase().startsWith('vente'));
      // Cumule les sorties ; `quantite` peut être stockée signée → on prend la
      // valeur absolue pour obtenir un volume consommé positif.
      final total = sorties.fold<double>(0, (s, mv) => s + mv.quantite.abs());
      if (total > 0) {
        consommation.add((nom: matiere.nom, quantite: total, unite: matiere.unite));
      }
    }
    consommation.sort((a, b) => b.quantite.compareTo(a.quantite));
    return consommation;
  }

  // ────────────────────────────── Helpers privés ─────────────────────────────

  /// Mappe une ligne Drift [LotsProductionData] vers le modèle de présentation,
  /// en calculant la progression (`produit * 100 / cible`) et en y joignant le
  /// nom du responsable résolu en amont.
  Batch _versBatch(LotsProductionData ligne, String? nomResponsable) {
    final progression =
        ligne.cible > 0 ? (ligne.produit * 100 / ligne.cible).round() : 0;
    return Batch(
      id: ligne.id,
      label: ligne.libelle,
      status: ligne.statut,
      cible: ligne.cible,
      produit: ligne.produit,
      progressionPct: progression,
      eta: ligne.eta?.toUtc().toIso8601String(),
      responsableId: ligne.responsableId,
      responsable: nomResponsable,
    );
  }

  /// Résout le nom d'un responsable depuis son identifiant (mode local).
  Future<String?> _nomResponsable(String? responsableId) async {
    if (responsableId == null) return null;
    final utilisateur = await baseLocale.daoUtilisateurs.obtenir(responsableId);
    return utilisateur?.nom;
  }

  /// Normalise une valeur de déroulant : chaîne vide → `null`.
  String? _nullSiVide(String? valeur) {
    if (valeur == null) return null;
    final net = valeur.trim();
    return net.isEmpty ? null : net;
  }

  /// Dépose une opération de mutation dans la file de synchronisation (outbox).
  Future<void> _journaliser(
    String operation,
    String id,
    Map<String, dynamic> payload,
  ) {
    return baseLocale.daoOutbox.enregistrer(
      entite: 'lot_production',
      entiteId: id,
      operation: operation,
      payloadJson: jsonEncode(payload),
    );
  }

  /// Construit la charge utile JSON d'un lot pour l'outbox.
  Map<String, dynamic> _payload({
    required String id,
    required String libelle,
    required String statut,
    required int cible,
    required int produit,
    String? responsableId,
    DateTime? eta,
  }) =>
      {
        'id': id,
        'libelle': libelle,
        'statut': statut,
        'cible': cible,
        'produit': produit,
        'responsable_id': responsableId,
        'eta': eta?.toUtc().toIso8601String(),
      };
}

/// Un lot de production — élément de `GET /production/batches`.
class Batch {
  final String id;
  final String label;
  final String status; // 'planned' | 'in_progress' | 'done'
  final int cible; // objectif d'unités (target)
  final int produit; // unités déjà produites (produced)
  final int progressionPct; // progression arrondie (progress_pct)
  final String? eta; // ISO 8601 ou null
  // Employé en charge (référence libre) ; `null` si non assigné.
  final String? responsableId;
  // Nom du responsable résolu pour l'affichage ; `null` si non assigné.
  final String? responsable;

  const Batch({
    required this.id,
    required this.label,
    required this.status,
    required this.cible,
    required this.produit,
    required this.progressionPct,
    required this.eta,
    this.responsableId,
    this.responsable,
  });

  factory Batch.depuisJson(Map<String, dynamic> json) => Batch(
        id: json['id'] as String,
        label: json['label'] as String,
        status: json['status'] as String,
        cible: (json['target'] as num?)?.toInt() ?? 0,
        produit: (json['produced'] as num?)?.toInt() ?? 0,
        progressionPct: (json['progress_pct'] as num?)?.toInt() ?? 0,
        eta: json['eta'] as String?,
        responsableId: json['responsable_id'] as String?,
        responsable: json['responsable'] as String?,
      );
}

/// Singleton — accessible depuis les écrans sans injection.
final productionRepository = ProductionRepository();
