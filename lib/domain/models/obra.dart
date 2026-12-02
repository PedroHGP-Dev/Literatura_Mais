import 'movimento_literario.dart';

typedef Personagem = ({String nome, String papel});

class Obra {
  const Obra({
    required this.id,
    required this.titulo,
    required this.autor,
    required this.seculo,
    required this.movimentoId,
    required this.movimento,
    required this.resumo,
    this.focoNarrativo = '',
    this.personagensPrincipais = const [],
    this.temasCentrais = const [],
    this.dicaProva = '',
  });

  final String id;
  final String titulo;
  final String autor;
  final String seculo;
  final String movimentoId;
  final String movimento;
  final String resumo;
  final String focoNarrativo;
  final List<Personagem> personagensPrincipais;
  final List<String> temasCentrais;
  final String dicaProva;

  factory Obra.fromJson(Map<String, dynamic> json) {
    final titulo = json['titulo'] as String;
    final autor = json['autor'] as String;
    final movimento = json['movimento'] as String;
    return Obra(
      id: json['id'] as String? ?? _idDoCatalogoLocal(titulo, autor),
      titulo: titulo,
      autor: autor,
      seculo: json['seculo'] as String,
      movimentoId:
          json['movimentoId'] as String? ??
          MovimentoLiterario.idDoNome(movimento),
      movimento: movimento,
      resumo: json['resumo'] as String,
      focoNarrativo: (json['focoNarrativo'] as String? ?? '').trim(),
      personagensPrincipais: [
        for (final item in (json['personagensPrincipais'] as List? ?? []))
          if (item is Map &&
              item['nome'] is String &&
              (item['nome'] as String).trim().isNotEmpty)
            (
              nome: (item['nome'] as String).trim(),
              papel: (item['papel'] as String? ?? '').trim(),
            ),
      ],
      temasCentrais: (json['temasCentrais'] as List? ?? [])
          .whereType<String>()
          .map((tema) => tema.trim())
          .where((tema) => tema.isNotEmpty)
          .toList(),
      dicaProva: (json['dicaProva'] as String? ?? '').trim(),
    );
  }

  static String _idDoCatalogoLocal(String titulo, String autor) {
    final tituloCodificado = Uri.encodeComponent(titulo.trim().toLowerCase());
    final autorCodificado = Uri.encodeComponent(autor.trim().toLowerCase());
    return '$tituloCodificado:$autorCodificado';
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'titulo': titulo,
    'autor': autor,
    'seculo': seculo,
    'movimentoId': movimentoId,
    'movimento': movimento,
    'resumo': resumo,
    'focoNarrativo': focoNarrativo,
    'personagensPrincipais': [
      for (final personagem in personagensPrincipais)
        {'nome': personagem.nome, 'papel': personagem.papel},
    ],
    'temasCentrais': temasCentrais,
    'dicaProva': dicaProva,
  };
}
