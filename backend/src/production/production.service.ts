import { Injectable } from '@nestjs/common';
import { ProductionBatch, RawMaterial } from '@prisma/client';
import { Errors } from '../common/exceptions/app.exception';
import { PrismaService } from '../prisma/prisma.service';
import { CreateBatchDto } from './dto/create-batch.dto';

/// Objectif de production journalier par défaut (lorsque aucun lot n'a de cible).
const OBJECTIF_JOUR_DEFAUT = 1600;

/// Variation statique vs mois précédent (placeholder métier raisonnable).
const DELTA_MOIS_PRECEDENT_PCT = 18;

@Injectable()
export class ProductionService {
  constructor(private readonly prisma: PrismaService) {}

  /// GET /production/batches — KPI du jour, lots de production et consommation matières.
  async lister() {
    const lots = await this.prisma.productionBatch.findMany();
    const materiaux = await this.prisma.rawMaterial.findMany({
      orderBy: { nom: 'asc' },
    });

    return {
      kpi: this.calculerKpi(lots),
      batches: lots.map((lot) => this.versLot(lot)),
      consumption: this.deriverConsommation(materiaux),
    };
  }

  /// POST /production/batches — upsert d'un lot par id client (idempotent).
  /// Une 2ᵉ synchro du même id met à jour le lot sans créer de doublon.
  async creer(dto: CreateBatchDto) {
    const id = dto.id ?? 'B-' + (Date.now() % 10000);
    // starts_at sert d'ETA prévisionnelle si fournie, sinon aucune ETA.
    const eta = dto.starts_at ? new Date(dto.starts_at) : null;
    const lot = await this.prisma.productionBatch.upsert({
      where: { id },
      create: {
        id,
        label: dto.label,
        status: dto.status ?? 'planned',
        target: dto.target,
        produced: dto.produced ?? 0,
        eta,
      },
      update: {
        label: dto.label,
        target: dto.target,
        ...(dto.status !== undefined ? { status: dto.status } : {}),
        ...(dto.produced !== undefined ? { produced: dto.produced } : {}),
        ...(dto.starts_at !== undefined ? { eta } : {}),
      },
    });

    return this.versLot(lot);
  }

  /// DELETE /production/batches/:id — supprime un lot de production.
  async supprimer(id: string) {
    const existant = await this.prisma.productionBatch.findUnique({ where: { id } });
    if (!existant) throw Errors.notFound('Lot de production introuvable');
    await this.prisma.productionBatch.delete({ where: { id } });
    return { deleted: true, id };
  }

  /// Calcule les indicateurs clés du jour à partir des lots en cours / terminés.
  private calculerKpi(lots: ProductionBatch[]) {
    const lotsActifs = lots.filter(
      (lot) => lot.status === 'in_progress' || lot.status === 'done',
    );
    const produitsJour = lotsActifs.reduce((somme, lot) => somme + lot.produced, 0);
    const objectifJour =
      lotsActifs.reduce((somme, lot) => somme + lot.target, 0) || OBJECTIF_JOUR_DEFAUT;

    return {
      produced_today: produitsJour,
      objective_today: objectifJour,
      delta_vs_last_month_pct: DELTA_MOIS_PRECEDENT_PCT,
    };
  }

  /// Dérive une courte liste de consommation matières (2 à 3 premières matières premières).
  private deriverConsommation(materiaux: RawMaterial[]) {
    return materiaux.slice(0, 3).map((m, index) => ({
      material_id: m.id,
      label: m.nom,
      // Delta de sortie négatif et rendement proche de 95 % (valeurs indicatives).
      delta: -(12 + index * 6),
      yield_pct: 96 - index,
    }));
  }

  /// Mappe un lot de production vers le contrat JSON snake_case.
  private versLot(lot: ProductionBatch) {
    return {
      id: lot.id,
      label: lot.label,
      status: lot.status,
      target: lot.target,
      produced: lot.produced,
      // Progression arrondie ; 0 si la cible est nulle pour éviter une division par zéro.
      progress_pct: lot.target > 0 ? Math.round((lot.produced / lot.target) * 100) : 0,
      eta: lot.eta ? lot.eta.toISOString() : null,
    };
  }
}
