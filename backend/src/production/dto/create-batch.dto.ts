import {
  IsInt,
  IsISO8601,
  IsOptional,
  IsPositive,
  IsString,
  Min,
  MinLength,
} from 'class-validator';

/// Corps de POST /production/batches — upsert d'un lot par id client (idempotent).
export class CreateBatchDto {
  /// Id client (« B-… » / « V-… ») — clé d'idempotence de l'upsert. Généré si absent.
  @IsOptional()
  @IsString()
  @MinLength(1)
  id?: string;

  /// Libellé du lot (ex. « Lot Praline — coffret 24 »).
  @IsString()
  @MinLength(1)
  label!: string;

  /// Objectif de production (nombre d'unités à produire).
  @IsInt()
  @IsPositive()
  target!: number;

  /// Statut du lot (planned | in_progress | done | aborted). Défaut : planned.
  @IsOptional()
  @IsString()
  status?: string;

  /// Quantité déjà produite (pour la synchro d'un lot en cours).
  @IsOptional()
  @IsInt()
  @Min(0)
  produced?: number;

  /// Date de démarrage optionnelle (ISO 8601) ; sert d'ETA prévisionnelle.
  @IsOptional()
  @IsISO8601()
  starts_at?: string;
}
