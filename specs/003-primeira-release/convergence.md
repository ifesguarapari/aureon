# Convergência da primeira release

Resultado final: **converged** no escopo L01–L06. O pedido de publicação foi implementado e verificado em repositório, CI, release e site público. A avaliação usou as evidências executadas, além das tarefas; não inferiu sucesso apenas pelos checkboxes.

| Requisito | Evidência |
| --- | --- |
| L01 | Commit da implementação criado no assistente Commitizen; hooks ativos; feature finalizada em develop pelo GitFlow, sem reescrever histórico |
| L02 | Incremento MINOR calculado pelo Commitizen; release/0.3.0 criada a partir de develop; PR #4 aprovada/integrada; tag anotada no commit de main; tag reintegrada em develop |
| L03 | Checks de PR, main, develop e tag aprovados; domínio, persistência, apresentação, exportação e ciclo Chromium executados remotamente |
| L04 | Gate verifica tag/versões/ancestralidade; nove testes protegem identidades inválidas e pacote; ZIP, checksum e manifesto do commit bce755b conferidos; 24 arquivos do Pages iguais ao ZIP |
| L05 | Workflow completo verify → validate → package → deploy → publish aprovado; HTTPS existente ativado; release pública com ZIP, SHA256SUMS e relatório; compra/venda/retomada/backup testados no endereço público |
| L06 | Issue #1 encerrada após publicação/testes; branches temporárias removidas pelo GitFlow; GPU e revisão humana preservadas nas issues #2/#3 |

Sem lacunas novas neste escopo e sem tarefa vazia de convergência. As limitações de homologação permanecem fora da primeira publicação, explicitamente rastreadas. Os princípios constitucionais de fonte, autonomia local, precisão, SDD, recursos editáveis, acesso e entrega honesta foram preservados; não foi adicionada API de rede no jogo nem alterado o schema 2.

Evidências e URLs em [validação da release](../../docs/releases/v0.3.0-validation.md). A fonte e os resultados da revisão econômica continuam em specs/002-campanhas-revisadas e docs/validation.md.
