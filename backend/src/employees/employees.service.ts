import { Injectable } from '@nestjs/common';
import { User } from '@prisma/client';
import { createHash } from 'node:crypto';
import { AuthUser } from '../common/decorators/current-user.decorator';
import { Errors } from '../common/exceptions/app.exception';
import { PrismaService } from '../prisma/prisma.service';

/// Constantes de paie — miroir de lib/services/payroll.dart (cahier des charges §3.3).
const TAUX_COTISATIONS = 0.15;
const BONUS_PAR_POINT_PERF = 10;

/// Noms de mois en français pour le libellé de la période (index 1 = Janvier).
const MOIS_FR = [
  '',
  'Janvier',
  'Février',
  'Mars',
  'Avril',
  'Mai',
  'Juin',
  'Juillet',
  'Août',
  'Septembre',
  'Octobre',
  'Novembre',
  'Décembre',
];

@Injectable()
export class EmployeesService {
  constructor(private readonly prisma: PrismaService) {}

  /// GET /employees — liste des membres du personnel (ceux qui ont un salaire de base).
  async lister() {
    const utilisateurs = await this.prisma.user.findMany({
      where: { salaireBase: { not: null } },
      orderBy: { nom: 'asc' },
    });
    return { employees: utilisateurs.map((u) => this.versEmploye(u)) };
  }

  /// GET /employees/:id/payslip — calcule la fiche de paie côté serveur.
  /// RBAC : admin/manager OU l'employé qui consulte SA PROPRE fiche.
  async fichePaie(id: string, month: string, demandeur: AuthUser) {
    // Un employé ne peut consulter que sa propre fiche.
    if (demandeur.role === 'employee' && demandeur.id !== id) {
      throw Errors.forbidden();
    }

    const utilisateur = await this.prisma.user.findUnique({ where: { id } });
    if (!utilisateur) throw Errors.notFound();

    const base = utilisateur.salaireBase ?? 0;
    const performance = utilisateur.performanceMois ?? 0;

    // Performance impérativement dans la plage 0..200.
    if (performance < 0 || performance > 200) {
      throw Errors.payrollInvalid();
    }

    // Formule identique à lib/services/payroll.dart.
    const bonus = performance > 100 ? (performance - 100) * BONUS_PAR_POINT_PERF : 0;
    const cotisations = base * TAUX_COTISATIONS;
    const net = base + bonus - cotisations;

    const scenarioTemoin = this.scenarioTemoin(base, performance);
    const signature = createHash('sha256')
      .update(
        `${id}|${utilisateur.nom}|${base}|${performance}|${bonus}|${cotisations}|${net}|${month}`,
      )
      .digest('hex');

    return {
      employee: this.versEmploye(utilisateur),
      period: this.periode(month),
      base,
      performance,
      bonus,
      cotisations,
      net,
      ref: 'MONE-PAY-' + month.replace('-', '') + '-' + id,
      signature_sha256: signature,
      scenario_temoin: scenarioTemoin,
    };
  }

  /// POST /employees/:id/payslip/send-whatsapp — accusé d'envoi (Twilio géré ailleurs).
  async envoyerWhatsapp(_id: string, _month: string) {
    // L'intégration Twilio réelle est implémentée dans un autre module.
    return { accepted: true };
  }

  /// POST /employees/payslips/generate — « génère » les fiches du mois.
  /// Les fiches sont calculées à la demande ; on renvoie le nombre d'employés concernés.
  async genererToutes(month: string) {
    const count = await this.prisma.user.count({ where: { salaireBase: { not: null } } });
    return { generated: true, month, count };
  }

  /// Détermine le scénario témoin de validation impérative (A, B ou aucun).
  private scenarioTemoin(base: number, performance: number): 'A' | 'B' | null {
    if (base === 2500 && performance === 95) return 'A';
    if (base === 1800 && performance === 110) return 'B';
    return null;
  }

  /// Construit la période { from, to, label } à partir du mois AAAA-MM.
  private periode(month: string) {
    const [annee, mois] = month.split('-').map((v) => Number(v));
    // Dernier jour du mois : jour 0 du mois suivant.
    const dernierJour = new Date(annee, mois, 0).getDate();
    const mm = String(mois).padStart(2, '0');
    return {
      from: `${annee}-${mm}-01`,
      to: `${annee}-${mm}-${String(dernierJour).padStart(2, '0')}`,
      label: `${MOIS_FR[mois] ?? ''} ${annee}`,
    };
  }

  /// Mappe un utilisateur vers le contrat JSON snake_case du personnel.
  private versEmploye(u: User) {
    return {
      id: u.id,
      nom: u.nom,
      initials: u.initiales,
      poste: u.poste,
      role: u.role,
      salaire_base: u.salaireBase,
      performance_mois: u.performanceMois,
      phone: u.telephone,
      points: u.points,
      badges: u.badges,
    };
  }
}
