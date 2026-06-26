import 'dart:convert';

import 'package:drift/drift.dart' show Value;

import '../../models.dart';
import '../api_client.dart';
import '../local_db.dart';
import '../seed.dart';

/// Accès aux données du module Chiffre d'Affaires — persistance local-first
/// (C3-FIN).
///
/// - En [ApiClient.localMode] (défaut) : lecture/écriture sur la base Drift via
///   `baseLocale.daoFinance`, chaque mutation déposant une opération dans
///   l'outbox de synchronisation.
/// - En `API_MOCK=true` : renvoie les données de `Seed` (aucune persistance).
/// - Sinon : appelle l'API REST (`/finances/period`).
class FinanceRepository {
  final ApiClient _api;
  FinanceRepository({ApiClient? api}) : _api = api ?? apiClient;

  /// Bilans des derniers mois (défaut : 6).
  Future<List<FinancePeriod>> periode({int mois = 6}) async {
    if (ApiClient.localMode) {
      final lignes = await baseLocale.daoFinance.lister();
      return lignes.map(_depuisDrift).toList();
    }
    if (ApiClient.mockMode) {
      await Future.delayed(const Duration(milliseconds: 200));
      return Seed.finances;
    }
    final json = await _api.get('/finances/period', query: {'months': '$mois'});
    final periodes = (json['periods'] as List).cast<Map<String, dynamic>>();
    return periodes.map(_depuisJson).toList();
  }

  /// Synonyme de [periode] : aperçu des derniers mois pour le tableau de bord.
  Future<List<FinancePeriod>> apercu({int mois = 6}) => periode(mois: mois);

  /// Crée (ou met à jour) une écriture mensuelle.
  ///
  /// En local : upsert par `mois` (clé unique). Si une période du même mois
  /// existe déjà, on la modifie ; sinon on l'insère. Dépose ensuite l'opération
  /// correspondante (`create` / `update`) dans l'outbox et renvoie le
  /// [FinancePeriod] résultant.
  ///
  /// En mode réel : POST /finances/period, corps `{month, label, revenu,
  /// depenses}`, réponse → [FinancePeriod].
  Future<FinancePeriod> creer({
    required String mois,
    required String label,
    required double revenu,
    required double depenses,
  }) async {
    if (ApiClient.localMode) {
      final moisNormalise = mois.trim();
      final labelNormalise = label.trim();
      // La clé locale est le mois lui-même ('AAAA-MM') : garantit l'unicité et
      // permet l'upsert sans recherche préalable par identifiant.
      final existant = await baseLocale.daoFinance.obtenir(moisNormalise);
      final compagnon = PeriodesFinanceCompanion.insert(
        id: moisNormalise,
        mois: moisNormalise,
        moisLabel: labelNormalise,
        revenuBrut: revenu,
        depenses: depenses,
        dirty: const Value(true),
        updatedAt: Value(DateTime.now()),
      );
      if (existant == null) {
        await baseLocale.daoFinance.inserer(compagnon);
        await _journaliser(
          operation: 'create',
          id: moisNormalise,
          mois: moisNormalise,
          label: labelNormalise,
          revenu: revenu,
          depenses: depenses,
        );
      } else {
        await baseLocale.daoFinance.modifier(compagnon);
        await _journaliser(
          operation: 'update',
          id: moisNormalise,
          mois: moisNormalise,
          label: labelNormalise,
          revenu: revenu,
          depenses: depenses,
        );
      }
      return FinancePeriod(
        moisLabel: labelNormalise,
        revenuBrut: revenu,
        depenses: depenses,
      );
    }
    if (ApiClient.mockMode) {
      await Future.delayed(const Duration(milliseconds: 200));
      return FinancePeriod(moisLabel: label, revenuBrut: revenu, depenses: depenses);
    }
    final json = await _api.post('/finances/period', body: {
      'month': mois,
      'label': label,
      'revenu': revenu,
      'depenses': depenses,
    });
    return _depuisJson(json);
  }

  /// Modifie une période existante (remplace les champs éditables) puis
  /// enregistre une opération `update` dans l'outbox.
  Future<FinancePeriod> modifier({
    required String id,
    required String mois,
    required String label,
    required double revenu,
    required double depenses,
  }) async {
    final moisNormalise = mois.trim();
    final labelNormalise = label.trim();
    if (ApiClient.localMode) {
      final existant = await baseLocale.daoFinance.obtenir(id);
      // `replace` exige une ligne complète : on repart de l'existant pour
      // préserver l'horodatage de création implicite, et on n'écrase que les
      // champs éditables.
      final compagnon = (existant?.toCompanion(false) ??
              PeriodesFinanceCompanion.insert(
                id: id,
                mois: moisNormalise,
                moisLabel: labelNormalise,
                revenuBrut: revenu,
                depenses: depenses,
              ))
          .copyWith(
        mois: Value(moisNormalise),
        moisLabel: Value(labelNormalise),
        revenuBrut: Value(revenu),
        depenses: Value(depenses),
        dirty: const Value(true),
        updatedAt: Value(DateTime.now()),
      );
      await baseLocale.daoFinance.modifier(compagnon);
      await _journaliser(
        operation: 'update',
        id: id,
        mois: moisNormalise,
        label: labelNormalise,
        revenu: revenu,
        depenses: depenses,
      );
      return FinancePeriod(
        moisLabel: labelNormalise,
        revenuBrut: revenu,
        depenses: depenses,
      );
    }
    if (ApiClient.mockMode) {
      await Future.delayed(const Duration(milliseconds: 200));
      return FinancePeriod(
        moisLabel: labelNormalise,
        revenuBrut: revenu,
        depenses: depenses,
      );
    }
    final json = await _api.put('/finances/period/$id', body: {
      'month': moisNormalise,
      'label': labelNormalise,
      'revenu': revenu,
      'depenses': depenses,
    });
    return _depuisJson(json);
  }

  /// Supprime une période (hard-delete) puis enregistre une opération `delete`
  /// dans l'outbox.
  Future<void> supprimer(String id) async {
    if (ApiClient.localMode) {
      await baseLocale.daoFinance.supprimer(id);
      await baseLocale.daoOutbox.enregistrer(
        entite: 'periode_finance',
        entiteId: id,
        operation: 'delete',
        payloadJson: jsonEncode({'id': id}),
      );
      return;
    }
    if (ApiClient.mockMode) {
      await Future.delayed(const Duration(milliseconds: 200));
      return;
    }
    await _api.delete('/finances/period/$id');
  }

  /// Dépose une opération de mutation (création / modification) dans l'outbox.
  Future<void> _journaliser({
    required String operation,
    required String id,
    required String mois,
    required String label,
    required double revenu,
    required double depenses,
  }) async {
    await baseLocale.daoOutbox.enregistrer(
      entite: 'periode_finance',
      entiteId: id,
      operation: operation,
      payloadJson: jsonEncode({
        'id': id,
        'mois': mois,
        'mois_label': label,
        'revenu_brut': revenu,
        'depenses': depenses,
      }),
    );
  }

  /// Mappe une ligne Drift [PeriodesFinanceData] vers le modèle métier
  /// [FinancePeriod].
  FinancePeriod _depuisDrift(PeriodesFinanceData p) => FinancePeriod(
        moisLabel: p.moisLabel,
        revenuBrut: p.revenuBrut,
        depenses: p.depenses,
      );

  FinancePeriod _depuisJson(Map<String, dynamic> j) => FinancePeriod(
    moisLabel: j['label'] as String,
    revenuBrut: (j['revenu'] as num).toDouble(),
    depenses: (j['depenses'] as num).toDouble(),
  );
}

/// Singleton — accessible depuis les écrans sans injection.
final financeRepository = FinanceRepository();
