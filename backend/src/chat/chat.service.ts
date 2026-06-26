import { Injectable } from '@nestjs/common';
import { Channel, ChatMessage } from '@prisma/client';
import { Errors } from '../common/exceptions/app.exception';
import { PrismaService } from '../prisma/prisma.service';
import { CreateMessageDto } from './dto/create-message.dto';
import { UpsertChannelDto } from './dto/upsert-channel.dto';

/// Type d'un canal avec son dernier message éventuel chargé (relation Prisma).
type CanalAvecDernierMessage = Channel & { messages: ChatMessage[] };

@Injectable()
export class ChatService {
  constructor(private readonly prisma: PrismaService) {}

  /// GET /chat/channels — liste des canaux avec aperçu du dernier message.
  /// Tous les rôles peuvent lire. Le suivi des messages non lus (`unread`) relève
  /// du WebSocket (traité ailleurs) ; on renvoie ici 0 par défaut.
  async listerCanaux() {
    const canaux = await this.prisma.channel.findMany({
      orderBy: { name: 'asc' },
      include: {
        // On ne charge que le message le plus récent de chaque canal.
        messages: { orderBy: { at: 'desc' }, take: 1 },
      },
    });
    return { channels: canaux.map((c) => this.versCanal(c)) };
  }

  /// POST /chat/channels — upsert d'un canal par id client (idempotent).
  async upsertCanal(dto: UpsertChannelDto) {
    const canal = await this.prisma.channel.upsert({
      where: { id: dto.id },
      create: { id: dto.id, name: dto.name, kind: dto.kind ?? 'group' },
      update: { name: dto.name, ...(dto.kind !== undefined ? { kind: dto.kind } : {}) },
    });
    return {
      channel: { id: canal.id, name: canal.name, kind: canal.kind, members_count: canal.membersCount },
    };
  }

  /// POST /chat/channels/:id/messages — pousse un message (idempotent par id client).
  /// Le canal doit exister (404 sinon).
  async pousserMessage(channelId: string, dto: CreateMessageDto) {
    const canal = await this.prisma.channel.findUnique({ where: { id: channelId } });
    if (!canal) throw Errors.notFound('Canal introuvable');

    const id = dto.id ?? `msg-${Date.now() % 100000}`;
    const at = dto.at ? new Date(dto.at) : new Date();
    const auteur = dto.author ?? 'Utilisateur';

    const message = await this.prisma.chatMessage.upsert({
      where: { id },
      create: { id, channelId, authorName: auteur, text: dto.text, at },
      update: {}, // idempotent : un rejeu du même id ne duplique pas.
    });

    return {
      message: {
        id: message.id,
        channel_id: message.channelId,
        from: message.authorName,
        text: message.text,
        at: message.at,
      },
    };
  }

  /// Mappe un canal (avec son dernier message) vers le contrat JSON snake_case.
  private versCanal(c: CanalAvecDernierMessage) {
    const dernier = c.messages[0];
    return {
      id: c.id,
      name: c.name,
      kind: c.kind,
      last_message: dernier ? { text: dernier.text, at: dernier.at } : null,
      // Suivi des non-lus assuré par le WebSocket (hors périmètre REST) → 0.
      unread: 0,
      members_count: c.membersCount,
    };
  }
}
