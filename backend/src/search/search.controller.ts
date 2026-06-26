import { Controller, Get, Query } from '@nestjs/common';
import { SearchQueryDto } from './dto/search-query.dto';
import { SearchService } from './search.service';

/// Recherche globale — accessible à tous les rôles (aucun @Roles requis ;
/// le JwtAuthGuard global impose seulement un token valide).
@Controller('search')
export class SearchController {
  constructor(private readonly search: SearchService) {}

  /// GET /search?q=<query>&kind=all — agrège les résultats par groupe.
  @Get()
  rechercher(@Query() query: SearchQueryDto) {
    return this.search.rechercher(query.q, query.kind);
  }
}
