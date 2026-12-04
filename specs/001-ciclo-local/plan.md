# Plano técnico

## Decisões

Godot 4.7.2 / GDScript / Compatibility / 1280×800, canvas_items e expansão responsiva. Mundo Node2D isométrico com Y-sort, CharacterBody2D e StaticBody2D. Cenas reutilizáveis de casa/personagem, AnimationPlayer para poses, estado simples de patrulha/espera/interação para NPCs. Nada de serviço de IA remoto.

Domínio RefCounted GameModel consome Balance Resource e conteúdo estático. Retorna resultado textual; muta apenas após validar operação inteira. Application na cena principal coordena domínio, HUD, áudio e persistência. Sem autoload: dependências explícitas por composição. Recursos de apresentação em .tscn/.tres/.gdshader, sem regras econômicas nos controles.

SaveRepository: IndexedDB nativo via JavaScriptBridge na Web, transação readwrite atômica e confirmação assíncrona. JSON validado no limite; native user:// com arquivo temporário e rename. Schema separado de versão do aplicativo. Interface permanece jogável em falha, alerta visível; Continuar só aparece para estado válido. Configurações e recorde locais no mesmo envelope. Sem importação de saves externos neste marco.

## Entregáveis e sequência

1. Constituir, especificar e registrar hipóteses e fontes.
2. Integrar CLI oficial em diretório gravável e fixar ferramentas; GitFlow.
3. Criar domínio, recursos e testes econômicos.
4. Criar SVGs originais e áudio determinístico, cenas editáveis e interface.
5. Integrar IndexedDB e acessibilidade; exportar e testar.
6. Confrontar requisitos e evidências; documentar pendências do épico.

## Orçamento Web
Sem threads, sem HDR, luzes locais limitadas e partículas limitadas; SVG rasterizado uma vez pelo importador. Sons mono PCM 22050 Hz; sem streaming obrigatório. Efeitos reduzidos desligam partículas e movimento ambiental. Meta inicial 60 FPS desktop a 1280×800, mínimo 30; registrar contexto real e tamanho comprimido da build. Sem prometer suporte móvel.

## Validação
Testes de transação/atomicidade/idempotência, dia 30/derrota, eventos, formato e roundtrip. Importação e execução headless, lint/formato, checks de dados e rede, exportação. Navegador real por HTTP para teclado, compra, encomenda, recarga, IndexedDB, persistência indisponível e layout. Separar evidências automatizadas de apreciação de áudio e arte.

## Otimização observada durante a validação

Objetos do mundo compartilham um atlas SVG e Resources AtlasTexture em resources/atlas. As fontes individuais continuam editáveis; tools/generate_art.py reconstrói atlas e regiões com margem. Isso permite batching de sprites sem fundir suas cenas, animações ou ordem por profundidade. O SVG do rio usa viewBox recortado e posição correspondente na cena; o shader processa apenas sua região, preservando coordenadas de animação no mundo. Pré-compressão gzip reduz transferência sem exigir APIs do jogo. Evidência e restrição do renderizador por software em docs/validation.md.
