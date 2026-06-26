import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:mone_nguema/data/local_db.dart';
import 'package:mone_nguema/data/repositories/finance_repository.dart';

/// En `flutter test`, `ApiClient.localMode` vaut `true` (défaut) : le dépôt lit
/// la base Drift via le singleton `baseLocale`. On injecte ici une base en
/// mémoire et on vérifie le mapping des périodes insérées.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() async {
    baseLocale = BaseLocale(NativeDatabase.memory());
  });

  tearDown(() async {
    await baseLocale.close();
  });

  group('FinanceRepository — base locale Drift', () {
    test('periode() renvoie les périodes persistées', () async {
      await baseLocale.daoFinance.inserer(PeriodesFinanceCompanion.insert(
        id: '2026-04',
        mois: '2026-04',
        moisLabel: 'Avril 2026',
        revenuBrut: 18000,
        depenses: 9000,
      ));
      await baseLocale.daoFinance.inserer(PeriodesFinanceCompanion.insert(
        id: '2026-05',
        mois: '2026-05',
        moisLabel: 'Mai 2026',
        revenuBrut: 21000,
        depenses: 9500,
      ));

      final periodes = await FinanceRepository().periode();

      expect(periodes, hasLength(2));
      expect(
        periodes.any((p) => p.moisLabel == 'Mai 2026' && p.revenuBrut == 21000),
        isTrue,
      );
      // Tri ascendant par mois : avril précède mai.
      expect(periodes.first.moisLabel, 'Avril 2026');
    });
  });
}
