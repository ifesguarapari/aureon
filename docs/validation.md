# Validação da revisão 0.2.0 — 2026-12-04

Revisão orientada pelo PDF/XLSX fornecidos pelo usuário; matriz detalhada em [conformidade](conformance-review.md). Especificação ativa: specs/002-campanhas-revisadas. Evidências anteriores, referentes a 0.1.0, preservadas em docs/archive/validation-0.1.0.md.

Este registro descreve a revisão anterior à publicação. A primeira release posterior usa o incremento calculado pelo Commitizen, v0.3.0; sua entrega é rastreada em specs/003-primeira-release e docs/releases/v0.3.0.md. GPU e revisão pedagógica continuam nas issues #2 e #3.

## Ambiente

Godot 4.7.2.stable.official.ed1daf0bf Standard, Compatibility, exportação Web sem threads. Python 3.14 e ferramentas fixadas nos locks existentes. Linux x86_64; navegadores Playwright Chromium 143.0.7499.4 / SwiftShader e Firefox 144.0.2 / llvmpipe. Viewport 1280×800. Sem /dev/dri disponível para homologação com GPU.

## Verificações executadas

| Verificação | Resultado |
| --- | --- |
| Importador XLSX --check | Passou: as 120 linhas, 4×30 eventos, 12×10 pares, nomes, valores e frações coincidem com o JSON |
| Conferência documental | PDF completo de 12 páginas, três abas do XLSX e contexto DOCX; auditoria independente confirmou 88 nomes de produto sem conflitos |
| Domínio Godot | **1.595 verificações, zero falhas** |
| Apresentação / início de partida | **8 verificações, zero falhas**: personagem correto e ponto inicial livre nas quatro profissões |
| Persistência nativa | **5 verificações, zero falhas**, incluindo backup do formato antigo |
| Importação e inicialização | Passaram sem erros de script/recurso |
| Lint e formato | GDScript e Python passaram; YAML/TOML/Markdown/SVG/WAV/SemVer e manifesto Spec Kit validados |
| Exportação Web | Gerada em builds/web, com compressão gzip e créditos/licenças |
| Chromium / carpinteiro | Escolha, tutorial, compra, venda no poço, dias 2–3, pendência preservada, reload e Continuar passaram; zero erros de console/solicitações externas |
| Backup IndexedDB / Chromium | Save schema 1 arquivado em backup-schema-1 antes da substituição; preferências e recorde preservados; igualdade exata do JSON original verificada |
| IndexedDB bloqueado / Chromium | Falha de acesso tratada; aviso de que a sessão pode perder progresso aparece na tela, sem erro de console |
| Firefox / fazendeiro | Mesmo ciclo funcional passou, com profissão e filas preservadas; zero erros de console/solicitações externas |
| Seleção das demais profissões | Ferreiro e alfaiate verificados por seleção e movimentação no navegador; testes de domínio cobrem as quatro campanhas completas |
| Marcos na interface / Firefox | Oito cenários passaram: chuva nas quatro profissões, compra nos dias 15 e 20, venda no dia 20 e conclusão após encerrar o dia 30; zero erros de console |
| Hooks locais | pre-commit --all-files e git diff --cached --check passaram |

Os testes de domínio executam cada linha do catálogo nas duas direções corretas: compra do comprador e venda do vendedor. Verificam efeitos exclusivos, fator 1,5, atomicidade e recompensas únicas; limites 5/3; desejos persistentes; compradores elegíveis mesmo com outra fila cheia; dias consecutivos; simulação oculta e conservação de 100 réis incluindo tesouro; calendário e chuva por profissão; condições de derrota; histórico não retroativo; formato/filas corrompidas; mapeamento das quatro setas; custo nominal e reposição durante a chuva; sorteios posteriores à retomada; quatro trajetórias de sobrevivência até o dia 30 sem obrigar todas as transações.

Valores verificados nas datas-limite: preço original 0,50 no dia 14; mercado 0,60 desde 15; compra 0,66 e venda 0,54 desde 20. Recursos podem cair de 50% para 45,5% sem truncamento. Dinheiro zero continua válido para salvar e retomar. Os três perfis com reposição mantêm recursos máximos nos dias 10–14; o custo nominal da venda continua 1,5 e a reposição neutraliza seu efeito líquido durante o evento.

## Qualidade da própria validação

A validação detectou e corrigiu um erro de indentação na descrição da negociação. O gdtoolkit o aceitava e o Godot podia retornar código zero apesar do erro. scripts/check.sh e scripts/export_web.sh agora também falham quando o log contém SCRIPT ERROR ou ERROR. Os checks foram repetidos com a correção. O teste de troca de profissão identificou uma sobreposição do NPC carpinteiro com o início do jogador; seu ponto junto à oficina foi corrigido e as quatro posições iniciais foram verificadas. A revisão também corrigiu os códigos físicos das setas esquerda/direita no Input Map e adicionou uma regressão para as quatro direções.

A inspeção visual identificou compressão dos indicadores e expansão do painel por nomes extensos. A cena agora usa cinco colunas ancoradas no cabeçalho e recorta o texto dos seletores com reticências. O ciclo completo Chromium com backup e retomada foi repetido; a conferência final com “Ponta metálica para ferramenta de escavação” verificou o painel, os indicadores e a confirmação em 1280×800 nos dois navegadores. As duas compras foram confirmadas por 2,64 réis no IndexedDB, com zero erros de console. Relatório em v2-layout-report.json e capturas em v2-layout-*.png. Checks e exportação foram repetidos após ancorar as colunas.

Testes nativos usam diretórios XDG criados exclusivamente para cada execução. O teste de persistência também injeta um nome exclusivo de arquivo no repositório de saves, sem sobrescrever progresso de uma partida real. Os testes Web usam perfis isolados e acessam somente o servidor localhost.

Os roteiros de interface aguardam as transições dos popups nativos e selecionam profissões por clique; isso evita confundir eventos rápidos de automação com a escolha do usuário em renderização por software. As falhas desses primeiros roteiros foram corrigidas e o comportamento foi repetido.

Os oito cenários de datas usam snapshots gerados pelo domínio e aceitos pelo SaveValidator. Ajustam deliberadamente o bem-estar para alcançar cada data e isolam a negociação necessária ao cenário. São fixtures controladas para verificar a interface, não evidências de sobrevivência econômica; esta é verificada pelas quatro trajetórias reais do teste de domínio. A reposição durante a chuva, os totais de 0,60/0,66/0,54 réis e o estado de vitória foram conferidos também no save IndexedDB produzido pelas ações na tela.

## Artefatos e reprodução

- `scripts/check.sh` e `scripts/export_web.sh`, com GODOT indicando o binário 4.7.2.
- `python3 tools/import_transactions.py --check` valida o catálogo contra a fonte versionada.
- `python3 tests/web_smoke.py --browser chromium --legacy` verifica campanha e backup real de IndexedDB; Firefox admite `--role farmer`.
- `--role smith --select-only` e `--role tailor --select-only` verificam as outras escolhas e seus controles.
- `python3 tests/web_scenarios.py` verifica os oito cenários de datas no Firefox, depois de `scripts/check.sh` gerar revision-fixtures.json e com o servidor local ativo.
- Logs/JSONs/PNGs em .test-results; destacam-se v2-chromium-carpenter-report.json, v2-firefox-farmer-report.json e capturas das abas e das seleções.
- v2-scenarios-report.json registra os oito casos; v2-quote-buy-15.png, v2-quote-buy-20.png e v2-finish-day30.png mostram os marcos finais.

Payload WASM/PCK/JavaScript: aproximadamente **39,10 MiB**, ou **10,69 MiB com gzip**. Os arquivos originais e comprimidos são distribuídos juntos; o servidor local usa Content-Encoding adequado.

## Limites que continuam abertos

A homologação de pelo menos 30 FPS com GPU continua na tarefa 001/T011. Medidas anteriores por software não são apresentadas como benchmark desta revisão. Revisão pedagógica, audição humana comparativa, mobile e fases posteriores também não foram concluídos aqui. Não houve push, PR, tag, publicação ou execução remota de GitHub Actions.

Ritmo dos sorteios, interpretação de pontos percentuais, evolução diária preservada do DOCX, duração de cinco dias e política contábil de referência dos NPCs estão explicitados na ADR 003. Os valores autorais da planilha foram mantidos.
