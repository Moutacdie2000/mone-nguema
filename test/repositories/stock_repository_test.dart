import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mone_nguema/data/local_db.dart';
import 'package:mone_nguema/data/repositories/stock_repository.dart';

/// En `flutter test`, `ApiClient.localMode` vaut `true` (défaut) : le dépôt lit
/// la base Drift via le singleton `baseLocale`. On injecte ici une base en
/// mémoire (aucun accès disque) et on vérifie le mapping des données insérées.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    baseLocale = BaseLocale(NativeDatabase.memory());
  });

  tearDown(() async {
    await baseLocale.close();
  });

  group('StockRepository — base locale Drift', () {
    test('list() renvoie les matières persistées', () async {
      await baseLocale.daoMatieres.inserer(MatieresCompanion.insert(
        id: 'm-1',
        nom: 'Sucre',
        unite: 'kg',
        prixUnitaire: const Value(2.5),
        actif: const Value(18),
      ));
      await baseLocale.daoMatieres.inserer(MatieresCompanion.insert(
        id: 'm-2',
        nom: 'Vanille',
        unite: 'kg',
        prixUnitaire: const Value(180),
        actif: const Value(3),
      ));

      final items = await StockRepository().list();

      expect(items.any((m) => m.id == 'm-1' && m.nom == 'Sucre'), isTrue);
      expect(items.any((m) => m.nom == 'Vanille'), isTrue);
    });

    test('get() renvoie le détail de la matière demandée', () async {
      await baseLocale.daoMatieres.inserer(MatieresCompanion.insert(
        id: 'm-vanille',
        nom: 'Vanille',
        unite: 'kg',
        prixUnitaire: const Value(180),
        actif: const Value(3),
        reserve: const Value(1),
      ));

      final detail = await StockRepository().get('m-vanille');

      expect(detail.item.id, 'm-vanille');
      expect(detail.item.nom, 'Vanille');
      // L'historique est reconstruit depuis les vrais mouvements de stock
      // (liste, vide tant qu'aucun mouvement n'est enregistré).
      expect(detail.history7d, isA<List>());
    });
  });
}
