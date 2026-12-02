import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/theme/colors.dart';
import '../../../data/repositories/progresso_repository.dart';
import '../../../domain/models/movimento_literario.dart';

class EstatisticasPage extends StatelessWidget {
  const EstatisticasPage({
    super.key,
    required this.progresso,
    required this.movimentos,
  });

  final ProgressoRepository progresso;
  final Future<List<MovimentoLiterario>> movimentos;

  @override
  Widget build(BuildContext context) {
    final desempenho = progresso.desempenho;
    final acertos = desempenho.values.fold(
      0,
      (soma, item) => soma + item.acertos,
    );
    final total = desempenho.values.fold(0, (soma, item) => soma + item.total);
    final concluidos = progresso.modulos;
    return FutureBuilder<List<MovimentoLiterario>>(
      future: movimentos,
      builder: (context, snapshot) {
        final lista = snapshot.data ?? [];
        final modulos = lista
            .where((item) => concluidos.contains(item.id))
            .length;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _MetaDeHoje(progresso: progresso),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Progresso geral',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    Text('$modulos de ${lista.length} módulos concluídos'),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: lista.isEmpty ? 0 : modulos / lista.length,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      progresso.salvas.length == 1
                          ? '1 obra salva'
                          : '${progresso.salvas.length} obras salvas',
                    ),
                    Text('$total questões respondidas'),
                    Text(
                      '$acertos acertos · ${total == 0 ? 0 : (100 * acertos / total).round()}% de aproveitamento',
                    ),
                  ],
                ),
              ),
            ),
            Card(
              child: Column(
                children: [
                  const ListTile(title: Text('Desempenho por movimento')),
                  if (snapshot.hasError)
                    const ListTile(title: Text('Movimentos indisponíveis.'))
                  else if (!snapshot.hasData)
                    const LinearProgressIndicator()
                  else
                    for (final movimento in lista)
                      ListTile(
                        title: Text(movimento.nome),
                        subtitle: Text(
                          '${desempenho[movimento.id]?.acertos ?? 0} acertos em '
                          '${desempenho[movimento.id]?.total ?? 0} questões',
                        ),
                        trailing: concluidos.contains(movimento.id)
                            ? const Icon(
                                Icons.check_circle,
                                color: AppColors.accent,
                                semanticLabel: 'Módulo concluído',
                              )
                            : null,
                      ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _MetaDeHoje extends StatefulWidget {
  const _MetaDeHoje({required this.progresso});

  final ProgressoRepository progresso;

  @override
  State<_MetaDeHoje> createState() => _MetaDeHojeState();
}

class _MetaDeHojeState extends State<_MetaDeHoje> {
  Timer? _viradaDoDia;

  @override
  void initState() {
    super.initState();
    _acompanharDia();
  }

  void _acompanharDia() {
    final agora = DateTime.now();
    final amanha = DateTime(agora.year, agora.month, agora.day + 1);
    _viradaDoDia = Timer(amanha.difference(agora), () {
      setState(() {});
      _acompanharDia();
    });
  }

  @override
  void dispose() {
    _viradaDoDia?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final feitas = widget.progresso.respostasNaData(DateTime.now());
    final meta = widget.progresso.metaDiaria;
    final rotulo = '$feitas de $meta questões respondidas hoje';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Meta de hoje', style: Theme.of(context).textTheme.titleLarge),
            Text(rotulo),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: feitas.clamp(0, meta) / meta,
              semanticsLabel: rotulo,
            ),
            if (feitas >= meta) ...[
              const SizedBox(height: 8),
              const Text('Meta atingida!'),
            ],
          ],
        ),
      ),
    );
  }
}
