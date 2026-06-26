import { Controller, Get } from '@nestjs/common';
import { DashboardService } from './dashboard.service';

/// Tableau de bord — accessible à tous les rôles authentifiés (admin, manager,
/// employee). Pas de @Roles() : le JwtAuthGuard global exige un Bearer valide et
/// le RolesGuard laisse passer en l'absence de restriction de rôle.
@Controller('dashboard')
export class DashboardController {
  constructor(private readonly dashboard: DashboardService) {}

  /// GET /dashboard/summary — indicateurs agrégés de la maison (finances du mois,
  /// production du jour, stock critique, équipe, boutiques, revenus et activité).
  @Get('summary')
  resume() {
    return this.dashboard.resume();
  }
}
