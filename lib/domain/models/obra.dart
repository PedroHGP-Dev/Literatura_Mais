import 'movimento_literario.dart';

class Obra {
  const Obra({
    required this.id,
    required this.titulo,
    required this.autor,
    required this.seculo,
    required this.movimentoId,
    required this.movimento,
    required this.resumo,
  });

  final String id;
  final String titulo;
  final String autor;
  final String seculo;
  final String movimentoId;
  final String movimento;
  final String resumo;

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
  };
}
