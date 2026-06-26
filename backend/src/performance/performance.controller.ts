import { Controller, Get, Query } from '@nestjs/common';
import { PerformanceService } from './performance.service';

@Controller('performance')
export class PerformanceController {
  constructor(private readonly performance: PerformanceService) {}

  /// GET /performance/leaderboard?period=AAAA-MM — classement de l'équipe.
  /// Accessible à tous les rôles (pas de @Roles) : podium + liste complète.
  @Get('leaderboard')
  classement(@Query('period') period?: string) {
    return this.performance.classement(period ?? '');
  }
}
