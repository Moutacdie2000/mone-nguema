import '../api_client.dart';
import '../local_db.dart';

/// Accès à la recherche globale (module Search).
///
/// - En [ApiClient.localMode] (défaut) : recherche directement dans la base
///   Drift (boutiques, matières, personnel, agenda), insensible à la casse.
/// - En mode `API_MOCK=true` : renvoie des résultats construits en dur filtrés
///   sur la requête.
/// - En mode réel : appelle `GET /search?q=<requete>`.
class SearchRepository {
  final ApiClient _api;
  SearchRepository({ApiClient? api}) : _api = api ?? apiClient;

  /// Recherche globale, insensible à la casse, sur tous les groupes.
  ///
  /// Le backend renvoie `{ total, groups }` où chaque groupe `{ kind, items }`
  /// porte des items `{ kind, id, title, subtitle, tag }`. On aplatit ces
  /// groupes en une seule liste de [ResultatRecherche].
  Future<List<ResultatRecherche>> rechercher(String requete) async {
    final terme = requete.trim();
    if (ApiClient.localMode) {
      if (terme.isEmpty) return const [];
      return _rechercherLocal(terme.toLowerCase());
    }
    if (ApiClient.mockMode) {
      await Future.delayed(const Duration(milliseconds: 200));
      if (terme.isEmpty) return const [];
      const tous = [
        ResultatRecherche(
          type: 'stock',
          id: 'm-vanille',
          titre: 'Vanille',
          sousTitre: 'L · ratio 76.9%',
          tag: 'MATIÈRE',
        ),
        ResultatRecherche(
          type: 'employee',
          id: 'E',
          titre: 'Sylvie Ondo',
          sousTitre: 'Cheffe atelier',
          tag: 'PERSONNEL',
        ),
        ResultatRecherche(
          type: 'store',
          id: 's-2',
          titre: 'Marché Akwa',
          sousTitre: 'Douala · Littoral',
          tag: 'BOUTIQUE',
        ),
        ResultatRecherche(
          type: 'event',
          id: 'evt-1',
          titre: 'Réunion mensuelle équipe',
          sousTitre: 'Atelier',
          tag: 'AGENDA',
        ),
      ];
      final termeMinuscule = terme.toLowerCase();
      return tous
          .where((r) =>
              r.titre.toLowerCase().contains(termeMinuscule) ||
              r.sousTitre.toLowerCase().contains(termeMinuscule))
          .toList();
    }
    final json = await _api.get('/search', query: {'q': terme});
    final groupes = (json['groups'] as List? ?? const []).cast<Map<String, dynamic>>();
    return [
      for (final groupe in groupes)
        ...(groupe['items'] as List? ?? const [])
            .cast<Map<String, dynamic>>()
            .map(ResultatRecherche.depuisJson),
    ];
  }

  /// Recherche local-first dans la base Drift. [termeMinuscule] est déjà en
  /// minuscules ; on confronte chaque entité par `contains` insensible à la
  /// casse, en réutilisant l'identifiant réel pour la navigation par détail.
  Future<List<ResultatRecherche>> _rechercherLocal(String termeMinuscule) async {
    final resultats = <ResultatRecherche>[];

    // Boutiques (type 'store') : recherche sur nom, ville et région.
    final boutiques = await baseLocale.daoBoutiques.lister();
    for (final b in boutiques) {
      if (_contient(termeMinuscule, [b.nom, b.ville, b.region])) {
        resultats.add(ResultatRecherche(
          type: 'store',
          id: b.id,
          titre: b.nom,
          sousTitre: '${b.ville} · ${b.region}',
          tag: 'BOUTIQUE',
        ));
      }
    }

    // Matières premières (type 'stock') : recherche sur nom et catégorie.
    final matieres = await baseLocale.daoMatieres.lister();
    for (final m in matieres) {
      if (_contient(termeMinuscule, [m.nom, m.categorie])) {
        resultats.add(ResultatRecherche(
          type: 'stock',
          id: m.id,
          titre: m.nom,
          sousTitre: '${m.unite} · ratio ${_ratioReserve(m).toStringAsFixed(1)}%',
          tag: 'MATIÈRE',
        ));
      }
    }

    // Personnel (type 'employee') : recherche sur nom, poste et email.
    final utilisateurs = await baseLocale.daoUtilisateurs.lister();
    for (final u in utilisateurs) {
      if (_contient(termeMinuscule, [u.nom, u.poste, u.email])) {
        resultats.add(ResultatRecherche(
          type: 'employee',
          id: u.id,
          titre: u.nom,
          sousTitre: u.poste,
          tag: 'PERSONNEL',
        ));
      }
    }

    // Agenda (type 'event') : recherche sur titre, lieu et quand.
    final evenements = await baseLocale.daoEvenements.lister();
    for (final e in evenements) {
      if (_contient(termeMinuscule, [e.titre, e.lieu, e.quand])) {
        resultats.add(ResultatRecherche(
          type: 'event',
          id: e.id,
          titre: e.titre,
          sousTitre: e.lieu ?? e.quand,
          tag: 'AGENDA',
        ));
      }
    }

    return resultats;
  }

  /// Vrai si l'un des [champs] (ignorant les `null`) contient [termeMinuscule],
  /// comparaison insensible à la casse.
  bool _contient(String termeMinuscule, List<String?> champs) => champs.any(
        (c) => c != null && c.toLowerCase().contains(termeMinuscule),
      );

  /// Ratio de réserve d'une matière, en pourcentage (0 si stock total nul).
  double _ratioReserve(Matiere m) {
    final total = m.actif + m.reserve;
    if (total <= 0) return 0;
    return (m.reserve / total) * 100;
  }
}

/// Un résultat unitaire de la recherche globale.
class ResultatRecherche {
  final String type; // kind : 'stock' | 'employee' | 'event' | 'store'
  final String id;
  final String titre;
  final String sousTitre;
  final String tag; // libellé court ('MATIÈRE', 'PERSONNEL', …)

  const ResultatRecherche({
    required this.type,
    required this.id,
    required this.titre,
    required this.sousTitre,
    required this.tag,
  });

  factory ResultatRecherche.depuisJson(Map<String, dynamic> json) => ResultatRecherche(
        type: json['kind'] as String,
        id: json['id'] as String,
        titre: json['title'] as String,
        sousTitre: json['subtitle'] as String? ?? '',
        tag: json['tag'] as String? ?? '',
      );
}

/// Singleton — accessible depuis les écrans sans injection.
final searchRepository = SearchRepository();
