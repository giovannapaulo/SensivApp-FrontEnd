class Conteudo {
  final int id;
  final String titulo;
  final String descricao;
  final String conteudo;
  final String categoria;
  final String? imagemUrl;
  final String? audioUrl;
  final int? duracao;
  final String tipo;

  Conteudo({
    required this.id,
    required this.titulo,
    this.descricao = '',
    this.conteudo = '',
    this.categoria = '',
    this.imagemUrl,
    this.audioUrl,
    this.duracao,
    required this.tipo,
  });

  factory Conteudo.fromJson(
    Map<String, dynamic> json, {
    required String tipo,
  }) {
    return Conteudo(
      id: _numero(
        json['id_artigo'] ??
            json['id_som'] ??
            json['id_meditacao'] ??
            json['id_dica'],
      ),
      titulo: (json['titulo'] ?? '').toString(),
      descricao: (json['descricao'] ?? json['resumo'] ?? '').toString(),
      conteudo: (json['conteudo'] ?? '').toString(),
      categoria: (json['categoria'] ?? '').toString(),
      imagemUrl: json['imagem_url']?.toString(),
      audioUrl: json['audio_url']?.toString(),
      duracao: json['duracao_segundos'] == null
          ? null
          : _numero(json['duracao_segundos']),
      tipo: tipo,
    );
  }

  static int _numero(dynamic valor) {
    if (valor is int) return valor;
    return int.tryParse('$valor') ?? 0;
  }
}
