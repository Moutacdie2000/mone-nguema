import { Module } from '@nestjs/common';
import { StockController } from './stock.controller';
import { StockService } from './stock.service';

/// Module Stock : matières premières, mouvements, réapprovisionnement.
@Module({
  controllers: [StockController],
  providers: [StockService],
})
export class StockModule {}
