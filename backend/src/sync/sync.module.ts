import { Module } from '@nestjs/common';
import { SyncController } from './sync.controller';
import { SyncService } from './sync.service';

/// Module Sync : endpoint de pull (GET /sync) pour l'app local-first.
/// PrismaService est fourni globalement (PrismaModule @Global).
@Module({
  controllers: [SyncController],
  providers: [SyncService],
})
export class SyncModule {}
