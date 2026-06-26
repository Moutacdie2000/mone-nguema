import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mone_nguema/data/local_db.dart';
import 'package:mone_nguema/data/repositories/chat_repository.dart';

/// En `flutter test`, `ApiClient.localMode` vaut `true` (défaut) : le dépôt lit
/// la base Drift via le singleton `baseLocale`. On injecte une base en mémoire
/// et on vérifie que les canaux persistés sont bien renvoyés (base vide → vide).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    baseLocale = BaseLocale(NativeDatabase.memory());
  });

  tearDown(() async {
    await baseLocale.close();
  });

  group('ChatRepository — base locale Drift', () {
    test('canaux() renvoie les canaux persistés', () async {
      await baseLocale.daoChat.insererCanal(CanauxCompanion.insert(
        id: 'c-atelier',
        nom: 'Atelier · Production',
      ));

      final canaux = await ChatRepository().canaux();

      expect(canaux.any((c) => c.id == 'c-atelier' && c.name == 'Atelier · Production'),
          isTrue);
    });

    test('canaux() est vide quand la base ne contient aucun canal', () async {
      final canaux = await ChatRepository().canaux();
      expect(canaux, isEmpty);
    });
  });
}
