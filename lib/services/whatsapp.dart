import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

/// Service d'envoi de rappels WhatsApp via l'API Twilio Business.
///
/// En développement, [WhatsAppService.simulate] = true → simule l'envoi
/// et log dans la console. En production, configurer [accountSid] et
/// [authToken] depuis l'environnement (`--dart-define`).
class WhatsAppService {
  final String accountSid;
  final String authToken;
  final String fromNumber; // "whatsapp:+33XXXXXXXXX"
  final bool simulate;

  WhatsAppService({
    required this.accountSid,
    required this.authToken,
    required this.fromNumber,
    this.simulate = true,
  });

  factory WhatsAppService.fromEnv() {
    const sid = String.fromEnvironment('TWILIO_SID');
    const token = String.fromEnvironment('TWILIO_TOKEN');
    const from = String.fromEnvironment('TWILIO_FROM',
        defaultValue: 'whatsapp:+33000000000');
    return WhatsAppService(
      accountSid: sid,
      authToken: token,
      fromNumber: from,
      simulate: sid.isEmpty,
    );
  }

  /// Envoie un rappel selon le template officiel MONE Nguema.
  /// Retourne l'identifiant du message Twilio (ou un id simulé).
  Future<String> sendReminder({
    required String employeePhone, // E.164 → "+237..."
    required String eventLabel,
  }) async {
    final body = 'Rappel Automatique MONE Nguema : $eventLabel.';

    if (simulate) {
      debugPrint('[WhatsApp · SIMULATION] → $employeePhone\n  $body');
      return 'SM_SIMULATED_${DateTime.now().millisecondsSinceEpoch}';
    }

    final uri = Uri.parse(
      'https://api.twilio.com/2010-04-01/Accounts/$accountSid/Messages.json',
    );
    final res = await http.post(
      uri,
      headers: {
        'Authorization': 'Basic ${_basicAuth(accountSid, authToken)}',
        'Content-Type': 'application/x-www-form-urlencoded',
      },
      body: {
        'Body': body,
        'From': fromNumber,
        'To': 'whatsapp:$employeePhone',
      },
    );
    if (res.statusCode >= 400) {
      throw Exception('Twilio error ${res.statusCode}: ${res.body}');
    }
    // Le JSON contient `sid` — décodage minimal sans dépendance.
    final sid = RegExp(r'"sid"\s*:\s*"([^"]+)"').firstMatch(res.body)?.group(1);
    return sid ?? '';
  }

  static String _basicAuth(String user, String pass) {
    final raw = '$user:$pass';
    final bytes = raw.codeUnits;
    return _base64(bytes);
  }

  static const _b64Alphabet =
      'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';
  static String _base64(List<int> input) {
    final out = StringBuffer();
    for (var i = 0; i < input.length; i += 3) {
      final b1 = input[i];
      final b2 = i + 1 < input.length ? input[i + 1] : 0;
      final b3 = i + 2 < input.length ? input[i + 2] : 0;
      out
        ..write(_b64Alphabet[b1 >> 2])
        ..write(_b64Alphabet[((b1 & 0x03) << 4) | (b2 >> 4)])
        ..write(i + 1 < input.length ? _b64Alphabet[((b2 & 0x0F) << 2) | (b3 >> 6)] : '=')
        ..write(i + 2 < input.length ? _b64Alphabet[b3 & 0x3F] : '=');
    }
    return out.toString();
  }
}
