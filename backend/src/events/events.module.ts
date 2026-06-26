import { Module } from '@nestjs/common';
import { EventsController } from './events.controller';
import { EventsService } from './events.service';

/// Module Calendrier / Événements : liste mensuelle et renvoi des rappels WhatsApp.
@Module({
  controllers: [EventsController],
  providers: [EventsService],
})
export class EventsModule {}
