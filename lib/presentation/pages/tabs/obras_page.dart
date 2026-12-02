import 'package:flutter/material.dart';
import '../../../core/theme/colors.dart';
import '../../../data/repositories/catalogo_repository.dart';
import '../../../domain/models/movimento_literario.dart';
import '../../../domain/models/obra.dart';

import '../../../data/repositories/progresso_repository.dart';
import '../../widgets/salvar_progresso.dart';

class ObrasPage extends StatefulWidget {
  const ObrasPage({
    super.key,
    required this.catalogo,
    required this.progresso,
    required this.alterarFiltroSalvas,
    this.movimentoInicial,
    this.somenteSalvas = false,
  });

  final CatalogoRepository catalogo;
  final ProgressoRepository progresso;
  final bool somenteSalvas;
  final ValueChanged<bool> alterarFiltroSalvas;
  final MovimentoLiterario? movimentoInicial;

  @override
  State<ObrasPage> createState() => _ObrasPageState();
}

class _ObrasPageState extends State<ObrasPage> {
  List<Obra> _todasObras = [];
  late String _movimentoSelecionado = widget.movimentoInicial?.nome ?? 'Todos';
  bool _isLoading = true;
  bool _erroCatalogo = false;
  String _busca = '';

  final List<String> _movimentosFiltro = const [
    'Todos',
    'Trovadorismo',
    'Humanismo',
    'Quinhentismo',
    'Classicismo',
    'Barroco',
    'Arcadismo',
    'Romantismo',
    'Naturalismo',
    'Realismo',
    'Parnasianismo',
    'Simbolismo',
    'Pré-Modernismo',
    'Modernismo',
    'Contemporâneo',
  ];

  @override
  void initState() {
    super.initState();
    _carregarObras();
  }

  Future<void> _carregarObras() async {
    try {
      final obras = await widget.catalogo.listarObras();
      if (!mounted) return;
      setState(() {
        _todasObras = obras;

        _erroCatalogo = false;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _erroCatalogo = true;
        _isLoading = false;
      });
    }
  }

  String _normalizar(String texto) {
    const acentos = 'áàâãäéèêëíìîïóòôõöúùûüç';
    const letras = 'aaaaaeeeeiiiiooooouuuuc';
    return texto.trim().toLowerCase().replaceAllMapped(
      RegExp('[$acentos]'),
      (match) => letras[acentos.indexOf(match[0]!)],
    );
  }

  List<Obra> get _obrasFiltradas {
    final busca = _normalizar(_busca);
    final salvas = widget.somenteSalvas ? widget.progresso.salvas : null;
    return _todasObras.where((obra) {
      final movimentoCorresponde =
          _movimentoSelecionado == 'Todos' ||
          obra.movimentoId ==
              (_movimentoSelecionado == widget.movimentoInicial?.nome
                  ? widget.movimentoInicial!.id
                  : MovimentoLiterario.idDoNome(_movimentoSelecionado));
      return (salvas == null || salvas.contains(obra.id)) &&
          movimentoCorresponde &&
          (_normalizar(obra.titulo).contains(busca) ||
              _normalizar(obra.autor).contains(busca));
    }).toList();
  }

  void _abrirObra(Obra obra) {
    final progresso = widget.progresso;
    salvarProgresso(
      context,
      () => progresso.registrar(TipoEstudo.obra, obra.id, obra.titulo),
    );
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: const Text('Ficha da obra'),
            actions: [
              ListenableBuilder(
                listenable: progresso,
                builder: (context, _) {
                  final salva = progresso.salvas.contains(obra.id);
                  return Tooltip(
                    message: salva ? 'Remover dos salvos' : 'Salvar obra',
                    child: TextButton.icon(
                      icon: Icon(
                        salva ? Icons.bookmark : Icons.bookmark_border,
                      ),
                      label: Text(salva ? 'Salva' : 'Salvar'),
                      onPressed: () => salvarProgresso(
                        context,
                        () => progresso.alternarSalva(obra.id),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                obra.titulo,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${obra.autor} · ${obra.movimento} · ${obra.seculo}',
                style: const TextStyle(color: AppColors.purpleLight),
              ),
              const SizedBox(height: 24),
              const Text(
                'Resumo',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                obra.resumo,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  height: 1.5,
                ),
              ),
              if (obra.focoNarrativo.isNotEmpty)
                _FichaCard(
                  titulo: 'Foco narrativo',
                  conteudo: Text(obra.focoNarrativo),
                ),
              if (obra.personagensPrincipais.isNotEmpty)
                _FichaCard(
                  titulo: 'Personagens e figuras principais',
                  conteudo: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (final personagem in obra.personagensPrincipais)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: personagem.nome,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                if (personagem.papel.isNotEmpty)
                                  TextSpan(text: ' · ${personagem.papel}'),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              if (obra.temasCentrais.isNotEmpty)
                _FichaCard(
                  titulo: 'Temas centrais',
                  conteudo: Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      for (final tema in obra.temasCentrais)
                        Chip(label: Text(tema)),
                    ],
                  ),
                ),
              if (obra.dicaProva.isNotEmpty)
                _FichaCard(
                  titulo: 'Dica de prova',
                  conteudo: Text(obra.dicaProva),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final obrasExibidas = _obrasFiltradas;

    return Scaffold(
      backgroundColor: AppColors.colorScaffold,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.somenteSalvas ? 'Obras Salvas' : 'Obras Literárias',
                    style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                  Text(
                    '${obrasExibidas.length} ${obrasExibidas.length == 1 ? 'OBRA' : 'OBRAS'}',
                    style: const TextStyle(
                      color: AppColors.accent,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              TextField(
                onChanged: (texto) => setState(() => _busca = texto),
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: const InputDecoration(
                  hintText: 'Busque por obra ou autor',
                  hintStyle: TextStyle(color: AppColors.textSecondary),
                  prefixIcon: Icon(
                    Icons.search,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Wrap(
                  spacing: 8.0,
                  runSpacing: 8.0,
                  children: [
                    FilterChip(
                      label: const Text('Salvas'),
                      labelStyle: TextStyle(
                        color: widget.somenteSalvas
                            ? AppColors.primary
                            : AppColors.textSecondary,
                        fontSize: 12,
                      ),
                      selected: widget.somenteSalvas,
                      selectedColor: AppColors.accent,
                      backgroundColor: AppColors.secondary,
                      showCheckmark: false,
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      visualDensity: VisualDensity.compact,
                      side: BorderSide(
                        color: widget.somenteSalvas
                            ? AppColors.accent
                            : Colors.white12,
                      ),
                      onSelected: widget.alterarFiltroSalvas,
                    ),
                    ..._movimentosFiltro.map((movimento) {
                      final bool isSelected =
                          _movimentoSelecionado == movimento;
                      return ChoiceChip(
                        label: Text(
                          movimento,
                          style: TextStyle(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.textSecondary,
                            fontSize: 12,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                        selected: isSelected,
                        selectedColor: AppColors.accent,
                        backgroundColor: AppColors.secondary,
                        showCheckmark: false,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        visualDensity: VisualDensity.compact,
                        side: BorderSide(
                          color: isSelected ? AppColors.accent : Colors.white12,
                        ),
                        onSelected: (selected) {
                          if (selected) {
                            setState(() {
                              _movimentoSelecionado = movimento;
                            });
                          }
                        },
                      );
                    }),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              Expanded(
                child: _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.accent,
                        ),
                      )
                    : _erroCatalogo
                    ? Center(
                        child: TextButton(
                          onPressed: _carregarObras,
                          child: const Text(
                            'Falha ao carregar. Tentar novamente',
                          ),
                        ),
                      )
                    : obrasExibidas.isEmpty
                    ? const Center(
                        child: Text(
                          'Nenhuma obra encontrada com esses filtros.',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      )
                    : RefreshIndicator(
                        color: AppColors.accent,
                        backgroundColor: AppColors.secondary,
                        onRefresh: _carregarObras,
                        child: ListView.builder(
                          itemCount: obrasExibidas.length,
                          itemBuilder: (context, index) {
                            return _buildObraCard(obrasExibidas[index]);
                          },
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildObraCard(Obra obra) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14.0),
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        color: AppColors.secondary,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCoverPlaceholder(),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      obra.seculo,
                      style: const TextStyle(
                        color: AppColors.accent,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white10,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        obra.movimento,
                        style: const TextStyle(
                          color: AppColors.purpleLight,
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  obra.titulo,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                Text(
                  obra.autor,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  obra.resumo,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.textSecondary.withValues(alpha: 0.8),
                    fontSize: 11.5,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => _abrirObra(obra),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(50, 20),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'VER FICHA',
                          style: TextStyle(
                            color: AppColors.accent,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(width: 2),
                        Icon(
                          Icons.chevron_right,
                          color: AppColors.accent,
                          size: 16,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCoverPlaceholder() {
    return Container(
      width: 70,
      height: 105,
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white12),
      ),
      child: const Center(
        child: Icon(Icons.menu_book, color: AppColors.textSecondary, size: 28),
      ),
    );
  }
}

class _FichaCard extends StatelessWidget {
  const _FichaCard({required this.titulo, required this.conteudo});

  final String titulo;
  final Widget conteudo;

  @override
  Widget build(BuildContext context) {
    final textos = Theme.of(context).textTheme;
    return Card(
      margin: const EdgeInsets.only(top: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(titulo, style: textos.titleMedium),
            const SizedBox(height: 8),
            DefaultTextStyle(
              style: textos.bodyLarge!.copyWith(height: 1.5),
              child: conteudo,
            ),
          ],
        ),
      ),
    );
  }
}
