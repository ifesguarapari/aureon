# Pesquisa e análise de conformidade

PDF lido integralmente por extração de texto das 12 páginas. XLSX lido por ZIP/XML nas três abas: 120 Transações, Regras e Conversão Compra-Venda. DOCX original já consultado e preservado como contexto. As fontes foram copiadas sem alteração para o projeto; hashes no relatório de conformidade e no catálogo importado.

A etapa de pesquisa de speckit-plan recebeu uma auditoria independente, somente leitura, dos arquivos e da spec. Confirmou 120 eventos, 30 por comprador, dez por par, 88 nomes distintos, conversão exata 1,5 e nenhum conflito para produto de mesmo nome. Chamou atenção para direção comprador/vendedor, preços fracionários, persistência das filas e impossibilidade de exigir todas as vendas do carpinteiro com reposição disponível.

O usuário esclareceu diretamente a inflação em compras e vendas. Demais interpretações operacionais estão na spec e ADR 003. Não há interface externa para criar contratos HTTP. Contratos locais/UI e save estão em data-model.md. Constituição 1.1.0 compatível: precisão inteira de centésimos, fonte rastreável, persistência local, requisitos antes de código e testes observáveis.
