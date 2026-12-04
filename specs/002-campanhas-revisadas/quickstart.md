# Validar a revisão

1. Preparar ambiente conforme README e executar scripts/check.sh.
2. Executar python3 tools/import_transactions.py --check: as 120 linhas devem coincidir integralmente com o JSON.
3. Exportar e servir Web. Escolher profissão e iniciar; HUD deve mostrar 25 réis e três barras em 50%.
4. Ler tutorial do carteiro. Abrir Compras, selecionar desejo e verificar tabela/mercado/imposto/efeito antes de confirmar.
5. Abrir Vendas, aproximar do comprador no poço e atender sua intenção. Somente ela desaparece. Sem recusa e sem saldo NPC na tela.
6. Encerrar dia: notícia de fechamento da estrada no dia 2; pendências anteriores persistem. Reload e Continuar preservam profissão, filas e contas.
7. Repetir com quatro profissões. Testes de domínio cobrem chuva, dias 15/20/30, limites, frações e quatro trajetórias de sobrevivência.
8. Conferir backup do save legado no IndexedDB ou arquivo nativo após iniciar uma nova campanha.
9. Com o servidor em 8060, executar `python3 tests/web_scenarios.py`: oito casos no Firefox conferem chuva por profissão, inflação, imposto e conclusão na interface. Os saves controlados de teste são gerados por scripts/check.sh; não substituem as trajetórias econômicas dos testes de domínio.

Resultado de exemplo independente do sorteio: Cesto de verduras vale 0,50 réis e +3 p.p. em compra; sua venda custa 4,5 p.p. de recursos. No dia 20, preço de mercado 0,60, compra 0,66 e receita da venda 0,54.
