import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiClient {
  static const String productionDomain = 'swamiastroserver.swamiwebcraft.com';
  static const String productionBaseUrl = 'https://$productionDomain/public/api/v1';
  static const String rootApiBaseUrl = 'https://$productionDomain/api/v1';
  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');

  String baseUrl;
  String? token;
  final http.Client _httpClient;

  ApiClient({String? initialBaseUrl, http.Client? httpClient})
      : baseUrl = initialBaseUrl ?? _defaultBaseUrl(),
        _httpClient = httpClient ?? http.Client();

  static String _defaultBaseUrl() {
    if (_envBaseUrl.isNotEmpty) return _envBaseUrl;
    return productionBaseUrl;
  }

  Map<String, String> get _headers => {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        if (token != null && token!.isNotEmpty) 'Authorization': 'Bearer $token',
      };

  String? _alternateProductionUrl() {
    if (baseUrl == productionBaseUrl) return rootApiBaseUrl;
    if (baseUrl == rootApiBaseUrl) return productionBaseUrl;
    return null;
  }

  Map<String, dynamic>? _decodeJsonMap(http.Response res, {bool includeStatus = false}) {
    try {
      final decoded = jsonDecode(res.body);
      if (decoded is Map<String, dynamic>) {
        if (includeStatus) {
          decoded['_statusCode'] = res.statusCode;
        }
        return decoded;
      }
    } catch (_) {}
    return null;
  }

  Future<Map<String, dynamic>?> get(String path) async {
    try {
      var res = await _httpClient
          .get(Uri.parse('$baseUrl$path'), headers: _headers)
          .timeout(const Duration(seconds: 12));
      var map = _decodeJsonMap(res);
      if (map == null && res.statusCode == 404) {
        final alt = _alternateProductionUrl();
        if (alt != null) {
          res = await _httpClient
              .get(Uri.parse('$alt$path'), headers: _headers)
              .timeout(const Duration(seconds: 12));
          map = _decodeJsonMap(res);
          if (map != null) baseUrl = alt;
        }
      }
      if (res.statusCode >= 200 && res.statusCode < 300) {
        return map;
      }
      return map;
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> post(
    String path,
    Map<String, dynamic> body,
  ) async {
    try {
      final encoded = jsonEncode(body);
      var res = await _httpClient
          .post(Uri.parse('$baseUrl$path'), headers: _headers, body: encoded)
          .timeout(const Duration(seconds: 12));
      var map = _decodeJsonMap(res, includeStatus: true);
      if (map == null && res.statusCode == 404) {
        final alt = _alternateProductionUrl();
        if (alt != null) {
          res = await _httpClient
              .post(Uri.parse('$alt$path'), headers: _headers, body: encoded)
              .timeout(const Duration(seconds: 12));
          map = _decodeJsonMap(res, includeStatus: true);
          if (map != null) baseUrl = alt;
        }
      }
      return map;
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> put(
    String path,
    Map<String, dynamic> body,
  ) async {
    try {
      final encoded = jsonEncode(body);
      var res = await _httpClient
          .put(Uri.parse('$baseUrl$path'), headers: _headers, body: encoded)
          .timeout(const Duration(seconds: 12));
      var map = _decodeJsonMap(res, includeStatus: true);
      if (map == null && res.statusCode == 404) {
        final alt = _alternateProductionUrl();
        if (alt != null) {
          res = await _httpClient
              .put(Uri.parse('$alt$path'), headers: _headers, body: encoded)
              .timeout(const Duration(seconds: 12));
          map = _decodeJsonMap(res, includeStatus: true);
          if (map != null) baseUrl = alt;
        }
      }
      return map;
    } catch (_) {
      return null;
    }
  }
}
