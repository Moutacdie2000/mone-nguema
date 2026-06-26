import { Injectable } from '@nestjs/common';
import {
  CalendarEvent,
  FinancePeriod,
  ProductionBatch,
  RawMaterial,
  Store,
  TypeItem,
  User,
} from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';

@Injectable()
export class SyncService {
  constructor(private readonly prisma: PrismaService) {}

  /// GET /sync?since=<iso> — renvoie toutes les lignes modifiées depuis `since`
  /// (ou tout si `since` absent/invalide). Permet à l'app local-first de tirer
  /// (pull) les changements serveur. Tri par updatedAt croissant pour un
  /// curseur stable côté client.
  async pull(since?: string) {
    const depuis = this.parserDate(since);
    // Filtre commun : lignes modifiées après `depuis` (ou aucune borne → tout).
    const where = depuis ? { updatedAt: { gt: depuis } } : undefined;
    const tri = { updatedAt: 'asc' as const };

    const [stores, users, stock, types, events, finances, production] = await Promise.all([
      this.prisma.store.findMany({ where, orderBy: tri }),
      this.prisma.user.findMany({ where, orderBy: tri }),
      this.prisma.rawMaterial.findMany({ where, orderBy: tri }),
      this.prisma.typeItem.findMany({ where, orderBy: tri }),
      this.prisma.calendarEvent.findMany({ where, orderBy: tri }),
      this.prisma.financePeriod.findMany({ where, orderBy: tri }),
      this.prisma.productionBatch.findMany({ where, orderBy: tri }),
    ]);

    return {
      // Horodatage serveur du pull : l'app le réutilise comme `since` au prochain appel.
      synced_at: new Date().toISOString(),
      stores: stores.map((s) => this.store(s)),
      users: users.map((u) => this.user(u)),
      stock: stock.map((m) => this.material(m)),
      types: types.map((t) => this.type(t)),
      events: events.map((e) => this.event(e)),
      finances: finances.map((f) => this.finance(f)),
      production: production.map((b) => this.batch(b)),
    };
  }

  /// Parse un ISO 8601 ; renvoie `undefined` si absent ou invalide (→ pull complet).
  private parserDate(since?: string): Date | undefined {
    if (!since) return undefined;
    const date = new Date(since);
    return Number.isNaN(date.getTime()) ? undefined : date;
  }

  // ── Mappage Prisma (camelCase) → JSON public (snake_case) ──────

  private store(s: Store) {
    return {
      id: s.id,
      nom: s.nom,
      ville: s.ville,
      region: s.region,
      lat: s.lat,
      lng: s.lng,
      map_x: s.mapX,
      map_y: s.mapY,
      statut: s.statut,
      stock_ratio: s.stockRatio,
      ca_mois: s.caMois,
      updated_at: s.updatedAt,
    };
  }

  /// Le hash du mot de passe n'est jamais exposé.
  private user(u: User) {
    return {
      id: u.id,
      email: u.email,
      nom: u.nom,
      initiales: u.initiales,
      role: u.role,
      poste: u.poste,
      telephone: u.telephone,
      salaire_base: u.salaireBase,
      performance_mois: u.performanceMois,
      points: u.points,
      badges: u.badges,
      updated_at: u.updatedAt,
    };
  }

  private material(m: RawMaterial) {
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
      updated_at: m.updatedAt,
    };
  }

  private type(t: TypeItem) {
    return {
      id: t.id,
      categorie: t.categorie,
      valeur: t.valeur,
      libelle: t.libelle,
      couleur: t.couleur,
      ordre: t.ordre,
      actif: t.actif,
      updated_at: t.updatedAt,
    };
  }

  private event(e: CalendarEvent) {
    return {
      id: e.id,
      day: e.day,
      starts_at: e.startsAt,
      ends_at: e.endsAt,
      title: e.title,
      where: e.location,
      kind: e.kind,
      agenda: e.agenda,
      updated_at: e.updatedAt,
    };
  }

  private finance(f: FinancePeriod) {
    return {
      id: f.id,
      month: f.month,
      label: f.label,
      revenu: f.revenu,
      depenses: f.depenses,
      updated_at: f.updatedAt,
    };
  }

  private batch(b: ProductionBatch) {
    return {
      id: b.id,
      label: b.label,
      status: b.status,
      target: b.target,
      produced: b.produced,
      eta: b.eta ? b.eta.toISOString() : null,
      updated_at: b.updatedAt,
    };
  }
}
