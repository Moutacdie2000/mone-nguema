import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mone_nguema/app_state.dart';
import 'package:mone_nguema/data/local_db.dart';
import 'package:mone_nguema/data/repositories/sales_repository.dart';
import 'package:mone_nguema/models.dart';
import 'package:mone_nguema/services/sales_service.dart';

/// Faux dépôt de ventes qui simule un échec réseau à chaque envoi : permet de
/// vérifier que `syncPending` conserve la file lorsque l'envoi échoue.
class _DepotVenteEnEchec extends SalesRepository {
  @override
  Future<({String venteId, double paye})> envoyer(
    Vente vente,
    List<LignePanier> lignes,
  ) =>
      Future.error(Exception('réseau indisponible'));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late BaseLocale db;
  late SalesService service;

  setUp(() {
    db = BaseLocale(NativeDatabase.memory());
    service = SalesService(db: db);
    AppState.horsLigne = false;
  });

  tearDown(() async {
    await db.close();
  });

  // Panier témoin : 2 bonbons à 12,00.
  const panier = Panier(
    lignes: [
      LignePanier(produitId: 'p-1', nom: 'Bonbon', quantite: 2, prixUnitaire: 12.0),
    ],
  );

  test('recordSale enregistre la vente et la met en file (hors-ligne)', () async {
    AppState.horsLigne = true;
    await service.recordSale(panier, MoyenPaiement.especes, boutiqueId: 's-1');
    expect(await service.nombreEnAttente(), 1);
  });

  test('syncPending conserve la file en cas d\'échec réseau', () async {
    // L'enregistrement local reste fiable et met la vente en file.
    await service.recordSale(panier, MoyenPaiement.especes, boutiqueId: 's-1');
    // Une synchro avec un envoi qui échoue ne doit pas vider la file : la vente
    // est réessayée plus tard (tentatives incrémentées, erreur conservée).
    final serviceEnEchec = SalesService(db: db, repo: _DepotVenteEnEchec());
    await serviceEnEchec.syncPending();
    expect(await service.nombreEnAttente(), 1);
  });

  test('syncPending vide la file une fois en ligne', () async {
    AppState.horsLigne = true;
    await service.recordSale(panier, MoyenPaiement.especes, boutiqueId: 's-1');
    AppState.horsLigne = false;
    await service.syncPending();
    expect(await service.nombreEnAttente(), 0);
  });
}
