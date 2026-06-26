import { INestApplication, ValidationPipe } from '@nestjs/common';
import { Test, TestingModule } from '@nestjs/testing';
import request from 'supertest';
import { App } from 'supertest/types';
import { AppModule } from './../src/app.module';
import { AllExceptionsFilter } from './../src/common/filters/all-exceptions.filter';
import { PrismaService } from './../src/prisma/prisma.service';

/// Tests e2e des mutations de synchro (upsert idempotent + pull /sync).
/// Pré-requis : Postgres lancé (:5433) + seed exécuté (admin@mone-app.cm / mone2026).
describe('Synchro local-first (e2e)', () => {
  let app: INestApplication<App>;
  let prisma: PrismaService;
  let token: string;

  // Identifiants d'objets de test (préfixe « test- » pour le nettoyage).
  const idStore = 'test-store-sync';
  const idUser = 'test-user-sync';

  beforeAll(async () => {
    const moduleFixture: TestingModule = await Test.createTestingModule({
      imports: [AppModule],
    }).compile();

    // Reproduit le bootstrap de production (cf. src/main.ts).
    app = moduleFixture.createNestApplication();
    app.setGlobalPrefix('v1');
    app.useGlobalPipes(new ValidationPipe({ whitelist: true, transform: true }));
    app.useGlobalFilters(new AllExceptionsFilter());
    await app.init();

    prisma = app.get(PrismaService);

    // Connexion avec le compte admin de synchro semé par défaut.
    const reponse = await request(app.getHttpServer())
      .post('/v1/auth/login')
      .send({ email: 'admin@mone-app.cm', password: 'mone2026' })
      .expect(201);
    token = reponse.body.token as string;
  });

  afterAll(async () => {
    // Nettoyage des objets de test.
    await prisma.store.deleteMany({ where: { id: idStore } });
    await prisma.user.deleteMany({ where: { id: idUser } });
    await app.close();
  });

  it('POST /v1/stores est idempotent (même id → pas de doublon)', async () => {
    const corps = { id: idStore, nom: 'Boutique Test', ville: 'Yaoundé', region: 'Centre' };

    // 1ʳᵉ pousse : crée la boutique.
    const r1 = await request(app.getHttpServer())
      .post('/v1/stores')
      .set('Authorization', `Bearer ${token}`)
      .send(corps)
      .expect(201);
    expect(r1.body.store.id).toBe(idStore);

    // 2ᵉ pousse (rejeu) : met à jour sans dupliquer.
    await request(app.getHttpServer())
      .post('/v1/stores')
      .set('Authorization', `Bearer ${token}`)
      .send({ ...corps, nom: 'Boutique Test 2' })
      .expect(201);

    // Une seule ligne en base pour cet id.
    const lignes = await prisma.store.findMany({ where: { id: idStore } });
    expect(lignes).toHaveLength(1);
    expect(lignes[0].nom).toBe('Boutique Test 2');
  });

  it('POST /v1/users est idempotent (upsert + bcrypt) puis connexion possible', async () => {
    const corps = {
      id: idUser,
      email: 'test.sync@mone-app.cm',
      nom: 'Test Sync',
      role: 'admin',
      password: 'secret123',
    };

    // 1ʳᵉ pousse : crée l'utilisateur (mot de passe hashé).
    await request(app.getHttpServer())
      .post('/v1/users')
      .set('Authorization', `Bearer ${token}`)
      .send(corps)
      .expect(201);

    // 2ᵉ pousse (rejeu sans mot de passe) : met à jour, conserve le hash.
    await request(app.getHttpServer())
      .post('/v1/users')
      .set('Authorization', `Bearer ${token}`)
      .send({ id: idUser, email: corps.email, nom: 'Test Sync MAJ', role: 'manager' })
      .expect(201);

    const lignes = await prisma.user.findMany({ where: { id: idUser } });
    expect(lignes).toHaveLength(1);
    expect(lignes[0].nom).toBe('Test Sync MAJ');
    expect(lignes[0].role).toBe('manager');

    // Le mot de passe initial reste valide (hash non écrasé au 2ᵉ upsert).
    await request(app.getHttpServer())
      .post('/v1/auth/login')
      .send({ email: corps.email, password: 'secret123' })
      .expect(201);
  });

  it('GET /v1/sync renvoie les collections attendues', async () => {
    const r = await request(app.getHttpServer())
      .get('/v1/sync')
      .set('Authorization', `Bearer ${token}`)
      .expect(200);

    // Toutes les clés de collection du contrat sont présentes.
    for (const cle of ['stores', 'users', 'stock', 'types', 'events', 'finances', 'production']) {
      expect(Array.isArray(r.body[cle])).toBe(true);
    }
    // La boutique de test (créée plus haut) figure dans le pull complet.
    const ids = (r.body.stores as Array<{ id: string }>).map((s) => s.id);
    expect(ids).toContain(idStore);
  });

  it('GET /v1/sync?since=<futur> ne renvoie aucune ligne', async () => {
    const futur = new Date(Date.now() + 60_000).toISOString();
    const r = await request(app.getHttpServer())
      .get(`/v1/sync?since=${encodeURIComponent(futur)}`)
      .set('Authorization', `Bearer ${token}`)
      .expect(200);
    expect(r.body.stores).toHaveLength(0);
    expect(r.body.users).toHaveLength(0);
  });
});
