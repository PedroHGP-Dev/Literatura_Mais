import 'dart:async';

import 'package:flutter/material.dart';
import '../../../core/theme/colors.dart';
import '../../../data/repositories/catalogo_repository.dart';
import '../../../data/repositories/progresso_repository.dart';
import '../perfil/perfil_page.dart';
import '../../../data/repositories/questoes_repository.dart';
import '../../../domain/models/movimento_literario.dart';
import '../../../features/linha_do_tempo/inicio_page.dart';
import '../../../features/questoes/questoes_page.dart';
import '../tabs/obras_page.dart';
import '../tabs/estatisticas_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.catalogo, required this.questoes});

  final CatalogoRepository catalogo;
  final QuestoesRepository questoes;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _currentIndex = 0;
  MovimentoLiterario? _movimentoAcervo;
  late final _movimentos = widget.catalogo.listarMovimentos();
  late final _questoes = widget.questoes.listarQuestoes();
  late final _obrasLinhaDoTempo = widget.catalogo.listarObras();
  late final _dadosProgresso = (_obrasLinhaDoTempo, _questoes).wait;
  final _progresso = ProgressoRepository();
  late Future<void> _carregamento = _progresso.carregar();
  bool _somenteSalvas = false;

  @override
  void dispose() {
    _progresso.dispose();
    super.dispose();
  }

  void _abrirAcervo(MovimentoLiterario movimento) {
    setState(() {
      _movimentoAcervo = movimento;
      _somenteSalvas = false;
      _currentIndex = 1;
    });
  }

  void _abrirPerfil() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => PerfilPage(progresso: _progresso)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _carregamento,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: FilledButton(
                onPressed: () =>
                    setState(() => _carregamento = _progresso.carregar()),
                child: const Text(
                  'Falha ao carregar o progresso. Tentar novamente',
                ),
              ),
            ),
          );
        }
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return ListenableBuilder(listenable: _progresso, builder: _buildHome);
      },
    );
  }

  Widget _buildHome(BuildContext context, Widget? child) {
    final primeiroNome = _progresso.nome.split(' ').first;
    final tela = switch (_currentIndex) {
      0 => InicioPage(
        movimentos: _movimentos,
        obras: _obrasLinhaDoTempo,
        dadosProgresso: _dadosProgresso,
        abrirAcervo: _abrirAcervo,
        progresso: _progresso,
      ),
      1 => ObrasPage(
        catalogo: widget.catalogo,
        key: ValueKey(_movimentoAcervo?.id),
        movimentoInicial: _movimentoAcervo,
        somenteSalvas: _somenteSalvas,
        alterarFiltroSalvas: (selecionado) =>
            setState(() => _somenteSalvas = selecionado),
        progresso: _progresso,
      ),
      2 => EstatisticasPage(progresso: _progresso, movimentos: _movimentos),
      _ => QuestoesPage(
        movimentos: _movimentos,
        questoes: _questoes,
        progresso: _progresso,
      ),
    };

    return Scaffold(
      backgroundColor: AppColors.colorScaffold,
      appBar: AppBar(
        backgroundColor: AppColors.colorAppBar,
        elevation: 0,
        title: Text(
          primeiroNome.isEmpty
              ? 'Vamos estudar?'
              : 'Vamos estudar, $primeiroNome?',
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18,
            fontStyle: FontStyle.italic,
          ),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: AppColors.textPrimary),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(color: Colors.white24, height: 1.0),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: GestureDetector(
              onTap: _abrirPerfil,
              child: Container(
                padding: const EdgeInsets.all(1.5),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.avatarBorder, width: 1.0),
                ),
                child: CircleAvatar(
                  radius: 18,
                  backgroundImage: _progresso.foto == null
                      ? null
                      : MemoryImage(_progresso.foto!),
                  child: _progresso.foto == null
                      ? const Icon(Icons.person)
                      : null,
                ),
              ),
            ),
          ),
        ],
      ),
      drawer: _buildMenuDrawer(context),
      body: tela,
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: AppColors.primary,
        currentIndex: _currentIndex,
        selectedItemColor: AppColors.accent,
        unselectedItemColor: AppColors.textSecondary,
        type: BottomNavigationBarType.fixed,
        iconSize: 28,
        selectedFontSize: 12,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
        onTap: (index) {
          setState(() {
            if (index != _currentIndex || _somenteSalvas) {
              _movimentoAcervo = null;
            }
            _somenteSalvas = false;
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Início'),
          BottomNavigationBarItem(icon: Icon(Icons.menu_book), label: 'Obras'),
          BottomNavigationBarItem(
            icon: Icon(Icons.analytics),
            label: 'Estatísticas',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.quiz), label: 'Questões'),
        ],
      ),
    );
  }

  Widget _buildMenuDrawer(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.primary,
      child: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 8.0,
                vertical: 8.0,
              ),
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Fechar menu',
                    icon: const Icon(Icons.menu, color: AppColors.textPrimary),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  const Expanded(
                    child: Text(
                      'Menu',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            const Divider(color: Colors.white12, height: 1),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _buildMenuItem(
                    'Meu Perfil',
                    onTap: () {
                      Navigator.of(context).pop();
                      _abrirPerfil();
                    },
                  ),
                  _buildMenuItem(
                    'Obras Salvas',
                    onTap: () {
                      Navigator.of(context).pop();
                      setState(() {
                        _movimentoAcervo = null;
                        _somenteSalvas = true;
                        _currentIndex = 1;
                      });
                    },
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 24.0),
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.purpleLight, width: 2),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(17),
                  child: Image.asset(
                    'assets/images/icon.png',
                    width: 100,
                    height: 100,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem(String title, {required VoidCallback onTap}) {
    return Column(
      children: [
        ListTile(
          contentPadding: const EdgeInsets.symmetric(vertical: 6.0),
          title: Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 20,
              fontStyle: FontStyle.italic,
            ),
          ),
          onTap: onTap,
        ),
        const Divider(color: Colors.white12, height: 1),
      ],
    );
  }
}
