# Changelog

## 2026-12-03 — Entrega

- Icarus 1.0 entregue e apresentado; a `main` recebe o rework (PRs #8 e #9) e o repositório fica
  público; selo "entregue" no README

## 2026-12-03 — README de vitrine para a entrega

- README refeito para a página do GitHub: banner com o título, botão de download da Release,
  selos, menu de navegação, GIF da abertura com as frases do jogo, os dois finais (em spoiler),
  fluxo da partida em Mermaid, mecânicas, controles com teclas, tabela de técnicas de Computação
  Gráfica com link para cada shader e script, grupo e documentação; o guia de desenvolvimento
  ficou em seções recolhíveis
- imagens novas em `docs/imagens/readme/` em `.webp` e `.gif`, formatos que o `.gitattributes` não manda para o LFS

## 2026-12-02 — Icarus 1.0: abertura, A/D, ícone, `.exe` de release e repositório (decisões 1–7 de Gabriel, 2026-12-02)

- **A/D (G-096):** braço e perna esquerdos levantavam na troca de direção; a mistura entre clipes
  ganha um `RESET` salvo (`assets/models/icaro_novo_reset.tres`, o primeiro quadro do `Parado`) como
  referência; `teste_modelo_do_icaro` mede as 20 trocas
- **abertura (G-097):** "não tocou" porque o save do computador de Gabriel já a marcava como vista (o
  editor e o `.exe` dividem o `tutorial.cfg`); sem save, ela abre; a fumaça cobre os dois caminhos
- **músicas (G-094):** ficam "Crusade" e "Ending Scene"; as outras 4 candidatas saem
- **narração (G-095):** descartada; o módulo saiu (G-087 vira histórico)
- **ícone (G-098):** Ícaro em figura negra sobre o sol, no `.exe`, na janela e na barra de tarefas;
  os outros 2 candidatos ficam fora do repositório
- **vídeo (G-099):** Forward+ com queda para OpenGL 3.3 escrita no `project.godot`
- **aviso de conquista (G-100):** espera o clarão da supernova acabar
- **vitrine (G-093, G-101):** README novo, com prints, controles, o grupo e o link da Release;
  `docs/LEIAME.txt` do zip; crédito das ilustrações "geradas com o Gemini e editadas pelo grupo";
  `VERSAO` "1.0"; G-083 a G-090 confirmadas (menos G-087)
- **`.exe` 1.0 final com o F1 (G-102):** o `.exe` da Release passa a ser o export de debug do mesmo
  código, para mostrar fases, chefe, finais e cutscenes pelo F1; um arquivo só, ícone próprio, sem
  console, em `C:\Users\DarkOS\Dev\builds\icarus\2026-12-02-final-f1\`; LEIAME com a seção do F1;
  zip e `SHA256SUMS.txt` novos
- **`.exe` 1.0 de release (substituído na Release por G-102):** um arquivo só, ícone próprio, sem console e sem F1, em
  `C:\Users\DarkOS\Dev\builds\icarus\2026-12-02-final\` (`Icarus.exe` e `Icarus-1.0.zip`); Release
  `v1.0` no GitHub

## 2026-11-28 — Ícaro novo com as animações antigas, voo vertical, clarão, trilhas e narração, créditos do grupo (decisões 1–9 de Gabriel, 2026-11-27)

- **Ícaro novo (G-083):** o `Icaro.blend` de 27/11 com os 5 clipes antigos convertidos para o repouso
  novo (o mesmo movimento); peças renomeadas e presas no `Corpo`; normais para fora (acabaram as partes
  pretas); 4,00 flechas/s; `teste_icaro_novo` compara com o `icaro.glb`
- **Voo de Ouro na vertical (G-084, G-085):** câmera de lado, Ícaro sobe sozinho, A/D para os lados,
  faixas de fogo com vão descem do alto; a que bate leva Ícaro 2 m para baixo e atrasa, com tranco,
  brilho e som, sem dano; o coração espera no alto da tela. A câmera atrás (G-079) saiu. Causa das
  rodelas inertes: a passagem perdia 28% das ondas
- **clarão (G-086):** sem as relíquias, a tela clareia até o branco e o mito entra num fade
- **narração (G-087):** um arquivo por quadro em `assets/audio/narracao/`; o quadro dura a fala + 0,8 s
  e a música abaixa; roteiro em `docs/ROTEIRO_NARRACAO.md`
- **trilhas (G-088):** a tema sai da abertura e dos finais; 3 candidatas por momento no F1 (Kevin
  MacLeod, Matthew Pablo, nene; CC-BY e CC0)
- **créditos (G-089):** cartão da pontuação e depois só o grupo, pela divisão de áreas; o resto no
  `docs/CREDITOS.md` e no `LEIAME.txt`
- **arco a 4,00 flechas/s (G-092):** dava 3,75/s desde `d4bf62e` (resto de ponto flutuante no `== 0.0`)
- **`.exe` de teste:** "teste 2026-11-28", debug (F1), `builds/icarus/2026-11-28-b/`, 136 MB
- **também:** exportação sem `icaro.glb`/`icaro_animado.glb` (G-090); LEIAME com o F1 e o voo; as
  duas intermitências da fumaça diagnosticadas e corrigidas na própria fumaça (caminho da flecha
  livre de sólidos; o pulo da abertura com limite separado do carregar); modos `vitrine` e `clarao` e
  opção `creditos` na captura

## 2026-11-27 — Ícaro de `d4bf62e`, final pelo caminho real, voo com a câmera atrás, pena recuperável e cutscenes ilustradas (decisões 1–6 de Gabriel)

- **Ícaro (G-077):** volta o Ícaro de `d4bf62e` inteiro (modelo, 5 clipes, pulo, arco e ritmo de 4
  flechas por segundo), plano B de Gabriel: as animações antigas não encaixam no modelo novo; as
  partes pretas do modelo novo eram malhas espelhadas com as normais invertidas
- **final pelo caminho real (G-078):** no código o caminho real já levava ao voo; a frase antiga vinha
  do `.exe` de 17/11 no Desktop; fumaça nova sem F1 (`-- final_real`)
- **Voo de Ouro com a câmera atrás (G-079):** Ícaro de costas, asas batendo (`Subindo` mais rápido),
  avança sozinho rumo ao coração no fundo da cena; WASD/setas desviam; anéis da supernova com um vão;
  bater empurra para trás e não fere; chegar ao coração leva à cutscene de ouro
- **pena recuperável (G-080):** saem o estouro branco e a pena que caía em todo golpe; a pena arrancada
  fica 3 s no ar perto de onde Ícaro foi atingido, encostar devolve 1, pisca no último segundo
- **cutscenes ilustradas (G-081):** abertura, final do mito e final de ouro com as 17 ilustrações de
  Gabriel (Gemini, com crédito), inteiras, com a moldura, sobre fundo escuro, aproximando devagar, com
  faixa de luz e partículas; créditos sobre `creditos_01`; regra: imagem gerada por IA só nas cutscenes
- **também:** modos `movimento`, `pena` e `cutscene` na captura; robô do chefe pilota pelo vão do anel

## 2026-11-26 — Ícaro animado, escudo legível e Voo de Ouro (decisões 1–4 de Gabriel)

- **Ícaro animado (G-070):** o modelo do `AnimaçãoFinal.zip` como veio (`icaro_animado.glb`), só a
  parte com esqueleto; Idle sempre, com o pulo (pernas) e o arco (braços) por cima; mesma altura,
  colisão e virada; também na tela inicial (G-074)
- **arco (G-073):** a flecha sai na soltura do clipe, uma por puxada; segurar puxa de novo depois do
  intervalo; `VELOCIDADE_DO_ARCO` para ajustar o ritmo
- **guarda com escudo (G-071, G-075):** escudo grande do lado que bloqueia, virado para a câmera, com
  aro que brilha; a flecha de frente quica com faíscas e o som do bronze, sem dano; escudete sobre a
  cabeça; dica "Escudo bloqueia de frente: acerte as costas" uma vez por save
- **Voo de Ouro (G-072, G-076):** com a vida do Sol em zero vem a supernova; sem as 3 relíquias, o
  mito; com elas, as relíquias giram e viram asas de ouro, Ícaro voa livre (WASD ou setas) pelas
  ondas da supernova, sem morrer, e vence encostando no coração; sai a frase "As relíquias de
  Dédalo te protegem. Agora!"
- **também:** modos `icaro`, `fps` e `voo` na captura; o robô do chefe segue os dois caminhos
  (`reliquias=0|3`); liga/desliga dos efeitos novos em `ajustes.gd`

## 2026-11-17 — Visual integrado (o que Gabriel viu jogando, 12 itens)

- **sem linhas de carregamento (item 1, G-063):** os poderes do Senhor do Sol avisam na fonte (a
  parte acende e pulsa, o som sobe de tom); nenhuma linha ou faixa no caminho
- **chefe integrado ao céu (itens 2, 4, 6, 7, G-064):** matéria com névoa e tinta do eclipse, luz
  aditiva em HDR para o bloom, halo que some antes da borda (o corpo de luz mostrava um quadrado);
  partículas redondas e macias; raio de luz sem borda reta
- **efeitos (itens 3, 8, 9, G-065):** chuva de raios de volta ao desenho de `34a3e5c`, de cima a baixo
  da tela, sem marca vermelha; relâmpago com galhos e clarão na tempestade, com nuvem escura e
  faíscas de aviso; corrente de vento com os riscos da ventania
- **câmera da arena (item 5, G-066):** enquadra pelo chão (ou pela última plataforma pisada) com
  2,5 m de folga, por mais que Ícaro pule
- **feixes esquiváveis (item 10, G-067):** acendem em janelas com aviso na fonte, e cada janela deixa
  um lugar seguro a um pulo (teste)
- **finais em 2D (item 11, G-068):** o mito e as asas de ouro como cutscenes em quadros, com os
  créditos subindo sobre o último quadro; sem o modelo 3D de Ícaro; a tela de créditos separada saiu
- **abertura (item 12, G-069):** fluida (camadas em Node2D, curvas suaves, MSAA 2D), uma cena
  desenhada por frase no estilo dos vasos, texto sobre faixa escura; saem os recortes do Met
- **também:** o HUD de penas não desenha além do que cresceu (erro no modo Fácil); a fumaça confere
  os poderes do chefe sem linha e os dois finais em 2D

## 2026-11-16 — Sun Lord, efeitos, acessibilidade e abertura (decisões A–L de Gabriel, G-057)

- **modelos (A):** os 16 `.glb` trocados por packs voltaram aos feitos por script de `9ce027d`;
  créditos sem Platformer, Nature, Retro Fantasy e Quaternius; os voadores sem o clipe `voar`
- **bloco 8 do polimento:** "menos clarões" em todo raio e clarão; o aviso de conquista espera o
  título da fase; cores soltas na `Paleta`; a linha dos voadores mostra a trava; a queda do robô
  atento aos 16 s era o golpe derrubando Ícaro pelo chão da arena (chão firme, camada 7)
- **efeitos (F, G, H, G-058):** linha de mira fina e contínua, dourada → branca na trava, que segue
  Ícaro sem salto (`PontaDaLinha`); chuva de raios com brilho no alto e fio branco, raio que nasce
  acima da tela e acompanha a câmera (`RaioDoCeu`); bolas de fogo e orbes em cometa (`Cometa`)
- **Senhor do Sol (E, G-059):** máscara de Hélios, mãos com olho na palma, coração com casca de
  placas de bronze, corpo de luz, eclipse; fases mãos → máscara (raio da morte que varre, as colunas
  protegem) → coração (Olhos do Sol, orbes) → ascensão (feixes girando) → alto → supernova e os dois
  finais; telegrafia branca; desenho só com formas (saíram 4 texturas do Particle Pack, `sol.gd`,
  o fogo que sobe e as lanças de luz)
- **acessibilidade (I, K, G-060):** tutorial com ícones das teclas e do mouse pulsando (Kenney
  Input Prompts, CC0); "Como jogar" na tela inicial e na pausa; opções iguais nos dois lugares
  (dificuldade, pulo automático, volumes, menos clarões e tremor) em `user://opcoes.cfg`; pulo
  automático desligado de começo
- **dificuldade (J, G-061):** Fácil, Normal e Difícil em `ModoDeDificuldade`; no Normal, nenhuma
  constante da subida mudou e a sonda (uma semente por processo) bate com a base
- **abertura (L, G-062):** 8 quadros narrados (~69 s) com recortes de vasos do Met em figura negra,
  câmera lenta, parallax e partículas; segurar para pular
- **verificação (bloco 8):** `--quit` 0; 275 testes; fumaça 227 etapas; subida no Normal igual à
  base (uma semente por processo); chefe, robô atento: Fácil 6/6, Normal 4/6, Difícil 0/6; revisão
  em dois eixos e auditoria de interface aplicadas (números em `ajustes.gd`, lanças ao mesmo tempo que
  o raio da morte sem cair no abrigo, fios brancos, coração à vista na ascensão, 3 feixes)

## 2026-11-14 — reta final, bloco 6 (verificação e revisão)

- **validação:** `--headless --quit` código 0; 236 testes, 0 falhas; fumaça com 198 etapas, código 0
  (chefe de ponta a ponta, os dois finais, Oficina, Conquistas, fim de partida, abertura)
- **sonda (só medida, G-034):** robô ingênuo 216/231/300 m → 372/353/401 m (sem golpe de sol: 4 a 6
  golpes a menos por partida); robô que atira 824/898/898 m → 851/898/898 m. Os robôs "so_sombra" e
  "sombra" viraram apelidos de "ingenuo" e "atirador" (G-030), então antes e depois não medem a mesma
  coisa nesses dois
- **revisão (`pocock-code-review` desde `aa6e8dd`):** corrigidos: as sondas gravavam na Oficina e
  nas Conquistas de quem joga (agora `Partida.usar_arquivos_de_teste`, um lugar só); faltavam as
  "plataformas que somem" do chefe (`REWORK.md`): regra `ChefeSol.laje_que_some` com teste visto
  falhar antes, ataque no alto, etapa na fumaça; código morto na batalha. Ficaram anotados (não
  graves): textos das conquistas e dos créditos fora de `textos.gd`, números da batalha e da Oficina
  fora de `ajustes.gd`, ataques como strings, sorteio sem semente nos ataques
- **auditoria de interface:** a Oficina passava da tela (agora em duas colunas); dica da abertura e
  conquistas por ganhar com mais contraste
- `ARQUITETURA.md` com as cenas, regras e saves do bloco 5

## 2026-11-14 — reta final, bloco 5 (G-046 a G-051)

Branch local `rework/teste-amigos`, sem push.

- **regras com teste** (`3326978`): `chefe_sol.gd` (atos, ataques sorteados, supernova), `finais.gd`
  (3 relíquias = final secreto), `oficina.gd` (penas douradas, 7 melhorias, `user://oficina.cfg`),
  `conquistas.gd` e `feitos.gd` (12 conquistas, `user://conquistas.cfg`), sorte da Oficina nas
  bênçãos. 234 testes, 0 falhas
- **em jogo** (`a1ede20`): batalha do chefe Sol depois do Céu, na mesma partida; os dois finais;
  abertura em figuras negras; tela de fim de partida no lugar da tela preta; Oficina e Conquistas na
  tela inicial; créditos com Kenney e os sons CC-BY (`creditos_do_jogo.gd`); Ícaro `Parado` na tela
  inicial (os clipes de voo têm os braços na horizontal e liam como pose de T); 12 ações de som novas
  na galeria (G-051)
- **bug achado nas prints:** parar os ataques do Sol no meio (mudança de ato, supernova) deixava a
  corrotina desenhar avisos já liberados (`Nonexistent function 'mostrar' in base 'previously
  freed'`). Causa: o laço só conferia se o ataque valia antes do `await`. Correção: cada ataque guarda
  a geração em que começou e sai na hora se `parar()` a avançou. Regressão na fumaça, vista falhar
  (3 erros) antes de passar
- **fumaça:** 196 etapas (eram 164), com abertura, chefe de ponta a ponta, final verdadeiro, Oficina,
  Conquistas, fim de partida e final secreto pelo F1
- **captura de telas:** modo `chefe` (25 prints)

## 2026-11-13 — reta final (G-030 a G-035)

Branch local `rework/teste-amigos`, sem push. Um bloco por commit.

- **decisões registradas:** G-030 (Luz e Sombra só no chefe), G-031 (Grécia estilizada; G-021 vira
  histórico), G-032 (linha vermelha), G-033 (tudo o que falta), G-034 (dificuldade adiada), G-035
  (trava da mira e limite de 6 m ficam). `REWORK.md` atualizado; rótulos novos **HISTÓRICO** e
  **PROPOSTA**
- **docs:** caminhos `C:\Users\bonaz` trocados por `C:\Users\DarkOS` (conferido: os arquivos citados
  existem lá); `CREDITOS.md` com a seção dos 8 sons CC-BY (7 em 4.0, 1 em 3.0), conferidos na página
  de cada um; autor "John Rayson" sem o `%20`
- **linha do aviso consertada (G-032):** a conta saiu dos dois scripts de cena e foi para uma regra
  pura, `scripts/logica/linha_de_aviso.gd`, com 9 testes (escritos antes: com a conta antiga, a
  diagonal saía 33° fora e a largura esticava até 9 m). Guarda, voadores e o chefe desenham com um nó
  só, `scripts/efeitos/aviso_de_ataque.gd` (shader `aviso_de_ataque.gdshader`). Medido no jogo, com
  janela (`scripts/testes/captura_de_telas.gd -- linha`): 8 casos, 0,00° e 0,000 m de erro (antes: de
  9° a 52° e toco de 1 m). A trava agora aparece (proposta G-036). A fumaça passou a medir as pontas
- **Luz e Sombra fora da subida (G-030):** o nó `LuzESombra` saiu de `scenes/jogo/jogo.tscn` e
  virou a cena `scenes/chefe/luz_e_sombra.tscn` (script em `scripts/chefe/`); na subida não há
  olhar, raios, faixas, aviso dourado nem golpe de luz. As caixas de sombra viraram **cobertura**
  (`scripts/cenario/cobertura.gd`), sem luz: tapam a visão dos guardas, abrigam do raio de Zeus e
  prendem o gancho; no chefe, `LuzESombra` faz cada cobertura projetar sombra. Guardas e voadores
  não param mais sem o nó (antes faziam `if _luz == null: return`). A rajada lateral ganhou relógio
  próprio (`scripts/logica/ciclo_anunciado.gd`); o olhar do Sol usa o mesmo relógio por dentro e,
  com intervalo infinito, só vem quando o chefe chama. Atena guarda o bloqueio na partida
  (`Partida.bloqueios_de_atena`). Saíram `INTERVALO_DO_OLHAR_POR_FASE` e
  `VELOCIDADE_DO_ESPIRITO_NA_SOMBRA`; `..._NA_LUZ` virou `VELOCIDADE_DO_ESPIRITO` (mesmo valor).
  Nada foi compensado (G-034). Padrões adotados: G-037 a G-042. Testes: 201 (sombra com limite,
  cobertura, relógio, olhar chamado pelo chefe); fumaça com 162 etapas, as de sombra reescritas
- **visual Grécia estilizada (G-031, propostas G-043 a G-045):** paleta única em
  `scripts/paleta.gd`; céu em degradê por altura e paisagem em camadas num shader só
  (`ceu_por_altura.gdshader`, no lugar dos cinco `paisagem_*`); luz, névoa e tonemap novos: o
  "quase branco" das fases altas caiu de até 31% da tela para 0,1% (medido nas prints antes e
  depois); sombra do toon azulada, contorno mais grosso nos personagens, sombra simples do mundo.
  **27 modelos próprios** em `assets/models/grecia/` (Blender 5.2 em background, todos validados) no
  lugar dos 23 provisórios; guarda com elmo de hoplita; medalhão de cerâmica nos itens de poder;
  cenário 3D de enfeite atrás do jogo. **Interface numa linguagem só:** tema de cerâmica montado
  por código (`tema_do_jogo.gd`), Cinzel e Alegreya Sans (OFL) no lugar da Lilita One, 6 tamanhos de
  fonte (eram 22), HUD reordenado (penas primeiro, altura em metros), avisos em fila no alto,
  tutorial no rodapé, cartas com largura fixa, loja com nome e preço na primeira linha, "menos
  clarões" e "menos tremor" na pausa. Ferramenta nova: `scripts/testes/captura_de_telas.gd`.
  Auditoria de interface feita e achados corrigidos (créditos e pose do Ícaro ficam para o bloco 5)

## 2026-11-02 — build de teste para os amigos (G-029)

Branch local `rework/teste-amigos` (a partir de `rework/subida-completa`), sem push.

- **loja travava — causa:** comprar refazia a lista apagando os botões com `free()` no meio do sinal
  do próprio botão ("Attempted to free a locked object"); a função abortava com a lista pela metade
  e o debugger parava ali. Agora `queue_free`. Teste de compra repetida pelos botões na fumaça. As
  outras telas não apagam botão assim: 43 botões apertados pelo sinal (F1, galeria, altar, pausa), 0 erros
- **flechas param no que é sólido** (`scripts/cenario/solido.gd`): plataformas, colunas e torres, as
  de Ícaro e as dos inimigos. Antes de andar, cada flecha olha o caminho com um raio
- **guarda cego — causa:** o teste de sombra é um raio sem limite até o Sol e, com as plataformas
  empilhadas, 74% dos lugares perto de um guarda contavam como sombra, inclusive a de plataformas
  fora da tela (o guarda ficava cego com Ícaro a 1 m). Dos inimigos, agora só esconde a sombra de algo
  a até `ALCANCE_DA_SOMBRA_CONTRA_INIMIGOS`; o olhar do Sol não mudou. **PENDENTE (Gabriel)** confirmar
- **inimigos mais difíceis:** ver em até 0,2 s, aviso de 0,6 s, alcance maior, flecha mais rápida e
  adiantada (a linha vermelha mostra esse caminho), recarga menor, vida nova (guarda 2 a fênix 5,
  elite com metade a mais). Sonda nova: `scripts/testes/sonda_do_guarda.gd`; números em `REWORK.md`
- **trava da mira:** a linha vermelha para de seguir Ícaro 0,2 s antes do disparo, para dar para sair
  da frente (`TRAVA_DA_MIRA`). Anda e pula: de 81% para 41% das flechas. **PENDENTE (Gabriel)** confirmar
- **dracmas em lugares arriscados** dos pedaços: perto de guarda, sobre espinhos, em plataforma que some
- **teste de fumaça** falha com erro de script ou do motor durante as etapas (contador ligado ao log do
  Godot), provado forçando um erro. `-- combate` roda só as etapas de combate
- **`.import` de `bau_colormap` e `guarda_colormap`** como o Godot do Windows gera: o ruído acabou
- **`.exe` de teste:** preset Windows Desktop (`export_presets.cfg`), versão no canto da tela inicial,
  `docs/LEIAME-TESTE.txt` para o `.zip`. Templates oficiais 4.7.2 instalados (só Windows x86_64).
  `.exe` e `.zip` fora do repositório, em `C:\Users\DarkOS\Dev\builds\icarus\`

## 2026-11-02 — rework, etapa 2: a subida completa (G-028)

Branch local `rework/subida-completa` (a partir de `rework/creta-ajustes`), sem push.

- **decisões de Gabriel registradas** (G-028 em `DECISIONS.md`, `REWORK.md`): uns 10 min até o
  céu, dificuldade-alvo (céu lá pela 3ª a 5ª partida), batida de asas instantânea, tabela de fases
  e inimigos nova, elite, relíquias na Cidade, Subida e Nuvens, eventos. Glossário: inimigo de
  elite, evento, loja de Hermes, relíquia guardada
- **menu de teste (F1)** em duas colunas com rolagem, ancorado à direita, inteiro em 1920×1080 e em
  janelas menores; ganhou relíquias (dar, zerar), loja, cada evento e um inimigo de elite de cada tipo
- **menu inicial:** botão "Sair"; o ESC pergunta "Sair do jogo?" (Ficar / Sair)
- **pulo duplo difícil — causa:** a batida de asas só saía ao **soltar** um toque de menos de
  0,18 s e ainda esperava 0,12 s (tolerância do pouso). Aperto firme (0,2 s ou mais) nunca batia,
  só planava; o curto saía 133 a 200 ms atrasado. Sonda: 25 de 25 apertos sem batida no quadro;
  depois do fix, 0 de 25. Agora o aperto bate na hora e segurar plana; perto do chão um raio para
  baixo prevê o pouso e o aperto vira pulo guardado (se não pousar, bate ao fim da tolerância)
- **fases:** Creta ganha um segundo lugar de guarda por pedaço; Cidade, Subida, Nuvens e Céu ganham
  6 pedaços cada (gerados por um roteiro offline com a regra de alcance e conferidos por
  `teste_pedacos.gd`), mais 3 pedaços de relíquia. Inimigos por pedaço da tabela, tipo pelo lugar
  e pela fase, elite a partir da Cidade, plataformas menores subindo (3,0 → 2,2 m; a entrada fica
  com 3 m), um poder temporário sorteado entre os 2 ou 3 lugares do pedaço (G-026)
- **plataformas e obstáculos:** coluna que desmorona, nuvem que some e volta, espinhos de bronze,
  corrente de vento para cima, rajada lateral anunciada
- **inimigos:** harpia (só na luz, mergulho anunciado), grifo (investida horizontal anunciada),
  espírito de fogo (mais rápido e com bola de fogo na luz), fênix (renasce uma vez com 2), guarda em
  torre (atira de 20 m), elite com borda dourada; dracmas ao derrubar
- **ritmo:** 6 pedaços por fase, 900 m, 10,0 min pela conta (10,9 com as esperas do Sol); olhar a
  cada 15, 12, 10, 8 e 6 s; subindo, mais plataformas não fixas (24% → 67%) e vãos maiores
- **visual:** céu e paisagem em camadas próprios de cada fase, do amanhecer ao meio-dia
  ofuscante; técnicas de CG novas na lista do `REWORK.md`
- **modelos provisórios** gerados por script no Blender (14 `.glb`, validados): harpia, grifo,
  espírito de fogo, fênix, torre, coluna que desmorona, nuvem, espinhos, banca de Hermes, 3
  relíquias, mola e boneco de cera
- **relíquias e eventos:** relíquias guardadas em `user://reliquias.cfg`, no HUD e no menu inicial,
  sem reaparecer; a da Subida é um desafio (subir sem levar golpe). Eventos por partida: um altar
  por fase, 2 lojas de Hermes (bênção, engenhoca e penas por dracmas), baús, ventania e tempestade
  de Zeus no Céu (raios anunciados que respeitam a sombra)
- **engenhocas e bênçãos:** mola portátil e boneco de cera; 10 bênçãos com peso por raridade
  (Éolo, Sandálias de Hermes, Flecha de Ártemis, Pena de Atena, Maré de Poseidon a mais)
- **dificuldade:** botões listados no topo de `ajustes.gd`; sonda com três robôs
  (`scripts/testes/sonda_de_dificuldade.gd`; números em `REWORK.md`, Dificuldade)
- **revisão:** Éolo deixa o vento a favor inteiro e enfraquece só o contra (e não duas vezes); o
  voador só fere encostando no meio do ataque anunciado; o desafio da relíquia virou regra testada
  (`DesafioSemGolpe`); o sorteio de poder não mexe em Creta
- **sons:** 33 ações novas na galeria, 2 ou 3 candidatos cada, do Freesound (CC0 e CC-BY 4.0), no
  mesmo tratamento; as escolhas de Gabriel ficaram

## 2026-10-31 — rework, ajustes de Gabriel em Creta (G-027)

Branch local `rework/creta-ajustes` (a partir de `rework/fatia-creta`), sem push.

- **decisões de Gabriel registradas** (G-027 em `DECISIONS.md`, `REWORK.md`): pulo manual, ritmo
  de 8 minutos, inimigos que endurecem com a altura (tabela), galeria de sons, ESC pausa
- **pulo manual:** sai o salto automático. Espaço pula; soltar cedo corta a subida
  (`CORTE_DO_PULO`); tolerâncias de Celeste: pular até 0,1 s depois de sair da borda e o Espaço
  apertado até 0,12 s antes de pousar. No ar, novo toque bate as asas (1 por pulo) e segurar
  plana, só caindo; segurar desde o chão não plana nem gasta carga. A carga volta no pouso.
  O pula-pula lança sozinho. Regras em `scripts/logica/controle_do_pulo.gd`, com 15 testes
- **clipes do Ícaro:** `Parado`, `Andar`, `Subindo` (braços em V de 72° a 86°, pernas
  encolhidas, batida de asa), `Caindo` e `Planar`, refeitos por script no Blender mantendo os
  pivôs da etapa 0; regra de troca com 5 clipes (`AnimacaoDoIcaro.clipe`) e teste de que toda
  troca mistura sem pulo de pose. Passos descalços ao andar (`passo`)
- **ritmo:** a causa dos "5000 m": a tela mostra o score (10 por metro), e a faixa "Subida para o
  céu" entra a 541 m com "Score: 5409"; a altura de verdade era 1350 m. Regra de alcance do pulo
  manual (correndo da borda, da fixa e da móvel). 5 pedaços por fase: 750 m, uns 90 s por fase e
  7,5 min até o céu (conta e tabela em `REWORK.md`)
- **tutorial desde o começo:** andar (A/D), pular (Espaço; segurar = mais alto), atirar (clique,
  desenho do mouse) e pausar (Esc), um de cada vez, conforme o jogador usa; depois as outras.
  Avisos de asas e planar no controle novo
- **pausa no ESC:** continuar, volume da música e dos efeitos (barramentos `Musica` e `Efeitos`,
  guardados em `user://opcoes.cfg`), refazer o tutorial, voltar ao menu inicial. O ESC não fecha
  mais o jogo
- **guardas que acertam:** a causa (sonda nos pedaços de Creta): a mira recomeçava a cada quadro
  sem visão (45 miras, 7 disparos), a visão era um raio fino até 0,8 m e a flecha batia na quina
  da plataforma de Ícaro, e a flecha ia onde ele estava; 1 acerto em 144 s. Agora a mira tolera um
  piscar de 0,4 s (`MiraDoGuarda`), mira no peito e a visão conta a espessura da flecha: parado na
  luz, à vista, a primeira flechada vem em 1,9 a 2 s; mexendo, escapa na maioria das posições
- **guarda com escudo** na segunda metade de Creta: 2 flechas, bloqueia a de frente (até 45°
  acima da horizontal); todo inimigo pisca a cada flechada e quem aguenta mais de uma mostra a
  barrinha de vida (`VidaDoInimigo`)
- **galeria de sons** (F1): os 30 sons da Kenney saíram; cada ação tem candidatos naturais em
  `assets/audio/sons/<ação>/`, a escolha fica em `assets/audio/escolha_dos_sons.cfg`
  (`CatalogoDeSons`); como pôr um som próprio em `ARQUITETURA.md`
- **menu de teste (F1):** ir direto para qualquer fase, pular para o fim da fase, invencível,
  altura e FPS na tela, galeria de sons
- **candidatos ao modelo do guarda** (sem trocar): renders lado a lado para Gabriel escolher
- **da revisão do diff:** o toque curto no ar só vira bater de asas depois da tolerância do pouso
  (antes, com carga de asa, engolia o pulo guardado; teste de regressão); o guarda com escudo gira
  devagar e bloqueia pelo lado para onde o modelo está virado (antes girava na hora e quase toda
  flecha contava como de frente); `LIMIAR_DE_ANDAR` e o texto da galeria foram para `ajustes.gd` e
  `textos.gd`

## 2026-10-31 — rework, etapa 1: fatia vertical em Creta

Branch local `rework/fatia-creta` (a partir de `rework/fundacao`), sem push.

- **decisões de Gabriel registradas** (G-026 em `DECISIONS.md`, `REWORK.md`): mecânica central
  Luz e Sombra com penas, fio de Ariadne, engenhocas de Dédalo, relíquia guardada entre partidas,
  lugares sorteados para os poderes temporários. Glossário: pena, golpe, olhar do Sol, sombra,
  carga de asa (revista), fio de Ariadne, carretel, engenhoca. Pendência registrada: a pose dos
  braços em `Subindo`
- **penas:** 5 penas de vida no HUD; cada golpe arranca uma, que sai voando; penas soltas em Creta
  repõem uma; sem penas, Ícaro cai e a partida acaba. O inimigo que encosta tira pena, não pontos
- **Luz e Sombra** (números iniciais, em `ajustes.gd`, para ajustar jogando): o Sol fica no alto,
  25° à esquerda; plataformas, colunas gregas, o escudo de
  bronze e a nuvem de Poseidon fazem sombra. Sombra em tempo real num fundo atrás do jogo, com
  raios de luz; o teste de sombra é um raio de Ícaro rumo ao Sol contra as mesmas caixas que
  desenham a sombra. Olhar do Sol a cada 15 s em Creta: aviso dourado de 1,5 s com som crescente,
  explosão de 1 s com bloom; na luz, um golpe por olhar; um sol pequeno sobre Ícaro avisa que ele
  está exposto
- **movimento:** dash no Shift e bater asas num toque no Espaço (1 de cada por pulo, recarregam ao
  pousar), planar segurando o Espaço; soltar antes de `LIMIAR_DO_TOQUE` é toque, e segurar para
  planar não gasta o bater de asas. A regra de alcance ganhou `com_ajudas()`: os pedaços
  continuam passando sem dash nem asas
- **fio de Ariadne:** 1 carretel; na primeira queda para fora da tela, puxa Ícaro para a última
  plataforma segura. Carretel no HUD
- **engenhocas:** Q e E, achadas em 2 baús por partida em Creta: gancho (puxa para a plataforma
  acima na direção do mouse) e escudo de bronze (sombra portátil por 4 s); recarga no HUD
- **altar** no meio de Creta (entrada do 5º pedaço): 3 de 5 bênçãos em cartas de cerâmica — Hermes
  (dash maior), Zeus (raio em cadeia), Ártemis (flecha a mais), Atena (bloqueia um olhar), Poseidon
  (nuvem de sombra ao levar golpe); raridade como dado
- **guardas de Minos** em plataformas de Creta (no lugar do inimigo genérico na fase): só veem
  Ícaro na luz, com linha de visão; mira anunciada por uma linha vermelha; a flecha de Ícaro mata
- **tutorial:** painel terracota com meandro e a tecla em figura negra, na primeira vez que cada
  mecânica é necessária (dash, asas, planar, sombra, fio, engenhoca, altar); some ao usar; guardado
  em `user://tutorial.cfg`; `REFAZER_TUTORIAL` em `ajustes.gd`
- **visual de Creta:** céu de amanhecer e paisagem procedural em camadas com parallax (Ida, mar,
  Cnossos, oliveiras e ciprestes). Lista de técnicas de CG no `REWORK.md`
- **sons:** 30 efeitos CC0 da Kenney, normalizados para conviver com a música (−16 LUFS);
  fonte e tratamento de cada um em `CREDITOS.md`
- **modelos:** guarda e baú do Mini Dungeon (Kenney, CC0), coluna dórica e altar grego gerados por
  script (provisórios), em `assets/models/creta/`
- **menu de teste** no F1, só em build de debug: bênção à escolha, engenhoca, repor penas, forçar
  olhar, mostrar o teste de sombra
- testes de regra novos (43): penas, golpe de luz, sombra, cargas de asa, fio, bênçãos,
  engenhocas, olhar do Sol, tutorial, alcance com ajudas e as listas novas das fases. O teste de
  fumaça ganhou etapas para todas as mecânicas novas; duas etapas antigas mudaram de "tira pontos"
  para "tira uma pena", por causa de G-026

## 2026-10-31 — rework, etapa 0: fundação

- **Gabriel assumiu o desenvolvimento** (G-025). O design que vale é o de
  [`REWORK.md`](REWORK.md), com glossário (partida, fase, pedaço, bênção, relíquia, carga de asa),
  a mecânica central ainda **PENDENTE (Gabriel)** e as 6 etapas. G-025 compara o rework com cada
  decisão do grupo e marca as substituídas; `CLAUDE.md` e `GROUP-DECISIONS.md` passam a apontar
  para o `REWORK.md`
- **Ícaro, braços soltos:** as animações giravam cada peça em volta do centro da caixa que a
  envolve, longe do ombro. No `icaro.glb`, os pontos de giro foram refeitos pelos vértices (ombro e
  quadril: média dos 10% mais altos do membro pendendo; pescoço: 10% mais baixos da cabeça; asa:
  10% mais perto do centro do corpo), medidos na pose em que o modelo foi feito. `Subindo` (12
  quadros) e `Caindo` (16 quadros) refeitos com a mesma intenção; o lado esquerdo compõe a rotação
  nova com o espelhamento do modelo. Nas poses extremas, todo membro encosta no corpo (antes os
  braços ficavam a até 0,52 unidade do tronco). Nenhum ângulo precisou ser reduzido. Nomes de nós
  e clipes iguais
- **pulo truncado:** a troca seca de `Subindo` para `Caindo` no topo do salto girava um membro 89°
  num quadro. Agora os clipes se misturam por `TRANSICAO_ENTRE_CLIPES` (16° por quadro no topo)
- **olho escuro:** um dos olhos da malha `Olhos` vinha com as faces para dentro; com a escala
  espelhada do nó, ele sumia pela frente e mostrava a casca do contorno da cabeça por dentro. Não
  era o contorno do PR #6 (sem ele o olho continuava escuro). O olho foi virado no `icaro.glb`
- **música tema** normalizada: de −31,3 LUFS e pico de −15,4 dBTP para −16,0 LUFS e −1,6 dBTP, com
  o mesmo número de amostras, o loop do arquivo inteiro e o corte do silêncio final. Ainda não há
  efeitos sonoros no projeto (os 10 ganchos tocam silêncio), então `VOLUME_DA_MUSICA` ficou em 0
- **ritmo:** Ícaro mais lento e flutuante (salto 9 m/s, gravidade 12 m/s², 1,5 s no ar), com
  aceleração e frenagem no ar e câmera mais suave. A geração aleatória deu lugar a 25 pedaços
  desenhados à mão (5 por fase, `scripts/logica/pedacos.gd`), sorteados a cada partida
  (`Fases.montar`): 9 pedaços de 30 m por fase, 1350 m até o céu, cerca de 11,4 min de jogo
  perfeito. Menos inimigos nas fases baixas. Tabelas antes/depois e a conta em
  [`REWORK.md`](REWORK.md#ritmo-medido)
- **regra de alcance** (`scripts/logica/alcance.gd`): de uma plataforma, Ícaro chega à próxima com o
  salto automático, o controle no ar e a câmera que não desce? Roda sobre os dados dos pedaços, sem
  abrir o jogo
- testes novos (20): regra de alcance, pedaços (alcance, espaçamento, bordas, instável antes de
  móvel, largura igual à das cenas), sorteio das fases (incluindo a ordem das listas), troca de
  clipe sem pulo de pose e os dois olhos com as faces para fora. O teste de fumaça não precisou
  mudar
- itens de poder: deixaram de nascer por sorteio a cada plataforma; cada pedaço tem os seus lugares
- `docs/CREDITOS.md` com os assets que já existem
- `ajustes.gd`: saíram os números da geração aleatória (distâncias, pesos e chances por plataforma);
  entraram `ACELERACAO_LATERAL`, `FRENAGEM_LATERAL`, `TRANSICAO_ENTRE_CLIPES`, `PEDACOS_POR_FASE`,
  `CHANCE_DE_INIMIGO_POR_FASE` e `CHANCE_DE_ESPELHAR_O_PEDACO`; `ALTURA_DO_CEU` passou a sair dos pedaços

## 2026-10-31 — o modelo de Ícaro numa cena só

- `scenes/icaro/modelo_do_icaro.tscn` (classe `ModeloDoIcaro`): o `icaro.glb` com a escala 0,298 e
  os pés na origem, o loop dos dois clipes e `tocar(clipe)`, que só troca quando o nome muda. O
  jogo, a cutscene final e a tela inicial usam essa cena; a escala deixou de estar repetida nas
  três e os scripts não precisam mais do caminho até o `AnimationPlayer`. Sem mudança de
  comportamento: física, colisão, `scripts/ajustes.gd` e a regra de qual clipe toca não mudaram
- o loop saiu de `AnimacaoDoIcaro` (que ficou só com a regra) e foi para a cena do modelo
- atribuição corrigida: o modelo de Ícaro é de Guilherme Falcucci; as animações continuam
  rascunho de Gabriel, aguardando a equipe de Modelos 3D (G-023)

## 2026-10-30 — Ícaro com o modelo de Guilherme Falcucci, animado

- `assets/models/icaro.glb` (modelo de Guilherme Falcucci) no lugar do Ícaro provisório, no jogo, na
  cutscene final e na tela inicial. `Visual` virou um `Node3D` que continua recebendo
  amassa/estica, inclinação e piscada; o modelo entra como filho `Modelo`, com escala 0,298 na
  instância (altura 5,37 pelos vértices para 1,6, a da colisão) e os pés na origem. Colisão,
  física e `scripts/ajustes.gd` não mudaram
- animações `Subindo` e `Caindo` em loop (ligado por código): `AnimacaoDoIcaro.clipe(velocidade
  vertical)` escolhe o clipe, com 2 testes de regra novos, e o jogo só troca quando o nome muda.
  Rascunho de Gabriel, aguardando a equipe de Modelos 3D (G-023)
- cutscene final: toca `Caindo` e as chamas pintam `Asa_Dir` e `Asa_Esq` (antes procurava `asa_*`,
  nome do provisório). Tela inicial: toca `Subindo`, e para junto com `TELA_INICIAL_ANIMADA`

## 2026-09-28 — música tema

- música tema `assets/audio/musica_tema.ogg` (Vorbis q5, feita de um único `.mp3`) no gancho
  de música do autoload `Sons`: toca da tela inicial aos créditos, sem recomeçar na troca de cena
- loop decidido por Gabriel: repete o arquivo inteiro, sem o silêncio de 1,2 s do fim (cortado no
  `.ogg`), e o fade-out emenda no fade-in
- aviso de recurso vazado que o Godot imprime ao sair com a música tocando: aceito por Gabriel
- `VOLUME_DA_MUSICA` em `scripts/ajustes.gd`, ao lado do liga/desliga `MUSICA`
- teste de fumaça: confere que a música toca na tela inicial e continua no jogo sem recomeçar

## 2026-09-28 — vibe indie: apresentação, game feel e recorde (provisório)

- correção de G-018: por um instante depois do dano (`TEMPO_SEM_QUIQUE_DEPOIS_DO_DANO`), Ícaro não
  quica nas plataformas, então o empurrão leva ele para baixo de verdade
- identidade visual: toon shading e contorno próprios (sem plugin), paleta por cenário no fundo
  provisório, na luz, na névoa e na saturação, sol mais quente e forte na subida, bloom perto do
  céu, vinheta, partículas ao fundo
- formas provisórias novas em `.glb`, feitas por script no Blender: Ícaro com asas de penas, as
  quatro plataformas chanfradas, inimigo genérico com olhos e flecha
- game feel: squash & stretch, inclinação e virada de Ícaro, rastro e aura dos poderes, poeira e
  afundada no pouso, "boing" do pula-pula, instável que treme e se parte, câmera que antecipa a
  subida, tremor por trauma, FOV no impulso, rastro da flecha, hit stop, inimigo que estoura,
  flash vermelho e "-50" no dano, "pop" na coleta, barra de tempo do poder
- vontade de jogar de novo: recorde de score e de altura salvo no computador, marcas no cenário na
  altura do recorde e da partida anterior, faixa com o nome do cenário, aviso de novo recorde,
  reinício rápido depois da tela preta com texto de altura e recorde (provisório, para o grupo
  aprovar)
- interface e texto: fonte Lilita One (OFL), tema com botões que respondem ao mouse, tela inicial
  com título animado, Ícaro em loop e recorde, score em contagem animada, créditos rolando, frases
  curtas do mito num arquivo só (`scripts/textos.gd`)
- cutscene final: câmera lenta, clarão do sol, chamas maiores, câmera acompanhando a queda e uma
  frase final
- sons: ganchos novos (`pula_pula`, `acerto`, `recorde`, `clique`) e música de fundo em loop
  (`musica`), todos em silêncio sem arquivo
- cada camada tem liga/desliga em `scripts/ajustes.gd`, incluindo reduzir tremor e reduzir flashes
- testes: 15 novos de regra (janela sem quique, recorde de score e de altura, arquivo do recorde,
  marcas, contagem do score), 33 no total; o teste de fumaça confere também o empurrão, o recorde
  salvo, a marca e que a antecipação da câmera não muda a linha da queda
- `docs/GAME-FEEL.md` novo (referências e o que cada uma ensina); `ARQUITETURA.md` com a tabela de
  efeitos e como desligar, textos, fonte, tema e onde fica o recorde
- este registro restaura as entradas "protótipo base" e "guia de instalação", que tinham saído do
  arquivo na resolução do conflito do merge do PR #5

## 2026-09-27 — protótipo base

- protótipo jogável com arte provisória, com tudo o que o grupo decidiu: tela inicial com "Jogar",
  Ícaro com A e D e salto automático, plataformas fixa, móvel, instável e pula-pula geradas até o
  céu com dificuldade crescente, flecha com o clique do mouse, inimigo provisório, contato com
  perda de pontos, empurrão e invulnerabilidade, três poderes em itens 2D, HUD com score e poder,
  5 fundos com fade, tela preta e reinício ao cair, cutscene final, créditos com o score
- `project.godot`: janela 1920×1080, autoloads, Input Map, nomes das camadas de física, cena
  principal na tela inicial; `scenes/main.tscn` e `scripts/main.gd` removidos
- `scripts/ajustes.gd`: todos os números de ajuste num lugar só
- `scripts/logica/` com testes de regra em `scripts/testes/` (18) e um teste de fumaça do fluxo
  inteiro (24 etapas), todos sem janela
- `assets/models/_provisorio/icaro_provisorio.glb`: Ícaro provisório low poly feito no Blender por
  script
- `docs/ARQUITETURA.md` novo; README, `CLAUDE.md` e `CURRENT_STATE.md` apontam para ele

## 2026-09-27 — guia de instalação

- `COMO-COMECAR.md`: o guia do Windows que o grupo recebeu virou a parte principal (GitHub Desktop
  ou Git Bash, Godot 4.7.2, abrir o projeto, dia a dia em branch); ficaram o convite do GitHub e o
  passo que aponta para a tabela do README; quem aprova os Pull Requests: Gabriel e Guilherme
  Falcucci (G-012)
- `README.md`: "Para quem usa o terminal" dividido em Linux (Flathub, comandos completos,
  conferidos em 2026-09-27) e Windows (Git Bash, pelo caminho do `.exe`, opcional)
- `README.md`: "Guia rápido → Todo dia" passou a só apontar para o passo a passo do
  `COMO-COMECAR.md`, com as mesmas três regras

## 2026-09-27 — decisões finais do grupo (G-013 a G-024)

- `DECISIONS.md`: G-013 a G-024 — divisão de tarefas, câmera em perspectiva, modelos em `.glb`,
  sem limite de tempo, três poderes (velocidade, pulo alto, escudo), inimigo que encosta em Ícaro,
  cutscene final com créditos e score, tela preta e reinício ao cair, estilo low poly cartoon,
  fundos PNG 1920×1080 com fade, animações com a equipe de Modelos 3D, sons autorais. Marcado o que
  foi substituído: os "outros bônus" e a tela de derrota do documento original
- `GROUP-DECISIONS.md`: as decisões foram para Decidido; Pendente ficou só com os inimigos (tipo,
  quantidade e movimento), que a equipe de Modelos 3D decide
- `README.md`: "Guia rápido" no topo (primeira vez, uso diário no GitHub Desktop e no Git Bash,
  onde colocar cada coisa, estilo visual, quem faz o quê); saíram "Áreas de trabalho" e "Como
  contribuir", que o guia substitui; resumo do jogo atualizado
- `COMO-COMECAR.md`: passo 7 aponta para a tabela de pastas e padrões no README
- `CURRENT_STATE.md` e `CLAUDE.md`: resumo das decisões e a única pendência

## 2026-09-25 — base técnica e revisores de Pull Request

- `project.godot` e `scenes/main.tscn` salvos pelo Godot 4.7.2 (sem janela, `ResourceSaver.save` e
  `ProjectSettings.save`): `config/features=PackedStringArray("4.7")` gravado e `load_steps`
  retirado da cena. Validação `--headless --quit`: código 0, sem ERROR/WARNING
- `.gitattributes`: Git LFS também para `*.jpg`, `*.jpeg`, `*.mp3`, `*.ttf`, `*.otf` e `*.fbx`
- `.gitignore`: sem a sobra de Python (`.venv/`); exports `*.exe`, `*.x86_64`, `*.apk`, `*.aab`,
  `*.dmg` e `/*.zip` ignorados
- `DECISIONS.md`: G-012 (Gabriel e Guilherme Falcucci revisam e aprovam os Pull Requests e ficam
  com a Programação); a nota de G-002 não cita mais uma "pendência 7" inexistente
- `GROUP-DECISIONS.md`: "como as branches são juntadas na `main`" foi para Decidido (G-012); divisão
  por pessoa parcialmente decidida; câmera e formato do modelo 3D entraram em Pendente, com as
  propostas marcadas como propostas
- `README.md`, `COMO-COMECAR.md`, `CLAUDE.md` e `CURRENT_STATE.md`: revisores de Pull Request
  (G-012) no lugar de "pendente"

## 2026-09-25 — auditoria de usabilidade da documentação

- `COMO-COMECAR.md` novo: guia para quem nunca usou Git nem Godot (acesso ao repositório privado,
  GitHub Desktop ou Git para Windows, nome e e-mail noreply, clone fora do OneDrive, Godot 4.7.2
  normal e não "mono", branch, commit, push e Pull Request)
- `README.md` reorganizado para quem chega: link para o guia no topo, tabela "Onde está cada
  coisa", explicação dos rótulos e dos IDs G-00N, clone por HTTPS em vez de SSH, e a tabela de
  áreas marcando o que o complemento substituiu (fases, tela de vitória, jump de impulso)
- `GROUP-DECISIONS.md`: a fonte do escopo passa a citar também o complemento
- `CURRENT_STATE.md`: tipo do nó raiz e câmera descritos como ainda não definidos
- `CLAUDE.md`: pendências apontadas para `GROUP-DECISIONS.md` em vez de repetidas; regra de
  branch e Pull Request (G-011); "fases" trocado por "cenários"

## 2026-09-25 — complemento de decisões do grupo

- complemento do grupo ao documento de escopo transcrito em `GROUP_SCOPE_COMPLEMENT.md`;
  `GROUP_SCOPE.md` ganhou só uma nota no cabeçalho apontando para ele
- `DECISIONS.md`: G-004 a G-011 (3D, estrutura contínua, final, pula-pula, flechas e inimigos,
  controles, checkpoint, branches); fases, vitória e tela de vitória do documento original marcadas
  como substituídas; nota em G-002 de que o documento do grupo agora também registra a engine
- `GROUP-DECISIONS.md`: respostas movidas para Decidido; Pendente reduzido aos 6 itens que o grupo
  deixou em aberto; os pontos técnicos de organização ainda não discutidos foram para "Para levar ao
  grupo"
- `README.md` e `CURRENT_STATE.md`: resumo do jogo sem fases e sem vitória; README ganhou a seção
  "Como contribuir" (branch, Pull Request, sem push direto na `main`)
- `CLAUDE.md`: lista de pendências e regra sobre 2D/3D atualizadas

## 2026-09-25 — Godot 4.7.2 fixado e projeto base validado

- versão do projeto fixada em Godot 4.7.2 para todos (README, `DECISIONS.md` G-002,
  `GROUP-DECISIONS.md`)
- projeto base validado sem janela no Godot 4.7.2: `--import`, `--quit` e `--check-only` com código 0
- `scripts/main.gd.uid` gerado pelo Godot e versionado

## 2026-09-25 — Godot 4 + GDScript

- engine e linguagem decididas por delegação do grupo: Godot 4 + GDScript (`DECISIONS.md` G-002,
  com a justificativa); substituem o trecho do documento de escopo que citava Python e "gamepy"
- bootstrap Python removido; novo projeto base Godot: `project.godot`, `scenes/main.tscn` vazia e
  `scripts/main.gd` (ESC fecha), pastas `scenes/`, `scripts/` e `assets/{models,textures,audio}/`
- `.gitignore` do Godot 4 e `.gitattributes` com LF e Git LFS para os binários
- `DECISIONS.md` recomeçado; pendência da engine fechada em `GROUP-DECISIONS.md`; a pendência sobre
  o 3D passa a ser "como os elementos 3D entram no jogo"
- `README.md` e `CLAUDE.md` reescritos

## 2026-09-25 — repositório reorganizado como projeto do grupo

- documentação reduzida ao escopo aprovado pelo grupo e a fatos técnicos verificados; documentos
  de pré-produção que o grupo não aprovou foram removidos (continuam no histórico do Git, até o
  commit `04979aa`)
- `DECISIONS.md` recomeçado como registro do grupo; `GROUP-DECISIONS.md` reescrito com os rótulos
  DECIDIDO (grupo), PENDENTE (grupo) e TÉCNICO (verificado)
- engine provisória em Python, substituída no mesmo dia pela entrada acima
- `README.md` e `CLAUDE.md` reescritos

As entradas anteriores estão no histórico do Git, até o commit `04979aa`.
