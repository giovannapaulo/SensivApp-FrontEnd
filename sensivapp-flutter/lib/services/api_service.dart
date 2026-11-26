import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../core/api_config.dart';

class ApiService {
  static const String _tokenKey = 'sensivapp_token';

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  static Future<void> removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }

  static Future<Map<String, String>> _headers({
    bool autenticado = true,
  }) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (autenticado) {
      final token = await getToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    return headers;
  }

  static dynamic _tratarResposta(http.Response response) {
    dynamic dados;

    try {
      dados = response.body.isNotEmpty
          ? jsonDecode(utf8.decode(response.bodyBytes))
          : null;
    } catch (_) {
      dados = response.body;
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return dados;
    }

    String mensagem = 'Não foi possível concluir a solicitação.';

    if (dados is Map) {
      final detalhe = dados['detail'] ?? dados['message'];
      if (detalhe is String) {
        mensagem = detalhe;
      } else if (detalhe is List && detalhe.isNotEmpty) {
        mensagem = detalhe
            .map((item) => item is Map ? item['msg'] : item.toString())
            .join('\n');
      }
    }

    throw Exception(mensagem);
  }

  static Future<dynamic> get(
    String caminho, {
    bool autenticado = true,
  }) async {
    final response = await http
        .get(
          Uri.parse('${ApiConfig.baseUrl}$caminho'),
          headers: await _headers(autenticado: autenticado),
        )
        .timeout(ApiConfig.timeout);

    return _tratarResposta(response);
  }

  static Future<dynamic> post(
    String caminho,
    Map<String, dynamic> dados, {
    bool autenticado = true,
  }) async {
    final response = await http
        .post(
          Uri.parse('${ApiConfig.baseUrl}$caminho'),
          headers: await _headers(autenticado: autenticado),
          body: jsonEncode(dados),
        )
        .timeout(ApiConfig.timeout);

    return _tratarResposta(response);
  }

  static Future<dynamic> put(
    String caminho,
    Map<String, dynamic> dados,
  ) async {
    final response = await http
        .put(
          Uri.parse('${ApiConfig.baseUrl}$caminho'),
          headers: await _headers(),
          body: jsonEncode(dados),
        )
        .timeout(ApiConfig.timeout);

    return _tratarResposta(response);
  }

  static Future<dynamic> patch(
    String caminho,
    Map<String, dynamic> dados,
  ) async {
    final response = await http
        .patch(
          Uri.parse('${ApiConfig.baseUrl}$caminho'),
          headers: await _headers(),
          body: jsonEncode(dados),
        )
        .timeout(ApiConfig.timeout);

    return _tratarResposta(response);
  }

  static Future<dynamic> delete(String caminho) async {
    final response = await http
        .delete(
          Uri.parse('${ApiConfig.baseUrl}$caminho'),
          headers: await _headers(),
        )
        .timeout(ApiConfig.timeout);

    return _tratarResposta(response);
  }
}
