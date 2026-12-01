import 'package:flutter/material.dart';
import '../../../core/services/book_cover_service.dart';
import '../../../core/theme/colors.dart';
import '../../../data/repositories/catalogo_repository.dart';
import '../../../domain/models/obra.dart';

class ObrasPage extends StatefulWidget {
  const ObrasPage({super.key, required this.catalogo});

  final CatalogoRepository catalogo;

  @override
  State<ObrasPage> createState() => _ObrasPageState();
}

class _ObrasPageState extends State<ObrasPage> {
  List<Obra> _todasObras = [];
  String _movimentoSelecionado = 'Todos';
  bool _isLoading = true;
  bool _erroCatalogo = false;
  String _busca = '';
  final Map<Obra, Future<String?>> _capas = {};

  final List<String> _movimentosFiltro = const [
    'Todos',
    'Quinhentismo',
    'Humanismo',
    'Barroco',
    'Arcadismo',
    'Romantismo',
    'Naturalismo',
    'Realismo',
    'Pré-Modernismo',
    'Modernismo',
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
        _capas.clear();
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
    return _todasObras.where((obra) {
      final movimentoCorresponde =
          _movimentoSelecionado == 'Todos' ||
          _normalizar(obra.movimento) == _normalizar(_movimentoSelecionado);
      return movimentoCorresponde &&
          (_normalizar(obra.titulo).contains(busca) ||
              _normalizar(obra.autor).contains(busca));
    }).toList();
  }

  void _abrirObra(Obra obra) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(title: const Text('Ficha da obra')),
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
                  const Text(
                    'Obras Literárias',
                    style: TextStyle(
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
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Wrap(
                  spacing: 8.0,
                  runSpacing: 8.0,
                  children: _movimentosFiltro.map((movimento) {
                    final bool isSelected = _movimentoSelecionado == movimento;
                    return ChoiceChip(
                      label: Text(
                        movimento,
                        style: TextStyle(
                          color: isSelected
                              ? Colors.white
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
                  }).toList(),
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
          FutureBuilder<String?>(
            future: _capas.putIfAbsent(
              obra,
              () => BookCoverService.fetchCoverUrl(obra.titulo, obra.autor),
            ),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Container(
                  width: 70,
                  height: 105,
                  decoration: BoxDecoration(
                    color: Colors.white10,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: AppColors.accent,
                        strokeWidth: 2,
                      ),
                    ),
                  ),
                );
              }

              if (snapshot.hasData &&
                  snapshot.data != null &&
                  snapshot.data!.isNotEmpty) {
                return ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    snapshot.data!,
                    width: 70,
                    height: 105,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return _buildCoverPlaceholder();
                    },
                  ),
                );
              }

              return _buildCoverPlaceholder();
            },
          ),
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
