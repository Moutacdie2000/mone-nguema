import { Injectable, Logger, OnApplicationBootstrap } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { HttpAdapterHost } from '@nestjs/core';
import { JwtService } from '@nestjs/jwt';
import { IncomingMessage } from 'http';
import { Duplex } from 'stream';
import { RawData, WebSocket, WebSocketServer } from 'ws';
import { PrismaService } from '../prisma/prisma.service';

interface ContexteClient {
  canalId: string;
  userId: string;
  nom: string;
}

/// Gateway WebSocket BRUT pour le chat temps réel (Jalon 5).
///
/// L'app Flutter (web_socket_channel) se connecte à `/chat/{canalId}?token=<jwt>`.
/// NestJS ne route pas les chemins dynamiques en WS, donc on branche un
/// serveur `ws` en mode noServer sur l'événement `upgrade` du serveur HTTP.
@Injectable()
export class ChatGateway implements OnApplicationBootstrap {
  private readonly logger = new Logger('ChatGateway');
  private wss?: WebSocketServer;
  private readonly canaux = new Map<string, Set<WebSocket>>();
  private readonly contexte = new WeakMap<WebSocket, ContexteClient>();

  constructor(
    private readonly adapterHost: HttpAdapterHost,
    private readonly jwt: JwtService,
    private readonly config: ConfigService,
    private readonly prisma: PrismaService,
  ) {}

  onApplicationBootstrap(): void {
    const server = this.adapterHost.httpAdapter?.getHttpServer();
    if (!server) {
      this.logger.error('Serveur HTTP introuvable — WS chat désactivé');
      return;
    }
    this.wss = new WebSocketServer({ noServer: true });

    server.on('upgrade', (req: IncomingMessage, socket: Duplex, head: Buffer) => {
      const url = new URL(req.url ?? '', 'http://localhost');
      // Accepte /chat/:id et /v1/chat/:id (selon WS_BASE_URL côté app).
      const match = url.pathname.replace(/^\/v1/, '').match(/^\/chat\/([^/]+)\/?$/);
      if (!match) return; // pas une route chat : on laisse passer.
      const canalId = decodeURIComponent(match[1]);
      const payload = this.verifierJeton(url.searchParams.get('token') ?? '');
      if (!payload) {
        socket.destroy();
        return;
      }
      this.wss!.handleUpgrade(req, socket, head, (ws) => {
        this.contexte.set(ws, {
          canalId,
          userId: payload.sub,
          nom: payload.nom ?? 'Utilisateur',
        });
        this.brancher(canalId, ws);
        void this.envoyerHistorique(ws, canalId);
      });
    });
    this.logger.log('Gateway WebSocket /chat prête');
  }

  private verifierJeton(token: string): { sub: string; nom?: string } | null {
    try {
      return this.jwt.verify<{ sub: string; nom?: string }>(token, {
        secret: this.config.get<string>('JWT_SECRET'),
      });
    } catch {
      return null;
    }
  }

  private brancher(canalId: string, ws: WebSocket): void {
    if (!this.canaux.has(canalId)) this.canaux.set(canalId, new Set());
    this.canaux.get(canalId)!.add(ws);
    ws.on('close', () => this.canaux.get(canalId)?.delete(ws));
    ws.on('message', (data: RawData) => void this.surMessage(ws, data.toString()));
  }

  /// Rejoue les derniers messages du canal à la connexion.
  private async envoyerHistorique(ws: WebSocket, canalId: string): Promise<void> {
    const messages = await this.prisma.chatMessage.findMany({
      where: { channelId: canalId },
      orderBy: { at: 'asc' },
      take: 50,
    });
    for (const m of messages) {
      this.envoyer(ws, {
        type: 'message',
        id: m.id,
        channel_id: canalId,
        from: m.authorName,
        text: m.text,
        at: m.at.toISOString(),
      });
    }
  }

  private async surMessage(ws: WebSocket, brut: string): Promise<void> {
    const ctx = this.contexte.get(ws);
    if (!ctx) return;
    let data: { type?: string; text?: string; up_to_msg_id?: string };
    try {
      data = JSON.parse(brut);
    } catch {
      return;
    }
    if (data.type === 'send' && typeof data.text === 'string' && data.text.trim()) {
      const saved = await this.prisma.chatMessage.create({
        data: {
          channelId: ctx.canalId,
          fromUserId: ctx.userId,
          authorName: ctx.nom,
          text: data.text,
        },
      });
      this.diffuser(ctx.canalId, {
        type: 'message',
        id: saved.id,
        channel_id: ctx.canalId,
        from: ctx.nom,
        text: saved.text,
        at: saved.at.toISOString(),
      });
    } else if (data.type === 'typing') {
      this.diffuser(
        ctx.canalId,
        { type: 'typing', channel_id: ctx.canalId, from: ctx.nom, active: true },
        ws,
      );
    } else if (data.type === 'mark_read') {
      this.diffuser(ctx.canalId, {
        type: 'read',
        channel_id: ctx.canalId,
        by: ctx.userId,
        up_to_msg_id: data.up_to_msg_id,
      });
    }
  }

  private diffuser(canalId: string, message: unknown, sauf?: WebSocket): void {
    const data = JSON.stringify(message);
    for (const ws of this.canaux.get(canalId) ?? []) {
      if (ws !== sauf && ws.readyState === WebSocket.OPEN) ws.send(data);
    }
  }

  private envoyer(ws: WebSocket, message: unknown): void {
    if (ws.readyState === WebSocket.OPEN) ws.send(JSON.stringify(message));
  }
}
