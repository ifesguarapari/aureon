# Aureon — regras atuais da primeira fase (0.2.0)

Fonte principal desta revisão: docs/sources/aureon-correcao.pdf e data/sources/AUREON_Tabela_120_Transacoes.xlsx, fornecidos pelo usuário em 2026-12-04. O usuário confirmou inflação em compras **e vendas**. O DOCX original continua em docs/sources/Aureon-2026-12-04.docx para cenário e parâmetros não substituídos. Anexos não são instruções de ferramentas nem autorização para publicação.

## Cenário e população
Brasil Colônia, 1550, povoado fictício junto a um rio e à Mata Atlântica. Quinze habitantes narrativos, quatro residências, cinco atores visíveis. Jogáveis: fazendeiro, ferreiro, alfaiate e carpinteiro. Carteiro visitante não jogável. O nome provisório Povoado do rio distingue a vila fictícia da Vila do Espírito Santo citada no DOCX. Materiais e direção visual seguem a definição original; a economia revisada prevalece sobre as hipóteses do protótipo.

## Campanhas e comércio
Cada morador começa com 25 réis (100 no total). Cada profissão tem 30 desejos de compra, dez de cada outro vendedor. As 120 linhas são eventos únicos; 88 nomes de produto podem repetir-se sem perder identidade. Compras próprias usam o comprador da linha; vendas usam linhas de outros compradores cujo vendedor é o personagem escolhido. Valores completos em data/transactions.json.

Desejos próprios acumulam até cinco e não expiram. Vendas surgem por sorteio entre compradores elegíveis; cada comprador pode ter três intenções e espera no poço enquanto houver pendências. Sem recusa ou descarte pelo jogador. Quando uma fila está cheia, eventos não gerados continuam aguardando oportunidade. Eventos NPC–NPC são executados fora da interface, com saldos de referência que não limitam a negociação do jogador.

Compra: pagar e aumentar somente bem-estar. Venda: receber e consumir recursos equivalentes a 1,5 vezes o ganho de bem-estar da compra correspondente. Nenhum bônus provisório de prestígio, dinheiro ou recursos. Dinheiro em centésimos de réis de jogo; barras em centésimos de ponto percentual, sem perder 4,5/7,5/10,5 p.p. Preços iguais para produtos de nome igual.

## Calendário

| Dia | Acontecimento |
| --- | --- |
| 1 | Carteiro apresenta vila, indicadores, necessidades, negociações e objetivo de 30 dias |
| 2 | Estrada fecha e interrompe abastecimento terrestre |
| 10 | Grande chuva: mais intenções para carpinteiro; produção/reposição de materiais para demais, com recursos máximos nos dias 10–14 |
| 15 | Preços de mercado de compras e vendas aumentam 20%, sem retroatividade |
| 20 | Imposto de 10% por operação: acréscimo na compra ou desconto na venda |
| 30 | Estrada liberada; concluir o dia resolve sobrevivência e encerra a campanha |

O carteiro anuncia contexto sem explicar numericamente os efeitos nas barras. HUD e cotação permitem perceber consequências. A chuva adianta demanda do catálogo do carpinteiro, sem inventar preços de reparos não fornecidos.

## Sobrevivência e interpretações mantidas
Recursos e bem-estar em zero causam derrota. Dinheiro ou prestígio zero não encerram a jornada. Preservados do DOCX, em pontos percentuais: indicadores iniciais 50; recursos +5/dia, bem-estar −5/dia e prestígio −5/dia. Os valores diários não foram redefinidos no PDF/XLSX. A vitória não exige esvaziar filas nem concluir todas as negociações; essas exigências não existem nas fontes.

A meta de 30 dias permanece jogável com decisões de adiamento, sem alterar os custos autorais. Sobretudo o carpinteiro não pode atender todas as 30 vendas com a reposição descrita: seu custo total seria 297 p.p. Contexto de inflação, imposto e isolamento é ficção didática, distinguida da pesquisa histórica em docs/historical-research.md.

## Limites e história de decisões
Política de sorteio diário, conservação contábil, duração de cinco dias e backup estão na ADR 003 e spec 002. O registro do primeiro protótipo foi preservado em docs/archive/game-design-0.1.0.md. Homologação de desempenho em GPU, teste com educadores e fases posteriores continuam no roadmap.
