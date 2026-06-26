import { IsBoolean, IsNumber, IsOptional, IsString, MinLength } from 'class-validator';

/// Corps de POST /stock — upsert d'une matière première par id client (idempotent).
export class UpsertMaterialDto {
  /// Id client (« m-… ») — clé d'idempotence de l'upsert.
  @IsString()
  @MinLength(1)
  id!: string;

  @IsString()
  @MinLength(1)
  nom!: string;

  @IsString()
  @MinLength(1)
  unite!: string;

  /// Catégorie libre (ex. « matière », « emballage »).
  @IsOptional()
  @IsString()
  categorie?: string;

  @IsOptional()
  @IsNumber()
  prix_unitaire?: number;

  /// Matière active/désactivée (drapeau, ≠ quantité active).
  @IsOptional()
  @IsBoolean()
  actif?: boolean;

  /// Quantité en réserve.
  @IsOptional()
  @IsNumber()
  reserve?: number;

  @IsOptional()
  @IsNumber()
  seuil_critique?: number;

  /// Glyphe d'icône (ex. « ◐ »).
  @IsOptional()
  @IsString()
  icon?: string;
}
