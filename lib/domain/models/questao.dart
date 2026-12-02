class Questao {
  const Questao({
    required this.id,
    required this.movimentoId,
    required this.movimento,
    required this.enunciado,
    required this.alternativas,
    required this.correta,
    required this.explicacao,
  });

  final String id;
  final String movimentoId;
  final String? movimento;
  final String enunciado;
  final List<String> alternativas;
  final int correta;
  final String explicacao;

  factory Questao.fromJson(
    Map<String, dynamic> json, {
    required String idLegado,
  }) => Questao(
    id: json['id'] as String? ?? idLegado,
    movimentoId: json['movimentoId'] as String,
    movimento: json['movimento'] as String?,
    enunciado: json['enunciado'] as String,
    alternativas: List<String>.from(json['alternativas'] as List),
    correta: (json['corretaIndex'] ?? json['correta']) as int,
    explicacao: json['explicacao'] as String,
  );
}
