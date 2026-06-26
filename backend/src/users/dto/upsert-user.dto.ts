import { Role } from '@prisma/client';
import {
  IsEmail,
  IsEnum,
  IsNumber,
  IsOptional,
  IsString,
  MinLength,
} from 'class-validator';

/// Corps de POST /users — upsert d'un utilisateur par id client (idempotent).
/// Les champs snake_case sont mappés vers le modèle Prisma (camelCase) dans le service.
export class UpsertUserDto {
  /// Id client (« U-… » ou identifiant local) — clé d'idempotence de l'upsert.
  @IsString()
  @MinLength(1)
  id!: string;

  @IsEmail()
  email!: string;

  @IsString()
  @MinLength(1)
  nom!: string;

  /// Initiales (déduites du nom si absentes).
  @IsOptional()
  @IsString()
  initiales?: string;

  @IsEnum(Role)
  role!: Role;

  @IsOptional()
  @IsString()
  poste?: string;

  @IsOptional()
  @IsString()
  telephone?: string;

  @IsOptional()
  @IsNumber()
  salaire_base?: number;

  @IsOptional()
  @IsNumber()
  performance_mois?: number;

  /// Mot de passe en clair : si fourni, hashé en bcrypt (comme le seed).
  @IsOptional()
  @IsString()
  @MinLength(1)
  password?: string;
}
