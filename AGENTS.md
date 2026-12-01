# Literatura+

- Leia [docs/Implementacao.md](docs/Implementacao.md) para conhecer o estado atual, as instruções de execução e o próximo recorte de trabalho. O PDF da Fase 4 em `docs/` é a referência pedagógica.
- Trabalhe em etapas pequenas. Antes de editar, confira `git status --short` e preserve mudanças locais do usuário. Siga as aprovações solicitadas na conversa da etapa.
- Use os modelos de catálogo em `lib/domain/models/`. As telas acessam dados por repositórios em `lib/data/repositories/`. Mantenha o SDK do Firebase nos serviços de dados e na inicialização do app.
- Preserve a busca, os filtros, as fichas e a leitura do catálogo local. Use IDs estáveis para relacionar as obras e os movimentos.
- Mantenha arquivos locais de configuração do Firebase e do VS Code fora do Git. Use valores de exemplo na documentação. Faça alterações no projeto remoto ou publique dados somente com autorização.
- Antes de entregar uma mudança de código, rode `flutter analyze` e `flutter test`. Valide o fluxo no Chrome quando afetar a navegação ou o Firebase e registre limitações que impeçam a verificação.
