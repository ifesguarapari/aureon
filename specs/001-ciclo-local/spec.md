# 001 — Fundação e ciclo local

> Registro do protótipo 0.1.0. Regras econômicas substituídas pela spec 002-campanhas-revisadas em 2026-12-04.
Status: especificado em 2026-12-04 · issue #1 · branch feature/issue/1

## Jornada prioritária P1
Novo jogo → caminhar até morador → E para conversar → conferir oferta → confirmar compra ou encomenda → observar saldos/indicadores → encerrar dia → salvar → recarregar → continuar.

## Requisitos e aceitação

| ID | Comportamento observável | Evidência prevista |
| --- | --- | --- |
| R01 | Godot 4.7.2 Compatibility, Web sem threads, nenhuma API de rede de jogo | importação/exportação/inspeção |
| R02 | Tela inicial com Novo jogo, Continuar apenas com save válido e áudio configurável | navegador |
| R03 | Quatro casas, poço, rio, Mata Atlântica; carpinteiro e quatro NPCs distinguíveis | captura visual |
| R04 | WASD/setas, colisões, profundidade por Y, E próximo ao NPC, Escape fecha diálogo | navegador/cena |
| R05 | HUD: dia, recursos, bem-estar, prestígio e réis | navegador |
| R06 | Compra e encomenda mostram preço, custo, recompensa, efeito e validade antes de confirmar | domínio/navegador |
| R07 | Saldo, recursos, saldo do NPC, dia e ID validados antes de mutação; sucesso uma única vez | testes de domínio |
| R08 | Encerrar dia aplica efeitos determinísticos e resumo; dinheiro zero encerra gestão e permite reinício | testes/navegador |
| R09 | Save versionado preserva dados, eventos, configurações, posição e recorde sem reaplicação; IndexedDB Web | teste de recarga e falha |
| R10 | SVG original, AnimationPlayer repouso/caminhada/trabalho, sombras, água, partículas e luz; efeitos reduzidos | cenas/navegador |
| R11 | Efeitos WAV sintetizados reprodutíveis, áudio após interação, mute/volume e feedback textual | geração/navegador |
| R12 | SDD, ferramentas fixadas, hooks, CI Web, GitFlow e SemVer documentados | verificações locais/arquivos |
| R13 | Contexto histórico acessível no jogo, fontes e vínculo com EF07HI13; fatos distintos da ficção | revisão de conteúdo |

## Regras provisórias aprovadas para experimentação técnica

Decisões em docs/decisions/001-prototipo.md. Recursos/bem-estar/prestígio começam em 50 pontos (0–100); dinheiro em 50 réis fictícios. Variações são pontos percentuais. Recursos +5/dia (abstração de preparação de materiais), bem-estar −5, prestígio −5. Dinheiro muda apenas por transações/tributos. Só dinheiro e bem-estar zero causam encerramento neste incremento. Prestígio zero não encerra. Recursos zero impedem encomendas. Custos e benefícios em 1–10 pontos por transação.

Negociações opcionais, uma compra e uma venda disponíveis por dia; oferta expira ao encerrar dia. Primeiro marco usa seis combinações de produtos/serviços em rotação de demonstração; não equivale a 60 demandas autorais finais. Três profissões se alternam. Preços inteiros arredondados para cima; desconto de 10% a partir de 70 de prestígio, inflação de 25% desde dia 15. Tributo fictício de 2 réis por encerramento desde dia 20. Temporal no dia 10 aumenta recompensa de reparo. Limite 30 dias demonstrável; campanha ainda depende de curadoria e balanceamento.

## Resolução diária

Fechar ofertas → +recursos/−bem-estar/−prestígio → tributo do dia encerrado → derrota → se dia 30: conclusão e pontuação → incrementar dia → aplicar marco uma vez e abrir novas ofertas → salvar. Transações também verificam derrota. Retomar não chama resolução diária.

## Fora deste incremento
Campanha autoral completa, validação pedagógica com alunos, toque/mobile, multiplayer, coleta manual, inventário por slots e fabricação complexa. Não representar trabalho escravizado como mercadoria ou recompensa. Personagens artesanais não transformam o cenário em Europa medieval.
