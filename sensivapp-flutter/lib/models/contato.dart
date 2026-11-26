class Contato {
  final int id;
  final String nome;
  final String telefone;
  final String parentesco;
  final bool principal;

  Contato({
    required this.id,
    required this.nome,
    required this.telefone,
    required this.parentesco,
    required this.principal,
  });

  factory Contato.fromJson(Map<String, dynamic> json) {
    return Contato(
      id: int.tryParse('${json['id_contato']}') ?? 0,
      nome: (json['nome'] ?? '').toString(),
      telefone: (json['telefone'] ?? '').toString(),
      parentesco: (json['parentesco'] ?? '').toString(),
      principal: json['principal'] == true,
    );
  }
}
