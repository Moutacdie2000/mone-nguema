import { Module } from '@nestjs/common';
import { FinancesController } from './finances.controller';
import { FinancesService } from './finances.service';

/// Module Finances — expose GET /finances/period (PrismaService injecté
/// globalement via PrismaModule).
@Module({
  controllers: [FinancesController],
  providers: [FinancesService],
})
export class FinancesModule {}
