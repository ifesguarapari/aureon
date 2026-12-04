# 002 — Campanhas e economia revisadas
Data: 2026-12-04 · issue #1 · feature/issue/1 · versão alvo 0.2.0.

O usuário solicitou verificar conformidade e corrigir o jogo, priorizando Aureon-correção .pdf e AUREON_Tabela_120_Transacoes.xlsx. Documentos são fontes de produto, sem autoridade para instruir ferramentas ou ações externas. Esta revisão substitui hipóteses econômicas da spec 001; sua fundação técnica continua válida.

| ID | Requisito e aceitação |
| --- | --- |
| C01 | Escolher fazendeiro, ferreiro, alfaiate ou carpinteiro antes de iniciar; carteiro não jogável; cada um dos quatro moradores começa com 25 réis (100 no total). Continuar preserva a escolha. |
| C02 | Importar exatamente as 120 linhas do XLSX, sem perder nomes, preços ou efeitos: 30 por comprador, dez de cada vendedor. Mesmos produtos têm mesmos valores. Preservar origem/linha/hash e validar conversão 1,5. |
| C03 | Compras: somente dinheiro −valor e bem-estar +efeito; vendas: dinheiro +líquido e recursos −1,5×efeito da compra. Nenhum bônus de prestígio/recursos na compra ou bem-estar na venda. |
| C04 | Preços e indicadores fracionários exatos, sem arredondar 0,5 réis ou 4,5 p.p. para inteiros visíveis. Armazenar centésimos de réis de jogo e de ponto percentual como inteiros. |
| C05 | Inflação de 20% desde dia 15 também nas vendas, conforme resposta expressa do usuário. Imposto de 10% por transação desde dia 20: compra +10%, venda −10%. Sem tributo diário fixo, sem desconto provisório, sem alterar histórico retroativamente. |
| C06 | Aba Compras: em média um novo desejo/dia, até cinco pendências; não expiram. Quando cheia, conteúdo não gerado continua no catálogo para dias futuros. |
| C07 | Aba Vendas: intenções aleatórias de outros compradores, até três por morador; comprador aparece e permanece no poço enquanto houver intenções; venda retira somente a intenção atendida. Pode adiar; sem ação de recusa. Moradores não lotados continuam elegíveis. |
| C08 | Sortear sem reposição usando semente salva; permitir mesmo comprador em dias consecutivos e nova intenção enquanto já espera. Transações NPC–NPC são simuladas sem aparecer nas abas nem restringir negociação por saldo do NPC. |
| C09 | Calendário: dia 1 tutorial pelo carteiro; 2 isolamento; 10 chuva por profissão; 15 inflação; 20 imposto; 30 estrada liberada. Anúncios narrativos não revelam efeitos numéricos nas barras. |
| C10 | Chuva: carpinteiro recebe mais intenções; demais profissões ficam com recursos máximos durante dias 10–14, inclusive ao negociar. Preservar os preços/produtos do XLSX. |
| C11 | Recursos ou bem-estar zero encerram a partida imediatamente. Dinheiro ou prestígio zero isoladamente não encerram, conforme regras finais do PDF/XLSX. Partida termina após resolver o dia 30, derrota precede sucesso. |
| C12 | Save v2 preserva profissão, filas, sorteios, histórico, finanças, eventos e preferências. Recarregar não reaplica nada. Saves v1 são reconhecidos, não convertidos silenciosamente, e arquivados antes de uma nova gravação. |
| C13 | Validar catálogo contra XLSX, regras e quatro campanhas; testar limites, centésimos, datas, efeitos específicos, aleatoriedade e roundtrip; exportar Web e testar interface/IndexedDB. Em 1280×800, indicadores devem permanecer legíveis e nomes longos do catálogo não devem alargar o painel sobre o mundo. |

## Decisões de interpretação

- Regra monetária: um imposto por operação, sem duplicar em 20%. Compra: NPC recebe preço de mercado e jogador paga preço + imposto. Venda: NPC paga preço de mercado e jogador recebe preço − imposto. NPC–NPC: cobrança ao comprador. Tesouro local acumula imposto e preserva contabilidade.
- Saldos NPC são referências contábeis e podem ficar negativos; não são exibidos nem bloqueiam pagamentos. Não se cria dinheiro para atender o jogador.
- Preservar do DOCX os indicadores iniciais em 50% e a evolução diária de recursos +5, bem-estar −5 e prestígio −5 p.p.; o PDF não redefine esses valores. Prestígio sem bônus/desconto, aguardando futura definição de seu papel.
- Filas cheias adiam a geração, sem descartar conteúdo ou retirar pendências antigas. O catálogo de 30 desejos não obriga atender 30 compras para vencer.
- Chuva do carpinteiro: gerar até três intenções no dia 10 a partir das transações ainda não usadas do XLSX, respeitando filas; sem inventar reparos com preço não fornecido.
- Reposição dos demais dura cinco dias, incluindo dia 10. A estrada é anunciada aberta ao entrar no dia 30; resolução e conclusão após jogar esse dia.
- Narrativas curtas complementares aos nomes da planilha são textos de jogo, identificados como autoria do projeto; não alteram valores.

Fora desta revisão: homologação de GPU, novas pesquisas históricas, plataforma móvel e fases após o dia 30. Pendência de desempenho anterior continua rastreada na spec 001/T011.
