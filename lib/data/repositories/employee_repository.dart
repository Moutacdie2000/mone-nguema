import '../../models.dart';
import '../../services/payroll.dart';
import '../../services/whatsapp_launcher.dart';
import '../api_client.dart';
import '../local_db.dart';
import '../seed.dart';

/// Accès au registre du personnel.
///
/// Ordre des modes (cf. `docs/ARCHITECTURE.md`) :
///   * [ApiClient.localMode] (défaut) — lecture sur la base Drift locale via
///     `baseLocale.daoUtilisateurs`, calcul de paie via [PayrollService] et
///     envoi WhatsApp réel via `wa.me`.
///   * `API_MOCK=true` — renvoie les données de `Seed` (dév hors base).
///   * sinon — appelle l'API REST NestJS et désérialise.
class EmployeeRepository {
  final ApiClient _api;
  EmployeeRepository({ApiClient? api}) : _api = api ?? apiClient;

  /// Liste des employés actifs.
  Future<List<Employee>> liste() async {
    if (ApiClient.localMode) {
      final lignes = await baseLocale.daoUtilisateurs.lister();
      return lignes.where((u) => u.actif).map(_versEmploye).toList();
    }
    if (ApiClient.mockMode) {
      await Future.delayed(const Duration(milliseconds: 200));
      return Seed.employees;
    }
    final json = await _api.get('/employees');
    final employes = (json['employees'] as List).cast<Map<String, dynamic>>();
    return employes.map(_depuisJson).toList();
  }

  /// Fiche de paie d'un employé pour un mois donné (`AAAA-MM`).
  ///
  /// En mode local, la paie est calculée par [PayrollService] (témoins A/B
  /// figés) à partir du salaire de base et de la performance persistés.
  /// GET /employees/:id/payslip (+ `?month=` si `mois` fourni) en mode réel.
  Future<FichePaie> fichePaie(String id, {String? mois}) async {
    if (ApiClient.localMode) {
      final utilisateur = await baseLocale.daoUtilisateurs.obtenir(id);
      if (utilisateur == null) {
        throw ApiException(
          statusCode: 404,
          code: 'NOT_FOUND',
          message: 'Employé introuvable.',
        );
      }
      final employe = _versEmploye(utilisateur);
      final paie = PayrollService.compute(
        base: utilisateur.salaireBase,
        performance: utilisateur.performanceMois,
      );
      final moisEffectif = mois ?? _moisCourant();
      return FichePaie(
        employe: employe,
        periodeLabel: _libellePeriode(moisEffectif),
        base: paie.base,
        performance: paie.performance,
        bonus: paie.bonus,
        cotisations: paie.cotisations,
        net: paie.net,
        ref: 'MONE-PAY-${moisEffectif.replaceAll('-', '')}-$id',
        signatureSha256: 'local-$id-${moisEffectif.replaceAll('-', '')}',
        scenarioTemoin: _scenarioTemoin(paie.base, paie.performance),
      );
    }
    if (ApiClient.mockMode) {
      await Future.delayed(const Duration(milliseconds: 200));
      final employe = Seed.employees.firstWhere((e) => e.id == id);
      final paie = PayrollService.compute(
        base: employe.salaireBase,
        performance: employe.performanceMois,
      );
      final moisEffectif = mois ?? '2026-05';
      return FichePaie(
        employe: employe,
        periodeLabel: 'Mai 2026',
        base: paie.base,
        performance: paie.performance,
        bonus: paie.bonus,
        cotisations: paie.cotisations,
        net: paie.net,
        ref: 'MONE-PAY-${moisEffectif.replaceAll('-', '')}-$id',
        signatureSha256: 'mock-signature-$id',
        scenarioTemoin: _scenarioTemoin(paie.base, paie.performance),
      );
    }
    final json = await _api.get(
      '/employees/$id/payslip',
      query: mois == null ? null : {'month': mois},
    );
    return FichePaie.depuisJson(json);
  }

  /// Envoie le récapitulatif de paie du mois via WhatsApp.
  ///
  /// En mode local, ouvre réellement `wa.me` avec un message FCFA pré-rempli ;
  /// lève une exception si le numéro est absent ou si l'ouverture échoue, afin
  /// que l'écran appelant affiche une SnackBar d'erreur.
  /// POST /employees/:id/payslip/send-whatsapp en mode réel.
  Future<void> envoyerPaieWhatsapp(String id, {required String mois}) async {
    if (ApiClient.localMode) {
      final utilisateur = await baseLocale.daoUtilisateurs.obtenir(id);
      if (utilisateur == null) {
        throw ApiException(
          statusCode: 404,
          code: 'NOT_FOUND',
          message: 'Employé introuvable.',
        );
      }
      final paie = PayrollService.compute(
        base: utilisateur.salaireBase,
        performance: utilisateur.performanceMois,
      );
      final ouvert = await lancerWhatsApp(
        telephone: utilisateur.telephone,
        message: _messageRecap(utilisateur.nom, mois, paie),
      );
      if (!ouvert) {
        throw ApiException(
          statusCode: 0,
          code: 'WHATSAPP_INDISPONIBLE',
          message: "Impossible d'ouvrir WhatsApp pour ce numéro.",
        );
      }
      return;
    }
    if (ApiClient.mockMode) {
      await Future.delayed(const Duration(milliseconds: 200));
      return;
    }
    await _api.post('/employees/$id/payslip/send-whatsapp', body: {'month': mois});
  }

  /// Génère les fiches de paie du mois pour tout le personnel actif et renvoie
  /// le nombre de fiches produites.
  /// POST /employees/payslips/generate?month=$mois en mode réel.
  Future<int> genererFiches({required String mois}) async {
    if (ApiClient.localMode) {
      final lignes = await baseLocale.daoUtilisateurs.lister();
      return lignes.where((u) => u.actif).length;
    }
    if (ApiClient.mockMode) {
      await Future.delayed(const Duration(milliseconds: 200));
      return Seed.employees.length;
    }
    final json = await _api.post('/employees/payslips/generate?month=$mois');
    return (json['count'] as num).toInt();
  }

  // ────────────────────────────── Helpers privés ─────────────────────────────

  /// Mois courant au format 'AAAA-MM'.
  String _moisCourant() {
    final maintenant = DateTime.now();
    return '${maintenant.year.toString().padLeft(4, '0')}-'
        '${maintenant.month.toString().padLeft(2, '0')}';
  }

  /// Libellé lisible d'une période 'AAAA-MM' (ex. « Mai 2026 »).
  String _libellePeriode(String mois) {
    const noms = [
      'Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin',
      'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre',
    ];
    final morceaux = mois.split('-');
    if (morceaux.length != 2) return mois;
    final indexMois = int.tryParse(morceaux[1]);
    if (indexMois == null || indexMois < 1 || indexMois > 12) return mois;
    return '${noms[indexMois - 1]} ${morceaux[0]}';
  }

  /// Identifie le scénario témoin (A/B) à partir des valeurs figées du calcul.
  String? _scenarioTemoin(double base, double performance) {
    if (base == 2500 && performance == 95) return 'A';
    if (base == 1800 && performance == 110) return 'B';
    return null;
  }

  /// Récapitulatif de paie pré-rempli pour WhatsApp (montants en FCFA).
  String _messageRecap(String nom, String mois, Payslip paie) {
    final periode = _libellePeriode(mois);
    return 'Bonjour $nom,\n'
        'Voici votre fiche de paie — $periode (Maison MONE Nguema).\n'
        'Salaire de base : ${_fcfa(paie.base)}\n'
        'Prime de rendement : ${_fcfa(paie.bonus)}\n'
        'Cotisations (15%) : -${_fcfa(paie.cotisations)}\n'
        'Net à payer : ${_fcfa(paie.net)}';
  }

  /// Met en forme un montant entier suivi de « FCFA » (récap WhatsApp).
  ///
  /// Volontairement local au repository pour ne pas dépendre d'un widget :
  /// l'écran utilise `formatFCFA` pour l'affichage, ce message part en texte
  /// brut vers WhatsApp.
  String _fcfa(double montant) {
    final chiffres = montant.round().abs().toString();
    final tampon = StringBuffer();
    for (var i = 0; i < chiffres.length; i++) {
      if (i != 0 && (chiffres.length - i) % 3 == 0) tampon.write(' ');
      tampon.write(chiffres[i]);
    }
    return '${tampon.toString()} FCFA';
  }

  /// Mappe une ligne Drift [Utilisateur] vers le modèle [Employee].
  Employee _versEmploye(Utilisateur u) => Employee(
    id: u.id,
    nom: u.nom,
    initiales: u.initiales.isEmpty ? null : u.initiales,
    poste: u.poste,
    role: _versRole(u.role),
    salaireBase: u.salaireBase,
    performanceMois: u.performanceMois,
    telephone: u.telephone,
    points: u.points,
    badges: _badgesDepuisCsv(u.badges),
  );

  /// Convertit le rôle persisté (texte) en [UserRole] (défaut : employé).
  UserRole _versRole(String role) => UserRole.values.firstWhere(
        (r) => r.name == role,
        orElse: () => UserRole.employee,
      );

  /// Décompose la liste CSV des badges en liste, en ignorant les entrées vides.
  List<String> _badgesDepuisCsv(String csv) => csv
      .split(',')
      .map((badge) => badge.trim())
      .where((badge) => badge.isNotEmpty)
      .toList();

  Employee _depuisJson(Map<String, dynamic> j) => Employee(
    id: j['id'] as String,
    nom: j['nom'] as String,
    initiales: j['initials'] as String?,
    poste: j['poste'] as String,
    role: UserRole.values.firstWhere(
      (r) => r.name == j['role'],
      orElse: () => UserRole.employee,
    ),
    salaireBase: (j['salaire_base'] as num).toDouble(),
    performanceMois: (j['performance_mois'] as num).toDouble(),
    telephone: j['phone'] as String,
    points: (j['points'] as num?)?.toInt() ?? 0,
    badges: (j['badges'] as List?)?.cast<String>() ?? const [],
  );
}

/// Fiche de paie calculée (local : [PayrollService] ; réel : GET …/payslip).
class FichePaie {
  final Employee employe;
  final String periodeLabel; // ex. « Mai 2026 »
  final double base;
  final double performance; // %
  final double bonus;
  final double cotisations;
  final double net;
  final String ref; // ex. MONE-PAY-202605-A
  final String signatureSha256;
  final String? scenarioTemoin; // 'A' | 'B' | null

  const FichePaie({
    required this.employe,
    required this.periodeLabel,
    required this.base,
    required this.performance,
    required this.bonus,
    required this.cotisations,
    required this.net,
    required this.ref,
    required this.signatureSha256,
    this.scenarioTemoin,
  });

  factory FichePaie.depuisJson(Map<String, dynamic> j) => FichePaie(
    employe: EmployeeRepository()._depuisJson(j['employee'] as Map<String, dynamic>),
    periodeLabel: (j['period'] as Map<String, dynamic>?)?['label'] as String? ?? '',
    base: (j['base'] as num).toDouble(),
    performance: (j['performance'] as num).toDouble(),
    bonus: (j['bonus'] as num).toDouble(),
    cotisations: (j['cotisations'] as num).toDouble(),
    net: (j['net'] as num).toDouble(),
    ref: j['ref'] as String,
    signatureSha256: j['signature_sha256'] as String? ?? '',
    scenarioTemoin: j['scenario_temoin'] as String?,
  );
}

/// Singleton — accessible depuis les écrans sans injection.
final employeeRepository = EmployeeRepository();
