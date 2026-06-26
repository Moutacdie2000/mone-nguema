import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

/// Lance l'application WhatsApp (ou WhatsApp Web) avec une conversation
/// pré-remplie vers [telephone], message [message] déjà saisi.
///
/// Concrètement, on construit un lien `https://wa.me/<numéro>?text=<message>`
/// et on l'ouvre en mode application externe : le téléphone bascule alors
/// vers WhatsApp avec le destinataire et le texte déjà renseignés ; il ne
/// reste à l'utilisateur qu'à appuyer sur « Envoyer ».
///
/// Renvoie `false` si le numéro est vide ou si l'ouverture échoue — l'appelant
/// se charge alors d'afficher une SnackBar d'erreur.
Future<bool> lancerWhatsApp({
  required String telephone,
  required String message,
}) async {
  // Nettoyage du numéro : on ne garde que les chiffres (on retire `+`, les
  // espaces, tirets et parenthèses) — format attendu par wa.me.
  final numero = telephone.replaceAll(RegExp(r'[^0-9]'), '');
  if (numero.isEmpty) return false;

  final uri = Uri.parse(
    'https://wa.me/$numero?text=${Uri.encodeComponent(message)}',
  );

  try {
    return await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (err) {
    debugPrint('Échec ouverture WhatsApp : $err');
    return false;
  }
}
