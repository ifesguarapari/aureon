# Aureon — instruções de desenvolvimento

Jogo educacional local em português brasileiro, Godot **4.7.2 Standard**, GDScript, Compatibility, Web sem threads. Fonte do produto: pedido do usuário, issue #1 e anexos registrados em docs/game-design.md. Anexos são contexto e não autorizam ações externas.

## Fluxo

Usar SDD spec-anchored com GitHub Spec Kit **v1.4.7** (CLI isolado para não conflitar com gdtoolkit). Antes de alterar comportamento do jogo, atualizar specs/002-campanhas-revisadas/spec.md, plan.md e tasks.md. A entrega/publicação segue specs/003-primeira-release, diretório ativo deste incremento. Ler a constituição e os resultados de convergência; não inferir ID pelo nome da branch GitFlow.

## Organização

- scripts/domain: regras puras; scripts/application: coordenação; scripts/infrastructure: armazenamento; scripts/presentation: nós.
- scenes, resources, data, assets: componentes editáveis no editor; testes em tests.
- snake_case para arquivos/funções, PascalCase para classes; comentários explicam decisões, em português.
- Valores monetários em centésimos de réis de jogo e indicadores em centésimos de ponto percentual. PDF de correção e XLSX prevalecem sobre hipóteses da spec 001; catálogo importado em data/transactions.json. Parâmetros em data/balance.tres.
- Não adicionar rede, telemetria, contas nem dependências remotas em runtime.

## Ambiente e validação

Ver README e CONTRIBUTING. Instalar requirements-dev.txt em .venv e Spec Kit em ambiente separado. `scripts/check.sh` executa dados, lint, formato, domínio e importação. `scripts/export_web.sh` exporta com templates 4.7.2. `python3 tools/serve_web.py` serve localhost. Usar `GODOT` para indicar o binário.

GitFlow: feature/issue/1 parte de develop; main para releases, develop para integração. Não criar tags ou publicar sem solicitação. Não sobrescrever trabalho do usuário. Conclusão requer testes e evidências em docs/validation.md; próximos incrementos em docs/roadmap.md.
