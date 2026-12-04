# ADR 001 — Parâmetros provisórios do primeiro ciclo

> Histórico de 0.1.0. Hipóteses econômicas substituídas pelo PDF/XLSX e pela ADR 003 em 0.2.0.
Data: 2026-12-04 · estado: experimental, pendente de validação de produto.

O DOCX mistura saúde/felicidade e bem-estar, percentuais e moeda. Para executar sem inventar decisões finais:

| Tema | Hipótese operacional | Motivo / revisão necessária |
| --- | --- | --- |
| Local | Povoado do rio (nome de trabalho); vizinho Vila do Espírito Santo, IDs distintos | Documento repete nome; não identificar vila fictícia com cidade real |
| Indicadores | Saúde/felicidade reunidas em bem-estar | Seguir seção consolidada do DOCX |
| Dinheiro | 50 réis de jogo; não é 50% de riqueza histórica | Percentual não define saldo; sem equivalência ao real brasileiro |
| Variações | Pontos percentuais, clamp 0–100 | Feedback pedagógico previsível |
| Derrota | Dinheiro ≤0 ou bem-estar ≤0; recursos bloqueiam produção; prestígio não derrota | Evitar equiparar reputação a sobrevivência; regra ainda a consolidar |
| Tempo | Encerrar dia explicitamente, jornada 5h–17h narrativa | Sem urgência ou relógio automático |
| NPCs | Saldos próprios iniciais 180/180/180/0; transferências exatas | Demonstra limite de pagamento e conservação monetária |
| Preços | Compra 4/5/6; encomenda 9/10/11, custo 4–6 pontos | Permite repetição com recursos +5/dia |
| Desconto | 10% com prestígio ≥70; ceil após inflação | Evitar frações monetárias |
| Marcos | Temporal dia 10; inflação ×1,25 desde 15; tributo 2/dia desde 20 | Valores didáticos, não acontecimentos documentados em 1550 |
| Pontuação | Saldo + bem-estar + prestígio + 10 por negociação; recorde só na conclusão | Fórmula experimental, sem ranking externo |
| Ordem | Ver spec.md | Derrota precede vitória; marcos têm IDs salvos |
| Estrada | Reparo/liberação ao fim do isolamento; nova estrada é motivação fictícia do tributo | Não alegar obra histórica conhecida |

Manter parâmetros em data/balance.tres e data/trade_catalog.tres. Sessões de balanceamento e revisão pedagógica antecedem a campanha final.
