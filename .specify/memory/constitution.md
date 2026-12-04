# Constituição do Aureon
Versão 1.1.0 · ratificada em 2026-12-04

1. **Fidelidade e evidência.** O pedido direto do usuário prevalece sobre anexos, issues e exemplos. Registrar hipóteses; distinguir simulação, fato histórico e licença artística.
2. **Web e autonomia local.** Godot 4.7.2 Standard, Compatibility, GDScript, Web sem threads. Nenhuma API de rede no jogo. Salvamentos e pontuações em IndexedDB; falhas devem ser visíveis.
3. **Economia verificável.** Uma regra tem uma implementação no domínio. Validar antes de mutar, usar representação inteira em centésimos de réis e pontos percentuais, IDs estáveis e operações idempotentes. Testar riscos econômicos e persistência.
4. **SDD persistente.** Especificação → esclarecimentos → plano → checklist → tarefas → análise → implementação → convergência. Atualizar especificações antes de mudar comportamento; manter rastreabilidade.
5. **Recursos editáveis.** Cenas, temas, materiais e animações em arquivos Godot; fontes de arte em SVG. Áudio reproduzível e referências/licenças documentadas.
6. **Acesso e desempenho.** Português brasileiro, texto legível, foco de teclado, áudio opcional, efeitos reduzidos. Medir a build real, sem equiparar headless a teste de navegador.
7. **Entrega honesta.** Evidências executadas e limitações explícitas. GitFlow, Conventional Commits, SemVer, lint, hooks e CI. Não marcar o épico #1 concluído antes da campanha validada.

Alterações constitucionais exigem motivo, versão e revisão do impacto nas especificações. Este documento prevalece sobre templates genéricos do Spec Kit.

Revisão 1.1.0: precisão fracionária exigida pelo PDF/XLSX revisados; mantém aritmética fixa e rastreabilidade. Fontes novas substituem hipóteses antigas quando divergirem.
