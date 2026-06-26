import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mone_nguema/data/local_db.dart';
import 'package:mone_nguema/data/repositories/store_repository.dart';

/// En `flutter test`, `ApiClient.localMode` vaut `true` (défaut) : le dépôt lit
/// la base Drift via le singleton `baseLocale`. On injecte ici une base en
/// mémoire et on vérifie le mapping des boutiques insérées.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    baseLocale = BaseLocale(NativeDatabase.memory());
  });

  tearDown(() async {
    await baseLocale.close();
  });

  group('StoreRepository — base locale Drift', () {
    test('liste() renvoie les boutiques persistées', () async {
      await baseLocale.daoBoutiques.inserer(BoutiquesCompanion.insert(
        id: 'b-1',
        nom: 'MONE Akwa',
        ville: 'Douala',
        region: 'Littoral',
        caMois: const Value(12000),
      ));
      await baseLocale.daoBoutiques.inserer(BoutiquesCompanion.insert(
        id: 'b-2',
        nom: 'MONE Centre',
        ville: 'Yaoundé',
        region: 'Centre',
      ));

      final boutiques = await StoreRepository().liste();

      expect(boutiques, hasLength(2));
      expect(boutiques.any((b) => b.id == 'b-1' && b.nom == 'MONE Akwa'), isTrue);
      expect(boutiques.any((b) => b.ville == 'Yaoundé'), isTrue);
    });
  });
}
