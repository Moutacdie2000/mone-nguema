import { Controller, Get, Query } from '@nestjs/common';
import { Role } from '@prisma/client';
import { Roles } from '../common/decorators/roles.decorator';
import { SyncService } from './sync.service';

/// Synchronisation (pull) local-first. Réservé aux rôles admin et manager
/// (RolesGuard global renvoie 403 sinon).
@Controller('sync')
@Roles(Role.admin, Role.manager)
export class SyncController {
  constructor(private readonly sync: SyncService) {}

  /// GET /sync?since=<iso> — lignes modifiées depuis `since` (ou tout si absent).
  @Get()
  pull(@Query('since') since?: string) {
    return this.sync.pull(since);
  }
}
