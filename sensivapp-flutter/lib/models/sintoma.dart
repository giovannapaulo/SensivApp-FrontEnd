class Sintoma {
  final int id;
  final int nivel;
  final String gravidade;
  final String anotacoes;
  final String origem;
  final DateTime? data;

  Sintoma({
    required this.id,
    required this.nivel,
    required this.gravidade,
    required this.anotacoes,
    required this.origem,
    this.data,
  });

  factory Sintoma.fromJson(Map<String, dynamic> json) {
    final nivel = int.tryParse('${json['nivel_sobrecarga']}') ?? 1;

    return Sintoma(
      id: int.tryParse('${json['id_registro']}') ?? 0,
      nivel: nivel,
      gravidade: (json['gravidade'] ?? _gravidade(nivel)).toString(),
      anotacoes: (json['anotacoes_diario'] ?? '').toString(),
      origem: (json['origem_registro'] ?? 'manual').toString(),
      data: json['data_hora'] == null
          ? null
          : DateTime.tryParse(json['data_hora'].toString()),
    );
  }

  static String _gravidade(int nivel) {
    if (nivel <= 2) return 'Leve';
    if (nivel == 3) return 'Moderado';
    return 'Grave';
  }
}
