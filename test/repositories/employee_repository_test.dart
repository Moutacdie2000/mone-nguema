import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mone_nguema/data/local_db.dart';
import 'package:mone_nguema/data/repositories/employee_repository.dart';

/// En `flutter test`, `ApiClient.localMode` vaut `true` (défaut) : le dépôt lit
/// la base Drift via le singleton `baseLocale`. On injecte ici une base en
/// mémoire et on vérifie le mapping des employés actifs insérés.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    baseLocale = BaseLocale(NativeDatabase.memory());
  });

  tearDown(() async {
    await baseLocale.close();
  });

  group('EmployeeRepository — base locale Drift', () {
    test('liste() renvoie les employés actifs persistés', () async {
      await baseLocale.daoUtilisateurs.inserer(UtilisateursCompanion.insert(
        id: 'u-1',
        email: 'eyene@mone.cm',
        motDePasseHash: 'hash',
        sel: 'sel',
        role: 'manager',
        nom: 'Eyene Mendome',
        poste: const Value('Responsable'),
        salaireBase: const Value(2500),
        performanceMois: const Value(95),
        telephone: const Value('+237699020812'),
      ));
      // Compte désactivé : il ne doit pas remonter dans la liste.
      await baseLocale.daoUtilisateurs.inserer(UtilisateursCompanion.insert(
        id: 'u-2',
        email: 'inactif@mone.cm',
        motDePasseHash: 'hash',
        sel: 'sel',
        role: 'employee',
        nom: 'Compte Inactif',
        actif: const Value(false),
      ));

      final employes = await EmployeeRepository().liste();

      expect(employes, hasLength(1));
      expect(employes.first.nom, 'Eyene Mendome');
      expect(employes.first.salaireBase, 2500);
    });
  });
}
