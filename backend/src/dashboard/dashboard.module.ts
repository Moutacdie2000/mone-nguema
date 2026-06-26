import { Module } from '@nestjs/common';
import { DashboardController } from './dashboard.controller';
import { DashboardService } from './dashboard.service';

/// Module Tableau de bord : agrégation des indicateurs clés (finances,
/// production, stock, équipe, boutiques) pour l'écran d'accueil.
@Module({
  controllers: [DashboardController],
  providers: [DashboardService],
})
export class DashboardModule {}
