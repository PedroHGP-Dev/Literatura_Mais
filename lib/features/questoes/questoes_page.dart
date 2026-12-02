import 'package:flutter/material.dart';

import '../../core/theme/colors.dart';
import '../../domain/models/movimento_literario.dart';
import '../../domain/models/questao.dart';

import '../../data/repositories/progresso_repository.dart';
import '../../presentation/widgets/salvar_progresso.dart';

class QuestoesPage extends StatelessWidget {
  const QuestoesPage({
    super.key,
    required this.movimentos,
    required this.questoes,
    required this.progresso,
  });

  final Future<List<MovimentoLiterario>> movimentos;
  final Future<List<Questao>> questoes;
  final ProgressoRepository progresso;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: movimentos,
      builder: (context, catalogo) => FutureBuilder(
        future: questoes,
        builder: (context, banco) {
          if (catalogo.hasError || banco.hasError) {
            return const Center(
              child: Text('Não foi possível carregar as questões.'),
            );
          }
          final lista = catalogo.data;
          final todasQuestoes = banco.data;
          if (lista == null || todasQuestoes == null) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.accent),
            );
          }
          final erros = progresso.errosPendentes;
          final revisao = todasQuestoes
              .where((questao) => erros.contains(questao.id))
              .toList();
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: ListTile(
                  leading: const Icon(
                    Icons.shuffle,
                    color: AppColors.purpleLight,
                  ),
                  title: const Text('Simulado Geral'),
                  subtitle: const Text('Questões de diferentes movimentos'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: todasQuestoes.isEmpty
                      ? null
                      : () => _abrirSimulado(
                          context,
                          id: 'simulado-geral',
                          titulo: 'Simulado Geral',
                          lista: _sortear(todasQuestoes),
                        ),
                ),
              ),
              Card(
                child: ListTile(
                  leading: const Icon(
                    Icons.replay,
                    color: AppColors.purpleLight,
                  ),
                  title: const Text('Revisar Meus Erros'),
                  subtitle: Text(
                    revisao.isEmpty
                        ? 'Parabéns! Você não tem erros pendentes.'
                        : revisao.length == 1
                        ? '1 questão para revisar'
                        : '${revisao.length} questões para revisar',
                  ),
                  trailing: revisao.isEmpty
                      ? null
                      : const Icon(Icons.chevron_right),
                  onTap: revisao.isEmpty
                      ? null
                      : () => _abrirSimulado(
                          context,
                          id: 'revisao-de-erros',
                          titulo: 'Revisar Meus Erros',
                          lista: revisao,
                        ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Simulados por movimento',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              for (final movimento in lista)
                _card(
                  context,
                  movimento,
                  todasQuestoes
                      .where((questao) => questao.movimentoId == movimento.id)
                      .toList(),
                ),
            ],
          );
        },
      ),
    );
  }

  List<Questao> _sortear(List<Questao> banco) {
    final porMovimento = <String, List<Questao>>{};
    for (final questao in banco) {
      (porMovimento[questao.movimentoId] ??= []).add(questao);
    }
    final grupos = porMovimento.values.toList()..shuffle();
    final selecionadas = <Questao>[];
    final restantes = <Questao>[];
    for (final grupo in grupos.take(10)) {
      grupo.shuffle();
      selecionadas.add(grupo.first);
      restantes.addAll(grupo.skip(1));
    }
    restantes.shuffle();
    selecionadas.addAll(restantes.take(10 - selecionadas.length));
    selecionadas.shuffle();
    return selecionadas;
  }

  void _abrirSimulado(
    BuildContext context, {
    required String id,
    required String titulo,
    required List<Questao> lista,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => _SimuladoPage(
          titulo: titulo,
          questoes: lista,
          progresso: progresso,
          registrar: (resultado, acertadas) => progresso.registrar(
            TipoEstudo.simulado,
            id,
            titulo,
            resultado: resultado,
            questoesAcertadas: acertadas,
          ),
        ),
      ),
    );
  }

  Widget _card(
    BuildContext context,
    MovimentoLiterario movimento,
    List<Questao> lista,
  ) {
    final ultimo = progresso.ultimosResultados[movimento.id];
    final quantidade = lista.length == 1
        ? '1 questão'
        : '${lista.length} questões';
    return Card(
      child: ListTile(
        title: Text(movimento.nome),
        subtitle: Text(
          ultimo == null
              ? quantidade
              : '$quantidade · Último resultado: ${ultimo.acertos}/${ultimo.total}',
        ),
        trailing: const Icon(Icons.chevron_right),
        enabled: lista.isNotEmpty,
        onTap: lista.isEmpty
            ? null
            : () => _abrirSimulado(
                context,
                id: movimento.id,
                titulo: movimento.nome,
                lista: lista,
              ),
      ),
    );
  }
}

class _SimuladoPage extends StatefulWidget {
  const _SimuladoPage({
    required this.titulo,
    required this.questoes,
    required this.progresso,
    required this.registrar,
  });

  final String titulo;
  final List<Questao> questoes;
  final ProgressoRepository progresso;
  final Future<void> Function(ResultadoSimulado, Set<String>) registrar;

  @override
  State<_SimuladoPage> createState() => _SimuladoPageState();
}

class _SimuladoPageState extends State<_SimuladoPage> {
  int _indice = 0;
  final _acertadas = <String>{};
  int get _acertos => _acertadas.length;
  int? _resposta;

  Future<void> _responder(int alternativa) async {
    if (_salvando || _resposta != null) return;
    final questao = widget.questoes[_indice];
    final acertou = alternativa == questao.correta;
    setState(() {
      _resposta = alternativa;
      _salvando = true;
    });
    final salvo = await salvarProgresso(
      context,
      () => widget.progresso.registrarResposta(questao.id, acertou: acertou),
    );
    if (!mounted) return;
    setState(() {
      _salvando = false;
      if (!salvo) {
        _resposta = null;
      } else if (acertou) {
        _acertadas.add(questao.id);
      }
    });
  }

  bool _salvando = false;

  Future<void> _avancar() async {
    if (_indice + 1 == widget.questoes.length) {
      setState(() => _salvando = true);
      final salvo = await salvarProgresso(
        context,
        () => widget.registrar((
          acertos: _acertos,
          total: widget.questoes.length,
        ), Set.of(_acertadas)),
      );
      if (!mounted) return;
      setState(() => _salvando = false);
      if (!salvo) return;
    }
    setState(() {
      _indice++;
      _resposta = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.questoes.length;
    final estilo = Theme.of(context).textTheme;
    if (_indice == total) {
      return Scaffold(
        appBar: AppBar(title: const Text('Resultado do simulado')),
        body: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            Text(widget.titulo, style: estilo.headlineSmall),
            const SizedBox(height: 16),
            Text('$_acertos de $total acertos', style: estilo.headlineMedium),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Voltar aos simulados'),
            ),
          ],
        ),
      );
    }
    final questao = widget.questoes[_indice];
    final acertou = _resposta == questao.correta;
    final corFeedback = acertou ? AppColors.accent : AppColors.purpleLight;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.titulo),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(36),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Questão ${_indice + 1} de $total'),
                const SizedBox(height: 6),
                LinearProgressIndicator(
                  value: (_indice + 1) / total,
                  backgroundColor: AppColors.secondary,
                ),
              ],
            ),
          ),
        ),
      ),
      body: ListView(
        key: ValueKey(_indice),
        padding: const EdgeInsets.all(16),
        children: [
          Text(questao.enunciado, style: estilo.titleLarge),
          const SizedBox(height: 16),
          for (final (indice, alternativa) in questao.alternativas.indexed)
            Card(
              color: _resposta == indice
                  ? Color.alphaBlend(
                      corFeedback.withValues(alpha: 0.18),
                      AppColors.secondary,
                    )
                  : null,
              child: ListTile(
                title: Text(alternativa),
                trailing: _resposta == indice
                    ? Icon(
                        acertou
                            ? Icons.check_circle_outline
                            : Icons.cancel_outlined,
                        color: corFeedback,
                      )
                    : null,
                onTap: _resposta == null ? () => _responder(indice) : null,
              ),
            ),
          if (_resposta != null) ...[
            const SizedBox(height: 16),
            Text(
              acertou ? 'Resposta correta' : 'Resposta incorreta',
              style: estilo.titleMedium?.copyWith(color: corFeedback),
            ),
            Text(
              'Alternativa correta: ${questao.alternativas[questao.correta]}',
            ),
            Text(questao.explicacao),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _salvando ? null : _avancar,
              child: Text(
                _indice + 1 == total ? 'Ver resultado' : 'Próxima questão',
              ),
            ),
          ],
        ],
      ),
    );
  }
}
