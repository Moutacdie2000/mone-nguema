import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// Dérivation et vérification de mots de passe pour l'auth locale (A2-AUTH).
///
/// Implémente PBKDF2-HMAC-SHA256 « fait main » par-dessus le paquet `crypto`
/// (pas de dépendance PBKDF2 native). Le sel est tiré au sort par compte ;
/// le hash dérivé et la comparaison se font sur des chaînes hexadécimales.
class HashMotDePasse {
  HashMotDePasse._();

  /// Nombre d'itérations de la boucle de dérivation. Élevé volontairement
  /// pour ralentir une attaque par force brute hors-ligne.
  static const int _iterations = 100000;

  /// Taille du sel en octets (128 bits).
  static const int _tailleSel = 16;

  /// Taille de la clé dérivée en octets (256 bits — un bloc SHA-256).
  static const int _tailleCle = 32;

  /// Génère un sel aléatoire cryptographique de 16 octets, encodé en hexa.
  static String genererSel() {
    final aleatoire = Random.secure();
    final octets = Uint8List(_tailleSel);
    for (var i = 0; i < _tailleSel; i++) {
      octets[i] = aleatoire.nextInt(256);
    }
    return _versHex(octets);
  }

  /// Dérive une clé de 32 octets à partir du [motDePasse] et du sel ([selHex]).
  ///
  /// PBKDF2 avec un seul bloc (32 octets = la sortie HMAC-SHA256). On calcule
  /// `U1 = HMAC(mdp, sel || INT(1))`, puis on enchaîne les itérations
  /// `Ui = HMAC(mdp, Ui-1)` en accumulant un XOR cumulatif. Résultat en hexa.
  static String derive(String motDePasse, String selHex) {
    final hmac = Hmac(sha256, utf8.encode(motDePasse));
    final sel = _depuisHex(selHex);

    // Premier bloc : sel concaténé à l'index du bloc (1) sur 4 octets big-endian.
    final entree = Uint8List(sel.length + 4)
      ..setRange(0, sel.length, sel)
      ..[sel.length] = 0
      ..[sel.length + 1] = 0
      ..[sel.length + 2] = 0
      ..[sel.length + 3] = 1;

    var bloc = Uint8List.fromList(hmac.convert(entree).bytes);
    final accumulateur = Uint8List.fromList(bloc);

    for (var i = 1; i < _iterations; i++) {
      bloc = Uint8List.fromList(hmac.convert(bloc).bytes);
      for (var j = 0; j < accumulateur.length; j++) {
        accumulateur[j] ^= bloc[j];
      }
    }

    // La sortie HMAC-SHA256 fait déjà 32 octets : un seul bloc suffit.
    return _versHex(Uint8List.sublistView(accumulateur, 0, _tailleCle));
  }

  /// Compare deux empreintes hexadécimales en **temps constant**.
  ///
  /// Le résultat ne dépend pas de la position du premier octet différent,
  /// ce qui empêche les attaques temporelles. Des longueurs différentes
  /// renvoient `false`.
  static bool egal(String aHex, String bHex) {
    final a = _depuisHex(aHex);
    final b = _depuisHex(bHex);
    if (a.length != b.length) return false;
    var difference = 0;
    for (var i = 0; i < a.length; i++) {
      difference |= a[i] ^ b[i];
    }
    return difference == 0;
  }

  /// Encode une suite d'octets en chaîne hexadécimale minuscule.
  static String _versHex(Uint8List octets) {
    final tampon = StringBuffer();
    for (final octet in octets) {
      tampon.write(octet.toRadixString(16).padLeft(2, '0'));
    }
    return tampon.toString();
  }

  /// Décode une chaîne hexadécimale en octets.
  static Uint8List _depuisHex(String hex) {
    final octets = Uint8List(hex.length ~/ 2);
    for (var i = 0; i < octets.length; i++) {
      octets[i] = int.parse(hex.substring(i * 2, i * 2 + 2), radix: 16);
    }
    return octets;
  }
}
