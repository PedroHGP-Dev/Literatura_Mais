# Implementação do Literatura+

O plano da Fase 4 define quatro áreas principais: Início com linha do tempo, Obras, Estatísticas e Questões. O perfil e o menu lateral completam a navegação. A sequência abaixo mantém essas telas e conecta cada uma a dados verificáveis.

## Ponto de retomada

- A aba Obras já tem busca por título ou autor, filtros por movimento e fichas. Ela usa `CatalogoRepository` e os modelos em `lib/domain/models/`. O repositório consulta a coleção `obras` quando o Firebase está configurado. A cópia local tem 24 obras e funciona sem Firebase.
- O build web, a análise estática e o teste de busca e abertura de ficha passaram após a integração. Uma consulta direta à coleção no Firestore retornou `teste_firestore_01`, a obra **O Cortiço (Teste Nuvem)**. Sua exibição pela interface do Chrome ainda precisa ser confirmada.
- A configuração local **Literatura+ (Firebase Web)** pode ser usada com F5 no VS Code. Em outro clone, recrie a configuração local com os valores do app Web conforme a seção Catálogo remoto.
- Início, Questões, Estatísticas e Perfil ainda exibem dados demonstrativos. O app ainda não tem autenticação funcional nem persistência de progresso. O build Android segue pendente porque o SDK Android não foi localizado nesta máquina.

## Próxima sessão

1. No Chrome, abra Obras e busque **Teste Nuvem**. Abra a ficha para confirmar a leitura remota. Execute também sem os parâmetros Firebase e confirme que o catálogo local abre.
2. Implemente a linha do tempo em um recorte pequeno. Defina os movimentos e a ordem cronológica, relacione cada um às obras por `movimentoId` e abra uma ficha de movimento a partir do Início. Valide o conteúdo e as classificações com o professor orientador.
3. Ligue a ficha do movimento à aba Obras com o filtro já selecionado. Verifique um movimento com obras e outro sem obras cadastradas. Rode a análise e teste o fluxo de navegação.
4. Depois, implemente o quiz por movimento e registre tentativas reais. Use esse histórico como base para substituir os números do protótipo. Defina o modo convidado e a autenticação antes de sincronizar o progresso entre dispositivos.

## Roteiro

| Etapa | Entrega | Critério de aceite |
| --- | --- | --- |
| 1. Acervo | Busca por título ou autor combinada com filtro por movimento, fichas com os resumos existentes e tratamento de falha do catálogo. | Encontrar uma obra, abrir sua ficha e retornar sem perder a busca. |
| 2. Linha do tempo | Movimentos em ordem cronológica com contexto, características, autores e obras relacionadas. | Abrir um movimento e navegar para suas obras. Validar conteúdo e classificação com o professor orientador. |
| 3. Questões | Banco autoral por movimento, alternativas, explicação da resposta e resultado ao concluir. | Concluir uma sessão e registrar o resultado por movimento. Dimensionar o simulado conforme o banco disponível. |
| 4. Progresso e perfil | Histórico persistente, obras salvas, acertos, conclusão de módulos e conquistas calculadas com regras explícitas. | Reabrir o app e encontrar os dados salvos. Exibir estado inicial com zero atividade. |
| 5. Mídia e serviços online | Miniaulas, imagens de autores, autenticação e ranking, conforme materiais e infraestrutura disponíveis. | Validar fontes e permissões de uso. Validar conta e ranking com dados de usuários reais em um ambiente de teste. |

A ficha inicial exibe título, autoria, período, movimento e resumo do catálogo fornecido. Análise de personagens, foco narrativo e tópicos de prova entram com a revisão pedagógica do acervo. Os números demonstrativos das outras abas ainda pertencem ao protótipo.

## Catálogo remoto

O app usa o catálogo local quando executado sem configuração Firebase. Para testar o Firestore no Chrome, registre um app Web no projeto Firebase, crie o banco e publique os documentos na coleção `obras`. Cada documento deve conter `titulo`, `autor`, `seculo`, `movimento` e `resumo` como texto. Use o ID estável da obra como ID do documento e inclua `movimentoId` quando disponível. As regras do ambiente de teste devem permitir a leitura das obras publicadas pelo app e reservar escritas para a administração do catálogo.

Na raiz do projeto, substitua os valores pelos dados da configuração do app Web correspondente.

```powershell
flutter run -d chrome `
  --dart-define=FIREBASE_API_KEY=CHAVE_DO_APP_WEB `
  --dart-define=FIREBASE_APP_ID=ID_DO_APP_WEB `
  --dart-define=FIREBASE_PROJECT_ID=ID_DO_PROJETO `
  --dart-define=FIREBASE_MESSAGING_SENDER_ID=ID_DO_REMETENTE
```

Para outras plataformas, use os valores do app Firebase registrado para a plataforma correspondente. Para verificar a origem remota, abra uma obra publicada no Firestore que ainda não consta no JSON local.

As áreas novas podem ser organizadas em `lib/features/<funcionalidade>/`, com interface e acesso a dados separados conforme a necessidade. O tema compartilhado fica em `lib/core/theme/`. Os dados de conteúdo ficam em `assets/data/`. Antes de integrar uma etapa, rodar `flutter analyze`, `flutter test` e verificar o fluxo na plataforma afetada.
