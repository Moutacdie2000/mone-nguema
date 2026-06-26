import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mone_nguema/models.dart';
import 'package:mone_nguema/services/local_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('LocalStore — persistance de session (Jalon 1)', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));

    test('Aucun rôle ni utilisateur au premier lancement', () async {
      final magasin = await LocalStore.open();
      expect(magasin.loadRole(), isNull);
      expect(magasin.loadUser(), isNull);
    });

    test('saveRole puis réouverture renvoie le rôle persisté', () async {
      await (await LocalStore.open()).saveRole(UserRole.manager);
      // Réouverture = simulation d'un redémarrage de l'app.
      final magasin = await LocalStore.open();
      expect(magasin.loadRole(), UserRole.manager);
    });

    test('saveUser persiste nom + initiales', () async {
      await (await LocalStore.open()).saveUser(name: 'Sylvie Ondo', initials: 'SO');
      final utilisateur = (await LocalStore.open()).loadUser();
      expect(utilisateur, isNotNull);
      expect(utilisateur!.name, 'Sylvie Ondo');
      expect(utilisateur.initials, 'SO');
    });

    test('clearAll efface toute la session', () async {
      final magasin = await LocalStore.open();
      await magasin.saveRole(UserRole.employee);
      await magasin.saveUser(name: 'Ondo K.', initials: 'OK');
      await magasin.clearAll();
      expect(magasin.loadRole(), isNull);
      expect(magasin.loadUser(), isNull);
    });
  });
}
