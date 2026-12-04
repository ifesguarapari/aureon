# Dados e contratos

Catálogo versão 1: 120 eventos estáticos. Cada um tem id buyer-seller-ordinal, buyer/seller dentre quatro papéis, ordinal 1–10, product, price_minor, wellbeing_units, resource_cost_units, narrative, source_row. Valores inteiros em centésimos de réis de jogo e de ponto percentual: 25 réis = 2500 e 50% = 5000. Nenhuma mutação do catálogo em transações.

Envelope schema_version 2: state, settings, best_score. Estado: role; day 1–30; seed; agenda por comprador (30 IDs cada); purchases (máximo 5); intentions por outro morador (máximo 3 cada); completed; ledger; money e npc_money; resources/wellbeing/prestige (0–10000); taxes; trades; npc_trades; events; boost_until; position; status/reason. completed e ledger incluem transações ocultas, mas trades e abas contam apenas as do jogador. Histórico conserva os valores originais.

Transação: selecionar ID pendente → calcular cotação atual imutável → confirmar → revalidar disponibilidade/capacidade → transferir dinheiro e imposto → aplicar efeitos específicos → remover somente ID atendido → gravar histórico → verificar derrota → solicitar save. Falhas não alteram o estado. NPC sem saldo não é precondição de erro.

Resolução diária: simular operações ocultas do dia → evolução dos indicadores → derrota → conclusão se dia 30 → incrementar dia → evento único → gerar filas conforme capacidade → save. Calendário não é executado ao restaurar. Sorteio determinístico por seed/day e ordem salva; agendas e IDs em uso evitam duplicatas.

UI: menu expõe quatro profissões; Compras lista desejos próprios com vendedor; Vendas lista intenções com comprador e quantidade. Vendas exigem comprador próximo ao poço. Carteiro não vende e não é selecionável. Nenhum valor de saldo NPC é apresentado.
