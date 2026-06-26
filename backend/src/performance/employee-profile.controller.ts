import { Body, Controller, Get, Param, Post } from '@nestjs/common';
import { Role } from '@prisma/client';
import { type AuthUser, CurrentUser } from '../common/decorators/current-user.decorator';
import { Roles } from '../common/decorators/roles.decorator';
import { AwardDto } from './dto/award.dto';
import { PerformanceService } from './performance.service';

/// Sous-routes /employees liées aux performances (profil + attribution de badge).
/// Distinctes des routes du module Personnel : aucun conflit de chemin.
@Controller('employees')
export class EmployeeProfileController {
  constructor(private readonly performance: PerformanceService) {}

  /// GET /employees/:id/profile — fiche détaillée d'un employé.
  /// Pas de @Roles : tout utilisateur authentifié ; le contrôle « soi-même »
  /// pour les employés est appliqué dans le service.
  @Get(':id/profile')
  profil(@Param('id') id: string, @CurrentUser() utilisateur: AuthUser) {
    return this.performance.profil(id, utilisateur);
  }

  /// POST /employees/:id/award — attribue un badge à un employé.
  @Post(':id/award')
  @Roles(Role.admin, Role.manager)
  attribuerBadge(@Param('id') id: string, @Body() body: AwardDto) {
    return this.performance.attribuerBadge(id, body.badge_id);
  }
}
