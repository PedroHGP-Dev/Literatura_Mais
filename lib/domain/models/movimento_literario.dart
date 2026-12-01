class MovimentoLiterario {
  const MovimentoLiterario({
    required this.id,
    required this.nome,
    required this.periodo,
    this.descricao = '',
  });

  final String id;
  final String nome;
  final String periodo;
  final String descricao;

  factory MovimentoLiterario.fromJson(Map<String, dynamic> json) {
    final nome = json['nome'] as String;
    return MovimentoLiterario(
      id: json['id'] as String? ?? idDoNome(nome),
      nome: nome,
      periodo: json['periodo'] as String,
      descricao: json['descricao'] as String? ?? '',
    );
  }

  static String idDoNome(String nome) =>
      Uri.encodeComponent(nome.trim().toLowerCase());

  Map<String, dynamic> toJson() => {
    'id': id,
    'nome': nome,
    'periodo': periodo,
    'descricao': descricao,
  };
}
