# 003 — Primeira release e implantação

Pedido direto de 2026-12-04: implantar a versão, usar Commitizen, GitFlow e SemVer, finalizar a issue #1 e a feature e criar a primeira release. Essa autorização substitui a restrição anterior de não publicar. Regras do jogo continuam definidas em specs/002-campanhas-revisadas.

| ID | Aceitação |
| --- | --- |
| L01 | Registrar a implementação com Commitizen/Conventional Commits e hooks ativos; integrar feature/issue/1 em develop, sem reescrever histórico. |
| L02 | Preparar release/0.3.0 a partir de develop; calcular pelo Commitizen o incremento MINOR de 0.2.0 para 0.3.0, sincronizada com project.godot e changelog. Criar tag anotada v0.3.0 somente no commit consolidado em main; reintegrar em develop. |
| L03 | GitHub Actions deve validar o commit entregue, executar checks, exportar e testar navegador. Publicação não deve dispensar checks por serem locais. |
| L04 | A tag precisa coincidir com as versões dos arquivos e apontar para commit presente em main. ZIP, SHA256SUMS e release.json devem identificar esse commit e os arquivos entregues. |
| L05 | Implantar o mesmo pacote no GitHub Pages já configurado para aureon.ifes.app.br e publicar a primeira GitHub Release com notas, pacote Web e checksum. Confirmar versão/commit pelo site publicado. |
| L06 | Encerrar a issue #1 e remover branches temporárias somente após integração/publicação verificadas. Preservar GPU e revisão pedagógica em issues próprias, sem declarar essas homologações concluídas. |

Sem nova API de rede no jogo, mudança do schema 2 ou alteração dos valores autorais. A primeira release permanece na série de desenvolvimento 0.x; primeira publicação não implica versão 1.0.0 nem homologação de equipamentos escolares.
