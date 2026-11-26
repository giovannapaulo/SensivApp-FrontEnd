import '../models/conteudo.dart';
import 'api_service.dart';

class ConteudoService {
  static Future<List<Conteudo>> listarArtigos() async {
    final resposta = await ApiService.get('/artigos/');
    return _converter(resposta, 'artigo');
  }

  static Future<Conteudo> buscarArtigo(int id) async {
    final resposta = await ApiService.get('/artigos/$id');
    return Conteudo.fromJson(
      Map<String, dynamic>.from(resposta),
      tipo: 'artigo',
    );
  }

  static Future<List<Conteudo>> listarDicas() async {
    final resposta = await ApiService.get(
      '/dicas/',
      autenticado: false,
    );

    return _converter(resposta, 'dica');
  }

  static Future<List<Conteudo>> listarSons() async {
    final resposta = await ApiService.get(
      '/sons/',
      autenticado: false,
    );

    return _converter(resposta, 'som');
  }

  static Future<List<Conteudo>> listarMeditacoes() async {
    final resposta = await ApiService.get(
      '/meditacoes/',
      autenticado: false,
    );

    return _converter(resposta, 'meditacao');
  }

  static List<Conteudo> _converter(dynamic resposta, String tipo) {
    if (resposta is! List) return [];

    return resposta
        .whereType<Map>()
        .map(
          (item) => Conteudo.fromJson(
            Map<String, dynamic>.from(item),
            tipo: tipo,
          ),
        )
        .toList();
  }
}
