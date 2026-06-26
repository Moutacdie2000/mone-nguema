part of '../local_db.dart';

/// Accès en lecture/agrégation aux ventes encaissées (POS).
@DriftAccessor(tables: [Ventes])
class DaoVentes extends DatabaseAccessor<BaseLocale> with _$DaoVentesMixin {
  DaoVentes(super.db);

  /// Somme des ventes par caissier : `caissierId` → total encaissé.
  /// Les ventes sans caissier sont regroupées sous la clé `'(inconnu)'`.
  Future<Map<String, double>> totalParCaissier() async {
    final somme = ventes.total.sum();
    final requete = selectOnly(ventes)
      ..addColumns([ventes.caissierId, somme])
      ..groupBy([ventes.caissierId]);
    final lignes = await requete.get();
    return {
      for (final ligne in lignes)
        (ligne.read(ventes.caissierId) ?? '(inconnu)'): ligne.read(somme) ?? 0,
    };
  }

  /// Total encaissé aujourd'hui (depuis minuit local).
  Future<double> totalDuJour() async {
    final somme = ventes.total.sum();
    final requete = selectOnly(ventes)
      ..addColumns([somme])
      ..where(ventes.creeLe.isBiggerOrEqualValue(_debutDuJour()));
    final ligne = await requete.getSingle();
    return ligne.read(somme) ?? 0;
  }

  /// Nombre de ventes encaissées aujourd'hui (depuis minuit local).
  Future<int> nombreDuJour() async {
    final compte = ventes.id.count();
    final requete = selectOnly(ventes)
      ..addColumns([compte])
      ..where(ventes.creeLe.isBiggerOrEqualValue(_debutDuJour()));
    final ligne = await requete.getSingle();
    return ligne.read(compte) ?? 0;
  }

  /// Chiffre d'affaires réel d'un mois, ventilé par boutique :
  /// `boutiqueId` → somme des `total` encaissés sur le mois 'AAAA-MM'.
  /// Seules les boutiques ayant encaissé au moins une vente apparaissent.
  Future<Map<String, double>> totalParBoutiqueDuMois(String mois) async {
    final debut = _debutDuMois(mois);
    final fin = _moisSuivant(debut);
    final somme = ventes.total.sum();
    final requete = selectOnly(ventes)
      ..addColumns([ventes.boutiqueId, somme])
      ..where(ventes.creeLe.isBiggerOrEqualValue(debut) &
          ventes.creeLe.isSmallerThanValue(fin))
      ..groupBy([ventes.boutiqueId]);
    final lignes = await requete.get();
    return {
      for (final ligne in lignes)
        ligne.read(ventes.boutiqueId)!: ligne.read(somme) ?? 0,
    };
  }

  /// Chiffre d'affaires journalier d'une boutique sur les 7 derniers jours
  /// (de J-6 à aujourd'hui, ordre chronologique). Un jour sans vente vaut 0.
  Future<List<double>> ventes7jParBoutique(String boutiqueId) async {
    final aujourdhui = _debutDuJour();
    final totaux = <double>[];
    for (var i = 6; i >= 0; i--) {
      final debut = aujourdhui.subtract(Duration(days: i));
      final fin = debut.add(const Duration(days: 1));
      final somme = ventes.total.sum();
      final requete = selectOnly(ventes)
        ..addColumns([somme])
        ..where(ventes.boutiqueId.equals(boutiqueId) &
            ventes.creeLe.isBiggerOrEqualValue(debut) &
            ventes.creeLe.isSmallerThanValue(fin));
      final ligne = await requete.getSingle();
      totaux.add(ligne.read(somme) ?? 0);
    }
    return totaux;
  }

  /// Revenu réel d'un mois donné : somme des `total` de toutes les ventes
  /// encaissées sur le mois 'AAAA-MM' (toutes boutiques confondues).
  Future<double> revenuDuMois(String mois) async {
    final debut = _debutDuMois(mois);
    final fin = _moisSuivant(debut);
    final somme = ventes.total.sum();
    final requete = selectOnly(ventes)
      ..addColumns([somme])
      ..where(ventes.creeLe.isBiggerOrEqualValue(debut) &
          ventes.creeLe.isSmallerThanValue(fin));
    final ligne = await requete.getSingle();
    return ligne.read(somme) ?? 0;
  }

  /// Revenu réel des [n] derniers mois (mois courant inclus), du plus ancien
  /// au plus récent. Un mois sans vente vaut 0.
  Future<List<double>> revenuParMois(int n) async {
    final maintenant = DateTime.now();
    final revenus = <double>[];
    for (var i = n - 1; i >= 0; i--) {
      final debut = DateTime(maintenant.year, maintenant.month - i, 1);
      final fin = _moisSuivant(debut);
      final somme = ventes.total.sum();
      final requete = selectOnly(ventes)
        ..addColumns([somme])
        ..where(ventes.creeLe.isBiggerOrEqualValue(debut) &
            ventes.creeLe.isSmallerThanValue(fin));
      final ligne = await requete.getSingle();
      revenus.add(ligne.read(somme) ?? 0);
    }
    return revenus;
  }

  /// Détail des ventes d'un caissier : nombre de ventes, somme totale encaissée,
  /// somme du jour, somme des 7 derniers jours et somme du mois courant.
  /// (Signature consommée par l'écran « performances » — à conserver.)
  Future<({int nombre, double total, double aujourdhui, double semaine, double mois})>
      detailCaissier(String caissierId) async {
    final filtreCaissier = ventes.caissierId.equals(caissierId);

    // Nombre de ventes + somme totale (toutes périodes) pour ce caissier.
    final compte = ventes.id.count();
    final sommeTotale = ventes.total.sum();
    final requeteGlobale = selectOnly(ventes)
      ..addColumns([compte, sommeTotale])
      ..where(filtreCaissier);
    final ligneGlobale = await requeteGlobale.getSingle();
    final nombre = ligneGlobale.read(compte) ?? 0;
    final total = ligneGlobale.read(sommeTotale) ?? 0;

    // Bornes temporelles : jour courant, 7 derniers jours, mois courant.
    final maintenant = DateTime.now();
    final debutJour = DateTime(maintenant.year, maintenant.month, maintenant.day);
    final debutSemaine = debutJour.subtract(const Duration(days: 6));
    final debutMois = DateTime(maintenant.year, maintenant.month, 1);

    final aujourdhui =
        await _sommeCaissierDepuis(caissierId, debutJour);
    final semaine = await _sommeCaissierDepuis(caissierId, debutSemaine);
    final mois = await _sommeCaissierDepuis(caissierId, debutMois);

    return (
      nombre: nombre,
      total: total,
      aujourdhui: aujourdhui,
      semaine: semaine,
      mois: mois,
    );
  }

  /// Somme des `total` encaissés par un caissier depuis [depuis] (inclus).
  Future<double> _sommeCaissierDepuis(String caissierId, DateTime depuis) async {
    final somme = ventes.total.sum();
    final requete = selectOnly(ventes)
      ..addColumns([somme])
      ..where(ventes.caissierId.equals(caissierId) &
          ventes.creeLe.isBiggerOrEqualValue(depuis));
    final ligne = await requete.getSingle();
    return ligne.read(somme) ?? 0;
  }

  /// Minuit du jour courant (heure locale).
  DateTime _debutDuJour() {
    final maintenant = DateTime.now();
    return DateTime(maintenant.year, maintenant.month, maintenant.day);
  }

  /// Premier instant d'un mois 'AAAA-MM' (heure locale). Mois invalide → mois
  /// courant (sécurité ; le format est validé en amont par les écrans).
  DateTime _debutDuMois(String mois) {
    final parties = mois.split('-');
    final annee = parties.isNotEmpty ? int.tryParse(parties[0]) : null;
    final numeroMois = parties.length > 1 ? int.tryParse(parties[1]) : null;
    final maintenant = DateTime.now();
    return DateTime(annee ?? maintenant.year, numeroMois ?? maintenant.month, 1);
  }

  /// Premier instant du mois suivant [debut] (gère le passage d'année).
  DateTime _moisSuivant(DateTime debut) => DateTime(debut.year, debut.month + 1, 1);
}
