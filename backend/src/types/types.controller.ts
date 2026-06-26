import { Body, Controller, Delete, Get, HttpCode, Param, Post } from '@nestjs/common';
import { Role } from '@prisma/client';
import { Roles } from '../common/decorators/roles.decorator';
import { UpsertTypeDto } from './dto/upsert-type.dto';
import { TypesService } from './types.service';

/// Types / Référentiels paramétrables. Lecture ouverte à tous les rôles ;
/// mutations réservées à l'admin (RolesGuard global renvoie 403 sinon).
@Controller('types')
export class TypesController {
  constructor(private readonly types: TypesService) {}

  /// GET /types — liste des items de référentiel. Tous les rôles peuvent lire.
  @Get()
  lister() {
    return this.types.lister();
  }

  /// POST /types — upsert d'un item par id client (idempotent, admin).
  @Post()
  @HttpCode(201)
  @Roles(Role.admin)
  upsert(@Body() dto: UpsertTypeDto) {
    return this.types.upsert(dto);
  }

  /// DELETE /types/:id — supprime un item de référentiel (admin).
  @Delete(':id')
  @Roles(Role.admin)
  supprimer(@Param('id') id: string) {
    return this.types.supprimer(id);
  }
}
