import '../api_client.dart';
import '../local_db.dart';
import '../../models.dart';

/// Dépôt responsable de l'envoi des ventes vers l'API REST.
///
/// En `ApiClient.mockMode`, simule une réponse serveur sans appel réseau.
class SalesRepository {
  final ApiClient _api;

  SalesRepository({ApiClient? api}) : _api = api ?? apiClient;

  /// Envoie une vente (et ses lignes) au serveur.
  /// Renvoie l'identifiant serveur attribué et le montant encaissé.
  Future<({String venteId, double paye})> envoyer(
    Vente vente,
    List<LignePanier> lignes,
  ) async {
    if (ApiClient.mockMode) {
      await Future.delayed(const Duration(milliseconds: 300));
      return (
        venteId: 'T-${DateTime.now().millisecondsSinceEpoch % 10000}',
        paye: vente.total,
      );
    }

    final corps = {
      'lines': [
        for (final ligne in lignes)
          {
            'product_id': ligne.produitId,
            'qty': ligne.quantite,
            'unit_price': ligne.prixUnitaire,
          },
      ],
      'discount': vente.remise,
      'payment_method': vente.moyenPaiement,
      'cashier_id': vente.caissierId,
    };

    final json = await _api.post('/stores/${vente.boutiqueId}/sales', body: corps);
    return (
      venteId: json['sale_id'] as String,
      paye: (json['paid'] as num).toDouble(),
    );
  }
}

/// Instance unique partagée par les services.
final salesRepository = SalesRepository();
