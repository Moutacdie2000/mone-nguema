import 'package:flutter_test/flutter_test.dart';
import 'package:mone_nguema/services/payroll.dart';

void main() {
  group('Algorithme de paie — scénarios témoins (cahier des charges §3.3)', () {
    test('Témoin A — Base 2500€ · Perf 95% · Net = 2125€', () {
      final p = PayrollService.compute(base: 2500, performance: 95);
      expect(p.bonus, 0);
      expect(p.cotisations, 375);
      expect(p.net, 2125);
    });

    test('Témoin B — Base 1800€ · Perf 110% · Bonus 100€ · Net = 1630€', () {
      final p = PayrollService.compute(base: 1800, performance: 110);
      expect(p.bonus, 100);
      expect(p.cotisations, 270);
      expect(p.net, 1630);
    });

    test('Perf à 100% n\'ouvre PAS le bonus', () {
      final p = PayrollService.compute(base: 2000, performance: 100);
      expect(p.bonus, 0);
    });

    test('Sur-performance proportionnelle', () {
      final p = PayrollService.compute(base: 2000, performance: 150);
      expect(p.bonus, 500); // (150-100)*10
      expect(p.cotisations, 300);
      expect(p.net, 2200);
    });
  });
}
