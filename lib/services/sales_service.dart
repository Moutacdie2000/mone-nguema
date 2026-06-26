import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import '../data/local_db.dart';
import '../data/repositories/sales_repository.dart';
import '../models.dart';

/// Service de caisse (POS) local-first.
///
/// Chaque vente est d'abord enregistrée localement et mise en file ;
/// la synchronisation réelle vers l'API (Phase S) consommera ensuite cette
/// file. L'enregistrement local reste fiable indépendamment du réseau.
class SalesService {
  final BaseLocale _db;
  final SalesRepository _repo;

  SalesService({BaseLocale? db, SalesRepository? repo})
      : _db = db ?? baseLocale,
        _repo = repo ?? salesRepository;

  /// Enregistre une vente localement et la met en file de synchronisation.
  /// Fonctionne toujours, même hors-ligne. Renvoie l'identifiant local.
  Future<String> recordSale(
    Panier panier,
    MoyenPaiement moyen, {
    required String boutiqueId,
    String? caissierId,
  }) async {
    final id = 'LOC-${DateTime.now().millisecondsSinceEpoch}';

    await _db.transaction(() async {
      await _db.into(_db.ventes).insert(
            VentesCompanion.insert(
              id: id,
              boutiqueId: boutiqueId,
              total: panier.total,
              remise: Value(panier.remise),
              moyenPaiement: _codeApi(moyen),
              caissierId: Value(caissierId),
            ),
          );

      for (final ligne in panier.lignes) {
        await _db.into(_db.lignesPanier).insert(
              LignesPanierCompanion.insert(
                venteId: id,
                produitId: ligne.produitId,
                quantite: ligne.quantite,
                prixUnitaire: ligne.prixUnitaire,
              ),
            );

        // Cohésion vente → stock : si la ligne correspond à une matière, on
        // enregistre une sortie de stock et on décrémente la quantité active.
        await _destocker(ligne, id);
      }

      await _db.into(_db.syncEnAttente).insert(
            SyncEnAttenteCompanion.insert(venteId: id),
          );
    });

    return id;
  }

  /// Applique le déstockage d'une ligne de vente : enregistre un mouvement
  /// `out` et décrémente `Matiere.actif` (marquée `dirty`), avec journalisation
  /// dans l'outbox. Sans effet si le produit ne correspond à aucune matière.
  /// Exécuté dans la transaction de [recordSale].
  Future<void> _destocker(LignePanier ligne, String venteId) async {
    final matiere = await _db.daoMatieres.obtenir(ligne.produitId);
    if (matiere == null) return;

    final maintenant = DateTime.now();
    final quantite = ligne.quantite.toDouble();

    await _db.daoMatieres.ajouterMouvement(MouvementsStockCompanion.insert(
      id: 'mv-${maintenant.microsecondsSinceEpoch}',
      matiereId: matiere.id,
      genre: 'out',
      quantite: quantite,
      libelle: Value('Vente $venteId'),
      faitLe: Value(maintenant),
    ));

    final actifApres = matiere.actif - quantite;
    final compagnon = matiere.toCompanion(false).copyWith(
          actif: Value(actifApres),
          dirty: const Value(true),
          updatedAt: Value(maintenant),
        );
    await _db.daoMatieres.modifier(compagnon);

    await _db.daoOutbox.enregistrer(
      entite: 'matiere',
      entiteId: matiere.id,
      operation: 'update',
      payloadJson: jsonEncode({
        'id': matiere.id,
        'nom': matiere.nom,
        'icon': matiere.icon,
        'unite': matiere.unite,
        'categorie': matiere.categorie,
        'actif': actifApres,
        'reserve': matiere.reserve,
        'prix_unitaire': matiere.prixUnitaire,
        'seuil_critique': matiere.seuilCritique,
      }),
    );
  }

  /// Nombre de ventes en attente de synchronisation.
  Future<int> nombreEnAttente() async {
    final lignes = await _db.select(_db.syncEnAttente).get();
    return lignes.length;
  }

  /// Tente de synchroniser toutes les ventes en file.
  /// Une erreur sur une vente n'interrompt pas le traitement des autres : la
  /// tentative est comptabilisée et l'erreur conservée pour diagnostic.
  Future<void> syncPending() async {
    final enAttente = await _db.select(_db.syncEnAttente).get();
    for (final item in enAttente) {
      try {
        final vente = await (_db.select(_db.ventes)
              ..where((v) => v.id.equals(item.venteId)))
            .getSingle();

        final lignesDb = await (_db.select(_db.lignesPanier)
              ..where((l) => l.venteId.equals(item.venteId)))
            .get();

        final lignesModele = [
          for (final l in lignesDb)
            LignePanier(
              produitId: l.produitId,
              nom: '',
              quantite: l.quantite,
              prixUnitaire: l.prixUnitaire,
            ),
        ];

        await _repo.envoyer(vente, lignesModele);

        await (_db.delete(_db.syncEnAttente)
              ..where((s) => s.id.equals(item.id)))
            .go();
      } catch (e) {
        await (_db.update(_db.syncEnAttente)
              ..where((s) => s.id.equals(item.id)))
            .write(
          SyncEnAttenteCompanion(
            tentatives: Value(item.tentatives + 1),
            derniereErreur: Value(e.toString()),
          ),
        );
        debugPrint('Échec de synchronisation de la vente ${item.venteId} : $e');
      }
    }
  }

  /// Traduit un moyen de paiement vers le code attendu par l'API.
  static String _codeApi(MoyenPaiement m) {
    switch (m) {
      case MoyenPaiement.especes:
        return 'cash';
      case MoyenPaiement.carte:
        return 'card';
      case MoyenPaiement.mobileMoney:
        return 'mobile_money';
      case MoyenPaiement.credit:
        return 'credit';
    }
  }
}

/// Instance unique partagée par les écrans de caisse.
final salesService = SalesService();
