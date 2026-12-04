# Aureon

Jogo educacional aberto sobre escolhas econômicas no Brasil Colônia, voltado aos anos finais do Ensino Fundamental. **Versão 0.3.0**, Godot **4.7.2 Standard**, GDScript, renderizador **Compatibility**, Web sem threads.

A revisão da [issue #1](https://github.com/ifesguarapari/aureon/issues/1) implementa quatro campanhas de 30 dias e as **120 transações da planilha revisada**. Escolha fazendeiro, ferreiro, alfaiate ou carpinteiro; acompanhe desejos, compradores no poço e mudanças econômicas. Fontes e comparação com o PDF/XLSX estão em [conformidade](docs/conformance-review.md).

## Jogar

Abra `project.godot` no Godot 4.7.2 e pressione **F6** na cena `scenes/main.tscn` ou **F5** para executar o projeto. A build gerada nesta execução fica em **builds/web/index.html**; os arquivos devem permanecer juntos. O exportador produz também versões gzip de WASM/PCK/JavaScript; o servidor local as entrega com Content-Encoding adequado. Hosts de produção devem habilitar compressão HTTP ou servir esses arquivos com os mesmos cabeçalhos.

```bash
python3 tools/serve_web.py --port 8060
```

Acesse **http://127.0.0.1:8060**. A primeira carga usa HTTP para obter os arquivos estáticos; o jogo não possui API, conta, telemetria ou comunicação de rede. O preset inclui PWA para cache local. Persistência Web em **IndexedDB**, banco `aureon-local`; depende da origem (host/porta), do perfil e da permissão do navegador. Limpar os dados do site apaga progresso e recorde. No desktop usa `user://aureon-save.json`.

- Antes de começar, escolha uma das quatro profissões. Todos começam com **25 réis**; o carteiro é NPC e apresenta as regras.
- **WASD / setas:** mover; **E:** conversar. **Compras:** escolha até cinco desejos acumulados e confirme. Compras aumentam somente bem-estar.
- **Vendas:** escolha uma intenção e aproxime-se do comprador no poço. Cada morador aguarda com até três intenções; pode adiar, sem recusar. Vendas consomem recursos pelo fator 1,5 da planilha.
- Confira preço de tabela, mercado, imposto, total e efeito antes de confirmar. Inflação de **20%** nas compras e vendas desde o dia 15; imposto de **10% por negociação** desde o dia 20. Sem tributo diário fixo.
- **Encerrar dia** conserva pendências. Recursos ou bem-estar em zero encerram a gestão; saldo zero permite continuar e buscar uma venda.
- **Ajustes:** volume, silêncio e efeitos reduzidos. **Caderno:** história, BNCC e mecânicas. O áudio começa após interação.

Saves do protótipo 0.1.0 não são convertidos para as novas campanhas. Antes de substituir, o original é arquivado no IndexedDB (`backup-schema-1`) ou no desktop (`aureon-save.json.schema-1.bak`). Preferências e recorde válido são preservados. Detalhes e interpretações em [ADR 003](docs/decisions/003-regras-revisadas.md).

## Preparar ferramentas

Python **3.14**, Git, ripgrep (`rg`), curl e unzip. Ferramentas diretas fixadas em requirements-dev.txt e resolução completa em requirements-dev.lock. Godot e templates devem ser exatamente **4.7.2**.

```bash
python3 -m venv .venv
.venv/bin/pip install -r requirements-dev.lock
source .venv/bin/activate
pre-commit install --hook-type pre-commit --hook-type commit-msg
scripts/setup_templates.sh
export GODOT=/caminho/para/Godot_v4.7.2-stable_linux.x86_64
scripts/check.sh
scripts/export_web.sh
pre-commit run --all-files
```

Templates são extraídos para `.tools/templates` e usados pelo preset versionado; não dependem da instalação global do editor. `scripts/check.sh` usa diretórios XDG temporários para isolar os saves dos testes e executa importação, lint, formato, validação dos recursos, domínio, persistência e inicialização. O gdtoolkit 4.5.0 mantém seu cache em `~/.cache/gdtoolkit`; em ambientes restritos esse diretório precisa estar gravável.

Para repetir a validação de navegador com viewport 1280×800:

```bash
playwright install chromium firefox
python3 tools/serve_web.py --port 8060
# Em outro terminal, com .venv ativado:
python3 tests/web_smoke.py --browser chromium
python3 tests/web_smoke.py --browser firefox
python3 tests/web_scenarios.py
```

Evidências são gravadas em `.test-results/`. `scripts/check.sh` gera os saves controlados usados por `web_scenarios.py` para verificar os dias 10, 15, 20 e 30 no Firefox. Esses estados verificam a interface; as trajetórias reais de sobrevivência ficam nos testes de domínio. Para comparar efeitos e testar recarga offline no Firefox, use `python3 tests/web_effects.py` com o servidor em 8060. O teste de falha de armazenamento usa `python3 tests/web_smoke.py --browser chromium --storage-blocked`.

## Publicação

A primeira release é **v0.3.0**, calculada pelo Commitizen a partir de 0.2.0. O workflow Release and deploy verifica a tag anotada, a versão e o commit em main; repete a CI; implanta o conteúdo no [GitHub Pages](https://aureon.ifes.app.br/); e publica o ZIP e SHA256SUMS na [GitHub Release](https://github.com/ifesguarapari/aureon/releases). `release.json` identifica o SHA e os hashes dos arquivos. Pages e ZIP recebem o mesmo conteúdo. Detalhes em [notas](docs/releases/v0.3.0.md) e [especificação da entrega](specs/003-primeira-release/spec.md).

O progresso de localhost pertence a outra origem e não é transferido automaticamente para o site publicado. Homologação com GPU continua na issue #2; pedagogia, acessibilidade e avaliação perceptiva do áudio na #3.

Publicação e integridade conferidas: [registro da release v0.3.0](docs/releases/v0.3.0-validation.md). A issue #1 está encerrada; as pendências de homologação continuam nas issues vinculadas.

## SDD e organização

[Constituição](.specify/memory/constitution.md), [especificação](specs/002-campanhas-revisadas/spec.md), [plano](specs/002-campanhas-revisadas/plan.md), [tarefas](specs/002-campanhas-revisadas/tasks.md) e [validação](docs/validation.md) são mantidos junto ao código. O Spec Kit **v1.4.7** está integrado ao Codex em `.agents/skills`; `.specify/feature.json` fixa o incremento ativo independentemente da branch GitFlow.

O ponteiro feature.json é local e ignorado pelo Git, conforme o Spec Kit. Em um novo checkout, selecione a entrega atual com `SPECIFY_FEATURE_DIRECTORY=specs/003-primeira-release .specify/scripts/bash/check-prerequisites.sh --json --require-spec`; o helper persiste essa seleção para as próximas sessões. As regras econômicas continuam em specs/002-campanhas-revisadas.

O CLI usa ambiente separado porque sua dependência `lark` conflita com a do gdtoolkit:

```bash
python3 -m venv .tools/spec-kit-venv
.tools/spec-kit-venv/bin/pip install -r requirements-speckit.lock
.tools/spec-kit-venv/bin/specify check
```

Em repositório novo sem scaffolding: `specify init --here --integration codex`. Neste projeto já inicializado, preserve o conteúdo. Para manutenção da integração: `specify integration install codex`. Na sessão Codex, use `$speckit-specify`, `$speckit-plan`, `$speckit-tasks`, `$speckit-implement` e `$speckit-converge`; são skills do agente, não comandos bash. Procedimento efetivamente aplicado: [pesquisa técnica](specs/002-campanhas-revisadas/research.md).

- `scripts/domain`: regras econômicas, sorteios e validação de saves independentes da interface.
- `scripts/application`: coordenação; `scripts/infrastructure`: banco/arquivo local.
- `scenes`, `resources`, `data`: cenas, temas, shaders, animações, balanceamento e conteúdo editáveis no Godot.
- `assets/art`, `assets/audio`: SVGs e WAVs originais; geradores em `tools`.
- [Pesquisa histórica](docs/historical-research.md), [áudio](docs/audio-references.md), [créditos](CREDITS.md), [contribuição/GitFlow](CONTRIBUTING.md).

Código e recursos originais sob [MIT](LICENSE); fontes e ferramentas têm avisos próprios em CREDITS.md.
