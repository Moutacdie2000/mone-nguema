import { IsOptional, IsString, MaxLength, MinLength } from 'class-validator';

/// Corps de POST /employees/:id/award — attribution d'un badge à un employé.
/// `badge_id` est l'identifiant du badge ; `note` est un commentaire facultatif.
export class AwardDto {
  @IsString({ message: 'badge_id doit être une chaîne' })
  @MinLength(1, { message: 'badge_id est requis' })
  @MaxLength(80, { message: 'badge_id est trop long' })
  badge_id!: string;

  @IsOptional()
  @IsString({ message: 'note doit être une chaîne' })
  @MaxLength(280, { message: 'note est trop longue' })
  note?: string;
}
