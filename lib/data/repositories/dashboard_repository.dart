import '../api_client.dart';
import '../local_db.dart';

/// Accès aux données agrégées du tableau de bord (module Dashboard).
///
/// - En [ApiClient.localMode] (défaut) : agrège en direct les vraies données de
///   la base Drift (boutiques, équipe, stock, finances, production, activité).
/// - En mode `API_MOCK=true` : renvoie un résumé construit en dur.
/// - En mode réel : appelle `GET /dashboard/summary` et désérialise la réponse
///   snake_case renvoyée par `DashboardService.resume()`.
class DashboardRepository {
  final ApiClient _api;
  DashboardRepository({ApiClient? api}) : _api = api ?? apiClient;

  /// Nombre d'éléments d'activité affichés sur le tableau de bord.
  static const int _maxActivite = 4;

  /// Résumé des indicateurs clés de la maison (finances, production, stock,
  /// équipe, boutiques, revenus mensuels et fil d'activité récent).
  Future<DashboardSummary> resume() async {
    if (ApiClient.localMode) {
      return _resumeLocal();
    }
    if (ApiClient.mockMode) {
      await Future.delayed(const Duration(milliseconds: 200));
      return const DashboardSummary(
        soldeMois: 6200,
        revenuMois: 10500,
        depenseMois: 4300,
        derniereLabel: 'Mai 2026',
        indicateur: 'green',
        productionJour: 1240,
        objectifJour: 1600,
        stockCritiqueCount: 2,
        stockCritiqueLabel: 'Vanille · ratio 23.1%',
        equipeActive: 4,
        equipeTotal: 6,
        boutiquesCount: 7,
        revenuMensuel: [8500, 7800, 6500, 9200, 8900, 10500],
        activite: [
          ElementActivite(
            kind: 'delivery',
            titre: 'Réapprovisionnement reçu',
            sousTitre: 'il y a 2 h · Réception Antalaha',
            le: '2026-05-26T10:00:00Z',
          ),
          ElementActivite(
            kind: 'stock_alert',
            titre: 'Stock critique — Vanille',
            sousTitre: 'Ratio de réserve sous le seuil',
            le: '2026-05-26T08:30:00Z',
          ),
          ElementActivite(
            kind: 'whatsapp',
            titre: 'Réunion mensuelle confirmée',
            sousTitre: 'il y a 5 h · 14 destinataires',
            le: '2026-05-26T07:00:00Z',
          ),
        ],
      );
    }
    final json = await _api.get('/dashboard/summary');
    return DashboardSummary.depuisJson(json);
  }

  /// Agrège le résumé à partir de la base Drift locale (mode local-first).
  ///
  /// Toutes les valeurs retombent à 0 / liste vide lorsque la base est vide :
  /// c'est le comportement attendu sur une installation neuve.
  Future<DashboardSummary> _resumeLocal() async {
    final boutiques = await baseLocale.daoBoutiques.lister();
    final utilisateurs = await baseLocale.daoUtilisateurs.lister();
    final matieres = await baseLocale.daoMatieres.lister();
    final finances = await baseLocale.daoFinance.lister();
    final lots = await baseLocale.daoProduction.lister();

    // ── Équipe : total et nombre d'actifs ────────────────────────────────────
    final equipeTotal = utilisateurs.length;
    final equipeActive = utilisateurs.where((u) => u.actif).length;

    // ── Stock critique : matières dont le ratio de réserve passe sous le seuil.
    // Ratio = réserve / (actif + réserve) × 100 (cf. `models.dart`).
    final critiques = matieres.where(_estCritique).toList();
    String? stockCritiqueLabel;
    if (critiques.isNotEmpty) {
      final m = critiques.first;
      stockCritiqueLabel = '${m.nom} · ratio ${_ratioReserve(m).toStringAsFixed(1)}%';
    }

    // ── Finances : dernière période connue + série des soldes mensuels ────────
    // `daoFinance.lister()` trie par mois croissant : la dernière entrée est la
    // période la plus récente.
    final revenuMensuel = finances.map((f) => f.revenuBrut - f.depenses).toList();
    final derniere = finances.isEmpty ? null : finances.last;
    final revenuMois = derniere?.revenuBrut ?? 0;
    final depenseMois = derniere?.depenses ?? 0;
    final soldeMois = revenuMois - depenseMois;
    // Libellé de la période affichée (ex. « Mai 2026 ») : tel que saisi en
    // finances ; vide tant qu'aucune écriture n'existe.
    final derniereLabel = derniere?.moisLabel ?? '';

    // ── Production du jour : cumul produit / objectif sur l'ensemble des lots ──
    final productionJour = lots.fold<int>(0, (somme, l) => somme + l.produit).toDouble();
    final objectifTotal = lots.fold<int>(0, (somme, l) => somme + l.cible);
    // Objectif par défaut si aucun lot n'a de cible renseignée (évite 0/0).
    final objectifJour = objectifTotal > 0 ? objectifTotal.toDouble() : _objectifParDefaut;

    return DashboardSummary(
      soldeMois: soldeMois,
      revenuMois: revenuMois,
      depenseMois: depenseMois,
      derniereLabel: derniereLabel,
      indicateur: _indicateurSelonSolde(soldeMois),
      productionJour: productionJour,
      objectifJour: objectifJour,
      stockCritiqueCount: critiques.length,
      stockCritiqueLabel: stockCritiqueLabel,
      equipeActive: equipeActive,
      equipeTotal: equipeTotal,
      boutiquesCount: boutiques.length,
      revenuMensuel: revenuMensuel,
      activite: await _activiteRecente(),
    );
  }

  /// Objectif de production par défaut (lorsqu'aucun lot n'a de cible définie).
  static const double _objectifParDefaut = 1600;

  /// Ratio de réserve d'une matière, en pourcentage (0 si stock total nul).
  double _ratioReserve(Matiere m) {
    final total = m.actif + m.reserve;
    if (total <= 0) return 0;
    return (m.reserve / total) * 100;
  }

  /// Une matière est critique lorsque son ratio de réserve passe sous son seuil.
  bool _estCritique(Matiere m) => _ratioReserve(m) < m.seuilCritique;

  /// Code d'indicateur du solde mensuel selon la grille de la maison :
  /// vert au-delà de 4 000, bleu à partir de 2 000, rouge en deçà.
  /// (Même grille que l'écran Finances — cf. `finances.dart`.)
  String _indicateurSelonSolde(double solde) {
    if (solde > 4000) return 'green';
    if (solde >= 2000) return 'blue';
    return 'red';
  }

  /// Construit le fil d'activité récent à partir des notifications, des lots de
  /// production et des évènements à venir. Renvoie au plus [_maxActivite]
  /// éléments, du plus récent au plus ancien ; liste vide si aucune donnée.
  Future<List<ElementActivite>> _activiteRecente() async {
    final elements = <ElementActivite>[];

    // Notifications applicatives (déjà triées du plus récent au plus ancien).
    final notifications = await baseLocale.daoNotifications.lister();
    for (final n in notifications) {
      elements.add(ElementActivite(
        kind: _kindNotification(n.genre),
        titre: n.titre,
        sousTitre: n.sousTitre ?? '',
        le: n.le.toUtc().toIso8601String(),
      ));
    }

    // Lots de production en cours / terminés : reflètent l'activité d'atelier.
    final lots = await baseLocale.daoProduction.lister();
    for (final l in lots.where((l) => l.statut != 'planned')) {
      elements.add(ElementActivite(
        kind: 'delivery',
        titre: 'Lot ${l.libelle} — ${l.produit}/${l.cible}',
        sousTitre: l.statut == 'done' ? 'Production terminée' : 'Production en cours',
        le: (l.eta ?? l.updatedAt).toUtc().toIso8601String(),
      ));
    }

    // Tri décroissant par horodatage ISO 8601 (comparaison lexicographique
    // valable sur ce format) puis on borne la liste.
    elements.sort((a, b) => b.le.compareTo(a.le));
    return elements.take(_maxActivite).toList();
  }

  /// Mappe le genre d'une notification vers le `kind` attendu par l'écran
  /// (icône + couleur) — voir `DashboardScreen`.
  String _kindNotification(String genre) {
    switch (genre) {
      case 'payslip':
      case 'stock_alert':
      case 'whatsapp':
      case 'delivery':
        return genre;
      default:
        return 'delivery';
    }
  }
}

/// Résumé du tableau de bord — réponse de `GET /dashboard/summary`.
class DashboardSummary {
  final double soldeMois;
  final double revenuMois;
  final double depenseMois;
  /// Libellé de la période du solde (ex. « Mai 2026 ») ; vide si aucune écriture.
  final String derniereLabel;
  final String indicateur; // 'green' | 'blue' | 'red'
  final double productionJour;
  final double objectifJour;
  final int stockCritiqueCount;
  final String? stockCritiqueLabel;
  final int equipeActive;
  final int equipeTotal;
  final int boutiquesCount;
  final List<double> revenuMensuel;
  final List<ElementActivite> activite;

  const DashboardSummary({
    required this.soldeMois,
    required this.revenuMois,
    required this.depenseMois,
    required this.derniereLabel,
    required this.indicateur,
    required this.productionJour,
    required this.objectifJour,
    required this.stockCritiqueCount,
    required this.stockCritiqueLabel,
    required this.equipeActive,
    required this.equipeTotal,
    required this.boutiquesCount,
    required this.revenuMensuel,
    required this.activite,
  });

  factory DashboardSummary.depuisJson(Map<String, dynamic> json) => DashboardSummary(
        soldeMois: (json['solde_mois'] as num).toDouble(),
        revenuMois: (json['revenu_mois'] as num).toDouble(),
        depenseMois: (json['depense_mois'] as num).toDouble(),
        derniereLabel: json['periode_label'] as String? ?? '',
        indicateur: json['indicateur'] as String,
        productionJour: (json['production_jour'] as num).toDouble(),
        objectifJour: (json['objectif_jour'] as num).toDouble(),
        stockCritiqueCount: (json['stock_critique_count'] as num).toInt(),
        stockCritiqueLabel: json['stock_critique_label'] as String?,
        equipeActive: (json['equipe_active'] as num).toInt(),
        equipeTotal: (json['equipe_total'] as num).toInt(),
        boutiquesCount: (json['boutiques_count'] as num).toInt(),
        revenuMensuel: (json['monthly_revenue'] as List? ?? const [])
            .cast<num>()
            .map((n) => n.toDouble())
            .toList(),
        activite: (json['activity'] as List? ?? const [])
            .cast<Map<String, dynamic>>()
            .map(ElementActivite.depuisJson)
            .toList(),
      );
}

/// Un élément du fil d'activité du tableau de bord.
class ElementActivite {
  final String kind; // 'delivery' | 'payslip' | 'stock_alert' | 'whatsapp'
  final String titre;
  final String sousTitre;
  final String le; // ISO 8601

  const ElementActivite({
    required this.kind,
    required this.titre,
    required this.sousTitre,
    required this.le,
  });

  factory ElementActivite.depuisJson(Map<String, dynamic> json) => ElementActivite(
        kind: json['kind'] as String,
        titre: json['title'] as String,
        sousTitre: json['subtitle'] as String? ?? '',
        le: json['at'] as String,
      );
}

/// Singleton — accessible depuis les écrans sans injection.
final dashboardRepository = DashboardRepository();
