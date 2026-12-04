# Plano 002 — implementação da revisão

## Contexto técnico e constituição
Godot 4.7.2, Compatibility, GDScript, Web sem threads; manter cenas e atlas existentes. Sem nova dependência de runtime e sem rede. Constituição 1.1.0 exige precisão fixa, fidelidade documental e spec antes do comportamento. Todos os gates passam; não há incompatibilidade técnica pendente.

## Pesquisa e decisões
Importador Python de XLSX por ZIP/XML, usando Decimal para valores exatos e registrando linhas e SHA-256. Arquivo de dados JSON versionado com Resource TradeCatalog que o carrega/valida. Isso dispensa uma biblioteca Excel no jogo e conserva os 120 registros.

GameModel coordena regras; CampaignSchedule sorteia filas com agenda embaralhada por semente. SaveValidator valida o envelope e invariantes antes de restaurar. Aritmética inteira: dinheiro e barras em centésimos; inflação 120/100, imposto 10/100 e conversão 150/100. Valores fornecidos não exigem perda de precisão; arredondamento comercial half-up somente se dados futuros exigirem.

Geração: um desejo por dia se houver vaga; uma intenção de venda escolhida entre compradores elegíveis; no dia 10 do carpinteiro até três. Seleção sem reposição a partir das agendas de cada comprador. Até uma operação NPC–NPC por morador no encerramento do dia, sem filtro de saldo; nunca consumir eventos reservados ao jogador. Estado, IDs concluídos e histórico impedem reaplicação.

Aplicação: escolher profissão no menu; promover o ator existente ao controle do jogador, com todos os demais como NPCs. Compradores com fila são posicionados nos pontos livres em torno do poço e permanecem até atendimento. Abas nativas TabContainer para Compras e Vendas, seleção de pendências por OptionButton, confirmação com preço-base/inflação/imposto/efeitos. Compras pela aba; vendas exigem aproximação ao comprador no poço. Sem mostrar saldo NPC ou botão recusar.

Calendário e notícias pertencem ao domínio. AcceptDialog do carteiro no início e marcos; nenhuma notícia revela bônus de barras. HUD e ofertas mostram as alterações para o jogador percebê-las. Nos dias 10–14, para três profissões, a barra de recursos é mantida em 100%.

Apresentação em 1280×800: cinco colunas de indicadores ancoradas em frações do cabeçalho, com largura mínima, para manter a posição independente da medição dos textos; seletores de produtos recortam nomes extensos com reticências e mantêm o painel na largura definida. O popup de escolha e os detalhes/confirmação continuam a expor o produto.

Persistência: IndexedDB continua com schema de banco 1; envelope passa a schema 2. Arquivar o JSON de versão anterior na mesma transação antes de substituir `current`; no desktop copiar para .schema-1.bak. Não tentar converter catálogo de três ofertas em campanha de 120 registros. Preservar configurações e recorde válido; nova partida exige confirmação quando houver progresso legado.

## Validação e entrega

1. Conferência de todas as células relevantes contra JSON e regras; teste de corrupção.
2. Testes de domínio para quatro papéis, valores e datas exatos, filas/capacidades, imutabilidade/idempotência, simulação oculta, chuva, encerramento e conservação monetária.
3. Roundtrip de estado complexo com semente e filas; backups do formato antigo.
4. Lint, formatação, importação, inicialização e exportação Web.
5. Teste real de navegador: escolha, tutorial, abas, compra e venda no poço, dia 2 e retomada. Cenários suplementares para dias 10/15/20/30 usam estado validado de teste, sem API de debug no jogo.
6. Matriz de conformidade PDF/XLSX e decisões explícitas; resultados e limites separados dos registros da versão anterior. Sem publicação remota nem commit automático.

Continuidade: o pedido posterior de implantação autoriza commit, integração, tag, release e Pages conforme specs/003-primeira-release. A versão exibida no menu deve vir de ProjectSettings para acompanhar o incremento do Commitizen; isso não altera regras econômicas.
