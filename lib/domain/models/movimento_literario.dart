class MovimentoLiterario {
  const MovimentoLiterario({
    required this.id,
    required this.nome,
    required this.periodo,
    this.descricao = '',
    this.ordem = 0,
    this.caracteristicas = const [],
    this.autores = const [],
    this.relevanciaProvas = '',
    this.revisao = const {},
  });

  final String id;
  final String nome;
  final String periodo;
  final String descricao;
  final int ordem;
  final List<String> caracteristicas;
  final List<String> autores;
  final String relevanciaProvas;
  final Map<String, String> revisao;

  factory MovimentoLiterario.fromJson(Map<String, dynamic> json) {
    final nome = json['nome'] as String;
    return MovimentoLiterario(
      id: json['id'] as String? ?? idDoNome(nome),
      nome: nome,
      ordem: json['ordem'] as int? ?? 0,
      caracteristicas: List<String>.from(
        json['caracteristicas'] as List? ?? [],
      ),
      autores: List<String>.from(json['autores'] as List? ?? []),
      periodo: json['periodo'] as String,
      descricao: json['descricao'] as String? ?? '',
      relevanciaProvas: json['relevanciaProvas'] as String? ?? '',
      revisao: Map<String, String>.from(json['revisao'] as Map? ?? {}),
    );
  }

  static String idDoNome(String nome) =>
      Uri.encodeComponent(nome.trim().toLowerCase());

  Map<String, dynamic> toJson() => {
    'id': id,
    'nome': nome,
    'periodo': periodo,
    'descricao': descricao,
    'ordem': ordem,
    'caracteristicas': caracteristicas,
    'autores': autores,
    'relevanciaProvas': relevanciaProvas,
    'revisao': revisao,
  };
}
