import { IsIn, IsOptional, IsString } from 'class-validator';

/// Types de groupes recherchables. 'all' agrège tous les groupes.
export type SearchKind = 'all' | 'stock' | 'employee' | 'event' | 'store';

/// Filtres de GET /search :
/// - `q`    : terme recherché (insensible à la casse). Vide → résultat vide.
/// - `kind` : restreint la recherche à un seul groupe (défaut 'all').
export class SearchQueryDto {
  @IsOptional()
  @IsString()
  q = '';

  @IsOptional()
  @IsIn(['all', 'stock', 'employee', 'event', 'store'])
  kind: SearchKind = 'all';
}
