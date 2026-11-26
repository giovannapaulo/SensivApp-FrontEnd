
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import 'api_service.dart';
import '../core/api_config.dart';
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

  static Future<Usuario> atualizarFotoPerfil({
    required Uint8List imagem,
    required int idUsuario,
    String extensao = 'jpg',
  }) async {
    final extensaoLimpa = extensao.toLowerCase().replaceAll('.', '');

    final tiposMime = {
      'jpg': 'image/jpeg',
      'jpeg': 'image/jpeg',
      'png': 'image/png',
      'webp': 'image/webp',
    };

    final mimeType = tiposMime[extensaoLimpa];

    if (mimeType == null) {
      throw Exception('Formato de imagem não suportado.');
    }

    final nomeArquivo =
        '$idUsuario-${DateTime.now().millisecondsSinceEpoch}.$extensaoLimpa';

    final caminho = 'fotos-perfil/$nomeArquivo';

    final urlUpload = Uri.parse(
      '${ApiConfig.supabaseUrl}/storage/v1/object/'
      '${ApiConfig.supabaseBucket}/$caminho',
    );

    final respostaUpload = await http.post(
      urlUpload,
      headers: {
        'apikey': ApiConfig.supabasePublishableKey,
        'Content-Type': mimeType,
        'x-upsert': 'true',
      },
      body: imagem,
    );

    if (respostaUpload.statusCode < 200 ||
        respostaUpload.statusCode >= 300) {
      throw Exception(
        'Não foi possível enviar a foto ao Supabase: '
        '${respostaUpload.body}',
      );
    }

    final urlPublica =
        '${ApiConfig.supabaseUrl}/storage/v1/object/public/'
        '${ApiConfig.supabaseBucket}/$caminho';

    final respostaApi = await ApiService.patch(
      '/auth/me/foto',
      {'url_foto': urlPublica},
    );

    return Usuario.fromJson(
      Map<String, dynamic>.from(respostaApi),
    );
  }

  static Future<void> logout() async {
    await ApiService.removeToken();
  }
}
