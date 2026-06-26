import { StoreStatus } from '@prisma/client';
import { IsEnum, IsNumber, IsOptional, IsString, MinLength } from 'class-validator';

/// Corps de POST /stores (upsert d'une boutique par id client, idempotent).
export class CreateStoreDto {
  /// Id client (« s-… ») — clé d'idempotence de l'upsert. Généré si absent.
  @IsOptional()
  @IsString()
  @MinLength(1)
  id?: string;

  @IsString()
  @MinLength(1)
  nom!: string;

  @IsString()
  @MinLength(1)
  ville!: string;

  @IsString()
  @MinLength(1)
  region!: string;

  @IsOptional()
  @IsNumber()
  map_x?: number;

  @IsOptional()
  @IsNumber()
  map_y?: number;

  @IsOptional()
  @IsNumber()
  ca_mois?: number;

  @IsOptional()
  @IsNumber()
  lat?: number;

  @IsOptional()
  @IsNumber()
  lng?: number;

  /// Statut de la boutique (open | low | closed).
  @IsOptional()
  @IsEnum(StoreStatus)
  statut?: StoreStatus;

  @IsOptional()
  @IsNumber()
  stock_ratio?: number;
}
