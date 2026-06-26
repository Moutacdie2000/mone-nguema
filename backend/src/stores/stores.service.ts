import { Injectable } from '@nestjs/common';
import { Store, StoreStatus } from '@prisma/client';
import { Errors } from '../common/exceptions/app.exception';
import { PrismaService } from '../prisma/prisma.service';
import { CreateSaleDto } from './dto/create-sale.dto';
import { CreateStoreDto } from './dto/create-store.dto';

@Injectable()
export class StoresService {
  constructor(private readonly prisma: PrismaService) {}

  /// GET /stores — liste des points de vente (JSON en snake_case).
  async lister() {
    const boutiques = await this.prisma.store.findMany({ orderBy: { nom: 'asc' } });
    return { stores: boutiques.map((b) => this.versJson(b)) };
  }

  /// POST /stores — upsert d'une boutique par id client (idempotent).
  /// Une 2ᵉ synchro du même id met à jour la ligne sans créer de doublon.
  /// Coordonnées carte par défaut au centre si absentes.
  async creer(dto: CreateStoreDto) {
    const id = dto.id ?? `s-${Date.now() % 100000}`;
    const boutique = await this.prisma.store.upsert({
      where: { id },
      create: {
        id,
        nom: dto.nom,
        ville: dto.ville,
        region: dto.region,
        mapX: dto.map_x ?? 50,
        mapY: dto.map_y ?? 100,
        lat: dto.lat ?? null,
        lng: dto.lng ?? null,
        statut: dto.statut ?? StoreStatus.open,
        stockRatio: dto.stock_ratio ?? 100,
        caMois: dto.ca_mois ?? 0,
      },
      update: {
        nom: dto.nom,
        ville: dto.ville,
        region: dto.region,
        ...(dto.map_x !== undefined ? { mapX: dto.map_x } : {}),
        ...(dto.map_y !== undefined ? { mapY: dto.map_y } : {}),
        ...(dto.lat !== undefined ? { lat: dto.lat } : {}),
        ...(dto.lng !== undefined ? { lng: dto.lng } : {}),
        ...(dto.statut !== undefined ? { statut: dto.statut } : {}),
        ...(dto.stock_ratio !== undefined ? { stockRatio: dto.stock_ratio } : {}),
        ...(dto.ca_mois !== undefined ? { caMois: dto.ca_mois } : {}),
      },
    });
    return { store: this.versJson(boutique) };
  }

  /// DELETE /stores/:id — supprime une boutique.
  async supprimer(id: string) {
    const existante = await this.prisma.store.findUnique({ where: { id } });
    if (!existante) throw Errors.notFound('Boutique introuvable');
    await this.prisma.store.delete({ where: { id } });
    return { deleted: true, id };
  }

  /// GET /stores/:id — détail boutique + ventes 7j + équipe + inventaire.
  async detail(id: string) {
    const boutique = await this.prisma.store.findUnique({ where: { id } });
    if (!boutique) throw Errors.notFound('Boutique introuvable');

    return {
      store: this.versJson(boutique),
      sales_7d: await this.ventes7Jours(id),
      team_on_duty: await this.equipeDeService(id),
      inventory: await this.inventaire(id),
    };
  }

  /// POST /stores/:id/sales — encaissement (POS), persistance idempotente.
  async encaisser(storeId: string, dto: CreateSaleDto) {
    const boutique = await this.prisma.store.findUnique({ where: { id: storeId } });
    if (!boutique) throw Errors.notFound('Boutique introuvable');

    // Total = somme(qty × prix unitaire) ; arrondi au centime.
    const total = this.arrondir(
      dto.lines.reduce((cumul, ligne) => cumul + ligne.qty * ligne.unit_price, 0),
    );
    const remise = dto.discount ?? 0;
    const paye = this.arrondir(total - remise);

    // Idempotence : on réutilise l'id local « LOC-… » fourni par l'app pour
    // qu'une synchro rejouée ne crée pas de doublon ; sinon on génère un ticket.
    const saleId = dto.id ?? `T-${Date.now() % 100000}`;

    const lignes = dto.lines.map((ligne) => ({
      productId: ligne.product_id,
      qty: ligne.qty,
      unitPrice: ligne.unit_price,
    }));

    await this.prisma.$transaction(async (tx) => {
      // upsert : la 2ᵉ synchro du même id est neutre (ne duplique pas).
      await tx.sale.upsert({
        where: { id: saleId },
        create: {
          id: saleId,
          storeId,
          total,
          discount: remise,
          paymentMethod: dto.payment_method,
          cashierId: dto.cashier_id ?? null,
          lines: { create: lignes },
        },
        update: {},
      });

      // Décrément de stock au mieux : seulement si la ligne correspond à une
      // matière première connue. On ignore silencieusement sinon.
      for (const ligne of dto.lines) {
        const matiere = await tx.rawMaterial.findUnique({ where: { id: ligne.product_id } });
        if (matiere) {
          await tx.rawMaterial.update({
            where: { id: ligne.product_id },
            data: { actif: { decrement: ligne.qty } },
          });
        }
      }
    });

    return {
      sale_id: saleId,
      total,
      discount: remise,
      paid: paye,
      receipt_url: `/files/receipts/${saleId}.pdf`,
    };
  }

  /// Mappe le modèle Prisma (camelCase) vers le JSON public (snake_case).
  private versJson(b: Store) {
    return {
      id: b.id,
      nom: b.nom,
      ville: b.ville,
      region: b.region,
      lat: b.lat,
      lng: b.lng,
      map_x: b.mapX,
      map_y: b.mapY,
      statut: b.statut,
      stock_ratio: b.stockRatio,
      ca_mois: b.caMois,
    };
  }

  /// Compte des ventes par jour sur les 7 derniers jours (du plus ancien au plus récent).
  private async ventes7Jours(storeId: string): Promise<number[]> {
    const debut = new Date();
    debut.setHours(0, 0, 0, 0);
    debut.setDate(debut.getDate() - 6); // fenêtre de 7 jours pleins

    const ventes = await this.prisma.sale.findMany({
      where: { storeId, createdAt: { gte: debut } },
      select: { total: true, createdAt: true },
    });

    // 7 seaux journaliers cumulant le chiffre d'affaires.
    const seaux = new Array<number>(7).fill(0);
    for (const vente of ventes) {
      const jour = new Date(vente.createdAt);
      jour.setHours(0, 0, 0, 0);
      const index = Math.floor((jour.getTime() - debut.getTime()) / 86_400_000);
      if (index >= 0 && index < 7) seaux[index] += vente.total;
    }
    return seaux.map((v) => this.arrondir(v));
  }

  /// Équipe de service — dérivée des caissiers ayant vendu récemment dans la boutique.
  private async equipeDeService(storeId: string) {
    const caissiers = await this.prisma.sale.findMany({
      where: { storeId, cashierId: { not: null } },
      select: { cashierId: true },
      distinct: ['cashierId'],
      take: 4,
    });
    return caissiers
      .filter((c): c is { cashierId: string } => c.cashierId !== null)
      .map((c) => ({ employee_id: c.cashierId, shift: '9h — 19h' }));
  }

  /// Inventaire dérivé : agrège les lignes de vente du mois par produit.
  private async inventaire(storeId: string) {
    const debutMois = new Date();
    debutMois.setHours(0, 0, 0, 0);
    debutMois.setDate(1);

    const lignes = await this.prisma.saleLine.findMany({
      where: { sale: { storeId, createdAt: { gte: debutMois } } },
      select: { productId: true, qty: true, unitPrice: true },
    });

    // Agrégation par produit : quantités vendues ce mois + dernier prix observé.
    const parProduit = new Map<string, { sold_month: number; price: number }>();
    for (const ligne of lignes) {
      const courant = parProduit.get(ligne.productId) ?? { sold_month: 0, price: ligne.unitPrice };
      courant.sold_month += ligne.qty;
      courant.price = ligne.unitPrice;
      parProduit.set(ligne.productId, courant);
    }

    return Array.from(parProduit.entries()).map(([productId, agg]) => ({
      product_id: productId,
      name: productId,
      sold_month: agg.sold_month,
      stock: 0, // stock par boutique non modélisé : valeur neutre.
      price: agg.price,
    }));
  }

  /// Arrondi monétaire au centime (évite les flottants type 30.000000004).
  private arrondir(montant: number): number {
    return Math.round(montant * 100) / 100;
  }
}
