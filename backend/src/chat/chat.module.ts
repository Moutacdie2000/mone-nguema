import { Module } from '@nestjs/common';
import { JwtModule } from '@nestjs/jwt';
import { ChatController } from './chat.controller';
import { ChatGateway } from './chat.gateway';
import { ChatService } from './chat.service';

/// Module Chat : canaux REST (`/chat/channels`) + gateway WebSocket temps réel
/// (`/chat/{id}?token=`). Nommé `ChatRestModule` pour des raisons historiques.
@Module({
  imports: [JwtModule.register({})],
  controllers: [ChatController],
  providers: [ChatService, ChatGateway],
})
export class ChatRestModule {}
