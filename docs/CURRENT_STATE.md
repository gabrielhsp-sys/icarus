# Estado atual

Atualizado em: 2026-10-31

## Escopo e engine

- **desde 2026-10-31, Gabriel desenvolve sozinho e o design é o de [`REWORK.md`](REWORK.md)**
  (G-025): roguelite de subida em 5 fases (Terra/Creta, Cidade, Subida, Nuvens, Céu) montadas com
  pedaços sorteados, chefe Sol, dois finais, bênçãos, relíquias, Oficina, Conquistas e tutorial em
  Creta. O que o rework substituiu das decisões do grupo está em G-025 de
  [`DECISIONS.md`](DECISIONS.md); o histórico do grupo fica em [`GROUP-DECISIONS.md`](GROUP-DECISIONS.md)
- etapa atual: **ajustes de Gabriel em Creta (G-027)**, na branch local `rework/creta-ajustes`
  (a partir de `rework/fatia-creta`; sem push). Etapa 1 em `rework/fatia-creta`, etapa 0 em
  `rework/fundacao`. Próxima: Gabriel jogar e escolher os sons na galeria; depois a etapa 2
- **DECIDIDO (Gabriel), G-027:** pulo manual (Espaço; segurar = mais alto; no ar, toque bate as
  asas e segurar plana), subida de cerca de 8 minutos, inimigos que endurecem com a altura,
  sons escolhidos numa galeria dentro do jogo, ESC pausa
- **DECIDIDO (Gabriel), G-026:** mecânica central Luz e Sombra com penas; fio de Ariadne;
  engenhocas; relíquia guardada entre partidas; lugares sorteados para os poderes temporários
  (registrado, **ainda não implementado**: os pedaços têm 0 ou 1 lugar de poder)
- continuam valendo: Godot 4.7.2 + GDScript (G-002), Ícaro, plataformas e inimigos em 3D com fundos
  2D (G-004), modelos `.glb` com 1 unidade = 1 metro (G-015), câmera em perspectiva (G-014), low
  poly cartoon (G-021), janela 1920×1080
- guia para quem vai mexer no projeto (Windows, Git, Godot 4.7.2): [`COMO-COMECAR.md`](COMO-COMECAR.md)

## Projeto — TÉCNICO

- **protótipo jogável** com arte provisória: tela inicial → partida → cutscene final → créditos →
  tela inicial; mapa das cenas, números de ajuste e como trocar cada peça em
  [`ARQUITETURA.md`](ARQUITETURA.md)
- `project.godot`: cena principal `res://scenes/telas/tela_inicial.tscn`; janela 1920×1080 (G-022),
  escala `canvas_items`, proporção mantida; autoloads `Partida`, `Sons`, `Telas` e `Efeitos`; tema
  da interface `assets/interface/tema.tres`; ações
  `mover_esquerda` (A), `mover_direita` (D) e `atirar` (botão esquerdo **e** direito do mouse);
  nomes das camadas de física
- mundo 3D travado no plano do jogo (z = 0), câmera em perspectiva que só sobe (G-014)
- uma cena por elemento; cada elemento 3D tem um nó `Visual` com a forma provisória, menos Ícaro,
  que já usa o modelo de Guilherme Falcucci (abaixo)
- todos os números de ajuste da jogabilidade em `scripts/ajustes.gd` — valores iniciais, para
  testar e mudar; as animações provisórias têm os números no próprio script
- regras sem cena em `scripts/logica/`, com testes em `scripts/testes/`
- formas provisórias low poly feitas por script no Blender, em `assets/models/_provisorio/` (Git
  LFS): as quatro plataformas chanfradas (topo em y = 0), o inimigo genérico com olhos e a flecha.
  O Ícaro provisório ficou na pasta, sem uso
- Ícaro: modelo de Guilherme Falcucci, `assets/models/icaro.glb` (Git LFS, 16 nós), no jogo, na
  cutscene final e na tela inicial, pela mesma cena (`scenes/icaro/modelo_do_icaro.tscn`), que
  guarda a escala, para ele ter a altura da colisão com os pés na origem. Cinco animações em loop
  (G-027): no chão `Parado` ou `Andar`, no ar `Subindo` ou `Caindo` pela velocidade vertical,
  planando `Planar` (regra em `scripts/logica/animacao_do_icaro.gd`, com teste), misturadas por
  `TRANSICAO_ENTRE_CLIPES` na troca; a cutscene toca `Caindo` e as chamas pintam `Asa_Dir` e `Asa_Esq`; a tela inicial toca
  `Subindo`. Na etapa 0 os pontos de giro foram refeitos pelos vértices, os dois clipes refeitos e
  um olho com as faces para dentro foi virado. Como trocar e de quais nomes o código depende:
  [`ARQUITETURA.md`](ARQUITETURA.md#o-modelo-de-ícaro)
- subida: 25 pedaços desenhados à mão (5 por fase, `scripts/logica/pedacos.gd`), sorteados a cada
  partida por `Fases.montar`; desde G-027, 5 pedaços de 30 m por fase, 750 m até o céu (antes 9
  pedaços e 1350 m). A regra de alcance (`scripts/logica/alcance.gd`) conta o pulo máximo, sem asas
  nem dash, e confere os pedaços sem abrir o jogo. A conta dos 7,5 minutos e a tabela antes/depois:
  [`REWORK.md`](REWORK.md#ritmo-com-o-pulo-manual-g-027)
- **apresentação provisória** (branch `feat/vibe-indie`): toon shading e contorno, paleta por
  cenário, luz e bloom na subida, game feel (squash, poeira, boing, tremor, hit stop, partículas),
  recorde salvo, marcas de altura, faixa de cenário, fonte Lilita One (OFL), frases do mito e
  cutscene com câmera lenta. Cada camada tem liga/desliga em `scripts/ajustes.gd`; a tabela está
  em [`ARQUITETURA.md`](ARQUITETURA.md#efeitos-e-como-desligar) e as referências em
  [`GAME-FEEL.md`](GAME-FEEL.md)
- recorde em `user://recorde.cfg` (onde fica em cada sistema:
  [`ARQUITETURA.md`](ARQUITETURA.md#onde-fica-o-recorde))
- **etapa 1 (Creta)** (números iniciais em `scripts/ajustes.gd`, para ajustar jogando): 5 penas; Luz e Sombra (Sol no alto, sombra em tempo real que bate
  com o teste de sombra, olhar do Sol a cada 15 s); dash, bater asas e planar; fio de Ariadne;
  engenhocas (gancho e escudo de bronze) em 2 baús; altar com 5 bênçãos; guardas de Minos;
  tutorial em painéis de cerâmica; céu de amanhecer e paisagem com parallax; menu de teste no F1
  (só debug). Nas outras 4 fases, as mecânicas novas valem, mas o conteúdo é o da etapa 0
- sons (G-027): os 30 da Kenney saíram; cada ação tem candidatos de som natural em
  `assets/audio/sons/<ação>/` e toca o escolhido na galeria de sons (F1), guardado em
  `assets/audio/escolha_dos_sons.cfg`; até haver escolha, o primeiro (lista, fontes e licenças em
  `CREDITOS.md`; som próprio: `ARQUITETURA.md`)
- pausa (G-027): ESC pausa; volumes da música e dos efeitos guardados em `user://opcoes.cfg`
- menu de teste (F1, só debug): bênçãos, engenhocas, penas, olhar do Sol, teste de sombra e, desde
  G-027, ir para qualquer fase, pular para o fim da fase, invencível, altura e FPS, galeria de sons
- modelos de Creta em `assets/models/creta/`: guarda e baú (Kenney, CC0), coluna e altar
  provisórios gerados por script
- música tema (`assets/audio/musica_tema.ogg`, 4 min 9 s, de Gabriel, no FL Studio) tocando da tela
  inicial aos créditos, sem recomeçar na troca de cena. Normalizada na etapa 0 para −16,0 LUFS
  integrado e pico real de −1,6 dBTP (antes −31,3 LUFS e −15,4 dBTP), a partir do `.ogg`; o mp3
  original não está no projeto. Loop decidido por Gabriel em 2026-09-28:
  repete o arquivo inteiro, e o silêncio de 1,2 s do fim foi cortado no próprio `.ogg`, então o
  fade-out emenda direto no fade-in
- fundos: 5 nomes prontos para PNG em `assets/textures/`; nenhum PNG ainda. Creta usa a paisagem
  procedural (`assets/shaders/paisagem_de_creta.gdshader`); as outras fases, o degradê provisório
- `.gitignore` do Godot 4 (`.godot/`, `/android/`, saídas de exportação: `/build/`, `/export/`,
  `*.pck`, `*.exe`, `*.x86_64`, `*.apk`, `*.aab`, `*.dmg`, `/*.zip`), backups do Blender,
  `renders/`, `tmp/`, `*.log`, editores e `.env`
- Git LFS para `*.blend`, `*.glb`, `*.png`, `*.jpg`, `*.jpeg`, `*.wav`, `*.ogg`, `*.mp3`, `*.ttf`,
  `*.otf` e `*.fbx`, verificado com `git check-attr`

### Padrões provisórios

Implementados para o protótipo funcionar; desde G-025 são decisões de Gabriel e mudam nas próximas
etapas do rework:

- inimigo genérico: um tipo só, andando de um lado para o outro (os inimigos de cada fase entram
  nas etapas 1 e 2)
- atirar com o botão esquerdo e com o direito do mouse; segurar o botão atira de novo a cada
  intervalo; a flecha vai na direção do cursor
- plataformas atravessáveis por baixo; Ícaro não passa das bordas laterais
- um poder por vez: pegar outro item substitui o poder ativo
- cada inimigo causa um contato por encontro (ao começar a encostar), não um por quadro
- o score nunca fica abaixo de zero
- as 5 fases têm a mesma altura (5 pedaços de 30 m desde G-027)
- o som `asas` toca só no início da cutscene final; andando, tocam os passos (`passo`)
- os créditos listam a divisão de tarefas (G-013); "Voltar ao início" volta à tela inicial
- ESC pausa só dentro da partida (G-027); na tela inicial e nos créditos não faz nada, e o jogo
  fecha pela janela
- nomes dos arquivos de fundo (`fundo_1_terra_creta.png` …) e de som (`pulo.ogg` …)
- todos os números de `scripts/ajustes.gd`
- depois do dano, Ícaro atravessa as plataformas por um instante (`TEMPO_SEM_QUIQUE_DEPOIS_DO_DANO`),
  para o empurrão de G-018 ter efeito
- toda a apresentação e a meta da branch `feat/vibe-indie` (tabela em `ARQUITETURA.md`)

### Para Gabriel aprovar

- o texto curto sobre a tela preta ao cair (altura e recorde); G-020 fala só de tela preta e
  reinício. Desliga com `TEXTO_NA_TELA_PRETA = false`
- as frases do mito em `scripts/textos.gd` (desliga com `FRASES = false`)
- as animações `Subindo` e `Caindo` refeitas na etapa 0, e o ritmo novo, jogando
- a fonte Lilita One (OFL) e o estilo toon com contorno

## Validação — TÉCNICO (verificado)

Desde 2026-10-22 a validação roda no Windows com WSL2, usando o Godot 4.7.2 instalado pelo winget
(`%LOCALAPPDATA%\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe\Godot_v4.7.2-stable_win64_console.exe`),
e não mais com o Godot do Flathub no Fedora. Em 2026-10-30, nessa instalação, `--quit`, os testes
de regra e o teste de fumaça deram o mesmo resultado descrito abaixo.

Em 2026-10-31, ajustes de Gabriel em Creta (G-027, branch `rework/creta-ajustes`):

- `--headless --path . --quit`: código 0, só com o aviso de áudio ao fechar já aceito
- `rodar_testes.gd`: 136 testes de regra (38 novos: pulo manual e tolerâncias, 5 clipes, alcance
  do pulo manual, opções de volume, mira do guarda, vida dos inimigos, escudo por fase, visão com a
  espessura da flecha, galeria de sons), 0 falhas, código 0
- `fumaca_fluxo.gd`: "fumaça ok", 92 etapas (66 antes), código 0. Etapas que dependiam do salto
  automático mudaram: "Ícaro salta sozinho" virou "sem o Espaço fica parado", "segurado pula alto"
  e "soltar cedo pula mais baixo"; os pulos antes da lição do dash agora são apertados; depois do
  teste do D, Ícaro volta à plataforma (sem quicar, andar para fora é cair); os inimigos sorteados
  saem antes das etapas de movimento (parado, Ícaro é alvo dos guardas); a batida de asas é
  esperada depois da tolerância do pouso. Novas: tutorial do começo, pausa e volume, refazer o
  tutorial, voltar ao menu, guarda com escudo, F1 ampliado, galeria
- sondas temporárias (apagadas): guardas nos 5 pedaços de Creta antes e depois (tabela no
  `CHANGELOG.md`); o que a tela mostra em cada altura (score, não metros); conta do ritmo
- `icaro.glb`: 5 clipes conferidos no Blender (nenhum braço encosta na cabeça, juntas presas ao
  corpo como no `Caindo` aprovado), validado com `validate_glb.py`; transições sem pulo de pose
  (teste); renders em `C:\Users\bonaz\Dev\tests\icaro-clipes\r2\`
- quadros gravados com janela (`--write-movie`, pasta temporária apagada): tutorial em ordem,
  Subindo, Planar e Parado de perto, guarda mirando com a linha vermelha e acertando Ícaro parado na
  luz em 2,1 s (penas 5 → 4), guarda com escudo e barrinha, pausa, F1 e galeria
- sons: 87 candidatos, maior pico −1,0 dBFS

Em 2026-10-31, etapa 1 do rework (branch `rework/fatia-creta`):

- `--headless --path . --quit`: código 0, só com o aviso de áudio ao fechar já aceito
- `rodar_testes.gd`: 98 testes de regra (43 novos), 0 falhas, código 0
- `fumaca_fluxo.gd`: "fumaça ok", 66 etapas (31 antes), código 0, com etapas novas para penas, dash, asas, planar, fio,
  engenhocas, baú, guarda, altar, bênçãos, tutorial e menu de teste
- sonda com janela e `--write-movie` (pasta temporária fora do repositório, apagada): com o fundo
  de luz e sombra em preto e branco, 3969 pontos da tela comparados com o teste de sombra: 3938
  batem, 31 divergem só a até 0,15 m de uma borda de sombra (o serrilhado do shadow map), 0
  longe das bordas. Olhar forçado com Ícaro na sombra: penas 5 → 5; na luz: 5 → 4, com o sol de
  "exposto" sobre ele no aviso. A lição do dash aparece depois de alguns pulos e some depois do dash
- `.glb` de Creta validados com `validate_glb.py`; sons medidos (RMS ativo e pico ≤ −0,8 dBFS)

Em 2026-10-31, etapa 0 do rework (branch `rework/fundacao`):

- `--headless --path . --quit`: código 0, só com o aviso de áudio ao fechar já aceito
- `rodar_testes.gd`: 55 testes de regra (20 novos), 0 falhas, código 0
- `fumaca_fluxo.gd`: 31 etapas, "fumaça ok", código 0, sem mudar nenhuma etapa
- `icaro.glb` refeito: validado (`validate_glb.py`), mesmos 16 nós, 21 materiais e 2 clipes; nas
  poses extremas de `Subindo` e `Caindo` todo membro cruza o corpo, com a junta a no máximo 0,011
  unidade dele (antes os braços nunca encostavam e ficavam a até 0,52); renders de perto de ombros e
  quadris, de frente e de lado, fora do repositório
- sondas temporárias no jogo: giro máximo de um membro num quadro no topo do salto, de 89° para 15°;
  altura do pulo medida 3,30 m; com o `icaro.glb` antigo um olho aparecia coberto pela cor do
  contorno, com o novo os dois aparecem; robô jogando a subida nova a 2,0 m/s (antes 2,8 m/s, mas
  morrendo antes de 225 m em 6 de 6 corridas)
- música medida com `ffmpeg` (`ebur128`): −16,0 LUFS, −1,6 dBTP
- quadros gravados com janela (`--write-movie`, numa pasta temporária já apagada): Ícaro de perto
  passando por `Subindo` e `Caindo`, com os ombros presos e os dois olhos; a subida de longe, com as
  plataformas espaçadas, itens e pula-pula

Em 2026-10-31, depois de juntar o modelo de Ícaro numa cena só (`modelo_do_icaro.tscn`):

- `--headless --path . --quit`: código 0, só com o aviso de áudio ao fechar já aceito
- `rodar_testes.gd`: 35 testes de regra, 0 falhas, código 0
- `fumaca_fluxo.gd`: 31 etapas, "fumaça ok", código 0
- sonda temporária: nas três cenas o modelo fica com a mesma escala e o mesmo deslocamento de
  antes; no jogo, com impulsos para cima, 17 trocas de clipe e nenhum reinício no meio; tela
  inicial tocando `Subindo` em loop; cutscene tocando `Caindo`, com as duas asas cor de fogo

Em 2026-10-30, depois da troca do Ícaro pelo `icaro.glb` (branch `feat/icaro-animado`):

- `--headless --path . --quit`: código 0, só com o aviso de áudio ao fechar já aceito
- `rodar_testes.gd`: 35 testes de regra (2 novos, da animação de Ícaro), 0 falhas, código 0
- `fumaca_fluxo.gd`: 31 etapas, "fumaça ok", código 0
- sonda temporária no jogo: modelo com 1,600 de altura pelos vértices (a cápsula tem 1,6), pés e
  centro na origem; em 480 quadros de pulos, o clipe tocando sempre bateu com a regra, 14 trocas e
  nenhum reinício no meio de um clipe; os dois clipes repetem; na cutscene, `Asa_Dir` e `Asa_Esq`
  ficam cor de fogo
- quadros gravados com janela (`--write-movie`): tela inicial, subida e queda com as duas poses,
  inclinação ao andar, amassa no pouso, piscada depois do dano, aura e rastro do poder, troca para
  Cidade e Céu, cutscene com fogo, frase final e créditos. Com `--write-movie` o teste de fumaça
  acusa falha na passagem da cutscene para os créditos: os limites de espera dele são em tempo real
  e a gravação deixa o tempo do jogo mais lento; nos quadros a cutscene chega aos créditos

Em 2026-09-28, com Godot 4.7.2 (Flathub):

- `--headless --path . --import`: código 0, sem ERROR/WARNING
- `--headless --path . --quit`: código 0. Com a música tocando, o Godot imprime ao fechar 1
  WARNING (4 instâncias vazadas) e 1 ERROR (2 recursos em uso): a reprodução ainda está presa no
  servidor de áudio, que só a solta uns quadros depois de a música parar. Aparece em qualquer saída
  com a música tocando: no `--quit`, no fim do teste de fumaça e também no ESC (conferido com e sem
  janela). Fica só no console, com código de saída 0; aceito por Gabriel em 2026-09-28
- `--script res://scripts/testes/rodar_testes.gd`: 33 testes de regra, 0 falhas, código 0
- `--script res://scripts/testes/fumaca_fluxo.gd`: 31 etapas, 0 falhas, código 0, em 5 execuções
  seguidas (mesmo aviso ao fechar que o `--quit`)
- música: sem janela, o mixer do Godot produziu som não nulo, a posição continuou na troca da tela
  inicial para o jogo e para os créditos, e passou do fim do arquivo para o início sem parar; os
  picos medidos batem com os do `ffmpeg` no mesmo trecho
- recorde salvo numa execução e lido igual numa segunda execução separada
- 7 `.glb` provisórios validados (`validate_glb.py`), importados sem erro e medidos no Godot
- com janela, todos os efeitos ligados, numa AMD Radeon RX 580 com monitor de 180 Hz e V-Sync: jogo
  entre 171 e 180 FPS, cutscene com mínimo de 177, tela inicial em 180

Só dá para conferir jogando: a sensação do salto e do movimento, a dificuldade, se os efeitos
ajudam ou cansam, a leitura do HUD e das faixas, e o desempenho em computadores mais fracos.

## Próximos passos

- Gabriel: jogar a fatia de Creta e ajustar os números de `scripts/ajustes.gd` (olhar do Sol,
  ângulo do Sol, dash, asas, planar, guardas, recargas)
- **para Gabriel decidir (escolhas desta etapa, todas fáceis de mudar):** o que o baú dá quando
  Ícaro já tem as duas engenhocas (hoje só abre; proposta: repor uma pena); encostar no guarda não
  dá golpe (só a flecha dele); o golpe de luz não empurra Ícaro; a luz ignora o poder escudo (só a
  sombra protege); se a última plataforma segura já saiu da tela, o fio leva à mais baixa ainda à
  vista; os guardas tomaram o lugar do inimigo genérico em Creta (tabela de inimigos do
  `REWORK.md`); o intervalo do olhar já tem valores para as 5 fases; raridades iniciais (Hermes e
  Ártemis comuns, Zeus e Poseidon raras, Atena épica); a lição do fio aparece depois que ele
  salva, e some sozinha
- **para Gabriel decidir (G-027, nada foi trocado):**
  - os sons, na galeria (F1 → Galeria de sons). Ficaram com 1 candidato só: `bencao`,
    `engenhoca_sem_alvo`, `escudo_bloqueou` e `guarda_mira`; 29 de 33 ações têm 2 ou 3
  - o modelo do guarda: o atual (Kenney, CC0) contra três soldados low poly do Poly Pizza, renders
    lado a lado em `C:\Users\bonaz\Dev\tests\guarda-candidatos\guardas_frente.png` e
    `guardas_tres_quartos.png`: "Roman Centurion" de blaeksprut (CC-BY, 2876 triângulos,
    https://poly.pizza/m/g2ckFsGszB), "Warrior" de mastjie (CC0, 4300, https://poly.pizza/m/Z6ZUtm6kc1) e
    "Warrior" de mastjie (CC0, 4222, https://poly.pizza/m/RaWl2GJ0NZ). Nenhum grego/hoplita livre
    apareceu; os três têm proporção realista (o atual é cartum como Ícaro) e não têm animação
  - propostas desta etapa: escudo bloqueia até 45° acima da horizontal e o guarda com escudo gira
    devagar; o toque no ar bate as asas 0,12 s depois do aperto (para não engolir o pulo guardado);
    ESC fora da partida não faz nada; o altar passou para a entrada do 3º pedaço de Creta (60 m)
  - jogar e cronometrar a subida: os 7,5 min são conta com 0,25 s no chão por pulo
- implementar os 2 ou 3 lugares sorteados de poder temporário por pedaço (decidido, não feito)
- etapa 2 do rework: a subida completa, relíquias e eventos
