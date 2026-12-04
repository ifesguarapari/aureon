# Pesquisa e produção de áudio
Pesquisa em 2026-12-04. Arquivos incorporados: **somente síntese original**, produzida por tools/generate_audio.py, autoria de contribuição do projeto Aureon, licença MIT do repositório. Nenhuma gravação de terceiros ou material de Freesound foi baixado/incorporado.

## Referências para estudo

- [SFB Games — ChipTone](https://sfbgames.itch.io/chiptone): síntese e edição de efeitos curtos. Referência de método e organização de envelopes/variações; o programa e seus arquivos não integram a build.
- [Freesound — FAQ e licenças](https://freesound.org/help/faq/): consulta sobre atribuição e distinções de licenças. Não se presume que a licença do site se aplique a todos os sons.
- [Godot — Audio streams](https://docs.godotengine.org/en/stable/tutorials/audio/audio_streams.html): reprodução Sample na Web; limitações de efeitos de bus e streaming. Preferimos WAVs curtos com envelope já aplicado, sem depender de efeitos de bus.
- [Godot 4.7 — exportação Web](https://docs.godotengine.org/en/4.7/tutorials/export/exporting_for_web.html): reprodução iniciada por gesto do usuário e limitações do navegador.

## Materiais entregues

| WAV | Evento | Método |
| --- | --- | --- |
| ui | Abrir negociação/diálogo | Dois tons curtos, envelope rápido |
| step | Passos, máximo a cada 0,36 s | Ruído com transientes e dois graves amortecidos |
| purchase | Compra confirmada | Três tons ascendentes |
| coins | Transferência de moedas na compra | Parciais agudas defasadas, envelope metálico |
| delivery | Entrega da encomenda | Três notas espaçadas |
| wood | Ação de carpintaria | Ruído percussivo e ressonâncias graves curtas |
| news | Mensageiro | Motivo de três notas |
| day | Início/passagem do dia | Acorde arpejado com decaimento suave |
| ambient | Ambiência discreta | Tons graves muito baixos e pequenos motivos agudos; repetição após término |

PCM mono, 16 bits, 22050 Hz. Semente 1550; senoides, ruído pseudoaleatório, ataque/decaimento e fade final. Gerar com `python3 tools/generate_audio.py`. Parâmetros por som estão no script. Volume de passos e ambiência abaixo dos sinais de ação; mute e volume do barramento Master. A ambiência é estilizada, sem alegação de registro histórico/biológico da Mata Atlântica.

O teste automático verifica existência, ausência de clipping e execução sem erros. A apreciação perceptiva por uma pessoa continua necessária; captura visual e navegador headless não comprovam qualidade sonora percebida.
