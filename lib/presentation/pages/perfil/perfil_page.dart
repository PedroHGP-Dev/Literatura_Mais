import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/theme/colors.dart';
import '../../../data/repositories/progresso_repository.dart';
import '../../widgets/salvar_progresso.dart';

class PerfilPage extends StatelessWidget {
  const PerfilPage({super.key, required this.progresso});

  final ProgressoRepository progresso;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.colorScaffold,
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'Perfil',
          style: TextStyle(fontSize: 20, fontStyle: FontStyle.italic),
        ),
        actions: [
          IconButton(
            tooltip: 'Editar perfil',
            icon: const Icon(Icons.edit),
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => _EditarPerfil(progresso: progresso),
            ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: progresso,
        builder: (context, _) {
          final historico = progresso.historico;
          final conquistas = progresso.conquistas;
          final foto = progresso.foto;
          final salvas = progresso.salvas.length;
          final modulos = progresso.modulos.length;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Center(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.avatarBorder, width: 2),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(3),
                    child: CircleAvatar(
                      radius: 46,
                      backgroundColor: AppColors.secondary,
                      foregroundColor: AppColors.purpleLight,
                      backgroundImage: foto == null ? null : MemoryImage(foto),
                      child: foto == null
                          ? const Icon(Icons.person, size: 42)
                          : null,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                progresso.nome.isEmpty ? 'Perfil local' : progresso.nome,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 24,
                  fontStyle: FontStyle.italic,
                ),
              ),
              if (progresso.bio.isNotEmpty)
                Text(
                  progresso.bio,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.textSecondary),
                ),
              Card(
                child: ListTile(
                  leading: const Icon(Icons.flag_outlined),
                  title: Text(
                    progresso.objetivo?.rotulo ?? 'Objetivo a definir',
                  ),
                  subtitle: Text('${progresso.metaDiaria} questões por dia'),
                ),
              ),
              Card(
                child: ListTile(
                  title: Text('${historico.length} atividades de estudo'),
                  subtitle: Text(
                    '${salvas == 1 ? '1 obra salva' : '$salvas obras salvas'} · '
                    '${modulos == 1 ? '1 módulo concluído' : '$modulos módulos concluídos'}',
                  ),
                ),
              ),
              Card(
                child: Column(
                  children: [
                    ListTile(title: Text('Conquistas (${conquistas.length})')),
                    if (conquistas.isEmpty)
                      const ListTile(title: Text('Nenhuma conquista ainda.')),
                    for (final conquista in conquistas)
                      ListTile(
                        leading: const Icon(Icons.emoji_events),
                        title: Text(conquista.titulo),
                        subtitle: Text(conquista.regra),
                      ),
                  ],
                ),
              ),
              const Card(child: ListTile(title: Text('Histórico de estudo'))),
              if (historico.isEmpty)
                const Card(
                  child: ListTile(title: Text('Nenhuma atividade registrada.')),
                ),
              for (final item in historico.reversed)
                Card(child: _Atividade(item: item)),
            ],
          );
        },
      ),
    );
  }
}

class _Atividade extends StatelessWidget {
  const _Atividade({required this.item});

  final RegistroEstudo item;

  @override
  Widget build(BuildContext context) {
    final tipo = switch (item.tipo) {
      TipoEstudo.movimento => 'Ficha do movimento',
      TipoEstudo.obra => 'Ficha da obra',
      TipoEstudo.simulado => 'Simulado concluído',
      TipoEstudo.modulo => 'Módulo concluído',
    };
    final data = MaterialLocalizations.of(
      context,
    ).formatShortDate(item.data.toLocal());
    final resultado = item.resultado;
    return ListTile(
      title: Text(item.titulo),
      subtitle: Text(
        '$tipo · $data'
        '${resultado == null ? '' : ' · ${resultado.acertos}/${resultado.total} acertos'}',
      ),
    );
  }
}

class _EditarPerfil extends StatefulWidget {
  const _EditarPerfil({required this.progresso});

  final ProgressoRepository progresso;

  @override
  State<_EditarPerfil> createState() => _EditarPerfilState();
}

class _EditarPerfilState extends State<_EditarPerfil> {
  late final _nome = TextEditingController(text: widget.progresso.nome);
  late final _bio = TextEditingController(text: widget.progresso.bio);
  late Uint8List? _foto = widget.progresso.foto;
  late ObjetivoEstudo? _objetivo = widget.progresso.objetivo;
  late int _meta = widget.progresso.metaDiaria;
  bool _ocupado = false;

  @override
  void dispose() {
    _nome.dispose();
    _bio.dispose();
    super.dispose();
  }

  Future<void> _selecionarFoto() async {
    setState(() => _ocupado = true);
    await salvarProgresso(context, () async {
      final arquivo = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 400,
        maxHeight: 400,
        imageQuality: 80,
      );
      if (arquivo == null) return;
      final bytes = await arquivo.readAsBytes();
      if (mounted) setState(() => _foto = bytes);
    });
    if (mounted) setState(() => _ocupado = false);
  }

  Future<void> _salvar() async {
    setState(() => _ocupado = true);
    final salvo = await salvarProgresso(
      context,
      () => widget.progresso.editarPerfil(
        _nome.text.trim(),
        _bio.text.trim(),
        _foto,
        objetivo: _objetivo,
        metaDiaria: _meta,
      ),
    );
    if (!mounted) return;
    setState(() => _ocupado = false);
    if (salvo) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Editar perfil'),
      scrollable: true,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(
            radius: 32,
            backgroundImage: _foto == null ? null : MemoryImage(_foto!),
            child: _foto == null ? const Icon(Icons.person) : null,
          ),
          TextButton(
            onPressed: _ocupado ? null : _selecionarFoto,
            child: const Text('Escolher foto'),
          ),
          TextField(
            controller: _nome,
            decoration: const InputDecoration(labelText: 'Nome ou apelido'),
          ),
          TextField(
            controller: _bio,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Bio'),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<ObjetivoEstudo>(
            initialValue: _objetivo,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Objetivo'),
            items: [
              for (final objetivo in ObjetivoEstudo.values)
                DropdownMenuItem(value: objetivo, child: Text(objetivo.rotulo)),
            ],
            onChanged: _ocupado
                ? null
                : (valor) => setState(() => _objetivo = valor),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<int>(
            initialValue: _meta,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Meta diária'),
            items: [
              for (final meta in ProgressoRepository.metasDiarias)
                DropdownMenuItem(
                  value: meta,
                  child: Text('$meta questões por dia'),
                ),
            ],
            onChanged: _ocupado
                ? null
                : (valor) => setState(() => _meta = valor!),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _ocupado ? null : _salvar,
          child: const Text('Salvar'),
        ),
      ],
    );
  }
}
