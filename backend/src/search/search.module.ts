import { Module } from '@nestjs/common';
import { SearchController } from './search.controller';
import { SearchService } from './search.service';

/// Module Recherche globale : agrège matières, personnel, agenda et boutiques.
@Module({
  controllers: [SearchController],
  providers: [SearchService],
})
export class SearchModule {}
