
import '../models/contato.dart';
import 'api_service.dart';

class ContatoService {
  static Future<List<Contato>> listar() async {
    final resposta = await ApiService.get('/contatos-emergencia/');

    if (resposta is! List) return [];

    return resposta
        .whereType<Map>()
        .map(
          (item) => Contato.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }

  static Future<void> criar({
    required String nome,
    required String telefone,
    String parentesco = '',
    bool principal = false,
  }) async {
    await ApiService.post(
      '/contatos-emergencia/',
      {
        'nome': nome,
        'telefone': telefone,
        'parentesco': parentesco,
        'principal': principal,
      },
    );
  }

  static Future<void> atualizar({
    required int id,
    required String nome,
    required String telefone,
    String parentesco = '',
    bool principal = false,
  }) async {
    await ApiService.put(
      '/contatos-emergencia/$id',
      {
        'nome': nome,
        'telefone': telefone,
        'parentesco': parentesco,
        'principal': principal,
      },
    );
  }

  static Future<void> excluir(int id) async {
    await ApiService.delete('/contatos-emergencia/$id');
  }
}