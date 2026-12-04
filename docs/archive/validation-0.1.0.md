# Validação do incremento 001
Data: 2026-12-04 · aplicação 0.1.0 · branch feature/issue/1 · épico #1 permanece aberto.

## Ambiente efetivamente usado

Linux x86_64, CPU AMD Ryzen 7 3700U (8 CPUs lógicas expostas). Sem /dev/dri no ambiente de execução. Navegadores Playwright com renderização por software: Chromium 143.0.7499.4 / SwiftShader; Firefox 144.0.2 / llvmpipe. Viewport 1280×800. Essa condição não representa uma medição da GPU do equipamento físico.

Godot 4.7.2.stable.official.ed1daf0bf, templates oficiais 4.7.2 e preset Compatibility sem threads. Ferramentas e dependências fixadas nos dois locks. Spec Kit v1.4.7 inicializado e pré-requisitos do incremento resolvidos pelo script oficial.

## Evidências executadas

| Verificação | Resultado observado |
| --- | --- |
| scripts/check.sh | Passou: versão, configuração, SVG/WAV, YAML/TOML/Markdown, SemVer, lint, formato, importação, domínio, persistência e boot |
| Domínio GDScript | 30 verificações, zero falhas: transações válidas, falta de saldo/recursos, NPC sem dinheiro, atomicidade, duplicatas, calendário, dinheiro zero, roundtrip, schema e dia 30 |
| Persistência nativa isolada | 4 verificações, zero falhas: escrita/leitura, validação e recompensa preservada como concluída |
| pre-commit --all-files | Hooks de formato, lint, Python e validação de projeto passaram; repetição final após documentação |
| Commitizen | Versão de projeto 0.1.0 e mensagem convencional de exemplo aceitas; hooks pre-commit e commit-msg instalados |
| Exportação Web | Sucesso, sem erros de script/recurso; arquivos em builds/web |
| Chromium | Novo jogo, teclas, E, compra, encomenda, dia 2, reload e Continuar; zero erros de console e zero solicitações externas |
| Firefox | Mesmo ciclo e mesmos valores econômicos; zero erros de console e zero solicitações externas |
| IndexedDB bloqueado (Chromium) | SecurityError simulado apenas para o banco do jogo, tratado sem erro de console; sessão jogável com aviso visível de que pode não ser salva |
| Efeitos reduzidos | Preferência salva e restaurada após reload, com partículas/luz/animação ambiental desativadas |
| PWA offline (Firefox) | Após cache e ativação do service worker, reload com rede desativada manteve carregamento e acesso ao banco |
| Áudio | Nove WAVs mono/22050 Hz com sinal e sem clipping; integração disparada após gesto inicial nos testes sem erros de console |

Estado confirmado após compra e encomenda do dia 1 e encerramento: dia 2, 55 réis, recursos 51%, bem-estar 53%, prestígio 52%, duas transações e IDs buy-01/sell-01 concluídos. O fazendeiro fica com 175 réis; total dos participantes conservado. Reload não reaplicou efeitos.

Os comandos de editor/exportação foram repetidos com diretórios XDG temporários e permissão para as portas locais do editor. Os primeiros erros de socket/cache eram restrições do ambiente, não APIs de rede do jogo. A primeira execução de Firefox sinalizou armazenamento indisponível; uma consulta direta posterior abriu o banco normalmente. A hipótese de prazo insuficiente sob contenção motivou elevar a espera de abertura de 8 para 30 segundos; o ciclo completo posterior passou.

## Desempenho e tamanho

- WASM + PCK + JavaScript finais: aproximadamente **39,03 MiB** sem compressão e **10,67 MiB** com gzip determinístico. Artefato inclui arquivos originais e versões gzip; o servidor de teste entrega os comprimidos com cabeçalhos corretos.
- Chromium: mediana de 33,3 ms por requestAnimationFrame, aproximadamente 30 quadros/s no ciclo funcional anterior ao atlas.
- Firefox durante teste concorrente: aproximadamente 5 quadros/s; não usar esse número como benchmark isolado.
- Firefox isolado antes do atlas: mediana normal 66,72 ms (~15,0 quadros/s); efeitos reduzidos 58,38 ms (~17,1).
- Firefox isolado após atlas e recorte do rio: normal **58.48 ms (~17.1 quadros/s)**; reduzido **49.78 ms (~20.1)**. Página visível e focada; renderer reportado: `llvmpipe, or similar`.

A amostra mede 30 intervalos de requestAnimationFrame, não FPS interno da engine nem percentis de sessões longas. A otimização melhorou o custo observado, mas **a meta de pelo menos 30 quadros/s não foi atingida no Firefox por software**. Homologação em GPU e equipamentos escolares permanece pendente; não declarar essa meta concluída.

## Reproduzir e inspecionar

Scripts e instruções em README. Testes de navegador gravam JSONs e PNGs em .test-results (ignorados pelo Git): chromium-report.json, firefox-report.json, chromium-storage-blocked-report.json, effects-before-atlas.json e effects-benchmark.json. Capturas optimized-world.png e chromium-storage-blocked-world.png foram inspecionadas visualmente. Os resultados resumidos neste documento são versionados; os dados brutos locais não são publicados automaticamente.

Para benchmark/offline: servidor local em 8060 e `python tests/web_effects.py`. No ambiente desta execução, usou-se `PLAYWRIGHT_BROWSERS_PATH=/tmp/aureon-browsers`; no Ubuntu 26.04 o instalador exigiu `PLAYWRIGHT_HOST_PLATFORM_OVERRIDE=ubuntu24.04-x64`. Isso seleciona os binários Linux de teste, sem alterar a engine.

## Limites da entrega

Campanha usa conteúdo de demonstração repetível, não sessenta demandas autorais finais. Não houve revisão de historiador/educador, teste de turma, audição humana comparativa, homologação móvel ou de GPU. A qualidade sonora percebida não é demonstrada por testes headless. GitHub Actions está configurado, mas nenhuma execução remota, push, PR, tag ou publicação foi feita. O trabalho fica preparado na branch local, sem commit criado.
