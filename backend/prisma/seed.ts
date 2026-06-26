// Seed Postgres — miroir de lib/data/seed.dart + comptes démo de l'app.
// Idempotent (upsert). Lancé par `prisma migrate dev` ou `npm run db:seed`.
import { PrismaClient, Role, StoreStatus } from '@prisma/client';
import * as bcrypt from 'bcryptjs';

const prisma = new PrismaClient();

async function main() {
  const hash = await bcrypt.hash('mone2026', 10);

  // ── Comptes démo (connexion de l'app) ───────────────────────
  const comptes = [
    // Compte admin de synchronisation par défaut (utilisé par l'app pour pousser
    // l'Outbox et tirer via /sync). Identifiants : admin@mone-app.cm / mone2026.
    { id: 'U-sync', email: 'admin@mone-app.cm', nom: 'Admin Synchro', initiales: 'AS', role: Role.admin },
    { id: 'U-admin', email: 'm.nguema@mone-app.cm', nom: 'M. Nguema', initiales: 'MN', role: Role.admin },
    { id: 'U-manager', email: 'e.obiang@mone-app.cm', nom: 'E. Obiang', initiales: 'EO', role: Role.manager },
    { id: 'U-employe', email: 'ondo.k@mone-app.cm', nom: 'Ondo K.', initiales: 'OK', role: Role.employee },
  ];
  for (const c of comptes) {
    await prisma.user.upsert({
      where: { email: c.email },
      update: {},
      create: { ...c, passwordHash: hash },
    });
  }

  // ── Employés (registre Personnel & Paies) ───────────────────
  const employes = [
    { id: 'A', email: 'eyene.mendome@mone-app.cm', nom: 'Eyene Mendome', initiales: 'EM', poste: 'Confiseuse Senior', role: Role.employee, salaireBase: 2500, performanceMois: 95, telephone: '+237699020812', points: 940, badges: ['confiseuse_senior', 'qualite_5'] },
    { id: 'B', email: 'bernard.obame@mone-app.cm', nom: 'Bernard Obame', initiales: 'BO', poste: 'Apprenti', role: Role.employee, salaireBase: 1800, performanceMois: 110, telephone: '+237645190278', points: 1320, badges: [] },
    { id: 'C', email: 'aline.ndong@mone-app.cm', nom: 'Aline Ndong', initiales: 'AN', poste: 'Vendeuse PdV', role: Role.employee, salaireBase: 2100, performanceMois: 124, telephone: '+237603674122', points: 1610, badges: ['top_vente'] },
    { id: 'D', email: 'joel.moundounga@mone-app.cm', nom: 'Joël Moundounga', initiales: 'JM', poste: 'Livreur', role: Role.employee, salaireBase: 1950, performanceMois: 88, telephone: '+237611287691', points: 780, badges: [] },
    { id: 'E', email: 'sylvie.ondo@mone-app.cm', nom: 'Sylvie Ondo', initiales: 'SO', poste: 'Cheffe atelier', role: Role.manager, salaireBase: 2900, performanceMois: 132, telephone: '+237677123402', points: 1840, badges: ['maitre', 'top1_x3'] },
    { id: 'F', email: 'lea.kombila@mone-app.cm', nom: 'Léa Kombila', initiales: 'LK', poste: 'Confiseuse', role: Role.employee, salaireBase: 2200, performanceMois: 101, telephone: '+237618925503', points: 1080, badges: [] },
  ];
  for (const e of employes) {
    await prisma.user.upsert({
      where: { email: e.email },
      update: {},
      create: { ...e, passwordHash: hash },
    });
  }

  // ── Fournisseur + Stock ─────────────────────────────────────
  await prisma.supplier.upsert({
    where: { id: 's-antalaha' },
    update: {},
    create: { id: 's-antalaha', name: 'Coopérative Antalaha', country: 'MG', leadTimeDays: 8, pricePerUnit: 180.0 },
  });
  const materials = [
    { id: 'm-sucre', nom: 'Sucre', icon: '◐', unite: 'kg', actif: 500, reserve: 200, prixUnitaire: 2.5 },
    { id: 'm-beurre', nom: 'Beurre', icon: '▥', unite: 'kg', actif: 200, reserve: 80, prixUnitaire: 6.2 },
    { id: 'm-vanille', nom: 'Vanille', icon: '⌇', unite: 'L', actif: 10, reserve: 3, prixUnitaire: 180.0, supplierId: 's-antalaha' },
    { id: 'm-cacao', nom: 'Cacao brut', icon: '◉', unite: 'kg', actif: 150, reserve: 60, prixUnitaire: 9.8 },
    { id: 'm-miel', nom: 'Miel forestier', icon: '◇', unite: 'L', actif: 40, reserve: 15, prixUnitaire: 22.0 },
    { id: 'm-gingem', nom: 'Gingembre', icon: '◈', unite: 'kg', actif: 22, reserve: 5, prixUnitaire: 4.1 },
  ];
  for (const m of materials) {
    await prisma.rawMaterial.upsert({ where: { id: m.id }, update: {}, create: m });
  }

  // ── Finances (6 mois) ───────────────────────────────────────
  const finances = [
    { month: '2026-01', label: 'Jan', revenu: 8500, depenses: 4200 },
    { month: '2026-02', label: 'Fév', revenu: 7800, depenses: 4500 },
    { month: '2026-03', label: 'Mar', revenu: 6500, depenses: 5200 },
    { month: '2026-04', label: 'Avr', revenu: 9200, depenses: 4100 },
    { month: '2026-05', label: 'Mai', revenu: 8900, depenses: 4300 },
    { month: '2026-06', label: 'Juin', revenu: 10500, depenses: 4000 },
  ];
  for (const f of finances) {
    await prisma.financePeriod.upsert({ where: { month: f.month }, update: {}, create: f });
  }

  // ── Boutiques ───────────────────────────────────────────────
  const stores = [
    { id: 's-1', nom: 'Boutique Centre', ville: 'Yaoundé', region: 'Centre · Capitale', caMois: 4820, statut: StoreStatus.open, stockRatio: 92, mapX: 50, mapY: 128 },
    { id: 's-2', nom: 'Marché Akwa', ville: 'Douala', region: 'Littoral', caMois: 5210, statut: StoreStatus.open, stockRatio: 84, mapX: 26, mapY: 130 },
    { id: 's-3', nom: 'Comptoir Bonanjo', ville: 'Douala', region: 'Littoral', caMois: 3890, statut: StoreStatus.open, stockRatio: 71, mapX: 22, mapY: 134 },
    { id: 's-4', nom: 'Salon Bafoussam', ville: 'Bafoussam', region: 'Ouest', caMois: 1450, statut: StoreStatus.low, stockRatio: 22, mapX: 30, mapY: 102 },
    { id: 's-5', nom: 'Pop-up Commercial Av.', ville: 'Bamenda', region: 'Nord-Ouest', caMois: 2640, statut: StoreStatus.open, stockRatio: 68, mapX: 24, mapY: 90 },
    { id: 's-6', nom: 'Marché Central', ville: 'Garoua', region: 'Nord', caMois: 1980, statut: StoreStatus.low, stockRatio: 28, mapX: 56, mapY: 38 },
    { id: 's-7', nom: 'Kiosque Plage', ville: 'Kribi', region: 'Sud · Côtier', caMois: 820, statut: StoreStatus.closed, stockRatio: 0, mapX: 34, mapY: 140 },
  ];
  for (const s of stores) {
    await prisma.store.upsert({ where: { id: s.id }, update: {}, create: s });
  }

  // ── Canaux de chat + quelques messages ──────────────────────
  const channels = [
    { id: 'c-atelier', name: 'Atelier · Production', kind: 'group', membersCount: 6 },
    { id: 'c-vente', name: 'Équipe Vente', kind: 'group', membersCount: 5 },
    { id: 'c-direction', name: 'Direction', kind: 'group', membersCount: 3 },
    { id: 'c-logistique', name: 'Logistique', kind: 'group', membersCount: 4 },
    { id: 'dm-sylvie', name: 'Sylvie Ondo (Cheffe)', kind: 'dm', membersCount: 2 },
    { id: 'dm-bernard', name: 'Bernard Obame', kind: 'dm', membersCount: 2 },
  ];
  for (const c of channels) {
    await prisma.channel.upsert({ where: { id: c.id }, update: {}, create: c });
  }
  const nbMessages = await prisma.chatMessage.count({ where: { channelId: 'c-atelier' } });
  if (nbMessages === 0) {
    await prisma.chatMessage.createMany({
      data: [
        { channelId: 'c-atelier', fromUserId: 'F', authorName: 'Léa', text: 'Lot vanille prêt à 16h ✦' },
        { channelId: 'c-atelier', fromUserId: 'A', authorName: 'Eyene', text: 'Parfait, je prépare les boîtes cadeau.' },
      ],
    });
  }

  // ── Événements ──────────────────────────────────────────────
  const events = [
    { id: 'E-001', day: 26, startsAt: new Date('2026-05-26T14:30:00Z'), endsAt: new Date('2026-05-26T16:00:00Z'), title: 'Réunion mensuelle équipe', location: 'Atelier', kind: 'meeting', agenda: ['Bilan production Mai', 'Performances & primes'] },
    { id: 'E-002', day: 26, startsAt: new Date('2026-05-26T16:00:00Z'), title: 'Livraison Beurre — Lot #B-422', location: 'Quai B', kind: 'delivery', agenda: [] },
    { id: 'E-003', day: 28, startsAt: new Date('2026-05-28T10:00:00Z'), title: 'Démonstration boutique Akwa', location: 'PdV Douala', kind: 'demo', agenda: [] },
    { id: 'E-004', day: 30, startsAt: new Date('2026-05-30T18:00:00Z'), title: 'Fermeture comptable Mai', location: 'Direction', kind: 'closing', agenda: [] },
  ];
  for (const ev of events) {
    await prisma.calendarEvent.upsert({ where: { id: ev.id }, update: {}, create: ev });
  }
  const nbRecip = await prisma.eventRecipient.count({ where: { eventId: 'E-001' } });
  if (nbRecip === 0) {
    await prisma.eventRecipient.createMany({
      data: [
        { eventId: 'E-001', employeeId: 'A', delivery: 'delivered' },
        { eventId: 'E-001', employeeId: 'E', delivery: 'read', readAt: new Date('2026-05-26T14:31:00Z') },
      ],
    });
  }

  // ── Production ──────────────────────────────────────────────
  const batches = [
    { id: 'V-118', label: 'Lot Vanille — boîte cadeau prestige', status: 'in_progress', target: 120, produced: 94, eta: new Date('2026-05-26T15:40:00Z') },
    { id: 'C-204', label: 'Lot Caramel — sachets 250g', status: 'planned', target: 200, produced: 0 },
  ];
  for (const b of batches) {
    await prisma.productionBatch.upsert({ where: { id: b.id }, update: {}, create: b });
  }

  // ── Notifications ───────────────────────────────────────────
  const nbNotif = await prisma.notification.count();
  if (nbNotif === 0) {
    await prisma.notification.createMany({
      data: [
        { kind: 'stock_alert', title: 'Vanille — stock sous le seuil critique', subtitle: 'ratio 23.1%', tag: 'STOCK' },
        { kind: 'delivery', title: 'Livraison Centre-Ville reçue', subtitle: '320 boîtes', tag: 'LIVRAISON', read: true },
      ],
    });
  }

  // eslint-disable-next-line no-console
  console.log('Seed terminé : comptes démo + employés + stock + finances + boutiques + chat + événements.');
}

main()
  .then(() => prisma.$disconnect())
  .catch(async (e) => {
    // eslint-disable-next-line no-console
    console.error(e);
    await prisma.$disconnect();
    process.exit(1);
  });
