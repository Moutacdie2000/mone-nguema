import { Body, Controller, Delete, HttpCode, Param, Post } from '@nestjs/common';
import { Role } from '@prisma/client';
import { Roles } from '../common/decorators/roles.decorator';
import { UpsertUserDto } from './dto/upsert-user.dto';
import { UsersService } from './users.service';

/// Utilisateurs / Personnel — mutations réservées à l'admin (RolesGuard global
/// renvoie 403 sinon). Sert à pousser l'Outbox de l'app (synchro local-first).
@Controller('users')
@Roles(Role.admin)
export class UsersController {
  constructor(private readonly users: UsersService) {}

  /// POST /users — upsert d'un utilisateur par id client (idempotent).
  @Post()
  @HttpCode(201)
  upsert(@Body() dto: UpsertUserDto) {
    return this.users.upsert(dto);
  }

  /// DELETE /users/:id — supprime un utilisateur.
  @Delete(':id')
  supprimer(@Param('id') id: string) {
    return this.users.supprimer(id);
  }
}
