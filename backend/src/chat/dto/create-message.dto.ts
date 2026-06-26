import { IsISO8601, IsOptional, IsString, MinLength } from 'class-validator';

/// Corps de POST /chat/channels/:id/messages — pousse un message (idempotent par id).
export class CreateMessageDto {
  /// Id client du message — clé d'idempotence de l'upsert. Généré si absent.
  @IsOptional()
  @IsString()
  @MinLength(1)
  id?: string;

  @IsString()
  @MinLength(1)
  text!: string;

  /// Nom de l'auteur affiché. Défaut : « Utilisateur ».
  @IsOptional()
  @IsString()
  author?: string;

  /// Horodatage du message (ISO 8601). Défaut : maintenant.
  @IsOptional()
  @IsISO8601()
  at?: string;
}
