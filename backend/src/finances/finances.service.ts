import { Injectable } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';

/// Période mensuelle enrichie exposée par l'API (snake_case côté JSON).
export interface PeriodeFinanciere {
  label: string;
  month: string;
  revenu: number;
  depenses: number;
  solde: number;
  indicateur: 'green' | 'blue' | 'red';
}

/// Réponse de GET /finances/period.
export interface ApercuFinancier {
  periods: PeriodeFinanciere[];
  marge_nette: number;
  total_solde: number;
}

@Injectable()
export class FinancesService {
  constructor(private readonly prisma: PrismaService) {}

  /// Détermine l'indicateur couleur d'une période selon la charte logique
  /// impérative (cf. docs/API_CONTRACTS.md §4) — seuils exacts, sans arrondi :
  /// solde > 4000 → green ; solde >= 2000 → blue ; sinon → red.
  private indicateurPour(solde: number): 'green' | 'blue' | 'red' {
    if (solde > 4000) return 'green';
    if (solde >= 2000) return 'blue';
    return 'red';
  }

  /// GET /finances/period — renvoie les `months` dernières périodes mensuelles
  /// triées par ordre chronologique croissant, avec solde et indicateur calculés
  /// côté serveur, plus les agrégats total_solde et marge_nette.
  async apercu(months: number): Promise<ApercuFinancier> {
    // On récupère les `months` derniers mois (les plus récents en base) puis on
    // rétablit l'ordre chronologique croissant pour l'affichage.
    const recentes = await this.prisma.financePeriod.findMany({
      orderBy: { month: 'desc' },
      take: months,
    });
    const triees = [...recentes].sort((a, b) => a.month.localeCompare(b.month));

    const periods: PeriodeFinanciere[] = triees.map((p) => {
      const solde = p.revenu - p.depenses;
      return {
        label: p.label,
        month: p.month,
        revenu: p.revenu,
        depenses: p.depenses,
        solde,
        indicateur: this.indicateurPour(solde),
      };
    });

    const totalSolde = periods.reduce((somme, p) => somme + p.solde, 0);
    const totalRevenu = periods.reduce((somme, p) => somme + p.revenu, 0);
    // marge_nette = part du solde dans le revenu, en pourcentage arrondi ;
    // valeur de repli 41 si aucun revenu (division par zéro évitée).
    const margeNette =
      totalRevenu === 0 ? 41 : Math.round((totalSolde / totalRevenu) * 100);

    return {
      periods,
      marge_nette: margeNette,
      total_solde: totalSolde,
    };
  }

  /// POST /finances/period — crée (ou met à jour) une écriture mensuelle (upsert par mois).
  /// `revenu` est optionnel : s'il est absent, on le recalcule depuis les ventes du mois ;
  /// à défaut de ventes on conserve le revenu existant (ou 0 en création).
  async creer(dto: {
    month: string;
    label: string;
    revenu?: number;
    depenses: number;
  }): Promise<PeriodeFinanciere> {
    const revenu = dto.revenu ?? (await this.revenuDuMois(dto.month));

    const periode = await this.prisma.financePeriod.upsert({
      where: { month: dto.month },
      update: { label: dto.label, revenu, depenses: dto.depenses },
      create: { month: dto.month, label: dto.label, revenu, depenses: dto.depenses },
    });
    const solde = periode.revenu - periode.depenses;
    return {
      label: periode.label,
      month: periode.month,
      revenu: periode.revenu,
      depenses: periode.depenses,
      solde,
      indicateur: this.indicateurPour(solde),
    };
  }

  /// Recalcule le revenu d'un mois (AAAA-MM) depuis la somme des ventes encaissées.
  /// Si aucune vente, on retombe sur le revenu déjà stocké pour ce mois (ou 0).
  private async revenuDuMois(month: string): Promise<number> {
    const correspondance = /^(\d{4})-(\d{2})$/.exec(month);
    if (!correspondance) {
      const existante = await this.prisma.financePeriod.findUnique({ where: { month } });
      return existante?.revenu ?? 0;
    }
    const annee = Number(correspondance[1]);
    const mois = Number(correspondance[2]); // 1..12

    // Bornes UTC : du 1er du mois (inclus) au 1er du mois suivant (exclu).
    const debut = new Date(Date.UTC(annee, mois - 1, 1));
    const fin = new Date(Date.UTC(annee, mois, 1));
    const agregat = await this.prisma.sale.aggregate({
      where: { createdAt: { gte: debut, lt: fin } },
      _sum: { total: true },
    });
    const totalVentes = agregat._sum.total ?? 0;
    if (totalVentes > 0) return Math.round(totalVentes * 100) / 100;

    // Pas de ventes : on préserve la valeur déjà connue pour ne pas écraser à 0.
    const existante = await this.prisma.financePeriod.findUnique({ where: { month } });
    return existante?.revenu ?? 0;
  }
}
