# Modelo de dados

`Balance` e `TradeCatalog` são Resources editáveis (data/balance.tres e data/trade_catalog.tres), imutáveis durante a partida. O catálogo contém títulos, profissões, preços, recompensas, custos e efeitos, com três combinações de demonstração. Estado é Dictionary próprio, sem modificar recursos compartilhados.

Save JSON schema_version=1: state, settings, best_score. `state` vazio representa preferências sem partida. Caso haja progresso: day 1–30; resources/wellbeing/prestige 0–100; money/trades/taxes inteiros não negativos; npc_money por ID estável; completed contém IDs buy-NN/sell-NN; events contém storm/inflation/tax; status active/lost/won; reason textual; position [x,y] finita dentro do mapa.

IDs de ofertas gerados por tipo/dia. Definição diária é determinística; título/preço/efeito são derivados sem aplicar efeitos ao ler. Moeda inteira em réis; teto após multiplicadores de preço. Transferências conservam o dinheiro dos dois participantes. Tributos saem do circuito de NPCs e acumulam em taxes.

Persistência Web: IndexedDB `aureon-local`, versão de banco 1, store `progress`, chave `current`. O valor é o envelope JSON. Schema de save separado do esquema do banco e de config/version. Transação readwrite e confirmação oncomplete; gravações serializadas e fila guarda o snapshot mais recente. Sem migração automática de versões desconhecidas; recusa com aviso e sem sobrescrever até uma nova ação do usuário.

Desktop: user://aureon-save.json, escrita em .tmp, flush/close/rename. Configurações: volume 0–1, muted e reduced_effects booleanos. Pontuação é saldo + bem-estar + prestígio + 10 × negociações; todos os componentes ficam no estado salvo. Recorde só muda ao concluir uma campanha demonstrativa. Nenhum dado identifica pessoa.
