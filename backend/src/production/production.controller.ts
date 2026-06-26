import { Body, Controller, Delete, Get, HttpCode, Param, Post } from '@nestjs/common';
import { Role } from '@prisma/client';
import { Roles } from '../common/decorators/roles.decorator';
import { CreateBatchDto } from './dto/create-batch.dto';
import { ProductionService } from './production.service';

@Controller('production')
export class ProductionController {
  constructor(private readonly production: ProductionService) {}

  /// GET /production/batches — KPI, lots et consommation. Tous les rôles peuvent lire.
  @Get('batches')
  lister() {
    return this.production.lister();
  }

  /// POST /production/batches — upsert d'un lot par id client (idempotent).
  /// Réservé aux rôles admin et manager (RolesGuard global renvoie 403 sinon).
  @Post('batches')
  @HttpCode(201)
  @Roles(Role.admin, Role.manager)
  creer(@Body() dto: CreateBatchDto) {
    return this.production.creer(dto);
  }

  /// DELETE /production/batches/:id — supprime un lot (admin/manager).
  @Delete('batches/:id')
  @Roles(Role.admin, Role.manager)
  supprimer(@Param('id') id: string) {
    return this.production.supprimer(id);
  }
}
