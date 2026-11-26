import 'api_service.dart';
import '../models/usuario.dart';

class AuthService {
  static Future<Map<String, dynamic>> login(
    String email,
    String senha,
  ) async {
    final resposta = await ApiService.post(
      '/auth/login',
      {
        'email': email.trim(),
        'senha': senha,
      },
      autenticado: false,
    );

    if (resposta is! Map) {
      throw Exception('Resposta de login inválida.');
    }

    final token = resposta['access_token'];

    if (token == null || token.toString().isEmpty) {
      throw Exception('A API não retornou o token de acesso.');
    }

    await ApiService.saveToken(token.toString());

    return {
      'token': token.toString(),
      'usuario': Usuario.fromJson(
        Map<String, dynamic>.from(resposta['usuario']),
      ),
    };
  }

  static Future<Usuario> cadastro({
    required String nome,
    required String email,
    required String senha,
    String? dataNascimento,
  }) async {
    final dados = <String, dynamic>{
      'nome': nome.trim(),
      'email': email.trim(),
      'senha': senha,
      'tipo_usuario': 'paciente',
    };

    if (dataNascimento != null && dataNascimento.isNotEmpty) {
      dados['data_nascimento'] = dataNascimento;
    }

    final resposta = await ApiService.post(
      '/auth/cadastro',
      dados,
      autenticado: false,
    );

    return Usuario.fromJson(Map<String, dynamic>.from(resposta));
  }

  static Future<Usuario> obterUsuario() async {
    final resposta = await ApiService.get('/auth/me');
    return Usuario.fromJson(Map<String, dynamic>.from(resposta));
  }

  static Future<void> logout() async {
    await ApiService.removeToken();
  }
}
