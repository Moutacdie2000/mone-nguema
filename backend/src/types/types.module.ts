import { Module } from '@nestjs/common';
import { TypesController } from './types.controller';
import { TypesService } from './types.service';

/// Module Types : référentiels paramétrables (catégories, méthodes…).
/// PrismaService est fourni globalement (PrismaModule @Global).
@Module({
  controllers: [TypesController],
  providers: [TypesService],
})
export class TypesModule {}
