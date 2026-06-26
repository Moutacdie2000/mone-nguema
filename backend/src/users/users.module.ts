import { Module } from '@nestjs/common';
import { UsersController } from './users.controller';
import { UsersService } from './users.service';

/// Module Utilisateurs : upsert/suppression du personnel (synchro Outbox).
/// PrismaService est fourni globalement (PrismaModule @Global).
@Module({
  controllers: [UsersController],
  providers: [UsersService],
})
export class UsersModule {}
