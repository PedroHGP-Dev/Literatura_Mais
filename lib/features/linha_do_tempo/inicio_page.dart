import 'package:flutter/material.dart';

import '../../core/theme/colors.dart';
import '../../domain/models/movimento_literario.dart';
import '../../domain/models/obra.dart';
import '../../domain/models/questao.dart';

import '../../data/repositories/progresso_repository.dart';
import '../../presentation/widgets/salvar_progresso.dart';

class InicioPage extends StatelessWidget {
  const InicioPage({
    super.key,
    required this.movimentos,
    required this.obras,
    required this.dadosProgresso,
    required this.abrirAcervo,
    required this.progresso,
  });

  final Future<List<MovimentoLiterario>> movimentos;
  final Future<List<Obra>> obras;
  final Future<(List<Obra>, List<Questao>)> dadosProgresso;
  final ProgressoRepository progresso;
  final ValueChanged<MovimentoLiterario> abrirAcervo;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: dadosProgresso,
      builder: (context, dados) => FutureBuilder<List<MovimentoLiterario>>(
        future: movimentos,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('Não foi possível carregar os movimentos.'),
            );
          }
          final lista = snapshot.data;
          if (lista == null) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.accent),
            );
          }
          final modulos = progresso.modulos;
          final concluidos = lista.where((m) => modulos.contains(m.id)).length;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Linha do tempo',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: _IndicadorProgresso(
                    rotulo:
                        '$concluidos de ${lista.length} movimentos concluídos',
                    valor: lista.isEmpty ? 0 : concluidos / lista.length,
                  ),
                ),
              ),
              for (final movimento in lista)
                _cardMovimento(context, movimento, dados),
            ],
          );
        },
      ),
    );
  }

  Widget _cardMovimento(
    BuildContext context,
    MovimentoLiterario movimento,
    AsyncSnapshot<(List<Obra>, List<Questao>)> dados,
  ) {
    return Card(
      child: ListTile(
        title: Text(
          movimento.nome,
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontStyle: FontStyle.italic),
        ),
        subtitle: Text(
          '${movimento.periodo} · ${_rotuloCompletude(dados, movimento, progresso)}',
          style: const TextStyle(
            color: AppColors.purpleLight,
            fontSize: 11,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        trailing: const Icon(Icons.arrow_forward, size: 18),
        onTap: () {
          salvarProgresso(
            context,
            () => progresso.registrar(
              TipoEstudo.movimento,
              movimento.id,
              movimento.nome,
            ),
          );
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (context) => _FichaMovimento(
                movimento: movimento,
                progresso: progresso,
                obras: obras,
                dadosProgresso: dadosProgresso,
                abrirAcervo: () => abrirAcervo(movimento),
              ),
            ),
          );
        },
      ),
    );
  }
}

double _completude(
  (List<Obra>, List<Questao>) catalogo,
  MovimentoLiterario movimento,
  ProgressoRepository progresso,
) {
  final idsObras = catalogo.$1
      .where((obra) => obra.movimentoId == movimento.id)
      .map((obra) => obra.id)
      .toSet();
  final idsQuestoes = catalogo.$2
      .where((questao) => questao.movimentoId == movimento.id)
      .map((questao) => questao.id)
      .toSet();
  return progresso.completudeMovimento(
    movimento.id,
    obras: idsObras,
    questoes: idsQuestoes,
  );
}

String _rotuloCompletude(
  AsyncSnapshot<(List<Obra>, List<Questao>)> dados,
  MovimentoLiterario movimento,
  ProgressoRepository progresso,
) {
  final catalogo = dados.data;
  if (catalogo == null) {
    return dados.hasError ? 'Progresso indisponível' : 'Carregando progresso…';
  }
  return _percentual(_completude(catalogo, movimento, progresso));
}

String _percentual(double valor) => '${(valor * 100).floor()}% estudado';

class _IndicadorProgresso extends StatelessWidget {
  const _IndicadorProgresso({required this.rotulo, required this.valor});

  final String rotulo;
  final double valor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(rotulo, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: valor,
          color: AppColors.accent,
          semanticsLabel: rotulo,
        ),
      ],
    );
  }
}

class _FichaMovimento extends StatelessWidget {
  const _FichaMovimento({
    required this.movimento,
    required this.obras,
    required this.abrirAcervo,
    required this.progresso,
    required this.dadosProgresso,
  });

  final MovimentoLiterario movimento;
  final Future<List<Obra>> obras;
  final ProgressoRepository progresso;
  final VoidCallback abrirAcervo;
  final Future<(List<Obra>, List<Questao>)> dadosProgresso;

  @override
  Widget build(BuildContext context) {
    final titulo = Theme.of(context).textTheme.titleLarge;
    return Scaffold(
      appBar: AppBar(title: Text(movimento.nome)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(movimento.periodo, style: titulo),
          const SizedBox(height: 12),
          FutureBuilder(
            future: dadosProgresso,
            builder: (context, dados) {
              final catalogo = dados.data;
              if (catalogo == null) {
                return Text(_rotuloCompletude(dados, movimento, progresso));
              }
              return ListenableBuilder(
                listenable: progresso,
                builder: (context, _) {
                  final valor = _completude(catalogo, movimento, progresso);
                  return _IndicadorProgresso(
                    rotulo: _percentual(valor),
                    valor: valor,
                  );
                },
              );
            },
          ),
          const SizedBox(height: 16),
          Text('Ponto-Chave para Revisão Rápida', style: titulo),
          _cardRevisao('Contexto', [
            movimento.revisao['contexto'] ?? movimento.descricao,
          ]),
          _cardRevisao('Estilo', [
            if (movimento.revisao['estilo'] case final estilo?)
              estilo
            else
              ...movimento.caracteristicas,
          ]),
          _cardRevisao('Autores-Chave', [
            movimento.autores
                .map((autor) => autor.split(' — ').first)
                .join(' · '),
          ]),
          _cardRevisao(
            'Obras Obrigatórias',
            [
              if (movimento.revisao['obras'] case final obras?)
                ...obras.split(' · ')
              else
                'Consulte as obras relacionadas abaixo.',
            ],
            nota:
                'Obras de referência para revisar o movimento. Confira a lista exigida pelo seu edital.',
          ),
          const SizedBox(height: 8),
          ListenableBuilder(
            listenable: progresso,
            builder: (context, _) {
              final concluido = progresso.modulos.contains(movimento.id);
              return OutlinedButton(
                onPressed: concluido
                    ? null
                    : () => salvarProgresso(
                        context,
                        () => progresso.registrar(
                          TipoEstudo.modulo,
                          movimento.id,
                          movimento.nome,
                        ),
                      ),
                child: Text(
                  concluido
                      ? 'Movimento revisado'
                      : 'Marcar movimento como revisado',
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          Text('Contexto histórico', style: titulo),
          Text(movimento.descricao),
          const SizedBox(height: 16),
          Text('Características', style: titulo),
          for (final item in movimento.caracteristicas) Text('• $item'),
          const SizedBox(height: 16),
          Text('Autores', style: titulo),
          for (final autor in movimento.autores) Text('• $autor'),
          if (movimento.relevanciaProvas.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text('ENEM e vestibulares', style: titulo),
            Text(movimento.relevanciaProvas),
          ],
          const SizedBox(height: 16),
          Text('Obras relacionadas', style: titulo),
          FutureBuilder<List<Obra>>(
            future: obras,
            builder: (context, snapshot) {
              if (snapshot.hasError) return const Text('Acervo indisponível.');
              final lista = snapshot.data;
              if (lista == null) return const LinearProgressIndicator();
              final relacionadas = lista.where(
                (obra) => obra.movimentoId == movimento.id,
              );
              if (relacionadas.isEmpty) {
                return const Text(
                  'Nenhuma obra cadastrada para este movimento.',
                );
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final obra in relacionadas)
                    Text('• ${obra.titulo} — ${obra.autor}'),
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: () {
              Navigator.of(context).pop();
              abrirAcervo();
            },
            icon: const Icon(Icons.menu_book),
            label: const Text('Ver obras no acervo'),
          ),
        ],
      ),
    );
  }

  Widget _cardRevisao(String titulo, List<String> itens, {String? nota}) =>
      Card(
        child: ExpansionTile(
          title: Text(titulo),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: [
            for (final item in itens) Text(item),
            if (nota != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  nota,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              ),
          ],
        ),
      );
}
