# Implementação do Literatura+

O plano da Fase 4 define quatro áreas principais: Início com linha do tempo, Obras, Estatísticas e Questões. O perfil e o menu lateral completam a navegação. A sequência abaixo mantém essas telas e conecta cada uma a dados verificáveis.

## Execução e estado atual

Para adicionar questões, acrescente objetos ao array de `assets/data/questoes.json` com os campos `id`, `movimentoId`, `movimento`, `enunciado`, `alternativas`, `corretaIndex` e `explicacao`. Use um `id` único e permanente, copie o ID e o nome do movimento de `assets/data/movimentos.json` e informe as alternativas como uma lista de textos. O índice da resposta começa em zero (a primeira alternativa tem índice `0`). O simulado usa automaticamente todos os itens do movimento, sem ajustes no Dart.

Durante a atualização do app web, uma cópia em cache do banco anterior também pode ser lida. O repositório aceita o antigo campo `correta` e recompõe os IDs pela posição original da questão dentro do movimento.

Execute `flutter run -d chrome` na raiz. O app carrega o acervo, a linha do tempo e os simulados dos arquivos em `assets/data/`. O ponto de entrada usa o catálogo local e as obras têm um ícone local como capa. Para empacotar também o renderizador web localmente, use `flutter build web --no-web-resources-cdn`.

- **Obras** oferece busca, filtros por movimento e fichas para as 24 obras.
- **Início** reúne 14 movimentos em ordem cronológica. Cada ficha apresenta contexto, características, autores e obras relacionadas. O botão da ficha abre o acervo com o movimento selecionado.
- **Questões** oferece 81 questões autorais, incluindo cinco novas por movimento. O total de cada simulado vem do banco, e cada resposta tem uma explicação. O último resultado por movimento continua disponível ao reabrir o app.
- A revisão pedagógica das classificações e questões com o professor orientador segue pendente.

## Roteiro

| Etapa | Entrega | Critério de aceite |
| --- | --- | --- |
| 1. Acervo | Busca por título ou autor combinada com filtro por movimento, fichas com os resumos existentes e tratamento de falha do catálogo. | Encontrar uma obra, abrir sua ficha e retornar sem perder a busca. |
| 2. Linha do tempo | Movimentos em ordem cronológica com contexto, características, autores e obras relacionadas. | Abrir um movimento e navegar para suas obras. Validar conteúdo e classificação com o professor orientador. |
| 3. Questões | Banco autoral por movimento, alternativas, explicação da resposta e resultado ao concluir. | Concluir uma sessão e registrar o resultado por movimento. Dimensionar o simulado conforme o banco disponível. |
| 4. Progresso e perfil | Histórico persistente, obras salvas, acertos, conclusão de módulos e conquistas calculadas com regras explícitas. | Reabrir o app e encontrar os dados salvos. Exibir estado inicial com zero atividade. |
| 5. Mídia e serviços online | Miniaulas, imagens de autores, autenticação e ranking, conforme materiais e infraestrutura disponíveis. | Validar fontes e permissões de uso. Validar conta e ranking com dados de usuários reais em um ambiente de teste. |

A ficha inicial exibe título, autoria, período, movimento e resumo do catálogo fornecido. Análise de personagens, foco narrativo e tópicos de prova entram com a revisão pedagógica do acervo.

## Progresso local

O progresso começa zerado. O app usa SharedPreferences para guardar os dados neste navegador ou dispositivo. O Perfil permite editar nome, bio e foto localmente, sem exigir conta.

- O Perfil também guarda o objetivo de estudo e a meta de 5, 10 ou 20 questões por dia. A meta em Estatísticas usa o dia local e conta cada resposta salva, incluindo retentativas e sessões interrompidas.
- Os quatro cards de revisão rápida ficam na ficha de cada movimento. **Marcar movimento como revisado** registra a conclusão do módulo uma única vez e preserva as conclusões já salvas. Os títulos indicados nos cards são referências de estudo.
- O build web em HTTPS ou localhost prepara o cache offline no primeiro acesso. Depois que o service worker assume a página, o estudante pode reabrir o app sem rede. O renderizador, as fontes e o conteúdo são servidos localmente.

- O histórico registra a abertura de fichas de movimentos e obras, o término de simulados e a conclusão de módulos.
- O botão de marcador na ficha da obra alterna seu estado. A opção **Obras Salvas** no menu abre o acervo filtrado.
- Cada tentativa concluída soma seus acertos e questões respondidas ao movimento. A aba Questões mostra o último resultado de cada movimento.
- O módulo é concluído pelo botão da ficha do movimento. Cada módulo conta uma única vez para o progresso geral.
- Na Linha do tempo, o percentual individual divide a soma de um módulo marcado como lido, obras com ficha aberta e questões acertadas pelo total desses itens disponíveis no movimento. Cada obra e questão conta uma vez. Para tentativas antigas, que guardavam apenas totais, vale o maior número de acertos entre as tentativas antigas e a contagem de questões identificadas nas novas, limitado ao tamanho atual do banco do movimento.
- As conquistas são calculadas a partir do histórico salvo. **Primeiro estudo** é liberada pela primeira atividade, **Primeiro simulado** pelo primeiro simulado concluído e **Primeiro módulo** pela primeira conclusão marcada.

## Organização do conteúdo

Os arquivos `movimentos.json`, `obras.json` e `questoes.json` usam IDs estáveis para vincular o conteúdo. As interfaces da linha do tempo e dos simulados ficam em `lib/features/`, os modelos em `lib/domain/models/` e a leitura dos dados em `lib/data/repositories/`.

Antes de integrar uma etapa, rode `flutter analyze` e `flutter test`. Para verificar os fluxos no navegador, execute `flutter test --platform chrome`.

Nesta máquina, o executor de testes web retornou 404 para o CanvasKit. Os fluxos de navegação e conclusão do simulado foram verificados no Chrome com o build web servido localmente.

Na Etapa 4, o executor de testes web ficou parado no carregamento da suíte. No Chrome, com o build web servido localmente, foi possível confirmar o estado inicial zerado, concluir um módulo, salvar uma obra, concluir um simulado e recuperar o progresso após recarregar a página.

Na revisão do tema e do banco de questões, os cinco testes locais passaram. O executor web voltou a parar no carregamento. O build com o renderizador local abriu Linha do tempo, Questões, Estatísticas, Obras e Perfil no Chrome headless.

Na revisão da completude da Linha do tempo, `flutter analyze` e os cinco testes locais passaram. No Chrome headless, o build com renderizador local confirmou a ficha do movimento, o acervo filtrado e a recuperação da conclusão após recarregar. A suíte web parou no carregamento, e a abertura do simulado ficou sem confirmação no Chrome. O simulado completo passou na suíte local.

Depois do ajuste de compatibilidade, o Chrome headless carregou a lista de simulados e abriu a primeira questão do Humanismo com os dois formatos do banco servidos localmente. Os seis testes locais passaram.

No acabamento da Fase 4, `flutter analyze` passou sem apontamentos e os oito testes locais passaram. No Chrome headless, com viewport de 390 × 844, o build local reabriu com a rede desativada e permitiu navegar por Início, Obras, Questões, Estatísticas, Perfil e menu lateral. A revisão do Humanismo, a resposta a uma questão e a edição do perfil foram gravadas offline. O nome, o objetivo e a meta de 1 de 10 questões foram recuperados após recarregar. O navegador não registrou solicitações externas durante a verificação.
