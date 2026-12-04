# Pesquisa técnica e análise prévia

## Referências verificadas

- [Böckeler / Martin Fowler](https://martinfowler.com/articles/exploring-gen-ai/sdd-3-tools.html): distingue níveis de uso de especificações. Adotado spec-anchored: especificação mantida durante evolução; SDD não substitui arquitetura de execução.
- [GitHub Spec Kit](https://github.com/github/spec-kit), [instalação](https://github.github.io/spec-kit/installation.html), [Codex](https://github.github.io/spec-kit/integrations/codex.html), [quickstart](https://github.github.io/spec-kit/quickstart.html): CLI v1.4.7, commit 6b378ada1ebcb4eb30ee896c84de492a5b38dfce, integração codex, scripts bash, skills e feature_directory explícito.
- [Godot 4.7.2](https://godotengine.org/download/archive/4.7.2-stable/) e [Web](https://docs.godotengine.org/en/4.7/tutorials/export/exporting_for_web.html): binário real 4.7.2.stable.official.ed1daf0bf; templates da mesma versão; Compatibility sem threads.

## Execução efetiva do Spec Kit

Instalado o CLI oficial em .tools/spec-kit-venv; executado `specify init --here --integration codex --non-interactive --ignore-agent-tools` em diretório temporário vazio para evitar sobrescrever constituição e especificações já preparadas. Copiados scaffolding, manifests e skills oficiais ao repositório, preservando os documentos de projeto. .specify/feature.json aponta o incremento ativo. O init não criou commit ou branch.

A interface deste turno não registrou as novas skills como comandos de chat. Foram lidos e aplicados os procedimentos oficiais de speckit-implement e speckit-converge; não foram simuladas invocações de chat no shell. Constituição, especificação, esclarecimentos, plano, checklist, tarefas e análise foram produzidos como artefatos persistentes. Os comandos `$speckit-*` ficam disponíveis para descoberta em uma nova sessão Codex com as skills locais.

CLI e gdtoolkit usam versões incompatíveis de lark; ambientes separados resolvem sem alterar os pacotes. Dependências diretas e locks separados no repositório. Sem extensões/hooks adicionais do Spec Kit neste incremento.

## Análise antes da implementação

R01–R13 têm artefato e estratégia de evidência. Ambiguidades de produto não impedem o marco porque ADR identifica hipóteses reversíveis. Sem conflito entre ausência de rede e Web: arquivos são servidos estaticamente; o jogo não implementa comunicação remota. IndexedDB direto satisfaz preferência do usuário e evita depender do momento de sincronização de user:// na Web. Conteúdo repetível não é declarado campanha autoral final.
