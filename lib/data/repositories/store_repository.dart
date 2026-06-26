import 'dart:convert';

import 'package:drift/drift.dart' show Value;

import '../../models.dart';
import '../api_client.dart';
import '../local_db.dart';
import '../seed.dart';

/// Accès aux points de vente (boutiques) — persistance local-first (B4-STORES).
///
/// - En [ApiClient.localMode] (défaut) : lecture/écriture sur la base Drift via
///   `baseLocale.daoBoutiques`, chaque mutation déposant une opération dans
///   l'outbox de synchronisation.
/// - En `API_MOCK=true` : renvoie les données de `Seed` (aucune persistance).
/// - Sinon : appelle l'API REST (`/stores`).
class StoreRepository {
  final ApiClient _api;
  StoreRepository({ApiClient? api}) : _api = api ?? apiClient;

  /// Liste des boutiques.
  ///
  /// En mode local, le chiffre d'affaires mensuel (`caMois`) n'est plus le champ
  /// stocké mais le **CA réel du mois courant**, recalculé en direct depuis les
  /// ventes encaissées (`daoVentes.totalParBoutiqueDuMois`).
  Future<List<Store>> liste() async {
    if (ApiClient.localMode) {
      final lignes = await baseLocale.daoBoutiques.lister();
      final caParBoutique =
          await baseLocale.daoVentes.totalParBoutiqueDuMois(_moisCourant());
      return lignes
          .map((b) => _depuisDrift(b, caMois: caParBoutique[b.id] ?? 0))
          .toList();
    }
    if (ApiClient.mockMode) {
      await Future.delayed(const Duration(milliseconds: 200));
      return Seed.stores;
    }
    final json = await _api.get('/stores');
    final boutiques = (json['stores'] as List).cast<Map<String, dynamic>>();
    return boutiques.map(_depuisJson).toList();
  }

  /// Détail d'une boutique : ventes 7 jours, équipe de service et inventaire.
  /// GET /stores/:id → `{ store, sales_7d, team_on_duty, inventory }`.
  Future<StoreDetail> detail(String id) async {
    if (ApiClient.localMode) {
      final boutique = await baseLocale.daoBoutiques.obtenir(id);
      if (boutique == null) {
        throw ApiException(
          statusCode: 404,
          code: 'NOT_FOUND',
          message: 'Boutique introuvable',
        );
      }
      // L'inventaire local reprend les matières premières en stock. Les ventes
      // par produit ne sont pas modélisées hors-ligne (`soldMonth` = 0), si bien
      // que le ticket moyen (CA réel / articles vendus) reste à 0 côté écran.
      final matieres = await baseLocale.daoMatieres.lister();
      // CA mensuel réel de la boutique (depuis les ventes encaissées du mois).
      final caMoisReel =
          (await baseLocale.daoVentes.totalParBoutiqueDuMois(_moisCourant()))[id] ??
              0;
      return StoreDetail(
        store: _depuisDrift(boutique, caMois: caMoisReel),
        // Ventes 7 jours réelles : CA journalier de J-6 à aujourd'hui.
        sales7d: await baseLocale.daoVentes.ventes7jParBoutique(id),
        // Équipe sur place non modélisée hors-ligne.
        teamOnDuty: const [],
        inventory: matieres
            .map((m) => LigneInventaire(
                  productId: m.id,
                  name: m.nom,
                  soldMonth: 0,
                  stock: (m.actif + m.reserve).round(),
                  price: m.prixUnitaire,
                ))
            .toList(),
      );
    }
    if (ApiClient.mockMode) {
      await Future.delayed(const Duration(milliseconds: 200));
      final boutique = Seed.stores.firstWhere((b) => b.id == id);
      return StoreDetail(
        store: boutique,
        sales7d: const [620, 540, 710, 480, 690, 805, 760],
        teamOnDuty: const [
          EquipeService(employeeId: 'C', shift: '9h — 19h'),
          EquipeService(employeeId: 'F', shift: '9h — 19h'),
        ],
        inventory: const [
          LigneInventaire(productId: 'm-sucre', name: 'Sucre',
            soldMonth: 42, stock: 18, price: 2.50),
          LigneInventaire(productId: 'm-vanille', name: 'Vanille',
            soldMonth: 7, stock: 3, price: 180.0),
          LigneInventaire(productId: 'm-cacao', name: 'Cacao brut',
            soldMonth: 21, stock: 9, price: 9.80),
        ],
      );
    }
    final json = await _api.get('/stores/$id');
    return StoreDetail.depuisJson(json);
  }

  /// Crée une boutique. POST /stores (corps `{nom, ville, region, ca_mois?}`).
  /// La réponse est `{store: {...}}` ; renvoie le `Store` parsé.
  Future<Store> creer({
    required String nom,
    required String ville,
    required String region,
    double? caMois,
  }) async {
    if (ApiClient.localMode) {
      final id = 'b-${DateTime.now().microsecondsSinceEpoch}';
      final boutique = Store(
        id: id,
        nom: nom.trim(),
        ville: ville.trim(),
        region: region.trim(),
        caMois: caMois ?? 0,
        statut: StoreStatus.open,
        stockRatio: 100,
        mapX: 50,
        mapY: 100,
      );
      await baseLocale.daoBoutiques.inserer(BoutiquesCompanion.insert(
        id: id,
        nom: boutique.nom,
        ville: boutique.ville,
        region: boutique.region,
        caMois: Value(boutique.caMois),
        statut: const Value('open'),
        stockRatio: Value(boutique.stockRatio),
        mapX: Value(boutique.mapX),
        mapY: Value(boutique.mapY),
        dirty: const Value(true),
        updatedAt: Value(DateTime.now()),
      ));
      await _journaliser(operation: 'create', boutique: boutique);
      return boutique;
    }
    if (ApiClient.mockMode) {
      await Future.delayed(const Duration(milliseconds: 200));
      return Store(
        id: 's-${DateTime.now().millisecondsSinceEpoch % 100000}',
        nom: nom,
        ville: ville,
        region: region,
        caMois: caMois ?? 0,
        statut: StoreStatus.open,
        stockRatio: 100,
        mapX: 50,
        mapY: 100,
      );
    }
    final json = await _api.post('/stores', body: {
      'nom': nom,
      'ville': ville,
      'region': region,
      if (caMois != null) 'ca_mois': caMois,
    });
    return _depuisJson(json['store'] as Map<String, dynamic>);
  }

  /// Modifie une boutique existante (remplace les champs éditables) puis
  /// enregistre une opération `update` dans l'outbox.
  Future<void> modifier({
    required String id,
    required String nom,
    required String ville,
    required String region,
    double caMois = 0,
    String statut = 'open',
    int stockRatio = 100,
  }) async {
    if (ApiClient.localMode) {
      final existant = await baseLocale.daoBoutiques.obtenir(id);
      if (existant == null) return;

      // `replace` exige la ligne complète : on repart de l'existant (coordonnées
      // carte préservées) et on n'écrase que les champs éditables.
      final compagnon = existant.toCompanion(false).copyWith(
            nom: Value(nom.trim()),
            ville: Value(ville.trim()),
            region: Value(region.trim()),
            caMois: Value(caMois),
            statut: Value(statut),
            stockRatio: Value(stockRatio),
            dirty: const Value(true),
            updatedAt: Value(DateTime.now()),
          );
      await baseLocale.daoBoutiques.modifier(compagnon);
      await _journaliser(
        operation: 'update',
        boutique: Store(
          id: id,
          nom: nom.trim(),
          ville: ville.trim(),
          region: region.trim(),
          caMois: caMois,
          statut: _statutDepuisTexte(statut),
          stockRatio: stockRatio,
          mapX: existant.mapX,
          mapY: existant.mapY,
        ),
      );
      return;
    }
    if (ApiClient.mockMode) {
      await Future.delayed(const Duration(milliseconds: 200));
      return;
    }
    await _api.put('/stores/$id', body: {
      'nom': nom,
      'ville': ville,
      'region': region,
      'ca_mois': caMois,
      'statut': statut,
      'stock_ratio': stockRatio,
    });
  }

  /// Supprime une boutique (hard-delete) puis enregistre une opération `delete`
  /// dans l'outbox.
  Future<void> supprimer(String id) async {
    if (ApiClient.localMode) {
      await baseLocale.daoBoutiques.supprimer(id);
      await baseLocale.daoOutbox.enregistrer(
        entite: 'boutique',
        entiteId: id,
        operation: 'delete',
        payloadJson: jsonEncode({'id': id}),
      );
      return;
    }
    if (ApiClient.mockMode) {
      await Future.delayed(const Duration(milliseconds: 200));
      return;
    }
    await _api.delete('/stores/$id');
  }

  /// Dépose une opération de mutation (création / modification) dans l'outbox.
  Future<void> _journaliser({
    required String operation,
    required Store boutique,
  }) async {
    await baseLocale.daoOutbox.enregistrer(
      entite: 'boutique',
      entiteId: boutique.id,
      operation: operation,
      payloadJson: jsonEncode({
        'id': boutique.id,
        'nom': boutique.nom,
        'ville': boutique.ville,
        'region': boutique.region,
        'ca_mois': boutique.caMois,
        'statut': boutique.statut.name,
        'stock_ratio': boutique.stockRatio,
        'map_x': boutique.mapX,
        'map_y': boutique.mapY,
      }),
    );
  }

  /// Mois courant au format 'AAAA-MM' (clé d'agrégation du CA mensuel réel).
  String _moisCourant() {
    final m = DateTime.now();
    return '${m.year}-${m.month.toString().padLeft(2, '0')}';
  }

  /// Mappe une ligne Drift [Boutique] vers le modèle métier [Store].
  /// [caMois] substitue le CA réel calculé depuis les ventes (sinon champ stocké).
  Store _depuisDrift(Boutique b, {double? caMois}) => Store(
        id: b.id,
        nom: b.nom,
        ville: b.ville,
        region: b.region,
        caMois: caMois ?? b.caMois,
        statut: _statutDepuisTexte(b.statut),
        stockRatio: b.stockRatio,
        mapX: b.mapX,
        mapY: b.mapY,
      );

  /// Convertit le statut textuel persisté ('open' | 'low' | 'closed') en enum.
  StoreStatus _statutDepuisTexte(String texte) => StoreStatus.values.firstWhere(
        (s) => s.name == texte,
        orElse: () => StoreStatus.open,
      );

  Store _depuisJson(Map<String, dynamic> j) => Store(
    id: j['id'] as String,
    nom: j['nom'] as String,
    ville: j['ville'] as String,
    region: j['region'] as String,
    caMois: (j['ca_mois'] as num).toDouble(),
    statut: StoreStatus.values.firstWhere(
      (s) => s.name == j['statut'],
      orElse: () => StoreStatus.open,
    ),
    stockRatio: (j['stock_ratio'] as num).toInt(),
    mapX: (j['map_x'] as num).toDouble(),
    mapY: (j['map_y'] as num).toDouble(),
  );
}

/// Détail d'une boutique tel que renvoyé par GET /stores/:id.
class StoreDetail {
  final Store store;
  final List<double> sales7d; // chiffre d'affaires par jour (7 derniers jours)
  final List<EquipeService> teamOnDuty;
  final List<LigneInventaire> inventory;

  const StoreDetail({
    required this.store,
    required this.sales7d,
    required this.teamOnDuty,
    required this.inventory,
  });

  factory StoreDetail.depuisJson(Map<String, dynamic> j) => StoreDetail(
    store: StoreRepository()._depuisJson(j['store'] as Map<String, dynamic>),
    sales7d: (j['sales_7d'] as List? ?? const [])
        .cast<num>()
        .map((n) => n.toDouble())
        .toList(),
    teamOnDuty: (j['team_on_duty'] as List? ?? const [])
        .cast<Map<String, dynamic>>()
        .map(EquipeService.depuisJson)
        .toList(),
    inventory: (j['inventory'] as List? ?? const [])
        .cast<Map<String, dynamic>>()
        .map(LigneInventaire.depuisJson)
        .toList(),
  );
}

/// Membre de l'équipe de service d'une boutique.
class EquipeService {
  final String employeeId;
  final String shift;

  const EquipeService({required this.employeeId, required this.shift});

  factory EquipeService.depuisJson(Map<String, dynamic> j) => EquipeService(
    employeeId: j['employee_id'] as String,
    shift: j['shift'] as String? ?? '',
  );
}

/// Ligne d'inventaire d'une boutique (agrégat des ventes du mois).
class LigneInventaire {
  final String productId;
  final String name;
  final int soldMonth; // quantité vendue ce mois
  final int stock; // stock par boutique (0 si non modélisé côté serveur)
  final double price; // dernier prix unitaire observé

  const LigneInventaire({
    required this.productId,
    required this.name,
    required this.soldMonth,
    required this.stock,
    required this.price,
  });

  factory LigneInventaire.depuisJson(Map<String, dynamic> j) => LigneInventaire(
    productId: j['product_id'] as String,
    name: j['name'] as String? ?? j['product_id'] as String,
    soldMonth: (j['sold_month'] as num?)?.toInt() ?? 0,
    stock: (j['stock'] as num?)?.toInt() ?? 0,
    price: (j['price'] as num?)?.toDouble() ?? 0,
  );
}

/// Singleton — accessible depuis les écrans sans injection.
final storeRepository = StoreRepository();
