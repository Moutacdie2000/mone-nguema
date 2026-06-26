import { Injectable } from '@nestjs/common';
import { User } from '@prisma/client';
import { AuthUser } from '../common/decorators/current-user.decorator';
import { Errors } from '../common/exceptions/app.exception';
import { PrismaService } from '../prisma/prisma.service';

/// Longueur de la tendance de performance affichée sur le profil (6 derniers points).
const LONGUEUR_HISTORIQUE = 6;

@Injectable()
export class PerformanceService {
  constructor(private readonly prisma: PrismaService) {}

  /// GET /performance/leaderboard?period=AAAA-MM — classement de l'équipe.
  /// Tous les rôles y ont accès. On classe les membres du personnel (salaire de
  /// base renseigné) par points décroissants ; le podium reprend les 3 premiers.
  async classement(_period: string) {
    const employes = await this.utilisateursTriesParPoints();

    // Podium : les 3 premiers, rang attribué dans l'ordre du classement.
    const podium = employes.slice(0, 3).map((u, index) => ({
      rank: index + 1,
      employee_id: u.id,
      points: u.points,
    }));

    return {
      podium,
      all: employes.map((u) => this.versEmploye(u)),
    };
  }

  /// GET /employees/:id/profile — fiche détaillée d'un employé.
  /// RBAC : admin/manager OU l'employé qui consulte SON PROPRE profil.
  async profil(id: string, demandeur: AuthUser) {
    // Un employé ne peut consulter que son propre profil.
    if (demandeur.role === 'employee' && demandeur.id !== id) {
      throw Errors.forbidden();
    }

    const utilisateur = await this.prisma.user.findUnique({ where: { id } });
    if (!utilisateur) throw Errors.notFound();

    return {
      employee: this.versEmploye(utilisateur),
      history: this.historiquePerformance(utilisateur),
      badges_acquired: utilisateur.badges,
      badges_locked: this.badgesAVerrouiller(utilisateur),
      activities: this.activitesRecentes(),
    };
  }

  /// POST /employees/:id/award — attribue un badge à un employé (dédoublonné).
  /// Réservé admin/manager (appliqué par @Roles dans le contrôleur).
  async attribuerBadge(id: string, badgeId: string) {
    const utilisateur = await this.prisma.user.findUnique({ where: { id } });
    if (!utilisateur) throw Errors.notFound();

    // Ajout du badge en évitant les doublons.
    const badges = utilisateur.badges.includes(badgeId)
      ? utilisateur.badges
      : [...utilisateur.badges, badgeId];

    await this.prisma.user.update({
      where: { id },
      data: { badges },
    });

    return { awarded: true, badge_id: badgeId };
  }

  /// Récupère les membres du personnel (salaire de base renseigné) triés par
  /// points décroissants — base commune au classement et au podium.
  private async utilisateursTriesParPoints() {
    return this.prisma.user.findMany({
      where: { salaireBase: { not: null } },
      orderBy: { points: 'desc' },
    });
  }

  /// Construit une tendance de performance sur 6 points à partir de la
  /// performance du mois courant (dégradé léger vers le haut, plage 0..200).
  private historiquePerformance(u: User): number[] {
    const cible = Math.round(u.performanceMois ?? 0);
    const historique: number[] = [];
    for (let i = LONGUEUR_HISTORIQUE - 1; i >= 0; i--) {
      // Décroît de ~6 points par mois antérieur, borné à 0.
      const valeur = Math.max(0, Math.min(200, cible - i * 6));
      historique.push(valeur);
    }
    return historique;
  }

  /// Badges en cours d'acquisition (échantillon) — non encore débloqués.
  private badgesAVerrouiller(u: User) {
    const progression = Math.min(6, u.badges.length + 1);
    return [
      { id: 'excellence_x6', label: 'Excellence x6', progress: progression, target: 6 },
      { id: 'mentor_or', label: 'Mentor Or', progress: Math.min(3, u.badges.length), target: 3 },
    ];
  }

  /// Activités récentes ayant influé sur les points (échantillon).
  private activitesRecentes() {
    const maintenant = new Date();
    return [
      {
        label: 'Lot V-118 validé · qualité parfaite',
        delta_points: 20,
        at: maintenant.toISOString(),
      },
      {
        label: 'Objectif mensuel atteint',
        delta_points: 15,
        at: new Date(maintenant.getTime() - 86_400_000).toISOString(),
      },
    ];
  }

  /// Mappe un utilisateur vers le contrat JSON snake_case du personnel
  /// (forme identique à GET /employees).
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
