import { Injectable } from '@nestjs/common';
import { User } from '@prisma/client';
import * as bcrypt from 'bcryptjs';
import { Errors } from '../common/exceptions/app.exception';
import { PrismaService } from '../prisma/prisma.service';
import { UpsertUserDto } from './dto/upsert-user.dto';

@Injectable()
export class UsersService {
  constructor(private readonly prisma: PrismaService) {}

  /// POST /users — upsert d'un utilisateur par id client (idempotent).
  /// Si `password` est fourni, on le hashe en bcrypt (coût 10, comme le seed).
  /// Sans `password`, on conserve le hash existant ; pour une création sans mot
  /// de passe on stocke une chaîne vide (compte non connectable tant qu'aucun
  /// mot de passe n'est défini).
  async upsert(dto: UpsertUserDto) {
    const initiales = dto.initiales ?? this.deriverInitiales(dto.nom);
    const hash = dto.password ? await bcrypt.hash(dto.password, 10) : undefined;

    const utilisateur = await this.prisma.user.upsert({
      where: { id: dto.id },
      create: {
        id: dto.id,
        email: dto.email.trim().toLowerCase(),
        passwordHash: hash ?? '',
        nom: dto.nom,
        initiales,
        role: dto.role,
        poste: dto.poste ?? null,
        telephone: dto.telephone ?? null,
        salaireBase: dto.salaire_base ?? null,
        performanceMois: dto.performance_mois ?? null,
      },
      update: {
        email: dto.email.trim().toLowerCase(),
        nom: dto.nom,
        initiales,
        role: dto.role,
        poste: dto.poste ?? null,
        telephone: dto.telephone ?? null,
        salaireBase: dto.salaire_base ?? null,
        performanceMois: dto.performance_mois ?? null,
        // On ne touche au hash que si un nouveau mot de passe est fourni.
        ...(hash ? { passwordHash: hash } : {}),
      },
    });

    return { user: this.versJson(utilisateur) };
  }

  /// DELETE /users/:id — supprime un utilisateur.
  async supprimer(id: string) {
    const existant = await this.prisma.user.findUnique({ where: { id } });
    if (!existant) throw Errors.notFound('Utilisateur introuvable');
    await this.prisma.user.delete({ where: { id } });
    return { deleted: true, id };
  }

  /// Déduit des initiales (2 lettres max) à partir du nom complet.
  private deriverInitiales(nom: string): string {
    const mots = nom.trim().split(/\s+/).filter(Boolean);
    if (mots.length === 0) return '?';
    if (mots.length === 1) return mots[0].slice(0, 2).toUpperCase();
    return (mots[0][0] + mots[mots.length - 1][0]).toUpperCase();
  }

  /// Mappe le modèle Prisma (camelCase) vers le JSON public (snake_case).
  /// Le hash du mot de passe n'est jamais exposé.
  private versJson(u: User) {
    return {
      id: u.id,
      email: u.email,
      nom: u.nom,
      initiales: u.initiales,
      role: u.role,
      poste: u.poste,
      telephone: u.telephone,
      salaire_base: u.salaireBase,
      performance_mois: u.performanceMois,
      points: u.points,
      badges: u.badges,
    };
  }
}
