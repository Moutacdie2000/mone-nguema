import { Body, Controller, Get, HttpCode, Param, Post } from '@nestjs/common';
import { ChatService } from './chat.service';
import { CreateMessageDto } from './dto/create-message.dto';
import { UpsertChannelDto } from './dto/upsert-channel.dto';

@Controller('chat')
export class ChatController {
  constructor(private readonly chat: ChatService) {}

  /// GET /chat/channels — liste des canaux de discussion. Tous les rôles peuvent lire.
  @Get('channels')
  listerCanaux() {
    return this.chat.listerCanaux();
  }

  /// POST /chat/channels — upsert d'un canal par id client (idempotent).
  /// Ouvert à tous les rôles authentifiés (synchro local-first).
  @Post('channels')
  @HttpCode(201)
  upsertCanal(@Body() dto: UpsertChannelDto) {
    return this.chat.upsertCanal(dto);
  }

  /// POST /chat/channels/:id/messages — pousse un message (idempotent par id).
  @Post('channels/:id/messages')
  @HttpCode(201)
  pousserMessage(@Param('id') id: string, @Body() dto: CreateMessageDto) {
    return this.chat.pousserMessage(id, dto);
  }
}
