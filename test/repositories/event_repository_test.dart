import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mone_nguema/data/local_db.dart';
import 'package:mone_nguema/data/repositories/event_repository.dart';

/// En `flutter test`, `ApiClient.localMode` vaut `true` (défaut) : le dépôt lit
/// la base Drift via le singleton `baseLocale`. On injecte ici une base en
/// mémoire et on vérifie le mapping des évènements insérés.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    baseLocale = BaseLocale(NativeDatabase.memory());
  });

  tearDown(() async {
    await baseLocale.close();
  });

  group('EventRepository — base locale Drift', () {
    test('aVenir() renvoie les évènements persistés', () async {
      await baseLocale.daoEvenements.inserer(EvenementsCompanion.insert(
        id: 'E-001',
        jour: 12,
        titre: 'Réunion équipe',
        typeEvenement: const Value('meeting'),
      ));
      await baseLocale.daoEvenements.inserer(EvenementsCompanion.insert(
        id: 'E-002',
        jour: 18,
        titre: 'Livraison Douala',
        typeEvenement: const Value('delivery'),
      ));

      final evts = await EventRepository().aVenir();

      expect(evts, hasLength(2));
      expect(evts.any((e) => e.id == 'E-001' && e.titre == 'Réunion équipe'), isTrue);
      // Tri ascendant par jour assuré par le DAO.
      expect(evts.first.day, 12);
    });

    test('renvoyerWhatsapp() ne lève pas (base locale)', () async {
      // Évènement sans numéro exploitable dans `via` : no-op silencieux,
      // aucune ouverture de WhatsApp n'est tentée.
      await baseLocale.daoEvenements.inserer(EvenementsCompanion.insert(
        id: 'E-001',
        jour: 12,
        titre: 'Réunion équipe',
      ));

      await expectLater(EventRepository().renvoyerWhatsapp('E-001'), completes);
    });
  });
}
