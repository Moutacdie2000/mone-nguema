import { Injectable } from '@nestjs/common';
import { TypeItem } from '@prisma/client';
import { Errors } from '../common/exceptions/app.exception';
import { PrismaService } from '../prisma/prisma.service';
import { UpsertTypeDto } from './dto/upsert-type.dto';

@Injectable()
export class TypesService {
  constructor(private readonly prisma: PrismaService) {}

  /// GET /types — liste des items de référentiel (snake_case).
  async lister() {
    const items = await this.prisma.typeItem.findMany({
      orderBy: [{ categorie: 'asc' }, { ordre: 'asc' }],
    });
    return { types: items.map((t) => this.versJson(t)) };
  }

  /// POST /types — upsert d'un item de référentiel par id client (idempotent).
  async upsert(dto: UpsertTypeDto) {
    const item = await this.prisma.typeItem.upsert({
      where: { id: dto.id },
      create: {
        id: dto.id,
        categorie: dto.categorie,
        valeur: dto.valeur,
        libelle: dto.libelle,
        couleur: dto.couleur ?? null,
        ordre: dto.ordre ?? 0,
        actif: dto.actif ?? true,
      },
      update: {
        categorie: dto.categorie,
        valeur: dto.valeur,
        libelle: dto.libelle,
        couleur: dto.couleur ?? null,
        ordre: dto.ordre ?? 0,
        actif: dto.actif ?? true,
      },
    });
    return { type: this.versJson(item) };
  }

  /// DELETE /types/:id — supprime un item de référentiel.
  async supprimer(id: string) {
    const existant = await this.prisma.typeItem.findUnique({ where: { id } });
    if (!existant) throw Errors.notFound('Type introuvable');
    await this.prisma.typeItem.delete({ where: { id } });
    return { deleted: true, id };
  }

  /// Mappe le modèle Prisma vers le JSON public (snake_case).
  private versJson(t: TypeItem) {
    return {
      id: t.id,
      categorie: t.categorie,
      valeur: t.valeur,
      libelle: t.libelle,
      couleur: t.couleur,
      ordre: t.ordre,
      actif: t.actif,
    };
  }
}
