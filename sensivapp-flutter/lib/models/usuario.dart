class Usuario {
  final int idUsuario;
  final String nome;
  final String email;
  final String tipoUsuario;
  final String? urlFoto;

  Usuario({
    required this.idUsuario,
    required this.nome,
    required this.email,
    required this.tipoUsuario,
    this.urlFoto,
  });

  factory Usuario.fromJson(Map<String, dynamic> json) {
    return Usuario(
      idUsuario: json['id_usuario'] is int
          ? json['id_usuario']
          : int.tryParse('${json['id_usuario']}') ?? 0,
      nome: json['nome'] ?? '',
      email: json['email'] ?? '',
      tipoUsuario: json['tipo_usuario'] ?? 'paciente',
      urlFoto: json['url_foto'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_usuario': idUsuario,
      'nome': nome,
      'email': email,
      'tipo_usuario': tipoUsuario,
      'url_foto': urlFoto,
    };
  }
}
