import 'dart:convert';

import 'package:drift/drift.dart' show Value;

import '../api_client.dart';
import '../local_db.dart';

/// Accès aux données du module Performance (classement + profils employés).
///
/// Trois modes, dans cet ordre de priorité :
///   - [ApiClient.localMode] (défaut) : agrégation sur la base Drift locale —
///     la « balance » d'un employé est le **total encaissé en caisse** sous son
///     identifiant de caissier (`daoVentes.totalParCaissier()`) ; le classement
///     est trié par balance décroissante.
///   - [ApiClient.mockMode] : données construites en dur (démo hors-base).
///   - sinon : API NestJS réelle
///       - `GET /performance/leaderboard?period=` → classement,
///       - `GET /employees/:id/profile` → profil détaillé,
///       - `POST /employees/:id/award` → attribution de badge.
class PerformanceRepository {
  final ApiClient _api;
  final BaseLocale _db;

  PerformanceRepository({ApiClient? api, BaseLocale? db})
      : _api = api ?? apiClient,
        _db = db ?? baseLocale;

  /// Classement complet de l'équipe par balance encaissée décroissante.
  ///
  /// En mode local : pour chaque employé, la balance est le total encaissé
  /// sous son identifiant de caissier ; les employés sans vente apparaissent
  /// avec une balance nulle. Les `points` reflètent la balance (arrondie) afin
  /// de conserver une métrique entière pour le podium.
  ///
  /// En mode réel : le backend renvoie `{ podium, all }` ; on conserve la liste
  /// complète `all` (chaque ligne porte son rang, calculé à partir de l'ordre).
  Future<List<LigneClassement>> classement() async {
    if (ApiClient.localMode) {
      final totaux = await _db.daoVentes.totalParCaissier();
      final employes = await _db.daoUtilisateurs.lister();

      // Construit une ligne par employé actif, balance = total encaissé.
      final lignes = [
        for (final employe in employes.where((e) => e.actif))
          LigneClassement(
            rang: 0,
            employeId: employe.id,
            nom: employe.nom,
            initiales: _initiales(employe),
            points: (totaux[employe.id] ?? 0).round(),
            balance: totaux[employe.id] ?? 0,
          ),
      ];

      // Tri par balance décroissante puis attribution du rang (1-indexé).
      lignes.sort((a, b) => b.balance.compareTo(a.balance));
      return [
        for (var i = 0; i < lignes.length; i++)
          lignes[i].avecRang(i + 1),
      ];
    }

    if (ApiClient.mockMode) {
      await Future.delayed(const Duration(milliseconds: 200));
      const brut = [
        ('E', 'Sylvie Ondo', 'SO', 1840),
        ('C', 'Aline Ndong', 'AN', 1610),
        ('B', 'Bernard Obame', 'BO', 1320),
        ('F', 'Léa Kombila', 'LK', 1080),
        ('A', 'Eyene Mendome', 'EM', 940),
        ('D', 'Joël Moundounga', 'JM', 780),
      ];
      return [
        for (var i = 0; i < brut.length; i++)
          LigneClassement(
            rang: i + 1,
            employeId: brut[i].$1,
            nom: brut[i].$2,
            initiales: brut[i].$3,
            points: brut[i].$4,
            balance: brut[i].$4.toDouble(),
          ),
      ];
    }

    final json = await _api.get('/performance/leaderboard');
    final lignes = (json['all'] as List? ?? const []).cast<Map<String, dynamic>>();
    return [
      for (var i = 0; i < lignes.length; i++)
        LigneClassement.depuisJson(lignes[i], rang: i + 1),
    ];
  }

  /// Profil détaillé d'un employé (fiche + tendance + badges + activités).
  ///
  /// En mode local, la balance encaissée est jointe à la fiche employé Drift ;
  /// les badges acquis proviennent du CSV `badges`. La tendance, les badges
  /// verrouillés et les activités ne sont pas encore persistés localement et
  /// restent vides (l'écran profil gère gracieusement ces listes vides).
  Future<ProfilEmploye> profil(String id) async {
    if (ApiClient.localMode) {
      final employe = await _db.daoUtilisateurs.obtenir(id);
      if (employe == null) {
        throw StateError('Employé introuvable : $id');
      }
      final totaux = await _db.daoVentes.totalParCaissier();
      return ProfilEmploye(
        id: employe.id,
        nom: employe.nom,
        initiales: _initiales(employe),
        poste: employe.poste,
        role: employe.role,
        points: employe.points,
        performanceMois: employe.performanceMois,
        balance: totaux[employe.id] ?? 0,
        historique: const [],
        badgesAcquis: _badgesDepuisCsv(employe.badges),
        badgesVerrouilles: const [],
        activites: const [],
      );
    }

    if (ApiClient.mockMode) {
      await Future.delayed(const Duration(milliseconds: 200));
      return ProfilEmploye(
        id: id,
        nom: 'Sylvie Ondo',
        initiales: 'SO',
        poste: 'Cheffe atelier',
        role: 'manager',
        points: 1840,
        performanceMois: 132,
        balance: 1840,
        historique: const [108, 114, 120, 126, 132, 132],
        badgesAcquis: const ['excellence_x6', 'mentor_or'],
        badgesVerrouilles: const [
          BadgeVerrouille(id: 'excellence_x6', label: 'Excellence x6', progres: 4, cible: 6),
          BadgeVerrouille(id: 'mentor_or', label: 'Mentor Or', progres: 2, cible: 3),
        ],
        activites: const [
          ActiviteProfil(
            label: 'Lot V-118 validé · qualité parfaite',
            deltaPoints: 20,
            le: '2026-05-26T10:00:00Z',
          ),
          ActiviteProfil(
            label: 'Objectif mensuel atteint',
            deltaPoints: 15,
            le: '2026-05-25T10:00:00Z',
          ),
        ],
      );
    }

    final json = await _api.get('/employees/$id/profile');
    return ProfilEmploye.depuisJson(json);
  }

  /// Attribue un badge à un employé.
  ///
  /// En mode local : ajoute le slug du badge au CSV `badges` de l'utilisateur
  /// (dédupliqué), marque la fiche `dirty` et dépose une opération `update`
  /// dans l'outbox de synchronisation.
  ///
  /// En mode réel : `POST /employees/:id/award`, corps `{ "badge_id": <badge> }`
  /// (clé snake_case `badge_id` attendue par `AwardDto`).
  Future<void> decerner({required String employeId, required String badge}) async {
    if (ApiClient.localMode) {
      final employe = await _db.daoUtilisateurs.obtenir(employeId);
      if (employe == null) {
        throw StateError('Employé introuvable : $employeId');
      }

      final badges = _badgesDepuisCsv(employe.badges);
      if (badges.contains(badge)) return; // déjà acquis : rien à faire
      badges.add(badge);
      final csv = badges.join(',');
      final maintenant = DateTime.now();

      await _db.daoUtilisateurs.modifier(
        employe.toCompanion(false).copyWith(
              badges: Value(csv),
              updatedAt: Value(maintenant),
              dirty: const Value(true),
            ),
      );
      await _db.daoOutbox.enregistrer(
        entite: 'utilisateur',
        entiteId: employeId,
        operation: 'update',
        payloadJson: jsonEncode({'id': employeId, 'badges': badges}),
      );
      return;
    }

    if (ApiClient.mockMode) {
      await Future.delayed(const Duration(milliseconds: 200));
      return;
    }

    await _api.post('/employees/$employeId/award', body: {'badge_id': badge});
  }

  /// Initiales de l'employé : valeur stockée si présente, sinon dérivées du nom.
  static String _initiales(Utilisateur employe) {
    if (employe.initiales.isNotEmpty) return employe.initiales;
    final mots = employe.nom.trim().split(RegExp(r'\s+'));
    final lettres = mots.where((m) => m.isNotEmpty).map((m) => m[0]).take(2);
    return lettres.join().toUpperCase();
  }

  /// Décompose la liste CSV des badges, en ignorant les entrées vides.
  static List<String> _badgesDepuisCsv(String csv) => csv
      .split(',')
      .map((badge) => badge.trim())
      .where((badge) => badge.isNotEmpty)
      .toList();
}

/// Une ligne du classement de l'équipe.
class LigneClassement {
  final int rang;
  final String employeId;
  final String nom;
  final String initiales;
  final int points;

  /// Total encaissé en caisse sous cet employé (métrique de classement, FCFA).
  final double balance;

  const LigneClassement({
    required this.rang,
    required this.employeId,
    required this.nom,
    required this.initiales,
    required this.points,
    this.balance = 0,
  });

  /// Copie de la ligne avec un nouveau rang (utilisé après le tri par balance).
  LigneClassement avecRang(int nouveauRang) => LigneClassement(
        rang: nouveauRang,
        employeId: employeId,
        nom: nom,
        initiales: initiales,
        points: points,
        balance: balance,
      );

  /// Désérialise une entrée de la liste `all` ; `rang` est fourni par l'appelant
  /// car le backend ne le porte que dans le podium.
  factory LigneClassement.depuisJson(Map<String, dynamic> json, {required int rang}) =>
      LigneClassement(
        rang: rang,
        employeId: json['id'] as String,
        nom: json['nom'] as String,
        initiales: json['initials'] as String? ?? '',
        points: (json['points'] as num?)?.toInt() ?? 0,
        balance: (json['balance'] as num?)?.toDouble() ?? 0,
      );
}

/// Profil détaillé d'un employé — réponse de `GET /employees/:id/profile`.
class ProfilEmploye {
  final String id;
  final String nom;
  final String initiales;
  final String poste;
  final String role; // 'admin' | 'manager' | 'employee'
  final int points;
  final double performanceMois; // %

  /// Total encaissé en caisse sous cet employé (FCFA).
  final double balance;

  final List<double> historique; // tendance de performance (6 points)
  final List<String> badgesAcquis;
  final List<BadgeVerrouille> badgesVerrouilles;
  final List<ActiviteProfil> activites;

  const ProfilEmploye({
    required this.id,
    required this.nom,
    required this.initiales,
    required this.poste,
    required this.role,
    required this.points,
    required this.performanceMois,
    this.balance = 0,
    required this.historique,
    required this.badgesAcquis,
    required this.badgesVerrouilles,
    required this.activites,
  });

  factory ProfilEmploye.depuisJson(Map<String, dynamic> json) {
    final employe = json['employee'] as Map<String, dynamic>;
    return ProfilEmploye(
      id: employe['id'] as String,
      nom: employe['nom'] as String,
      initiales: employe['initials'] as String? ?? '',
      poste: employe['poste'] as String? ?? '',
      role: employe['role'] as String,
      points: (employe['points'] as num?)?.toInt() ?? 0,
      performanceMois: (employe['performance_mois'] as num?)?.toDouble() ?? 0,
      balance: (employe['balance'] as num?)?.toDouble() ?? 0,
      historique: (json['history'] as List? ?? const [])
          .cast<num>()
          .map((n) => n.toDouble())
          .toList(),
      badgesAcquis: (json['badges_acquired'] as List? ?? const []).cast<String>(),
      badgesVerrouilles: (json['badges_locked'] as List? ?? const [])
          .cast<Map<String, dynamic>>()
          .map(BadgeVerrouille.depuisJson)
          .toList(),
      activites: (json['activities'] as List? ?? const [])
          .cast<Map<String, dynamic>>()
          .map(ActiviteProfil.depuisJson)
          .toList(),
    );
  }
}

/// Un badge en cours d'acquisition (non encore débloqué).
class BadgeVerrouille {
  final String id;
  final String label;
  final int progres;
  final int cible;

  const BadgeVerrouille({
    required this.id,
    required this.label,
    required this.progres,
    required this.cible,
  });

  factory BadgeVerrouille.depuisJson(Map<String, dynamic> json) => BadgeVerrouille(
        id: json['id'] as String,
        label: json['label'] as String,
        progres: (json['progress'] as num?)?.toInt() ?? 0,
        cible: (json['target'] as num?)?.toInt() ?? 0,
      );
}

/// Une activité récente ayant influé sur les points de l'employé.
class ActiviteProfil {
  final String label;
  final int deltaPoints;
  final String le; // ISO 8601

  const ActiviteProfil({
    required this.label,
    required this.deltaPoints,
    required this.le,
  });

  factory ActiviteProfil.depuisJson(Map<String, dynamic> json) => ActiviteProfil(
        label: json['label'] as String,
        deltaPoints: (json['delta_points'] as num?)?.toInt() ?? 0,
        le: json['at'] as String,
      );
}

/// Singleton — accessible depuis les écrans sans injection.
final performanceRepository = PerformanceRepository();
