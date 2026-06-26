import { Injectable } from '@nestjs/common';
import { CalendarEvent, RawMaterial, Store, User } from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';
import { SearchKind } from './dto/search-query.dto';

/// Un résultat unitaire normalisé (tous types confondus).
interface SearchItem {
  kind: string;
  id: string;
  title: string;
  subtitle: string;
  tag: string;
}

/// Un groupe de résultats homogènes (même `kind`).
interface SearchGroup {
  kind: string;
  items: SearchItem[];
}

@Injectable()
export class SearchService {
  constructor(private readonly prisma: PrismaService) {}

  /// GET /search?q=&kind= — recherche globale, insensible à la casse.
  /// Renvoie `{ total, groups }`. `total` = somme des items de tous les groupes.
  async rechercher(q: string, kind: SearchKind) {
    const terme = q.trim();

    // Terme vide → pas de requête, résultat vide (contrat §11).
    if (terme.length === 0) {
      return { total: 0, groups: [] as SearchGroup[] };
    }

    // On n'interroge que les groupes demandés (tous si kind === 'all').
    const groupes: SearchGroup[] = [];

    if (kind === 'all' || kind === 'stock') {
      groupes.push(await this.groupeStock(terme));
    }
    if (kind === 'all' || kind === 'employee') {
      groupes.push(await this.groupePersonnel(terme));
    }
    if (kind === 'all' || kind === 'event') {
      groupes.push(await this.groupeAgenda(terme));
    }
    if (kind === 'all' || kind === 'store') {
      groupes.push(await this.groupeBoutiques(terme));
    }

    // On écarte les groupes vides pour ne pas polluer la réponse.
    const groupesNonVides = groupes.filter((g) => g.items.length > 0);
    const total = groupesNonVides.reduce((somme, g) => somme + g.items.length, 0);

    return { total, groups: groupesNonVides };
  }

  /// Matières premières dont le nom contient le terme → kind 'stock'.
  private async groupeStock(terme: string): Promise<SearchGroup> {
    const materiaux = await this.prisma.rawMaterial.findMany({
      where: { nom: { contains: terme, mode: 'insensitive' } },
      orderBy: { nom: 'asc' },
    });
    return {
      kind: 'stock',
      items: materiaux.map((m) => this.versItemStock(m)),
    };
  }

  /// Personnel (salaireBase non nul) dont le nom ou le poste contient le terme.
  private async groupePersonnel(terme: string): Promise<SearchGroup> {
    const utilisateurs = await this.prisma.user.findMany({
      where: {
        // Seuls les utilisateurs « paie » (salaireBase défini) sont du personnel.
        salaireBase: { not: null },
        OR: [
          { nom: { contains: terme, mode: 'insensitive' } },
          { poste: { contains: terme, mode: 'insensitive' } },
        ],
      },
      orderBy: { nom: 'asc' },
    });
    return {
      kind: 'employee',
      items: utilisateurs.map((u) => this.versItemPersonnel(u)),
    };
  }

  /// Événements de l'agenda dont le titre contient le terme → kind 'event'.
  private async groupeAgenda(terme: string): Promise<SearchGroup> {
    const evenements = await this.prisma.calendarEvent.findMany({
      where: { title: { contains: terme, mode: 'insensitive' } },
      orderBy: { startsAt: 'asc' },
    });
    return {
      kind: 'event',
      items: evenements.map((e) => this.versItemAgenda(e)),
    };
  }

  /// Boutiques dont le nom ou la ville contient le terme → kind 'store'.
  private async groupeBoutiques(terme: string): Promise<SearchGroup> {
    const boutiques = await this.prisma.store.findMany({
      where: {
        OR: [
          { nom: { contains: terme, mode: 'insensitive' } },
          { ville: { contains: terme, mode: 'insensitive' } },
        ],
      },
      orderBy: { nom: 'asc' },
    });
    return {
      kind: 'store',
      items: boutiques.map((s) => this.versItemBoutique(s)),
    };
  }

  /// Mappe une matière première vers un item de recherche.
  /// Sous-titre : unité + ratio actif/(actif+réserve) en pourcentage.
  private versItemStock(m: RawMaterial): SearchItem {
    const total = m.actif + m.reserve;
    const ratio = total > 0 ? (m.actif / total) * 100 : 0;
    return {
      kind: 'stock',
      id: m.id,
      title: m.nom,
      subtitle: `${m.unite} · ratio ${ratio.toFixed(1)}%`,
      tag: 'MATIÈRE',
    };
  }

  /// Mappe un membre du personnel vers un item de recherche.
  private versItemPersonnel(u: User): SearchItem {
    return {
      kind: 'employee',
      id: u.id,
      title: u.nom,
      subtitle: u.poste ?? '',
      tag: 'PERSONNEL',
    };
  }

  /// Mappe un événement vers un item de recherche.
  private versItemAgenda(e: CalendarEvent): SearchItem {
    return {
      kind: 'event',
      id: e.id,
      title: e.title,
      subtitle: e.location ?? '',
      tag: 'AGENDA',
    };
  }

  /// Mappe une boutique vers un item de recherche (sous-titre : ville + région).
  private versItemBoutique(s: Store): SearchItem {
    return {
      kind: 'store',
      id: s.id,
      title: s.nom,
      subtitle: `${s.ville} · ${s.region}`,
      tag: 'BOUTIQUE',
    };
  }
}
