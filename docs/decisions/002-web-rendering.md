# ADR 002 — Custo de apresentação na Web
Data: 2026-12-04 · estado: adotado para o protótipo.

A exportação usa os templates oficiais 4.7.2 sem recompilar a engine. O orçamento é governado por Compatibility, ausência de threads, poucos nós luminosos e partículas limitadas. Os primeiros testes funcionais passaram, mas o Firefox com llvmpipe apresentou cadência abaixo da meta. Essa condição não prova o desempenho com GPU.

O modo de efeitos reduzidos pausa a animação ambiental, oculta partículas, desliga luz e reduz força do shader a zero. A primeira comparação isolada mediu aproximadamente 15 quadros/s normais e 17 reduzidos, por requestAnimationFrame; a economia visual ajuda parcialmente, sem atribuir toda a lentidão aos efeitos.

Otimizações de implementação: atlas compartilhado para reduzir trocas de textura; viewBox recortado do rio para evitar shader em pixels transparentes; gzip determinístico para arquivos Web; áudio mono curto; fontes locais; nenhuma dependência remota em runtime. AtlasTexture preserva composição de cenas e Y-sort. O atlas acrescenta uma textura de aproximadamente 3,4 MiB antes de mipmaps; não incorpora imagens externas.

A medida de requestAnimationFrame é uma aproximação da cadência do navegador, não um contador interno da engine nem teste de usabilidade. Resultado após otimização e restrições restantes estão em docs/validation.md. Antes de declarar suporte de desempenho em equipamentos escolares, medir FPS da engine e GPU real em Chromium e Firefox; isso pertence à homologação do roadmap.
