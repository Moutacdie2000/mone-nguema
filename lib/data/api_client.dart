import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

/// Client HTTP minimaliste pour l'API MONE Nguema.
///
/// Configuration via `--dart-define` :
///   --dart-define=API_BASE_URL=https://api.mone-nguema.cm/v1
///   --dart-define=API_MOCK=true   (utilise les données seed en mémoire)
///
/// Voir `docs/API_CONTRACTS.md` pour les endpoints et schémas.
class ApiClient {
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.mone-nguema.cm/v1',
  );
  static const bool mockMode = bool.fromEnvironment('API_MOCK', defaultValue: true);

  /// Mode local-first (A2-AUTH) : l'authentification se fait hors-ligne
  /// contre la base Drift locale (cf. `AuthService.login`). Activé par défaut ;
  /// désactiver avec `--dart-define=LOCAL_MODE=false` pour viser l'API réelle.
  static const bool localMode = bool.fromEnvironment('LOCAL_MODE', defaultValue: true);

  final http.Client _http;
  String? _token;

  ApiClient({http.Client? httpClient}) : _http = httpClient ?? http.Client();

  /// Définit le token JWT pour les requêtes suivantes.
  /// Appelé après login par `AuthService`.
  void setToken(String? token) {
    _token = token;
  }

  Map<String, String> get _headers => {
        'Accept': 'application/json',
        'Content-Type': 'application/json; charset=utf-8',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  Future<Map<String, dynamic>> get(String path, {Map<String, String>? query}) async {
    final uri = Uri.parse('$baseUrl$path').replace(queryParameters: query);
    final res = await _http.get(uri, headers: _headers);
    return _decode(res);
  }

  Future<Map<String, dynamic>> post(String path, {Object? body}) async {
    final uri = Uri.parse('$baseUrl$path');
    final res = await _http.post(uri, headers: _headers, body: jsonEncode(body));
    return _decode(res);
  }

  Future<Map<String, dynamic>> put(String path, {Object? body}) async {
    final uri = Uri.parse('$baseUrl$path');
    final res = await _http.put(uri, headers: _headers, body: jsonEncode(body));
    return _decode(res);
  }

  Future<void> delete(String path) async {
    final uri = Uri.parse('$baseUrl$path');
    final res = await _http.delete(uri, headers: _headers);
    if (res.statusCode >= 400) throw ApiException.fromResponse(res);
  }

  Map<String, dynamic> _decode(http.Response res) {
    if (res.statusCode >= 400) {
      throw ApiException.fromResponse(res);
    }
    if (res.body.isEmpty) return const {};
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  void close() => _http.close();
}

/// Exception unifiée pour toutes les erreurs API.
class ApiException implements Exception {
  final int statusCode;
  final String code;
  final String message;
  final Map<String, dynamic>? details;

  ApiException({
    required this.statusCode,
    required this.code,
    required this.message,
    this.details,
  });

  factory ApiException.fromResponse(http.Response res) {
    try {
      final body = jsonDecode(res.body) as Map<String, dynamic>;
      final err = body['error'] as Map<String, dynamic>? ?? const {};
      return ApiException(
        statusCode: res.statusCode,
        code: err['code'] as String? ?? 'UNKNOWN',
        message: err['message'] as String? ?? 'Erreur ${res.statusCode}',
        details: err['details'] as Map<String, dynamic>?,
      );
    } catch (_) {
      return ApiException(
        statusCode: res.statusCode,
        code: 'PARSE_ERROR',
        message: 'Réponse invalide (HTTP ${res.statusCode})',
      );
    }
  }

  bool get isAuthError => statusCode == 401;
  bool get isForbidden => statusCode == 403;
  bool get isNotFound  => statusCode == 404;
  bool get isRateLimit => statusCode == 429;

  @override
  String toString() => 'ApiException($statusCode · $code): $message';
}

/// Singleton accessible depuis n'importe quel repository.
final apiClient = ApiClient();
