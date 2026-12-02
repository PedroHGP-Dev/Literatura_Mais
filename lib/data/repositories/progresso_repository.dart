import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef ResultadoSimulado = ({int acertos, int total});

enum ObjetivoEstudo {
  enem('ENEM'),
  fuvest('Fuvest'),
  unicamp('Unicamp'),
  ensinoMedio('Ensino Médio');

  const ObjetivoEstudo(this.rotulo);

  final String rotulo;
}

enum TipoEstudo { movimento, obra, simulado, modulo }

class RegistroEstudo {
  const RegistroEstudo(
    this.tipo,
    this.id,
    this.titulo,
    this.data,
    this.resultado, {
    this.questoesAcertadas,
  });

  final TipoEstudo tipo;
  final String id;
  final String titulo;
  final DateTime data;
  final ResultadoSimulado? resultado;
  final Set<String>? questoesAcertadas;

  factory RegistroEstudo.fromJson(Map<String, dynamic> json) => RegistroEstudo(
    TipoEstudo.values.byName(json['tipo'] as String),
    json['id'] as String,
    json['titulo'] as String,
    DateTime.parse(json['data'] as String),
    json['total'] == null
        ? null
        : (acertos: json['acertos'] as int, total: json['total'] as int),
    questoesAcertadas: (json['questoesAcertadas'] as List?)
        ?.cast<String>()
        .toSet(),
  );

  Map<String, Object?> toJson() => {
    'tipo': tipo.name,
    'id': id,
    'titulo': titulo,
    'data': data.toIso8601String(),
    if (questoesAcertadas case final ids?) 'questoesAcertadas': ids.toList(),
    if (resultado case final valor?) ...{
      'acertos': valor.acertos,
      'total': valor.total,
    },
  };
}

class ProgressoRepository extends ChangeNotifier {
  static const _chave = 'progresso.v1';
  static const metasDiarias = [5, 10, 20];

  Future<void> _fila = Future.value();
  List<RegistroEstudo> _historico = [];
  Set<String> _salvas = {};
  Set<String> _errosPendentes = {};
  String _nome = '';
  String _bio = '';
  Uint8List? _foto;
  ObjetivoEstudo? _objetivo;
  int _metaDiaria = 5;
  String? _diaRespostas;
  int _respostasDoDia = 0;

  List<RegistroEstudo> get historico => List.unmodifiable(_historico);
  Set<String> get salvas => Set.unmodifiable(_salvas);
  Set<String> get errosPendentes => Set.unmodifiable(_errosPendentes);
  String get nome => _nome;
  String get bio => _bio;
  Uint8List? get foto => _foto;
  ObjetivoEstudo? get objetivo => _objetivo;
  int get metaDiaria => _metaDiaria;

  int respostasNaData(DateTime data) =>
      _diaRespostas == _chaveDia(data) ? _respostasDoDia : 0;

  static String _chaveDia(DateTime data) =>
      DateTime(data.year, data.month, data.day).toIso8601String();

  Set<String> get modulos => {
    for (final item in _historico)
      if (item.tipo == TipoEstudo.modulo) item.id,
  };

  double completudeMovimento(
    String movimentoId, {
    required Set<String> obras,
    required Set<String> questoes,
  }) {
    final vistas = <String>{};
    final acertadas = <String>{};
    var moduloLido = false;
    var melhorResultadoAntigo = 0;
    for (final registro in _historico) {
      if (registro.tipo == TipoEstudo.obra && obras.contains(registro.id)) {
        vistas.add(registro.id);
      }
      if (registro.questoesAcertadas case final ids?) {
        acertadas.addAll(ids.where(questoes.contains));
      }
      if (registro.id != movimentoId) continue;
      if (registro.tipo == TipoEstudo.modulo) moduloLido = true;
      if (registro.resultado case final resultado?
          when registro.questoesAcertadas == null &&
              resultado.acertos > melhorResultadoAntigo) {
        melhorResultadoAntigo = resultado.acertos;
      }
    }
    final acertos = acertadas.length.clamp(
      melhorResultadoAntigo.clamp(0, questoes.length),
      questoes.length,
    );
    return ((moduloLido ? 1 : 0) + vistas.length + acertos) /
        (1 + obras.length + questoes.length);
  }

  Map<String, ResultadoSimulado> get ultimosResultados => {
    for (final item in _historico) item.id: ?item.resultado,
  };

  Map<String, ResultadoSimulado> get desempenho {
    final totais = <String, ResultadoSimulado>{};
    for (final item in _historico) {
      if (item.resultado case final resultado?) {
        final anterior = totais[item.id] ?? (acertos: 0, total: 0);
        totais[item.id] = (
          acertos: anterior.acertos + resultado.acertos,
          total: anterior.total + resultado.total,
        );
      }
    }
    return totais;
  }

  List<({String titulo, String regra})> get conquistas => [
    if (_historico.isNotEmpty)
      (titulo: 'Primeiro estudo', regra: 'Registre uma atividade de estudo.'),
    if (_historico.any((item) => item.resultado != null))
      (titulo: 'Primeiro simulado', regra: 'Conclua um simulado.'),
    if (modulos.isNotEmpty)
      (titulo: 'Primeiro módulo', regra: 'Marque um módulo como concluído.'),
  ];

  Future<void> carregar() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    final dados = prefs.getString(_chave);
    if (dados == null) return;
    final json = jsonDecode(dados) as Map<String, dynamic>;
    _historico = (json['historico'] as List)
        .cast<Map<String, dynamic>>()
        .map(RegistroEstudo.fromJson)
        .toList();
    _salvas = (json['salvas'] as List).cast<String>().toSet();
    _errosPendentes =
        (json['errosPendentes'] as List?)?.cast<String>().toSet() ?? {};
    _nome = json['nome'] as String? ?? '';
    _bio = json['bio'] as String? ?? '';
    final foto = json['foto'] as String?;
    _foto = foto == null ? null : base64Decode(foto);
    _objetivo = ObjetivoEstudo.values
        .where((item) => item.name == json['objetivo'])
        .firstOrNull;
    final meta = json['metaDiaria'];
    _metaDiaria = metasDiarias.firstWhere(
      (item) => item == meta,
      orElse: () => 5,
    );
    _diaRespostas = json['diaRespostas'] as String?;
    _respostasDoDia = json['respostasDoDia'] as int? ?? 0;
    if (!json.containsKey('diaRespostas')) {
      final hoje = _chaveDia(DateTime.now());
      _diaRespostas = hoje;
      _respostasDoDia = _historico
          .where((item) => _chaveDia(item.data.toLocal()) == hoje)
          .fold(0, (total, item) => total + (item.resultado?.total ?? 0));
    }
  }

  Future<void> registrar(
    TipoEstudo tipo,
    String id,
    String titulo, {
    ResultadoSimulado? resultado,
    Set<String>? questoesAcertadas,
  }) => _enfileirar(() async {
    if (tipo == TipoEstudo.modulo && modulos.contains(id)) return;
    await _salvar(
      historico: [
        ..._historico,
        RegistroEstudo(
          tipo,
          id,
          titulo,
          DateTime.now().toUtc(),
          resultado,
          questoesAcertadas: questoesAcertadas,
        ),
      ],
    );
  });

  Future<void> alternarSalva(String id) => _enfileirar(() async {
    final salvas = {..._salvas};
    if (!salvas.remove(id)) salvas.add(id);
    await _salvar(salvas: salvas);
  });

  Future<void> registrarResposta(String id, {required bool acertou}) {
    final data = DateTime.now();
    return _enfileirar(() async {
      final erros = {..._errosPendentes};
      if (acertou) {
        erros.remove(id);
      } else {
        erros.add(id);
      }
      await _salvar(
        errosPendentes: erros,
        diaRespostas: _chaveDia(data),
        respostasDoDia: respostasNaData(data) + 1,
      );
    });
  }

  Future<void> editarPerfil(
    String nome,
    String bio,
    Uint8List? foto, {
    ObjetivoEstudo? objetivo,
    int? metaDiaria,
  }) => _enfileirar(
    () => _salvar(
      nome: nome,
      bio: bio,
      foto: foto,
      objetivo: objetivo,
      metaDiaria: metaDiaria,
    ),
  );

  Future<void> _enfileirar(Future<void> Function() gravar) {
    final operacao = _fila.then((_) => gravar());
    _fila = operacao.then<void>((_) {}, onError: (Object _) {});
    return operacao;
  }

  Future<void> _salvar({
    List<RegistroEstudo>? historico,
    Set<String>? salvas,
    Set<String>? errosPendentes,
    String? nome,
    String? bio,
    Uint8List? foto,
    ObjetivoEstudo? objetivo,
    int? metaDiaria,
    String? diaRespostas,
    int? respostasDoDia,
  }) async {
    final novoHistorico = historico ?? _historico;
    final novasSalvas = salvas ?? _salvas;
    final novosErros = errosPendentes ?? _errosPendentes;
    final novoNome = nome ?? _nome;
    final novaBio = bio ?? _bio;
    final novaFoto = foto ?? _foto;
    final novoObjetivo = objetivo ?? _objetivo;
    final novaMeta = metaDiaria ?? _metaDiaria;
    final novoDia = diaRespostas ?? _diaRespostas;
    final novasRespostas = respostasDoDia ?? _respostasDoDia;
    final salvo = await (await SharedPreferences.getInstance()).setString(
      _chave,
      jsonEncode({
        'historico': novoHistorico.map((item) => item.toJson()).toList(),
        'salvas': novasSalvas.toList(),
        'errosPendentes': novosErros.toList(),
        'nome': novoNome,
        'bio': novaBio,
        'foto': novaFoto == null ? null : base64Encode(novaFoto),
        'objetivo': novoObjetivo?.name,
        'metaDiaria': novaMeta,
        'diaRespostas': novoDia,
        'respostasDoDia': novasRespostas,
      }),
    );
    if (!salvo) throw StateError('Falha ao salvar o progresso.');
    _historico = novoHistorico;
    _salvas = novasSalvas;
    _errosPendentes = novosErros;
    _nome = novoNome;
    _bio = novaBio;
    _foto = novaFoto;
    _objetivo = novoObjetivo;
    _metaDiaria = novaMeta;
    _diaRespostas = novoDia;
    _respostasDoDia = novasRespostas;
    if (hasListeners) notifyListeners();
  }
}
