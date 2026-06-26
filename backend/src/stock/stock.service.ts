import { Injectable } from '@nestjs/common';
import { RawMaterial, StockMovement, Supplier } from '@prisma/client';
import { Errors } from '../common/exceptions/app.exception';
import { PrismaService } from '../prisma/prisma.service';
import { UpsertMaterialDto } from './dto/upsert-material.dto';

@Injectable()
export class StockService {
  constructor(private readonly prisma: PrismaService) {}

  /// GET /stock — liste des matières premières (snake_case, sans détails).
  async lister() {
    const materiaux = await this.prisma.rawMaterial.findMany({
      orderBy: { nom: 'asc' },
    });
    return { items: materiaux.map((m) => this.versItem(m)) };
  }

  /// GET /stock/:id — détail d'une matière + mouvements + fournisseur + historique 7 jours.
  async detail(id: string) {
    const materiau = await this.prisma.rawMaterial.findUnique({
      where: { id },
      include: {
        supplier: true,
        movements: { orderBy: { at: 'desc' } },
      },
    });
    if (!materiau) throw Errors.stockNotFound(id);

    return {
      item: this.versItem(materiau),
      movements: materiau.movements.map((mv) => this.versMouvement(mv)),
      supplier: this.versFournisseur(materiau.supplier),
      history_7d: this.historique7Jours(materiau.movements),
    };
  }

  /// POST /stock — upsert d'une matière première par id client (idempotent).
  /// `actif` est ici le drapeau actif/désactivé (champ Prisma `actifFlag`),
  /// distinct de la quantité active `actif` (Float) gérée par les mouvements.
  async upsert(dto: UpsertMaterialDto) {
    const materiau = await this.prisma.rawMaterial.upsert({
      where: { id: dto.id },
      create: {
        id: dto.id,
        nom: dto.nom,
        unite: dto.unite,
        icon: dto.icon ?? '◐',
        // Quantités initialisées à 0 : ajustées ensuite par les mouvements.
        actif: 0,
        reserve: dto.reserve ?? 0,
        prixUnitaire: dto.prix_unitaire ?? 0,
        seuilCritique: dto.seuil_critique ?? 25,
        categorie: dto.categorie ?? null,
        actifFlag: dto.actif ?? true,
      },
      update: {
        nom: dto.nom,
        unite: dto.unite,
        ...(dto.icon !== undefined ? { icon: dto.icon } : {}),
        ...(dto.reserve !== undefined ? { reserve: dto.reserve } : {}),
        ...(dto.prix_unitaire !== undefined ? { prixUnitaire: dto.prix_unitaire } : {}),
        ...(dto.seuil_critique !== undefined ? { seuilCritique: dto.seuil_critique } : {}),
        ...(dto.categorie !== undefined ? { categorie: dto.categorie } : {}),
        ...(dto.actif !== undefined ? { actifFlag: dto.actif } : {}),
      },
    });
    return { item: this.versItem(materiau) };
  }

  /// DELETE /stock/:id — supprime une matière première.
  async supprimer(id: string) {
    const existant = await this.prisma.rawMaterial.findUnique({ where: { id } });
    if (!existant) throw Errors.stockNotFound(id);
    await this.prisma.rawMaterial.delete({ where: { id } });
    return { deleted: true, id };
  }

  /// POST /stock/:id/reorder — enregistre un mouvement entrant 'Réappro' et renvoie l'ordre.
  async reapprovisionner(id: string, quantity: number) {
    const materiau = await this.prisma.rawMaterial.findUnique({
      where: { id },
      include: { supplier: true },
    });
    if (!materiau) throw Errors.stockNotFound(id);

    // Mouvement entrant : le solde ne peut donc pas devenir négatif.
    await this.prisma.stockMovement.create({
      data: { materialId: id, kind: 'in', quantity, label: 'Réappro' },
    });

    return {
      order_id: 'ORD-' + (Date.now() % 10000),
      eta_days: materiau.supplier?.leadTimeDays ?? 8,
    };
  }

  /// Garde-fou métier : refuse un mouvement de sortie qui rendrait (actif + reserve) négatif.
  /// Non utilisé par le réappro (entrant), mais conservé pour les futurs chemins 'out'.
  private verifierSoldePositif(materiau: RawMaterial, deltaSortie: number): void {
    if (materiau.actif + materiau.reserve - deltaSortie < 0) {
      throw Errors.stockBelowZero();
    }
  }

  /// Mappe une matière première vers le contrat JSON snake_case.
  /// `actif` = quantité active (Float) ; `actif_flag` = drapeau actif/désactivé.
  private versItem(m: RawMaterial) {
    return {
      id: m.id,
      nom: m.nom,
      unite: m.unite,
      icon: m.icon,
      categorie: m.categorie,
      actif: m.actif,
      actif_flag: m.actifFlag,
      reserve: m.reserve,
      prix_unitaire: m.prixUnitaire,
      seuil_critique: m.seuilCritique,
    };
  }

  /// Mappe un mouvement de stock vers le contrat JSON.
  private versMouvement(mv: StockMovement) {
    return {
      id: mv.id,
      kind: mv.kind,
      quantity: mv.quantity,
      label: mv.label,
      at: mv.at,
    };
  }

  /// Mappe le fournisseur (ou null) vers le contrat JSON snake_case.
  private versFournisseur(s: Supplier | null) {
    if (!s) return null;
    return {
      id: s.id,
      name: s.name,
      country: s.country,
      lead_time_days: s.leadTimeDays,
      price_per_unit: s.pricePerUnit,
    };
  }

  /// Reconstitue la consommation des 7 derniers jours à partir des mouvements de sortie.
  /// Tableau de longueur 7 (index 0 = il y a 6 jours … index 6 = aujourd'hui).
  private historique7Jours(movements: StockMovement[]): number[] {
    const jours = new Array<number>(7).fill(0);
    const aujourdHui = new Date();
    aujourdHui.setHours(0, 0, 0, 0);

    for (const mv of movements) {
      if (mv.kind !== 'out') continue;
      const date = new Date(mv.at);
      date.setHours(0, 0, 0, 0);
      const ecart = Math.floor(
        (aujourdHui.getTime() - date.getTime()) / (1000 * 60 * 60 * 24),
      );
      if (ecart >= 0 && ecart < 7) {
        // quantity des sorties est négatif → on cumule la valeur absolue consommée.
        jours[6 - ecart] += Math.abs(mv.quantity);
      }
    }
    return jours;
  }
}
