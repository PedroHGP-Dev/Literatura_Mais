import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:literatura_mais/app.dart';
import 'package:literatura_mais/data/repositories/catalogo_repository.dart';
import 'package:literatura_mais/data/repositories/questoes_repository.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'Carrega o formato anterior com o mesmo ID das questões atuais',
    () async {
      const caminho = 'assets/data/questoes.json';
      final atual = await QuestoesRepository().listarQuestoes();
      final registros =
          (jsonDecode(await rootBundle.loadString(caminho)) as List)
              .cast<Map<String, dynamic>>();
      for (final registro in registros) {
        registro
          ..remove('id')
          ..remove('movimento');
        registro['correta'] = registro.remove('corretaIndex');
      }
      final legado = await QuestoesRepository(
        assets: _AssetsDoTeste({caminho: jsonEncode(registros)}),
      ).listarQuestoes();
      expect(legado.map((q) => q.id), atual.map((q) => q.id));
      expect(legado.map((q) => q.correta), atual.map((q) => q.correta));
    },
  );
  test('O banco cobre a linha do tempo e usa os IDs do acervo', () async {
    final catalogo = CatalogoRepository();
    final movimentos = await catalogo.listarMovimentos();
    final obras = await catalogo.listarObras();
    final questoes = await QuestoesRepository().listarQuestoes();
    final ids = movimentos.map((movimento) => movimento.id).toSet();
    expect(ids.length, movimentos.length);
    expect(ids, hasLength(14));
    expect(obras.map((obra) => obra.movimentoId), everyElement(isIn(ids)));
    expect(questoes.map((questao) => questao.movimentoId).toSet(), ids);
    expect(
      questoes.map((questao) => questao.id).toSet(),
      hasLength(questoes.length),
    );
    final nomes = {
      for (final movimento in movimentos) movimento.id: movimento.nome,
    };
    expect(movimentos.map((m) => m.relevanciaProvas), everyElement(isNotEmpty));
    for (final movimento in movimentos) {
      for (final campo in ['contexto', 'estilo', 'obras']) {
        expect(movimento.revisao[campo], isNotEmpty, reason: movimento.nome);
      }
    }
    for (final id in ids) {
      expect(
        questoes
            .where(
              (questao) =>
                  questao.movimentoId == id &&
                  [4, 5].contains(questao.alternativas.length),
            )
            .length,
        greaterThanOrEqualTo(5),
        reason: id,
      );
    }
    final ordem = movimentos.map((movimento) => movimento.ordem).toList();
    expect(ordem, [...ordem]..sort());
    for (final questao in questoes) {
      expect(questao.movimento, nomes[questao.movimentoId]);
      expect(questao.alternativas.length, greaterThanOrEqualTo(2));
      expect(
        questao.correta,
        inInclusiveRange(0, questao.alternativas.length - 1),
      );
      expect(questao.explicacao, isNotEmpty);
    }
  });

  for (final (nome, mensagem) in [
    ('Humanismo', 'Auto da Barca do Inferno'),
    ('Quinhentismo', 'Nenhuma obra encontrada com esses filtros.'),
  ]) {
    testWidgets('Abre o acervo filtrado por $nome', (tester) async {
      await _carregarApp(tester);
      await tester.pumpAndSettle();
      await tester.tap(find.text(nome));
      await tester.pumpAndSettle();
      expect(find.text('Contexto'), findsOneWidget);
      expect(find.text('0% estudado'), findsOneWidget);
      await tester.scrollUntilVisible(find.text('Obras relacionadas'), 150);
      await tester.scrollUntilVisible(
        find.text('Ver obras no acervo').hitTestable(),
        150,
      );
      await tester.tap(find.text('Ver obras no acervo'));
      await tester.pumpAndSettle();
      expect(find.text(mensagem), findsOneWidget);
    });
  }

  testWidgets('Conclui um simulado e exibe seu resultado por movimento', (
    tester,
  ) async {
    final questoes = (await tester.runAsync(
      () => QuestoesRepository().listarQuestoes(),
    ))!.where((questao) => questao.movimentoId == 'humanismo').toList();
    final total = questoes.length;
    await _carregarApp(tester);
    await tester.pumpAndSettle();
    expect(find.text('0 de 14 movimentos concluídos'), findsOneWidget);
    await tester.tap(find.text('Estatísticas'));
    await tester.pumpAndSettle();
    expect(find.text('0 de 14 módulos concluídos'), findsOneWidget);
    expect(find.text('0 questões respondidas'), findsOneWidget);
    expect(find.text('0 obras salvas'), findsOneWidget);
    await tester.tap(find.text('Início'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Humanismo'));
    await tester.pumpAndSettle();
    expect(find.text('Ponto-Chave para Revisão Rápida'), findsOneWidget);
    await tester.tap(find.text('Contexto'));
    await tester.pumpAndSettle();
    expect(find.textContaining('A corte de Avis'), findsOneWidget);
    final concluir = find.text('Marcar movimento como revisado');
    await tester.scrollUntilVisible(concluir.hitTestable(), 150);
    await tester.tap(concluir);
    await tester.pumpAndSettle();
    expect(find.text('Movimento revisado'), findsOneWidget);
    final abrirAcervo = find.text('Ver obras no acervo');
    await tester.scrollUntilVisible(abrirAcervo.hitTestable(), 150);
    await tester.tap(abrirAcervo);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('VER FICHA').first);
    await tester.tap(find.text('VER FICHA').first);
    await tester.pumpAndSettle();
    expect(find.text('Foco narrativo'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Dica de prova'), 150);
    expect(find.text('Dica de prova'), findsOneWidget);
    await tester.tap(find.byTooltip('Salvar obra'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Remover dos salvos'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Questões'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Humanismo'));
    await tester.pumpAndSettle();
    for (final (indice, questao) in questoes.indexed) {
      expect(find.text('Questão ${indice + 1} de $total'), findsOneWidget);
      final alternativa = find.text(questao.alternativas[questao.correta]);
      await tester.scrollUntilVisible(alternativa, 150);
      await tester.tap(alternativa);
      await tester.pumpAndSettle();
      final explicacao = find.text(questao.explicacao);
      await tester.scrollUntilVisible(explicacao, 150);
      expect(explicacao, findsOneWidget);
      final avancar = find.text(
        indice + 1 == total ? 'Ver resultado' : 'Próxima questão',
      );
      await tester.scrollUntilVisible(avancar.hitTestable(), 150);
      await tester.tap(avancar);
      await tester.pumpAndSettle();
    }
    expect(find.text('$total de $total acertos'), findsOneWidget);
    await tester.tap(find.text('Voltar aos simulados'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Último resultado: $total/$total'),
      findsOneWidget,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await _carregarApp(tester);
    await tester.pumpAndSettle();
    expect(find.text('1 de 14 movimentos concluídos'), findsOneWidget);
    expect(find.textContaining('100% estudado'), findsOneWidget);
    await tester.tap(find.text('Estatísticas'));
    await tester.pumpAndSettle();
    expect(find.text('1 de 14 módulos concluídos'), findsOneWidget);
    expect(find.text('1 obra salva'), findsOneWidget);
    expect(find.text('$total acertos em $total questões'), findsOneWidget);

    await tester.tap(find.byType(CircleAvatar));
    await tester.pumpAndSettle();
    expect(find.text('4 atividades de estudo'), findsOneWidget);
    expect(find.text('1 obra salva · 1 módulo concluído'), findsOneWidget);
    expect(find.text('Conquistas (3)'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Obras Salvas'));
    await tester.pumpAndSettle();
    expect(find.text('1 OBRA'), findsOneWidget);
    await tester.tap(find.text('Salvas'));
    await tester.pumpAndSettle();
    expect(find.text('24 OBRAS'), findsOneWidget);
    await tester.tap(find.text('Salvas'));
    await tester.pumpAndSettle();
    expect(find.text('1 OBRA'), findsOneWidget);
    await tester.tap(find.text('VER FICHA'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Remover dos salvos'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('0 OBRAS'), findsOneWidget);
  });

  testWidgets('Salva o perfil e conta uma resposta antes de concluir', (
    tester,
  ) async {
    await _carregarApp(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(CircleAvatar));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Editar perfil'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Nome ou apelido'),
      'Dani',
    );
    await tester.ensureVisible(find.text('Objetivo'));
    await tester.tap(find.text('Objetivo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fuvest').last);
    await tester.pumpAndSettle();
    final meta = find.byType(DropdownButtonFormField<int>);
    await tester.ensureVisible(meta);
    await tester.tap(meta);
    await tester.pumpAndSettle();
    await tester.tap(find.text('10 questões por dia').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Salvar'));
    await tester.pumpAndSettle();
    expect(find.text('Dani'), findsOneWidget);
    expect(find.text('Fuvest'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Questões'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Humanismo'));
    await tester.pumpAndSettle();
    final alternativa = find.byType(ListTile).first;
    await tester.scrollUntilVisible(alternativa.hitTestable(), 100);
    await tester.tap(alternativa);
    await tester.pumpAndSettle();

    await tester.pumpWidget(const SizedBox.shrink());
    await _carregarApp(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Estatísticas'));
    await tester.pumpAndSettle();
    expect(find.text('1 de 10 questões respondidas hoje'), findsOneWidget);
    await tester.tap(find.byType(CircleAvatar));
    await tester.pumpAndSettle();
    expect(find.text('Dani'), findsOneWidget);
    expect(find.text('Fuvest'), findsOneWidget);
    expect(find.text('10 questões por dia'), findsOneWidget);
  });

  testWidgets('Sorteia dez movimentos e revisa o erro após reabrir', (
    tester,
  ) async {
    final banco = (await tester.runAsync(
      () => QuestoesRepository().listarQuestoes(),
    ))!;
    final mensagem = find.text('Parabéns! Você não tem erros pendentes.');
    await _carregarApp(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Questões'));
    await tester.pumpAndSettle();
    expect(mensagem, findsOneWidget);
    await tester.tap(find.text('Simulado Geral'));
    await tester.pumpAndSettle();
    final movimentos = <String>{};
    late final String enunciadoErrado;
    for (var numero = 1; numero <= 10; numero++) {
      expect(find.text('Questão $numero de 10'), findsOneWidget);
      final questao = banco.singleWhere(
        (item) => find.text(item.enunciado).evaluate().isNotEmpty,
      );
      expect(movimentos.add(questao.movimentoId), isTrue);
      if (numero == 1) enunciadoErrado = questao.enunciado;
      final indice = numero == 1
          ? (questao.correta + 1) % questao.alternativas.length
          : questao.correta;
      final resposta = find.text(questao.alternativas[indice]).hitTestable();
      await tester.scrollUntilVisible(resposta, 120);
      await tester.tap(resposta);
      await tester.pumpAndSettle();
      final feedback = find.text(
        numero == 1 ? 'Resposta incorreta' : 'Resposta correta',
      );
      await tester.scrollUntilVisible(feedback.hitTestable(), 120);
      expect(feedback, findsOneWidget);
      final avancar = find
          .text(numero == 10 ? 'Ver resultado' : 'Próxima questão')
          .hitTestable();
      await tester.scrollUntilVisible(avancar, 120);
      await tester.tap(avancar);
      await tester.pumpAndSettle();
    }
    expect(find.text('9 de 10 acertos'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await _carregarApp(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Questões'));
    await tester.pumpAndSettle();
    expect(find.text('1 questão para revisar'), findsOneWidget);
    await tester.tap(find.text('Revisar Meus Erros'));
    await tester.pumpAndSettle();
    expect(find.text('Questão 1 de 1'), findsOneWidget);
    expect(find.text(enunciadoErrado), findsOneWidget);
    final questao = banco.firstWhere(
      (item) => item.enunciado == enunciadoErrado,
    );
    final correta = find
        .text(questao.alternativas[questao.correta])
        .hitTestable();
    await tester.scrollUntilVisible(correta, 120);
    await tester.tap(correta);
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(mensagem, findsOneWidget);
  });
}

Future<void> _carregarApp(WidgetTester tester) async {
  final dados = await tester.runAsync(
    () async => {
      for (final arquivo in ['movimentos', 'obras', 'questoes'])
        'assets/data/$arquivo.json': await rootBundle.loadString(
          'assets/data/$arquivo.json',
          cache: false,
        ),
    },
  );
  final assets = _AssetsDoTeste(dados!);
  await tester.pumpWidget(
    MyApp(
      catalogo: CatalogoRepository(assets: assets),
      questoes: QuestoesRepository(assets: assets),
    ),
  );
}

class _AssetsDoTeste extends CachingAssetBundle {
  _AssetsDoTeste(this.dados);

  final Map<String, String> dados;

  @override
  Future<String> loadString(String key, {bool cache = true}) async =>
      dados[key]!;

  @override
  Future<ByteData> load(String key) => rootBundle.load(key);
}
