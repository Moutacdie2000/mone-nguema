/// Modèles métier MONE Nguema.
/// Dérivés du cahier des charges + DTO de l'API REST.

enum UserRole { admin, manager, employee }

enum StockStatus { ok, low, out }

enum StoreStatus { open, low, closed }

class RawMaterial {
  final String id;
  final String nom;
  final String icon; // décoratif
  final String unite; // 'kg' | 'L'
  final double actif;
  final double reserve;
  final double prixUnitaire; // FCFA
  final double seuilCritique; // ratio %

  const RawMaterial({
    required this.id,
    required this.nom,
    required this.icon,
    required this.unite,
    required this.actif,
    required this.reserve,
    required this.prixUnitaire,
    this.seuilCritique = 25,
  });

  double get total => actif + reserve;
  double get ratio => total == 0 ? 0 : (reserve / total) * 100;
  double get valeur => total * prixUnitaire;
  StockStatus get status =>
      total == 0 ? StockStatus.out : (ratio < seuilCritique ? StockStatus.low : StockStatus.ok);
}

class Employee {
  final String id;
  final String nom;
  final String poste;
  final UserRole role;
  final double salaireBase; // FCFA
  final double performanceMois; // %
  final String telephone; // E.164, ex: '+237699020812'
  final int points; // gamification
  final List<String> badges;
  final String initiales;

  const Employee({
    required this.id,
    required this.nom,
    required this.poste,
    required this.role,
    required this.salaireBase,
    required this.performanceMois,
    required this.telephone,
    this.points = 0,
    this.badges = const [],
    String? initiales,
  }) : initiales = initiales ?? '';
}

class FinancePeriod {
  final String moisLabel;
  final double revenuBrut;
  final double depenses;

  const FinancePeriod({
    required this.moisLabel,
    required this.revenuBrut,
    required this.depenses,
  });

  double get solde => revenuBrut - depenses;
}

class Store {
  final String id;
  final String nom;
  final String ville;
  final String region;
  final double caMois; // FCFA
  final StoreStatus statut;
  final int stockRatio; // %
  // Coordonnées normalisées 0..100 sur la carte du Cameroun (viewBox 100x150).
  final double mapX;
  final double mapY;

  const Store({
    required this.id,
    required this.nom,
    required this.ville,
    required this.region,
    required this.caMois,
    required this.statut,
    required this.stockRatio,
    required this.mapX,
    required this.mapY,
  });
}

class Channel {
  final String id;
  final String name;
  final String last;
  final String time;
  final int unread;
  final String iconGlyph;
  final bool dm;
  final String? avatarInitiales;

  const Channel({
    required this.id,
    required this.name,
    required this.last,
    required this.time,
    this.unread = 0,
    this.iconGlyph = '◉',
    this.dm = false,
    this.avatarInitiales,
  });
}

class CalendarEvent {
  final String id;
  final int day;
  final String titre;
  final String quand;
  final String via;
  final String couleur; // 'gold' | 'blue' | 'red'
  // Lignes de l'ordre du jour (« agenda ») ; vide si aucun point n'est défini.
  final List<String> agenda;

  const CalendarEvent({
    required this.id,
    required this.day,
    required this.titre,
    required this.quand,
    required this.via,
    required this.couleur,
    this.agenda = const [],
  });
}

/// Moyen de paiement encaissé en caisse (Jalon 8).
enum MoyenPaiement { especes, carte, mobileMoney, credit }

/// Ligne d'un panier de caisse (POS).
class LignePanier {
  final String produitId;
  final String nom;
  final int quantite;
  final double prixUnitaire;

  const LignePanier({
    required this.produitId,
    required this.nom,
    required this.quantite,
    required this.prixUnitaire,
  });

  double get sousTotal => quantite * prixUnitaire;
}

/// Panier de caisse — lignes + remise éventuelle.
class Panier {
  final List<LignePanier> lignes;
  final double remise;

  const Panier({required this.lignes, this.remise = 0});

  double get sousTotal => lignes.fold(0, (s, l) => s + l.sousTotal);
  double get total => sousTotal - remise;
}

/// Message de chat temps réel (Jalon 7).
class ChatMessage {
  final String id;
  final String canalId;
  final String auteur; // identifiant ou nom de l'expéditeur
  final String texte;
  final DateTime envoyeLe;
  final bool deMoi; // true si envoyé par l'utilisateur courant
  final bool lu;

  const ChatMessage({
    required this.id,
    required this.canalId,
    required this.auteur,
    required this.texte,
    required this.envoyeLe,
    this.deMoi = false,
    this.lu = false,
  });
}
