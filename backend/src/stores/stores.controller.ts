import { Body, Controller, Delete, Get, HttpCode, Param, Post } from '@nestjs/common';
import { Role } from '@prisma/client';
import { Roles } from '../common/decorators/roles.decorator';
import { CreateSaleDto } from './dto/create-sale.dto';
import { CreateStoreDto } from './dto/create-store.dto';
import { StoresService } from './stores.service';

/// Points de vente + caisse (POS). Toutes les routes exigent un JWT
/// (garde globale) et sont ouvertes à tous les rôles, caissier compris.
@Controller('stores')
export class StoresController {
  constructor(private readonly stores: StoresService) {}

  /// GET /stores — liste des boutiques.
  @Get()
  lister() {
    return this.stores.lister();
  }

  /// GET /stores/:id — détail d'une boutique.
  @Get(':id')
  detail(@Param('id') id: string) {
    return this.stores.detail(id);
  }

  /// POST /stores — upsert d'une boutique par id client (idempotent, admin).
  @Post()
  @HttpCode(201)
  @Roles(Role.admin)
  creer(@Body() dto: CreateStoreDto) {
    return this.stores.creer(dto);
  }

  /// DELETE /stores/:id — supprime une boutique (admin).
  @Delete(':id')
  @Roles(Role.admin)
  supprimer(@Param('id') id: string) {
    return this.stores.supprimer(id);
  }

  /// POST /stores/:id/sales — encaisse une vente.
  @Post(':id/sales')
  @HttpCode(201)
  encaisser(@Param('id') id: string, @Body() dto: CreateSaleDto) {
    return this.stores.encaisser(id, dto);
  }
}
