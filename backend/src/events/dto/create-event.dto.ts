import { IsArray, IsInt, IsOptional, IsString, MinLength } from 'class-validator';

/// Corps de POST /events (upsert d'un événement par id client, idempotent).
export class CreateEventDto {
  /// Id client (« E-… ») — clé d'idempotence de l'upsert. Généré si absent.
  @IsOptional()
  @IsString()
  @MinLength(1)
  id?: string;

  @IsString()
  @MinLength(1)
  title!: string;

  @IsOptional()
  @IsString()
  starts_at?: string;

  @IsOptional()
  @IsString()
  ends_at?: string;

  @IsOptional()
  @IsInt()
  day?: number;

  @IsOptional()
  @IsString()
  where?: string;

  @IsOptional()
  @IsString()
  kind?: string;

  @IsOptional()
  @IsArray()
  @IsString({ each: true })
  agenda?: string[];
}
