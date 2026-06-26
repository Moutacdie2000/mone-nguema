import { Module } from '@nestjs/common';
import { ProductionController } from './production.controller';
import { ProductionService } from './production.service';

/// Module Production : lots de fabrication, KPI du jour et consommation matières.
@Module({
  controllers: [ProductionController],
  providers: [ProductionService],
})
export class ProductionModule {}
