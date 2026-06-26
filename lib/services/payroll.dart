/// Algorithme d'édition automatique des fiches de paie.
/// Spécification — cahier des charges §3.3 :
///   * Prime de Rendement : si Performance > 100 % → bonus = (perf − 100) × 10 FCFA
///                          sinon bonus = 0 FCFA
///   * Cotisations sociales : 15 % du salaire brut
///   * Net Comptable        : (Base + Bonus) − Cotisations
///
/// Témoins de validation impérative :
///   A — Base 2500 FCFA / Perf 95%  → Net 2 125 FCFA
///   B — Base 1800 FCFA / Perf 110% → Net 1 630 FCFA
library;

class Payslip {
  final double base;
  final double performance;
  final double bonus;
  final double cotisations;
  final double net;

  const Payslip({
    required this.base,
    required this.performance,
    required this.bonus,
    required this.cotisations,
    required this.net,
  });

  @override
  String toString() =>
      'Payslip(base: $base, perf: $performance%, bonus: $bonus, cotis: $cotisations, net: $net)';
}

class PayrollService {
  static const double tauxCotisations = 0.15;
  static const double bonusParPointPerf = 10.0;

  /// Calcule la fiche de paie à partir du salaire de base et de la performance.
  static Payslip compute({
    required double base,
    required double performance,
  }) {
    final bonus = performance > 100 ? (performance - 100) * bonusParPointPerf : 0.0;
    final cotisations = base * tauxCotisations;
    final net = (base + bonus) - cotisations;
    return Payslip(
      base: base,
      performance: performance,
      bonus: bonus,
      cotisations: cotisations,
      net: net,
    );
  }

  /// Scénarios témoins — utilisés dans les tests unitaires.
  static Payslip get temoinA => compute(base: 2500, performance: 95);
  static Payslip get temoinB => compute(base: 1800, performance: 110);
}
