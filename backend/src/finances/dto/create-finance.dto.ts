import { IsNumber, IsOptional, IsString, Matches, MinLength } from 'class-validator';

/// Corps de POST /finances/period (upsert d'une écriture mensuelle par mois).
export class CreateFinanceDto {
  @IsString()
  @Matches(/^\d{4}-\d{2}$/, { message: 'month doit être au format AAAA-MM' })
  month!: string;

  @IsString()
  @MinLength(1)
  label!: string;

  /// Revenu : optionnel — s'il est absent, le serveur le recalcule depuis les
  /// ventes du mois (cf. docs/API_CONTRACTS.md §4) ; sinon il est stocké tel quel.
  @IsOptional()
  @IsNumber()
  revenu?: number;

  @IsNumber()
  depenses!: number;
}
