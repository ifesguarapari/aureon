# ADR 003 — Correção por PDF/XLSX
Data: 2026-12-04 · adotada nesta revisão.

O pedido do usuário prioriza o PDF e o XLSX. Substituem 50 réis iniciais, três produtos rotativos, inflação 25%, tributo diário, expiração das ofertas, bloqueio por saldo NPC, bônus de prestígio e derrota por dinheiro zero do protótipo. O usuário confirmou diretamente inflação tanto em compras quanto em vendas.

- Dinheiro e barras usam inteiros em centésimos, para representar os valores exatos das fontes. Não se usa arredondamento para réis inteiros. As frações monetárias são convenção didática da tabela, sem introduzir uma moeda histórica denominada centavo.
- Uma cobrança de imposto por operação. Na compra, jogador paga mercado +10%, vendedor recebe mercado. Na venda, comprador paga mercado, jogador recebe mercado −10%. NPC–NPC adota cobrança ao comprador. Tesouro registra a diferença; nunca cobrar 20% numa mesma operação. Saldos de referência NPC podem ficar negativos, sem bloquear o jogador.
- Um desejo e uma intenção por dia enquanto houver vagas; a chuva do carpinteiro tenta gerar três intenções no dia 10. Esses ritmos são parâmetros operacionais para a média e o aumento de procura descritos pelo PDF. Sorteio sem reposição, semente/agenda salvas; um comprador pode aparecer em dias consecutivos.
- Filas cheias adiam geração. Não expirar, não substituir a pendência antiga, não expor botão recusar. A campanha não obriga realizar todos os eventos.
- Reposição por cinco dias completos, dias 10–14. A barra fica em 100% também durante vendas. Anúncio do carteiro não revela esse valor.
- Evolução diária e início em 50% mantidos do DOCX; prestígio não ganha bônus/desconto sem nova especificação. Os novos arquivos restringem os efeitos das transações e definem os indicadores de derrota.
- Abertura da estrada anunciada ao entrar no dia 30; resolver o dia antes do sucesso. Derrota por recursos/bem-estar tem precedência.
- Save schema 2: profissão, catálogo, filas e contabilidade diferem de schema 1. Recusar conversão automática, preservar preferências e arquivar o progresso anterior antes da primeira substituição. Versão de banco IndexedDB continua 1; formato de save é independente.

Auditoria independente da etapa de pesquisa Spec Kit confirmou 120 linhas e 88 nomes de produtos, sem inconsistências de nomes idênticos. Interpretações acima são explícitas e reversíveis; não alteram os valores da planilha.
