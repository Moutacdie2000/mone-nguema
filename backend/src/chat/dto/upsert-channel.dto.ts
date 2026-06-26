import { IsOptional, IsString, MinLength } from 'class-validator';

/// Corps de POST /chat/channels — upsert d'un canal par id client (idempotent).
export class UpsertChannelDto {
  /// Id client (« c-… » / « dm-… ») — clé d'idempotence de l'upsert.
  @IsString()
  @MinLength(1)
  id!: string;

  @IsString()
  @MinLength(1)
  name!: string;

  /// Type de canal (group | dm). Défaut : group.
  @IsOptional()
  @IsString()
  kind?: string;
}
