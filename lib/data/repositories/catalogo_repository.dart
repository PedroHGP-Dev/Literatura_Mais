import 'dart:async';
import 'dart:convert';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';

import '../../domain/models/movimento_literario.dart';
import '../../domain/models/obra.dart';
import '../services/firestore_catalogo_service.dart';

class CatalogoRepository {
  CatalogoRepository({FirestoreCatalogoService? remoto, AssetBundle? assets})
    : _remoto = remoto,
      _assets = assets ?? rootBundle;

  final FirestoreCatalogoService? _remoto;
  final AssetBundle _assets;

  Future<List<MovimentoLiterario>> listarMovimentos() async {
    final conteudo = await _assets.loadString('assets/data/movimentos.json');
    final registros = jsonDecode(conteudo) as List<dynamic>;
    return registros
        .map(
          (registro) =>
              MovimentoLiterario.fromJson(registro as Map<String, dynamic>),
        )
        .toList()
      ..sort((a, b) {
        final ordem = a.ordem.compareTo(b.ordem);
        return ordem == 0 ? a.nome.compareTo(b.nome) : ordem;
      });
  }

  Future<List<Obra>> listarObras() async {
    final remoto = _remoto;
    if (remoto != null) {
      try {
        final registros = await remoto.listarObras();
        if (registros.isNotEmpty) {
          return registros.map(Obra.fromJson).toList();
        }
      } on FirebaseException {
        // A cópia local mantém o catálogo disponível quando a consulta falha.
      } on TimeoutException {
        // A conexão lenta segue o mesmo caminho da indisponibilidade.
      }
    }

    final conteudo = await _assets.loadString('assets/data/obras.json');
    final registros = jsonDecode(conteudo) as List<dynamic>;
    return registros
        .map((registro) => Obra.fromJson(registro as Map<String, dynamic>))
        .toList();
  }
}
