import 'dart:convert';

import 'package:flutter/services.dart';

import '../../domain/models/questao.dart';

class QuestoesRepository {
  QuestoesRepository({AssetBundle? assets}) : _assets = assets ?? rootBundle;

  final AssetBundle _assets;

  Future<List<Questao>> listarQuestoes() async {
    final conteudo = await _assets.loadString('assets/data/questoes.json');
    final registros = jsonDecode(conteudo) as List<dynamic>;
    final ordensPorMovimento = <String, int>{};
    return [
      for (final registro in registros.cast<Map<String, dynamic>>())
        _lerQuestao(registro, ordensPorMovimento),
    ];
  }

  Questao _lerQuestao(
    Map<String, dynamic> registro,
    Map<String, int> ordensPorMovimento,
  ) {
    final movimentoId = registro['movimentoId'] as String;
    final ordem = ordensPorMovimento.update(
      movimentoId,
      (valor) => valor + 1,
      ifAbsent: () => 1,
    );
    // O banco anterior usava esta ordem dentro de cada movimento.
    final idLegado = '$movimentoId-${ordem.toString().padLeft(3, '0')}';
    return Questao.fromJson(registro, idLegado: idLegado);
  }
}
