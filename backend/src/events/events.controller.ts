import { Body, Controller, Delete, Get, HttpCode, Param, Post, Query } from '@nestjs/common';
import { Role } from '@prisma/client';
import { Roles } from '../common/decorators/roles.decorator';
import { CreateEventDto } from './dto/create-event.dto';
import { EventsService } from './events.service';

@Controller('events')
export class EventsController {
  constructor(private readonly events: EventsService) {}

  /// GET /events?month=2026-05 — liste des événements. Tous les rôles peuvent lire.
  @Get()
  lister(@Query('month') month?: string) {
    return this.events.lister(month);
  }

  /// POST /events — upsert d'un événement par id client (idempotent, admin/manager).
  @Post()
  @HttpCode(201)
  @Roles(Role.admin, Role.manager)
  creer(@Body() dto: CreateEventDto) {
    return this.events.creer(dto);
  }

  /// DELETE /events/:id — supprime un événement (admin/manager).
  @Delete(':id')
  @Roles(Role.admin, Role.manager)
  supprimer(@Param('id') id: string) {
    return this.events.supprimer(id);
  }

  /// POST /events/:id/whatsapp/resend — renvoie le rappel à tous les destinataires.
  /// 202 Accepted. Réservé aux rôles admin et manager (RolesGuard renvoie 403 sinon).
  @Post(':id/whatsapp/resend')
  @HttpCode(202)
  @Roles(Role.admin, Role.manager)
  renvoyerWhatsapp(@Param('id') id: string) {
    return this.events.renvoyerWhatsapp(id);
  }
}
