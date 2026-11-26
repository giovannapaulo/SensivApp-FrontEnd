import '../models/conteudo.dart';
import 'api_service.dart';

class FavoritoService {
  static Future<List<Conteudo>> listarArtigos() async {
    final resposta = await ApiService.get('/artigos/favoritos/meus');
    return _converter(resposta, 'artigo');
  }

  static Future<List<Conteudo>> listarSons() async {
    final resposta = await ApiService.get('/sons/favoritos/meus');
    return _converter(resposta, 'som');
  }

  static Future<List<Conteudo>> listarMeditacoes() async {
    final resposta = await ApiService.get('/meditacoes/favoritos/meus');
    return _converter(resposta, 'meditacao');
  }

  static Future<void> favoritar(String tipo, int id) async {
    final caminho = _caminho(tipo, id);
    await ApiService.post('$caminho/favorito', {});
  }

  static Future<void> desfavoritar(String tipo, int id) async {
    final caminho = _caminho(tipo, id);
    await ApiService.delete('$caminho/favorito');
  }

  static String _caminho(String tipo, int id) {
    switch (tipo) {
      case 'artigo':
        return '/artigos/$id';
      case 'som':
        return '/sons/$id';
      case 'meditacao':
        return '/meditacoes/$id';
      default:
        throw Exception('Tipo de favorito inválido.');
    }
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
