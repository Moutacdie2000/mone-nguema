import { Body, Controller, Delete, Get, HttpCode, Param, Post } from '@nestjs/common';
import { Role } from '@prisma/client';
import { Roles } from '../common/decorators/roles.decorator';
import { ReorderDto } from './dto/reorder.dto';
import { UpsertMaterialDto } from './dto/upsert-material.dto';
import { StockService } from './stock.service';

@Controller('stock')
export class StockController {
  constructor(private readonly stock: StockService) {}

  /// GET /stock — liste des matières premières. Tous les rôles peuvent lire.
  @Get()
  lister() {
    return this.stock.lister();
  }

  /// GET /stock/:id — détail d'une matière. Tous les rôles peuvent lire.
  @Get(':id')
  detail(@Param('id') id: string) {
    return this.stock.detail(id);
  }

  /// POST /stock — upsert d'une matière par id client (idempotent, admin/manager).
  @Post()
  @HttpCode(201)
  @Roles(Role.admin, Role.manager)
  upsert(@Body() dto: UpsertMaterialDto) {
    return this.stock.upsert(dto);
  }

  /// DELETE /stock/:id — supprime une matière première (admin/manager).
  @Delete(':id')
  @Roles(Role.admin, Role.manager)
  supprimer(@Param('id') id: string) {
    return this.stock.supprimer(id);
  }

  /// POST /stock/:id/reorder — déclenche un réapprovisionnement.
  /// Réservé aux rôles admin et manager (RolesGuard global renvoie 403 sinon).
  @Post(':id/reorder')
  @HttpCode(201)
  @Roles(Role.admin, Role.manager)
  reapprovisionner(@Param('id') id: string, @Body() dto: ReorderDto) {
    return this.stock.reapprovisionner(id, dto.quantity);
  }
}
