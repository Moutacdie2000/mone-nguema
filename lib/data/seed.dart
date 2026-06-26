import '../models.dart';

/// Données de démonstration MONE Nguema.
class Seed {
  static const stock = <RawMaterial>[
    RawMaterial(id: 'm-sucre',   nom: 'Sucre',          icon: '◐', unite: 'kg', actif: 500, reserve: 200, prixUnitaire: 2.50),
    RawMaterial(id: 'm-beurre',  nom: 'Beurre',         icon: '▥', unite: 'kg', actif: 200, reserve: 80,  prixUnitaire: 6.20),
    RawMaterial(id: 'm-vanille', nom: 'Vanille',        icon: '⌇', unite: 'L',  actif: 10,  reserve: 3,   prixUnitaire: 180.0),
    RawMaterial(id: 'm-cacao',   nom: 'Cacao brut',     icon: '◉', unite: 'kg', actif: 150, reserve: 60,  prixUnitaire: 9.80),
    RawMaterial(id: 'm-miel',    nom: 'Miel forestier', icon: '◇', unite: 'L',  actif: 40,  reserve: 15,  prixUnitaire: 22.0),
    RawMaterial(id: 'm-gingem',  nom: 'Gingembre',      icon: '◈', unite: 'kg', actif: 22,  reserve: 5,   prixUnitaire: 4.10),
  ];

  static const employees = <Employee>[
    Employee(id: 'A', initiales: 'EM', nom: 'Eyene Mendome',
      poste: 'Confiseuse Senior', role: UserRole.employee,
      salaireBase: 2500, performanceMois: 95,  telephone: '+237699020812', points: 940),
    Employee(id: 'B', initiales: 'BO', nom: 'Bernard Obame',
      poste: 'Apprenti', role: UserRole.employee,
      salaireBase: 1800, performanceMois: 110, telephone: '+237645190278', points: 1320),
    Employee(id: 'C', initiales: 'AN', nom: 'Aline Ndong',
      poste: 'Vendeuse PdV', role: UserRole.employee,
      salaireBase: 2100, performanceMois: 124, telephone: '+237603674122', points: 1610),
    Employee(id: 'D', initiales: 'JM', nom: 'Joël Moundounga',
      poste: 'Livreur', role: UserRole.employee,
      salaireBase: 1950, performanceMois: 88,  telephone: '+237611287691', points: 780),
    Employee(id: 'E', initiales: 'SO', nom: 'Sylvie Ondo',
      poste: 'Cheffe atelier', role: UserRole.manager,
      salaireBase: 2900, performanceMois: 132, telephone: '+237677123402', points: 1840),
    Employee(id: 'F', initiales: 'LK', nom: 'Léa Kombila',
      poste: 'Confiseuse', role: UserRole.employee,
      salaireBase: 2200, performanceMois: 101, telephone: '+237618925503', points: 1080),
  ];

  static const finances = <FinancePeriod>[
    FinancePeriod(moisLabel: 'Jan',  revenuBrut: 8500,  depenses: 4200),
    FinancePeriod(moisLabel: 'Fév',  revenuBrut: 7800,  depenses: 4500),
    FinancePeriod(moisLabel: 'Mar',  revenuBrut: 6500,  depenses: 5200),
    FinancePeriod(moisLabel: 'Avr',  revenuBrut: 9200,  depenses: 4100),
    FinancePeriod(moisLabel: 'Mai',  revenuBrut: 8900,  depenses: 4300),
    FinancePeriod(moisLabel: 'Juin', revenuBrut: 10500, depenses: 4000),
  ];

  // Coordonnées sur viewBox 100×150 utilisé par CameroonMap.
  static const stores = <Store>[
    Store(id: 's-1', nom: 'Boutique Centre',       ville: 'Yaoundé',   region: 'Centre · Capitale',
      caMois: 4820, statut: StoreStatus.open,   stockRatio: 92, mapX: 50, mapY: 128),
    Store(id: 's-2', nom: 'Marché Akwa',           ville: 'Douala',    region: 'Littoral',
      caMois: 5210, statut: StoreStatus.open,   stockRatio: 84, mapX: 26, mapY: 130),
    Store(id: 's-3', nom: 'Comptoir Bonanjo',      ville: 'Douala',    region: 'Littoral',
      caMois: 3890, statut: StoreStatus.open,   stockRatio: 71, mapX: 22, mapY: 134),
    Store(id: 's-4', nom: 'Salon Bafoussam',       ville: 'Bafoussam', region: 'Ouest',
      caMois: 1450, statut: StoreStatus.low,    stockRatio: 22, mapX: 30, mapY: 102),
    Store(id: 's-5', nom: 'Pop-up Commercial Av.', ville: 'Bamenda',   region: 'Nord-Ouest',
      caMois: 2640, statut: StoreStatus.open,   stockRatio: 68, mapX: 24, mapY: 90),
    Store(id: 's-6', nom: 'Marché Central',        ville: 'Garoua',    region: 'Nord',
      caMois: 1980, statut: StoreStatus.low,    stockRatio: 28, mapX: 56, mapY: 38),
    Store(id: 's-7', nom: 'Kiosque Plage',         ville: 'Kribi',     region: 'Sud · Côtier',
      caMois: 820,  statut: StoreStatus.closed, stockRatio: 0,  mapX: 34, mapY: 140),
  ];

  static const channels = <Channel>[
    Channel(id: 'c-atelier', name: 'Atelier · Production',  last: 'Léa : Lot vanille prêt à 16h ✦', time: '14:32', unread: 3, iconGlyph: '◉'),
    Channel(id: 'c-vente', name: 'Équipe Vente',          last: 'Aline : 14 boîtes vendues à Akwa', time: '13:58', iconGlyph: '◐'),
    Channel(id: 'c-direction', name: 'Direction',             last: 'M. Nguema : Audit confirmé pour le 18', time: '11:20', unread: 1, iconGlyph: '◈'),
    Channel(id: 'c-logistique', name: 'Logistique',            last: 'Joël : Camion en route — Bafoussam', time: '10:45', iconGlyph: '◇'),
    Channel(id: 'dm-so', name: 'Sylvie Ondo (Cheffe)',  last: 'Vous : Merci pour le rapport', time: 'Hier', dm: true, avatarInitiales: 'SO'),
    Channel(id: 'dm-bo', name: 'Bernard Obame',         last: 'Bernard : Je peux passer ce soir ?', time: 'Hier', unread: 2, dm: true, avatarInitiales: 'BO'),
  ];

  static const upcomingEvents = <CalendarEvent>[
    CalendarEvent(id: 'E-1', day: 26, titre: 'Réunion mensuelle équipe',
      quand: '14:30 · Atelier', via: 'WhatsApp · 14 dest.', couleur: 'gold'),
    CalendarEvent(id: 'E-2', day: 26, titre: 'Livraison Beurre — Lot #B-422',
      quand: '16:00 · Quai B', via: 'Push automatique', couleur: 'blue'),
    CalendarEvent(id: 'E-3', day: 28, titre: 'Démonstration boutique Akwa',
      quand: '10:00 · PdV Douala', via: 'WhatsApp · 3 dest.', couleur: 'gold'),
    CalendarEvent(id: 'E-4', day: 30, titre: 'Fermeture comptable Mai',
      quand: '18:00 · Direction', via: 'Email', couleur: 'gold'),
  ];
}
