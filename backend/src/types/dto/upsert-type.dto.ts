import { IsBoolean, IsInt, IsOptional, IsString, MinLength } from 'class-validator';

/// Corps de POST /types — upsert d'un item de référentiel par id client (idempotent).
export class UpsertTypeDto {
  /// Id client — clé d'idempotence de l'upsert.
  @IsString()
  @MinLength(1)
  id!: string;

  /// Catégorie du type (ex. « stock_categorie », « event_kind »).
  @IsString()
  @MinLength(1)
  categorie!: string;

  /// Code machine de la valeur (ex. « emballage »).
  @IsString()
  @MinLength(1)
  valeur!: string;

  /// Libellé affiché (ex. « Emballage »).
  @IsString()
  @MinLength(1)
  libelle!: string;

  /// Couleur hex optionnelle (ex. « #FF9900 »).
  @IsOptional()
  @IsString()
  couleur?: string;

  @IsOptional()
  @IsInt()
  ordre?: number;

  @IsOptional()
  @IsBoolean()
  actif?: boolean;
}
