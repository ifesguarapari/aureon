# Plano 003

GitFlow usa main/develop e os prefixos feature/, release/ e hotfix/, com tag v. Commitizen calcula o incremento MINOR da versão de desenvolvimento 0.2.0 para 0.3.0, gera/verifica mensagens e prepara arquivos sem criar tag antecipadamente. Feature integra em develop; release parte de develop, passa por PR para main e retorna a develop. Nenhum force push.

Reutilizar Quality and Web via workflow_call, com checkout do SHA solicitado. O workflow de release valida tag anotada/versões/ancestralidade em main, reutiliza os checks, baixa a exportação, gera pacote e manifesto, implanta Pages e publica a GitHub Release. Ações fixadas por SHA oficial. Jobs de build têm leitura; implantação e publicação recebem somente as permissões respectivas.

O runner Ubuntu recebe ripgrep explicitamente: o primeiro check remoto identificou que rg não fazia parte da imagem hospedada. Os demais requisitos Python/engine/templates continuam fixados e verificados.

Hooks gdformat/gdlint executam serialmente: o cache inicial do gdtoolkit não suporta criação concorrente pelos lotes do pre-commit. A CI de push passou após instalar rg; a CI da PR expôs essa condição de cache frio, resolvida sem dispensar os hooks.

O roteiro Web aguarda a abertura e o fechamento da notícia nativa depois do callback IndexedDB, pois a confirmação de gravação pode chegar antes de a janela receber foco. Os artefatos de evidência incluem explicitamente o diretório oculto .test-results; os asserts econômicos e de retomada permanecem obrigatórios.

tools/release.py usa somente biblioteca padrão para verificar a tag e empacotar arquivos em ordem fixa, com hashes de conteúdo. Pages e ZIP recebem o mesmo diretório, incluindo release.json. Deploy mantém o domínio já configurado; não muda DNS. Notas em docs/releases/v0.3.0.md distinguem entrega funcional e homologações futuras.

Usar GitHub CLI autenticado para operações de escrita, pois o conector retornou 403. Criar issues de continuidade para GPU e revisão pedagógica/áudio, vincular documentação e encerrar #1 após verificar CI, release e site. Testar a URL HTTPS publicada com a mesma rotina de compra/venda/IndexedDB, em perfil isolado.
