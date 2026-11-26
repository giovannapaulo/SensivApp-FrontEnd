
import '../models/sintoma.dart';
import 'api_service.dart';

class SintomaService {
  static Future<List<Sintoma>> listar() async {
    final resposta = await ApiService.get('/sintomas/');

    if (resposta is! List) return [];

    return resposta
        .whereType<Map>()
        .map(
          (item) => Sintoma.fromJson(
            Map<String, dynamic>.from(item),
          ),
        )
        .toList();
  }

  static Future<Sintoma> criar({
    required int nivel,
    required String anotacoes,
    String origem = 'manual',
  }) async {
    final resposta = await ApiService.post(
      '/sintomas/',
      {
        'nivel_sobrecarga': nivel,
        'anotacoes_diario': anotacoes,
        'origem_registro': origem,
      },
    );

    return Sintoma.fromJson(Map<String, dynamic>.from(resposta));
  }

  static Future<void> atualizar({
    required int id,
    required int nivel,
    required String anotacoes,
  }) async {
    await ApiService.put(
      '/sintomas/$id',
      {
        'nivel_sobrecarga': nivel,
        'anotacoes_diario': anotacoes,
      },
    );
  }

  static Future<void> excluir(int id) async {
    await ApiService.delete('/sintomas/$id');
  }
}