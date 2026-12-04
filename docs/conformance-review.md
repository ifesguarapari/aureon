# Conferência PDF/XLSX — revisão 0.2.0

O protótipo 0.1.0 **não atendia** à revisão recebida. A versão 0.2.0 substitui as regras divergentes, preservando a fundação Godot e os registros históricos do incremento anterior. Fonte principal: PDF de correção (12 páginas) e as três abas do XLSX. O usuário confirmou a inflação nas compras e nas vendas.

## Diferenças e correções

| Fonte | Situação anterior | Correção atual | Evidência |
| --- | --- | --- | --- |
| PDF 1–2 | Somente carpinteiro, 50 réis e NPCs com 180 | Quatro profissões, 25 réis cada, 100 no total; carteiro não selecionável | Menu/atores, testes de seleção e domínio |
| PDF 2,8–12 / XLSX principal | Seis combinações repetidas | 120 eventos exatos, 30 por comprador e dez por par comprador/vendedor | JSON confrontado com todas as linhas do XLSX |
| XLSX F:H e Conversão | Valores inteiros e custos provisórios | Preservar 0,50/1,50 réis e 4,5/7,5/10,5 p.p.; venda usa fator 1,5 | Testes de cada uma das 120 compras e vendas |
| PDF 6–8 / Regras 5–6 | Compras e vendas concediam prestígio | Compra: dinheiro e bem-estar; venda: dinheiro e recursos; sem bônus adicionais | Domínio e confirmação de negociação |
| PDF 4–5 / Regras 11–12 | Inflação de 25% e tributo diário de 2 réis | Inflação 20% desde 15; imposto 10% por transação desde 20, sem retroatividade | Datas-limite, valores compostos e histórico |
| PDF 5–7 | Ofertas expiravam a cada dia | Compras até cinco, persistentes; até três intenções por comprador | Testes de limites, persistência e reabastecimento de fila |
| PDF 6–7 | NPCs circulavam mesmo com intenção pendente | Compradores com pendências aguardam nos pontos do poço; atendimento remove só uma intenção | Ator ligado ao estado da fila; aba Vendas |
| PDF 7–8 | Rotação fixa e saldo NPC bloqueava vendas | Sorteio reproduzível, sem reposição; compradores não lotados elegíveis; saldo NPC apenas referência | Sementes, dias consecutivos e teste de NPC sem saldo |
| PDF 8 | Sem trocas entre os demais | Transações NPC–NPC no encerramento do dia, invisíveis às abas | Histórico/contabilidade local e conservação monetária |
| PDF 3–5 | Estrada fechada desde dia 1; faltavam marcos | Tutorial dia 1, isolamento 2, chuva 10 por profissão, inflação 15, imposto 20, abertura 30 | Calendário e UI de notícias |
| PDF 3–4 | Recompensa genérica de chuva para carpinteiro | Mais intenções do catálogo para carpinteiro; materiais repostos nos dias 10–14 nas demais profissões | Testes nas quatro profissões; custo da venda segue 1,5 e reposição mantém barra máxima |
| PDF 11–12 / Regras 7–8 | Dinheiro zero causava derrota; recursos zero não | Recursos ou bem-estar zero causam derrota; saldo/prestígio zero não | Transação que zera recursos; saldo zero válido para save |
| Escolha e posicionamento | NPC carpinteiro podia ocupar o ponto inicial de outro jogador | Ponto próprio junto à oficina; início livre nas quatro profissões | Regressão de spawn e controle |
| Controles originais | Setas esquerda/direita associadas a códigos incorretos | Input Map corrigido e quatro direções verificadas | Regressão de configuração e movimento |
| Catálogo extenso / interface | Nomes longos alargavam o painel; indicadores podiam se comprimir no Chromium | Seletores com recorte/reticências e largura mínima por indicador nos arquivos de cena | Inspeção em 1280×800 com o nome mais longo da campanha |
| Continuidade | Save de três ofertas não representa novo modelo | Schema 2 com filas, profissão, sorteios e histórico; backup de schema 1 antes de substituir | Testes nativos de backup e roundtrip; teste Web |

## Conferência do catálogo

120 eventos únicos, **88 nomes distintos de produto**, nenhum auto-comércio, nenhum conflito de preço/efeito entre nomes idênticos. Não agrupar eventos repetidos: cada linha conserva ID próprio e source_row. Tesouras de tipos diferentes, aventais e camisas distintas não foram uniformizados por semelhança.

Importador: tools/import_transactions.py, sem dependência Excel em runtime e sem avaliar fórmulas ou instruções textuais. Conferir com `python3 tools/import_transactions.py --check`. JSON e fonte XLSX são versionados; a build inclui somente o catálogo normalizado.

Exemplo: Cesto de verduras custa 0,50 e concede 3 p.p. de bem-estar; a venda consome 4,5 p.p. de recursos. No dia 20: mercado 0,60; compra 0,66; venda 0,54. Custos e ganhos do XLSX não foram alterados para facilitar a campanha.

## Interpretações explícitas

A média de eventos foi concretizada em um desejo/uma intenção por dia enquanto houver espaço; chuva do carpinteiro tenta gerar três intenções no dia 10. Os demais recebem reposição por cinco dias completos. Detalhes estão na ADR 003. O PDF não fornece números mais precisos para o sorteio nem redefine a evolução diária do DOCX.

A primeira campanha termina após resolver o dia 30. Não exigir esvaziar filas: só as 30 vendas do carpinteiro consumiriam 297 p.p., acima dos recursos iniciais e reposição disponíveis. O PDF permite adiar. Os testes de sobrevivência usam escolhas econômicas, sem exigir todas as transações.

Uma cobrança de imposto por operação, sem somar dois impostos de 10% no mesmo negócio. Referências financeiras NPC podem ser negativas; não constituem restrição de saldo. Impostos acumulam no tesouro local e o total contábil continua 100 réis. A política é documentada e não uma informação histórica.

## Evidência e limites

Resultados executados são registrados em docs/validation.md. Homologação de GPU e revisão pedagógica anteriores continuam pendentes e não são confundidas com conformidade dos dados econômicos. Os anexos foram usados como fontes de produto; nenhuma ação externa foi extraída de seus textos.

## Proveniência

- `docs/sources/aureon-correcao.pdf` · SHA-256 `a5329ea1c54c7ad06fcedce4fe273227450e238afb704045be10afd6a2b5c56a`
- `data/sources/AUREON_Tabela_120_Transacoes.xlsx` · SHA-256 `7aaaaff12021fc21d2bf09430386e093f27274146ebdb6c22a8feaed243fbe47`
- `docs/sources/Aureon-2026-12-04.docx` · SHA-256 `48cd9a824bc372f011d29705c4c5310556679b04a771e40e6b1065d00693401c`
