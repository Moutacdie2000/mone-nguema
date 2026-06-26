import { Module } from '@nestjs/common';
import { StoresController } from './stores.controller';
import { StoresService } from './stores.service';

/// Module Points de vente + caisse (POS).
/// PrismaService est fourni globalement (PrismaModule @Global).
@Module({
  controllers: [StoresController],
  providers: [StoresService],
})
export class StoresModule {}
