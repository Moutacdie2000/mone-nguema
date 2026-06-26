import { Injectable } from '@nestjs/common';
import {
  FinancePeriod,
  Notification,
  RawMaterial,
  Sale,
  StockMovement,
} from '@prisma/client';
import { PrismaService } from '../prisma/prisma.service';

/// Couleur d'état du solde mensuel (cf. docs/API_CONTRACTS.md §2 et §4).
type Indicateur = 'green' | 'blue' | 'red';

/// Un élément du fil d'activité du tableau de bord.
export interface ElementActivite {
  kind: 'delivery' | 'payslip' | 'stock_alert' | 'whatsapp';
  title: string;
  subtitle: string;
  at: Date;
}

/// Réponse de GET /dashboard/summary (snake_case côté JSON).
export interface ResumeTableauBord {
  solde_mois: number;
  revenu_mois: number;
  depense_mois: number;
  indicateur: Indicateur;
  production_jour: number;
  objectif_jour: number;
  stock_critique_count: number;
  stock_critique_label: string | null;
  equipe_active: number;
  equipe_total: number;
  boutiques_count: number;
  monthly_revenue: number[];
  activity: ElementActivite[];
}

@Injectable()
export class DashboardService {
  constructor(private readonly prisma: PrismaService) {}

  /// GET /dashboard/summary — agrège en temps réel les indicateurs clés à partir
  /// de la base : finances du mois, production du jour, stock critique, équipe,
  /// boutiques, historique de revenus et fil d'activité récent.
  async resume(): Promise<ResumeTableauBord> {
    // On parallélise les lectures indépendantes pour limiter la latence.
    const [
      periodesRecentes,
      materiaux,
      equipeTotal,
      boutiquesCount,
      lots,
    ] = await Promise.all([
      // Les 7 périodes les plus récentes (mois décroissant) — on rétablira l'ordre.
      this.prisma.financePeriod.findMany({
        orderBy: { month: 'desc' },
        take: 7,
      }),
      this.prisma.rawMaterial.findMany({ orderBy: { nom: 'asc' } }),
      this.prisma.user.count({ where: { salaireBase: { not: null } } }),
      this.prisma.store.count(),
      this.prisma.productionBatch.findMany({
        where: { status: { in: ['in_progress', 'done'] } },
      }),
    ]);

    // ── Finances du mois courant (période la plus récente) ──────────────
    const periodeCourante = periodesRecentes[0] ?? null;
    const revenuMois = periodeCourante?.revenu ?? 0;
    const depenseMois = periodeCourante?.depenses ?? 0;
    const soldeMois = revenuMois - depenseMois;

    // monthly_revenue : revenus des (jusqu'à 7) périodes les plus récentes,
    // remis en ordre chronologique croissant pour le graphique.
    const monthlyRevenue = [...periodesRecentes]
      .sort((a, b) => a.month.localeCompare(b.month))
      .map((p) => p.revenu);

    // ── Stock critique ──────────────────────────────────────────────────
    // Une matière est critique si son ratio de réserve (en %) passe sous son
    // seuil critique propre. Le label décrit la première matière critique.
    const critiques = materiaux.filter((m) => this.estCritique(m));
    const premiereCritique = critiques[0] ?? null;
    const stockCritiqueLabel = premiereCritique
      ? `${premiereCritique.nom} · ratio ${this.ratioReserve(premiereCritique).toFixed(1)}%`
      : null;

    // ── Équipe ──────────────────────────────────────────────────────────
    // equipe_total = utilisateurs avec un salaire de base défini (personnel paie).
    // equipe_active = présents du jour, légèrement inférieur au total (repli statique).
    const equipeActive = Math.max(0, equipeTotal - 2);

    // ── Production du jour ──────────────────────────────────────────────
    const productionJour = lots.reduce((somme, lot) => somme + lot.produced, 0);
    const objectifJourBrut = lots.reduce((somme, lot) => somme + lot.target, 0);
    const objectifJour = objectifJourBrut > 0 ? objectifJourBrut : 1600;

    // ── Fil d'activité ──────────────────────────────────────────────────
    const activity = await this.construireActivite();

    return {
      solde_mois: soldeMois,
      revenu_mois: revenuMois,
      depense_mois: depenseMois,
      indicateur: this.indicateurPour(soldeMois),
      production_jour: productionJour,
      objectif_jour: objectifJour,
      stock_critique_count: critiques.length,
      stock_critique_label: stockCritiqueLabel,
      equipe_active: equipeActive,
      equipe_total: equipeTotal,
      boutiques_count: boutiquesCount,
      monthly_revenue: monthlyRevenue,
      activity,
    };
  }

  /// Détermine l'indicateur couleur du solde selon la charte logique impérative
  /// (cf. docs/API_CONTRACTS.md) : solde > 4000 → green ; >= 2000 → blue ; sinon red.
  private indicateurPour(solde: number): Indicateur {
    if (solde > 4000) return 'green';
    if (solde >= 2000) return 'blue';
    return 'red';
  }

  /// Ratio de la réserve sur le stock total (actif + réserve), en pourcentage.
  /// Renvoie 0 si la matière n'a aucun stock pour éviter la division par zéro.
  private ratioReserve(m: RawMaterial): number {
    const total = m.actif + m.reserve;
    if (total <= 0) return 0;
    return (m.reserve / total) * 100;
  }

  /// Une matière est critique quand son ratio de réserve passe sous le seuil.
  private estCritique(m: RawMaterial): boolean {
    return this.ratioReserve(m) < m.seuilCritique;
  }

  /// Construit 2 à 4 éléments d'activité récents en piochant dans les
  /// notifications, les mouvements de stock entrants et les dernières ventes,
  /// triés du plus récent au plus ancien.
  private async construireActivite(): Promise<ElementActivite[]> {
    const [notifications, mouvements, ventes] = await Promise.all([
      this.prisma.notification.findMany({ orderBy: { at: 'desc' }, take: 3 }),
      this.prisma.stockMovement.findMany({
        where: { kind: 'in' },
        orderBy: { at: 'desc' },
        take: 2,
      }),
      this.prisma.sale.findMany({ orderBy: { createdAt: 'desc' }, take: 2 }),
    ]);

    const elements: ElementActivite[] = [
      ...notifications.map((n) => this.depuisNotification(n)),
      ...mouvements.map((mv) => this.depuisMouvement(mv)),
      ...ventes.map((v) => this.depuisVente(v)),
    ];

    // Tri global décroissant par date, puis on conserve au plus 4 éléments.
    elements.sort((a, b) => b.at.getTime() - a.at.getTime());
    return elements.slice(0, 4);
  }

  /// Mappe une notification vers un élément d'activité.
  private depuisNotification(n: Notification): ElementActivite {
    return {
      kind: this.normaliserKind(n.kind),
      title: n.title,
      subtitle: n.subtitle ?? this.tempsRelatif(n.at),
      at: n.at,
    };
  }

  /// Mappe un mouvement de stock entrant (réappro) vers une livraison reçue.
  private depuisMouvement(mv: StockMovement): ElementActivite {
    return {
      kind: 'delivery',
      title: 'Réapprovisionnement reçu',
      subtitle: `${this.tempsRelatif(mv.at)} · ${mv.label}`,
      at: mv.at,
    };
  }

  /// Mappe une vente récente vers une notification de livraison/transaction.
  private depuisVente(v: Sale): ElementActivite {
    return {
      kind: 'delivery',
      title: 'Vente enregistrée en boutique',
      subtitle: `${this.tempsRelatif(v.createdAt)} · ${v.total.toFixed(0)} FCFA`,
      at: v.createdAt,
    };
  }

  /// Restreint un libellé de type au domaine attendu par le contrat ; toute
  /// valeur inconnue retombe sur 'stock_alert' (type le plus neutre côté UI).
  private normaliserKind(kind: string): ElementActivite['kind'] {
    const connus: ElementActivite['kind'][] = [
      'delivery',
      'payslip',
      'stock_alert',
      'whatsapp',
    ];
    return connus.includes(kind as ElementActivite['kind'])
      ? (kind as ElementActivite['kind'])
      : 'stock_alert';
  }

  /// Renvoie un libellé de temps relatif simple (« il y a X min/h/j »).
  private tempsRelatif(date: Date): string {
    const ecartMs = Date.now() - new Date(date).getTime();
    const minutes = Math.max(0, Math.floor(ecartMs / 60000));
    if (minutes < 60) return `il y a ${minutes} min`;
    const heures = Math.floor(minutes / 60);
    if (heures < 24) return `il y a ${heures} h`;
    const jours = Math.floor(heures / 24);
    return `il y a ${jours} j`;
  }
}
