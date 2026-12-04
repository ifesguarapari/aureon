# Contribuir com Aureon

Leia AGENTS.md, a constituição e a especificação ativa. Atualize requisitos e critérios de aceitação antes de mudar comportamento. Registre hipóteses e fontes; não confunda regras do jogo com afirmações históricas.

## GitFlow

- `main`: versões publicáveis; `develop`: integração.
- Para a issue #1: `feature/issue/1`, derivada de develop. Outras issues seguem `feature/issue/<n>`; a ligação aparece também na spec/PR.
- `release/<versão>` parte de develop; após validação, integrar em main e develop. A tag `v<versão>` identifica o commit final em main.
- `hotfix/<versão>` parte de main e retorna para main e develop.
- Não rebasear histórico compartilhado nem descartar arquivos alheios. A integração remota e publicação são passos próprios.

## Commits e versões

Conventional Commits com Commitizen Python: `cz commit`. Exemplos: `feat(economy): validate local purchases`, `fix(save): preserve completed orders`, `docs(sdd): record balance assumptions`.

SemVer 2.0.0, fonte principal `[tool.commitizen].version` em pyproject.toml; `version_files` sincroniza `config/version` do Godot. CHANGELOG.md acompanha releases. O padrão de `cz bump` cria commit e tag: não usar automaticamente em develop/release antes da integração final.

Procedimento de release:

1. Criar release a partir de develop. Calcular próximo número com `cz bump --dry-run` e revisar impacto e changelog.
2. Preparar versão/CHANGELOG com `cz bump --files-only`; revisar diff e commitar com mensagem convencional. Esse modo não deve criar tag antecipada.
3. Executar checks e build; PR para main. Após integração, criar `vX.Y.Z` no commit final de main e reintegrar em develop.
4. Anexar artefato Web validado à release quando a publicação for solicitada. Não alterar save schema automaticamente ao mudar versão do app.

O workflow Release and deploy é acionado por tags vMAJOR.MINOR.PATCH. Verifica tag anotada, versão e presença do commit em main, reutiliza Quality and Web, gera ZIP/manifesto/checksum, implanta Pages e publica a release somente após a implantação. O ambiente github-pages permite main e tags v*. Não criar uma tag antes da integração da release em main. Em falha parcial, inspecionar o job e repetir apenas os jobs que falharam; não recriar ou mover uma tag publicada.

A CI usa os SHAs reais base/head de PR e before/after de push, fetch-depth 0, ignora merges e o commit raiz legado. Branches recém-criadas verificam histórico não merge, exceto raiz. Tags de release não geram bump recursivo: o workflow valida branches, sem automação de push/tag. Eventos de GitHub Actions originados por GITHUB_TOKEN têm restrições próprias; não depender deles para encadear uma release silenciosa.

## Qualidade

Instale hooks conforme README. Execute scripts/check.sh, exporte e teste a build afetada. Novas regras econômicas exigem testes de risco; edições cosméticas simples exigem inspeção visual, sem testes que apenas espelhem implementação. Não adicionar scripts de rede em runtime. Validar YAML/TOML/SVG, formato, IDs, saldo e retomada.

Manter Godot 4.7.2, Compatibility e ausência de threads. Recursos visuais e parâmetros em .tscn/.tres quando aplicável. Código snake_case e classes PascalCase. Comentários em português explicam decisões. SVGs editáveis e áudio com método/origem/licença rastreáveis.
