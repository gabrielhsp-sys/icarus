# Registro de decisões

Registro do grupo, recomeçado em 2026-09-25. O histórico anterior está no Git, no commit `8d19488` e
anteriores.

Rótulos: **DECIDIDO (grupo)** · **PENDENTE (grupo)** · **TÉCNICO (verificado)** — ver
[`GROUP-DECISIONS.md`](GROUP-DECISIONS.md). Desde G-025: **DECIDIDO (Gabriel)** · **PENDENTE (Gabriel)** ·
**SUBSTITUÍDA (G-025)**. Desde G-030: **HISTÓRICO** (não vale mais; fica como registro) e
**PROPOSTA** (padrão adotado por falta de resposta de Gabriel: está implementado, mas ele não confirmou;
nunca tratar como decidido).

Decisões novas entram no fim. Uma decisão não é reescrita: outra entrada a substitui e diz qual.

| ID | Data | Decisão | Status | Referência |
|---|---|---|---|---|
| G-001 | 2026-09-25 | Escopo do jogo aprovado pelo grupo, sujeito a alteração | **DECIDIDO (grupo)** | [`GROUP_SCOPE.md`](GROUP_SCOPE.md); o que ficou em aberto está em [`GROUP-DECISIONS.md`](GROUP-DECISIONS.md#pendente) |
| G-002 | 2026-09-25 | Engine e linguagem: **Godot 4 + GDScript**. Substitui só o trecho do documento de escopo que cita Python e "gamepy"; a transcrição em `GROUP_SCOPE.md` fica intacta | **DECIDIDO (grupo)**, por delegação: o grupo delegou a escolha da engine a um integrante | [justificativa abaixo](#g-002--godot-4--gdscript) |
| G-003 | 2026-09-25 | Infraestrutura: Git LFS para `*.blend`, `*.glb`, `*.png`, `*.wav` e `*.ogg`; repositório privado no GitHub, branch `main` | **TÉCNICO (verificado)** | `.gitattributes` |
| G-004 | 2026-09-25 | Elementos 3D: Ícaro, as plataformas e os inimigos são objetos 3D; os cenários de fundo são 2D. **Substitui** o trecho do documento original que descreve uma engine 2D em que o 3D só complementa o visual dos cenários | **DECIDIDO (grupo)**, pelo complemento | [`GROUP_SCOPE_COMPLEMENT.md`](GROUP_SCOPE_COMPLEMENT.md), "Elementos 3D" |
| G-005 | 2026-09-25 | Estrutura contínua: não há fases. Ícaro sobe sem parar e o cenário de fundo muda ao longo da subida (Terra/Creta, Cidade, Subida para o céu, Nuvens, Céu). **Substitui** as fases do documento original ("fases/temas", "quatro fases principais", "Quantidade de Fases") | **DECIDIDO (grupo)**, pelo complemento | [`GROUP_SCOPE_COMPLEMENT.md`](GROUP_SCOPE_COMPLEMENT.md), "Estrutura do jogo" |
| G-006 | 2026-09-25 | Final: não existe vitória. Ao chegar ao céu, o jogo termina com uma cutscene em que o sol derrete as asas e Ícaro cai. Derrota: Ícaro cai das plataformas durante a subida. **Substitui** a vitória do documento original ("Vitória: completar todos os cenários e fases") e a tela de vitória (em "Interfaces" e em "Programação"). O que aparece depois da cutscene continua **PENDENTE (grupo)** | **DECIDIDO (grupo)**, pelo complemento | [`GROUP_SCOPE_COMPLEMENT.md`](GROUP_SCOPE_COMPLEMENT.md), "Final" |
| G-007 | 2026-09-25 | "Jump de impulso": é uma plataforma do tipo pula-pula | **DECIDIDO (grupo)**, pelo complemento | [`GROUP_SCOPE_COMPLEMENT.md`](GROUP_SCOPE_COMPLEMENT.md), "Jump de impulso" |
| G-008 | 2026-09-25 | Flechas e inimigos: Ícaro atira flechas com o clique do mouse; inimigo atingido morre ou sai da tela. O que acontece quando um inimigo atinge Ícaro continua **PENDENTE (grupo)** | **DECIDIDO (grupo)**, pelo complemento | [`GROUP_SCOPE_COMPLEMENT.md`](GROUP_SCOPE_COMPLEMENT.md), "Flechas e inimigos" |
| G-009 | 2026-09-25 | Controles: A e D movem Ícaro para os lados; o salto é automático; o clique do mouse dispara as flechas | **DECIDIDO (grupo)**, pelo complemento | [`GROUP_SCOPE_COMPLEMENT.md`](GROUP_SCOPE_COMPLEMENT.md), "Controles" |
| G-010 | 2026-09-25 | Checkpoint: não há checkpoint; a partida dura até chegar ao fim ou perder | **DECIDIDO (grupo)**, pelo complemento | [`GROUP_SCOPE_COMPLEMENT.md`](GROUP_SCOPE_COMPLEMENT.md), "Checkpoint" |
| G-011 | 2026-09-25 | Organização: cada integrante trabalha em uma branch separada no Git, para não quebrar a `main`. Como as branches são juntadas na `main` (quem revisa e aprova) continua **PENDENTE (grupo)** | **DECIDIDO (grupo)**, pelo complemento | [`GROUP_SCOPE_COMPLEMENT.md`](GROUP_SCOPE_COMPLEMENT.md), "Organização" |
| G-012 | 2026-09-25 | Revisão de Pull Requests: Gabriel e Guilherme Falcucci revisam e aprovam os Pull Requests para a `main`. Os dois ficam com a Programação. Responde a parte de G-011 que continuava pendente (quem revisa e aprova). A divisão dos outros 4 integrantes continua **PENDENTE (grupo)** | **DECIDIDO (grupo)**, confirmado por Gabriel em 2026-09-25 | [`GROUP-DECISIONS.md`](GROUP-DECISIONS.md#2026-09-25--revisão-de-pull-requests-e-programação-g-012) |
| G-013 | 2026-09-25 | Divisão de tarefas: **Modelos 3D** (Blender) — Danilo e Luiz: Ícaro, plataformas (fixa, móvel, instável, pula-pula), inimigos e flecha. **Visual 2D** — Diogo e Gabriela: os 5 fundos, o desenho da tela inicial e da tela final, e os itens de poder. **Programação** (Godot) — Gabriel e Guilherme Falcucci: movimento e salto, plataformas, flechas e inimigos, câmera, score e derrota, troca dos fundos, telas e HUD, cutscene final. **Sons** — Gabriel. Responde a pendência "Divisão das tarefas por pessoa" do complemento e a parte de G-012 que continuava pendente | **DECIDIDO (grupo)**, confirmado por Gabriel em 2026-09-25 | [abaixo](#g-013-a-g-024--decisões-finais-do-grupo) |
| G-014 | 2026-09-25 | Câmera em perspectiva | **DECIDIDO (grupo)**, confirmado por Gabriel em 2026-09-25 | [abaixo](#g-013-a-g-024--decisões-finais-do-grupo) |
| G-015 | 2026-09-25 | Modelos 3D: exportados do Blender em `.glb` (File → Export → glTF 2.0, formato `.glb`); nome em minúsculo e sem espaço (ex.: `icaro.glb`); escala real, 1 unidade = 1 metro | **DECIDIDO (grupo)**, confirmado por Gabriel em 2026-09-25 | [abaixo](#g-013-a-g-024--decisões-finais-do-grupo) |
| G-016 | 2026-09-25 | Duração da partida: sem limite de tempo. A partida dura até chegar ao céu ou cair | **DECIDIDO (grupo)**, confirmado por Gabriel em 2026-09-25 | [abaixo](#g-013-a-g-024--decisões-finais-do-grupo) |
| G-017 | 2026-09-25 | Poderes temporários: exatamente três — **velocidade** (Ícaro se move mais rápido para os lados), **pulo alto** (o salto fica mais alto) e **escudo** (o próximo inimigo que encostar em Ícaro não causa dano; o escudo some ao ser usado ou quando o tempo acaba). Os itens de poder são 2D. A duração de cada poder é ajuste da Programação em teste. **Substitui** os "outros bônus" do documento original | **DECIDIDO (grupo)**, confirmado por Gabriel em 2026-09-25 | [abaixo](#g-013-a-g-024--decisões-finais-do-grupo) |
| G-018 | 2026-09-25 | Inimigo encosta em Ícaro: Ícaro perde pontos do score, é empurrado para baixo e fica invulnerável por um instante (piscando). Não há barra de vida. Os valores de pontos e de tempo são ajuste da Programação em teste. Completa G-008 | **DECIDIDO (grupo)**, confirmado por Gabriel em 2026-09-25 | [abaixo](#g-013-a-g-024--decisões-finais-do-grupo) |
| G-019 | 2026-09-25 | Final: cutscene final de Ícaro caindo de costas com as asas queimando, depois os créditos e o score do jogador. O final expressa a lição do mito (a arrogância leva à queda); não é vitória. Responde a pendência "O que aparece depois da cutscene final" de G-006 | **DECIDIDO (grupo)**, confirmado por Gabriel em 2026-09-25 | [abaixo](#g-013-a-g-024--decisões-finais-do-grupo) |
| G-020 | 2026-09-25 | Cair durante a subida: tela preta e a partida reinicia. Não existe tela de derrota desenhada. **Substitui** a tela de derrota do documento original ("telas de vitória e derrota", em "Interfaces") | **DECIDIDO (grupo)**, confirmado por Gabriel em 2026-09-25 | [abaixo](#g-013-a-g-024--decisões-finais-do-grupo) |
| G-021 | 2026-09-26 | Estilo visual: low poly cartoon, com referência no Mario antigo (estilo Mario 64): formas simples, cores fortes e saturadas, texturas simples. A referência é só de estilo: nenhum personagem, modelo ou textura da Nintendo entra no jogo | **DECIDIDO (grupo)**, confirmado por Gabriel em 2026-09-26 | [abaixo](#g-013-a-g-024--decisões-finais-do-grupo) |
| G-022 | 2026-09-26 | Fundos 2D: 1920×1080, em PNG, uma imagem por cenário (5 no total); a troca entre cenários é com fade. A janela do jogo é 1920×1080 (16:9), decisão da Programação; ela é configurada no projeto quando a Programação começar | **DECIDIDO (grupo)**, confirmado por Gabriel em 2026-09-26 | [abaixo](#g-013-a-g-024--decisões-finais-do-grupo) |
| G-023 | 2026-09-26 | Animações de Ícaro (asas, queda de costas) e da plataforma quebrando: equipe de Modelos 3D (Danilo e Luiz) | **DECIDIDO (grupo)**, confirmado por Gabriel em 2026-09-26 | [abaixo](#g-013-a-g-024--decisões-finais-do-grupo) |
| G-024 | 2026-09-26 | Sons: produzidos por Gabriel no FL Studio. São autorais, sem licença de terceiros | **DECIDIDO (grupo)**, confirmado por Gabriel em 2026-09-26 | [abaixo](#g-013-a-g-024--decisões-finais-do-grupo) |
| G-025 | 2026-10-31 | Gabriel assumiu o desenvolvimento em 2026-10-31; o design passa a ser o de [`REWORK.md`](REWORK.md). **Substitui** G-005, G-006, G-011 a G-013, G-019, G-020, G-023 e G-024, e em parte G-001, G-009 e G-022; G-018 vale até a mecânica central ser decidida. Responde a pendência dos inimigos | **DECIDIDO (Gabriel)** | [abaixo](#g-025--gabriel-assume-o-desenvolvimento) |
| G-027 | 2026-10-31 | Ajustes de Gabriel depois de jogar a fatia de Creta: pulo manual no Espaço (segurar pula mais alto), bater asas e planar só no ar, subida de cerca de 8 minutos, inimigos que endurecem com a altura, sons escolhidos numa galeria dentro do jogo, ESC pausa. **Substitui** o salto automático (G-001, G-009 e o que G-025 manteve deles) e a meta de 12 minutos | **DECIDIDO (Gabriel)** | [abaixo](#g-027--pulo-manual-ritmo-de-8-minutos-inimigos-por-altura-sons-e-pausa) |
| G-028 | 2026-11-02 | Subida completa: 10 minutos, dificuldade-alvo, inimigos por fase, relíquias e eventos | **DECIDIDO (Gabriel)** | [abaixo](#g-028--subida-completa-10-minutos-dificuldade-alvo-inimigos-por-fase-relíquias-e-eventos) |
| G-029 | 2026-11-02 | Build de teste para os amigos, flechas param no sólido, inimigos mais difíceis | **DECIDIDO (Gabriel)** | [abaixo](#g-029--build-de-teste-para-os-amigos-flechas-param-no-sólido-inimigos-mais-difíceis) |
| G-030 | 2026-11-13 | **Luz e Sombra sai inteira da subida.** Tudo o que envolve o olhar do Sol (o Sol "olhando", os raios de sol, as faixas de luz e sombra no mapa) deixa de existir na subida e passa a existir só na batalha do chefe Sol. **Substitui em parte** G-026 (a mecânica deixa de ser a "mecânica central" da subida; as penas continuam sendo a vida) | **DECIDIDO (Gabriel)** | [abaixo](#g-030-a-g-035--decisões-de-2026-11-13-a-reta-final) |
| G-031 | 2026-11-13 | **Direção visual: Grécia estilizada**, low-poly com paleta de mito grego (terracota, mármore, azul do Egeu, dourado). **Substitui** G-021 (cartoon estilo Mario 64), que vira **HISTÓRICO**. Os detalhes (céu em degradê por altura, névoa, contorno nos personagens) são **PROPOSTA** | **DECIDIDO (Gabriel)** a direção; **PROPOSTA** os detalhes | [abaixo](#g-030-a-g-035--decisões-de-2026-11-13-a-reta-final) |
| G-032 | 2026-11-13 | **Consertar a linha vermelha** do aviso de ataque dos inimigos (bugada e feia). Causa raiz já diagnosticada: `Basis(...).scaled(...)` escala no eixo do mundo | **DECIDIDO (Gabriel)** | [abaixo](#g-030-a-g-035--decisões-de-2026-11-13-a-reta-final) |
| G-033 | 2026-11-13 | **Terminar tudo o que falta e deixar o jogo bonito, de uma vez**, sem etapas picadas: chefe Sol, os dois finais, Oficina, Conquistas, abertura, tela de fim de partida, tutorial, clipes do Ícaro e áudio. Muda a "Ordem das etapas" do `REWORK.md` (3, 4 e 5 viram uma reta final só) | **DECIDIDO (Gabriel)** | [abaixo](#g-030-a-g-035--decisões-de-2026-11-13-a-reta-final) |
| G-034 | 2026-11-13 | **Dificuldade: ADIADA** até o retorno dos amigos que testaram o `.exe`. Nada é retunado de propósito; só se mede (sonda antes e depois) | **DECIDIDO (Gabriel)** (adiar); a dificuldade em si, **PENDENTE (Gabriel)** | [abaixo](#g-030-a-g-035--decisões-de-2026-11-13-a-reta-final) |
| G-035 | 2026-11-13 | **A trava da mira (`TRAVA_DA_MIRA`, 0,2 s antes do disparo) e o limite de 6 m da sombra contra inimigos ficam.** Valem onde a mecânica existir (depois de G-030, a sombra só no chefe). Responde as duas pendências de G-029 | **DECIDIDO (Gabriel)** | [abaixo](#g-030-a-g-035--decisões-de-2026-11-13-a-reta-final) |
| G-036 | 2026-11-13 | **A trava da mira aparece na tela:** enquanto segue Ícaro, a linha do aviso é fina, tracejada e translúcida, com os traços correndo para o alvo; ao travar (os últimos 0,2 s), vira um risco inteiro, grosso e claro com beirada vermelha, e a marca do alvo acende. A faixa do grifo é um retângulo com a altura do corpo dele e setas no sentido da investida. A linha aparece na frente das plataformas. Padrão adotado por falta de resposta; alternativa descartada: só mudar a cor, sem engrossar (some em 720p), ou deixar a trava sem sinal na tela (era o que o `.exe` de teste tinha) | **PROPOSTA** | `scripts/logica/linha_de_aviso.gd`, `scripts/efeitos/aviso_de_ataque.gd` |
| G-037 | 2026-11-13 | **"Sai inteira" inclui a regra de visão dos inimigos** (pergunta 1 do diagnóstico): na subida nenhum inimigo depende de luz. O guarda vê por linha de visão (cobertura e sólidos tapam); a harpia ataca quem está ao alcance; o espírito de fogo fica sempre como era "na luz" (velocidade e tamanho). Efeito esperado, não compensado (G-034): os guardas ficam mais presentes (a sombra escondia Ícaro em 51% dos lugares perto deles). Padrão adotado por falta de resposta; alternativa descartada: manter a regra de sombra contra inimigos sem ela aparecer na tela | **PROPOSTA** | `scripts/inimigos/`, `scripts/cenario/cobertura.gd` |
| G-038 | 2026-11-13 | **Atena, Poseidon e o escudo de bronze continuam** no altar, na loja e no baú (pergunta 2): Atena bloqueia um olhar do Sol do chefe (o bloqueio fica guardado na partida); a nuvem de Poseidon e o escudo de bronze são cobertura na subida (abrigam do raio de Zeus, tapam a visão de quem está acima) e sombra no chefe. Os textos dizem isso. Padrão adotado por falta de resposta (o que muda menos o jogo); alternativa descartada: tirar os três dos sorteios da subida, ou dar a eles um efeito novo (seria design novo) | **PROPOSTA** | `scripts/textos.gd`, `scripts/autoload/partida.gd` |
| G-039 | 2026-11-13 | **A tempestade de Zeus continua tendo abrigo** (pergunta 3): o raio cai reto do céu e não acerta quem tem cobertura em cima. Não é mais "sombra": é a mesma caixa que tapa a visão dos guardas. Padrão adotado por falta de resposta; alternativa descartada: raio que acerta sempre | **PROPOSTA** | `scripts/eventos/tempestade.gd` |
| G-040 | 2026-11-13 | **As colunas de Creta e da Cidade ficam como cenário** (pergunta 4): continuam sólidas para flechas e tapam a visão dos guardas; "menos sombra lá no alto" deixa de ser regra de dificuldade. Padrão adotado por falta de resposta; alternativa descartada: tirar as colunas dos 12 pedaços | **PROPOSTA** | `scripts/cenario/coluna.gd`, `scripts/logica/pedacos.gd` |
| G-041 | 2026-11-13 | **As 8 técnicas de CG de Luz e Sombra continuam na lista da apresentação** (pergunta 5), marcadas "só no chefe". Padrão adotado por falta de resposta; alternativa descartada: tirá-las da lista | **PROPOSTA** | `REWORK.md`, Técnicas de CG usadas |
| G-042 | 2026-11-13 | **A lição "sombra" ("O Sol vai olhar! Fique na sombra") sai do tutorial da subida e aparece no primeiro olhar do chefe.** Padrão adotado por falta de resposta; alternativa descartada: apagar a lição | **PROPOSTA** | `scripts/hud/tutorial_na_tela.gd` |
| G-043 | 2026-11-13 | **Detalhes da Grécia estilizada** (os que G-031 deixou como proposta): céu em degradê contínuo por altura, num shader só, com camadas presas ao mundo (mar Egeu, Olimpo com templos, nuvens, dourado perto do Sol); névoa e luz por altura; tonemap Filmic e bloom baixo (o estouro de branco caiu de até 31% da tela para 0,1%); sombra do toon azulada; contorno de nanquim, mais grosso nos personagens; sombra simples do mundo; paleta única em `scripts/paleta.gd`, com os modelos pintados pelo nome do material; 27 modelos próprios no lugar dos 23 provisórios; cenário 3D de enfeite; fontes Cinzel e Alegreya Sans no lugar da Lilita One; seis tamanhos de fonte; tema de cerâmica único. Padrão adotado por falta de resposta; alternativas descartadas: um fundo PNG por fase (G-022, nunca feito), modelos prontos de terceiros (nenhum grego livre apareceu em G-027) | **PROPOSTA** | `docs/REFERENCIAS-VISUAIS.md`, prints em `C:\Users\DarkOS\Dev\tests\icarus-reta-final-2026-11-13\depois\` |
| G-044 | 2026-11-13 | **O HUD mostra a altura em metros** ("541 m") no lugar de "Score: 5410": o score são os metros × 10 e não tinha unidade (Gabriel leu 5000 m onde eram 541 m). O score continua existindo para o recorde e os créditos. O guarda continua sendo o boneco do Mini Dungeon (Kenney), agora com um elmo coríntio do projeto preso à cabeça. Padrão adotado por falta de resposta; alternativas descartadas: manter "Score" sem unidade; trocar o guarda por um modelo sem animação | **PROPOSTA** | `scripts/hud/hud.gd`, `scripts/inimigos/guarda.gd` |
| G-045 | 2026-11-13 | **"Menos clarões" e "Menos tremor de tela" no menu de pausa**, guardados em `user://opcoes.cfg` (antes eram só constantes). Padrão adotado por falta de resposta (achado da auditoria de interface); alternativa descartada: deixar só como constante | **PROPOSTA** | `scripts/logica/opcoes.gd`, `scripts/hud/menu_de_pausa.gd` |
| G-046 | 2026-11-14 | **Padrões do chefe Sol** (o `REWORK.md` diz o quê, não quanto): três atos, a **arena** (o Sol leva dano até 60% da vida), a **subida** com o fogo (42 m de plataformas em ziguezague, o Sol não leva dano) e o **alto** (ato final); 40 flechas de vida; um ataque a cada 3,2 s, sorteado entre os do ato sem repetir o anterior (arena: lanças em leque com a trava da mira, chuva, olhar; subida: orbes, chuva; alto: feixes, lanças, olhar, orbes e **plataformas que somem**, a laje mais perto de Ícaro pisca 1,2 s e some 3 s); a sombra das colunas da arena protege do olhar (Luz e Sombra só aqui, G-030). Os números são tuning (G-034). Padrão adotado por falta de resposta; alternativa descartada: um ato só com todos os ataques | **PROPOSTA** | `scripts/logica/chefe_sol.gd`, `scripts/chefe/`, `scripts/ajustes.gd` |
| G-047 | 2026-11-14 | **Oficina de Dédalo: lista, preços e moeda.** Sete melhorias (pulo +4%/nível, velocidade +5%, flechas 8% mais rápidas, +1 pena, +1 carretel, bênção comum inicial, sorte nas raras e épicas), 10 a 45 penas douradas por nível; a partida rende 1 pena dourada a cada 50 m, +5 por chegar ao Sol, +20 no final verdadeiro e +40 no secreto; sem melhoria o jogo é o de antes. Padrão adotado por falta de resposta; alternativa descartada: moeda = dracmas da partida | **PROPOSTA** | `scripts/logica/oficina.gd` |
| G-048 | 2026-11-14 | **Lista de Conquistas:** 12 (chegar à Cidade, às Nuvens, ao Céu, ao Sol; os dois finais; as 3 relíquias; 25 inimigos numa partida; uma fase sem golpe; salvo pelo fio; comprar na loja; 4 bênçãos), de 5 a 50 penas douradas, aviso no HUD ao ganhar. Padrão adotado por falta de resposta; alternativa descartada: conquistas só de progresso | **PROPOSTA** | `scripts/logica/conquistas.gd`, `scripts/logica/feitos.gd` |
| G-049 | 2026-11-14 | **A abertura:** três quadros (a torre de Minos, as asas de penas e cera, o salto), os modelos do jogo como silhuetas pretas sobre terracota com faixa de grega em cima e embaixo, legenda por quadro; aparece no primeiro "Jogar" (e depois de refazer o tutorial), pula com Espaço, clique, Enter ou Esc. Padrão adotado por falta de resposta; alternativa descartada: ilustração 2D desenhada à mão (não há arte; imagem gerada por IA é proibida) | **SUBSTITUÍDA (G-057, G-062)** | `scripts/cutscene/abertura.gd` |
| G-050 | 2026-11-14 | **O final secreto (voo livre):** Ícaro com as asas de ouro plana no céu do jogo, a frase "Desta vez, a cera aguentou. Ícaro voa livre." e os créditos sobem ao lado; no fim (ou com um clique), "Voltar ao início". O final verdadeiro segue a cutscene da queda e os créditos (`REWORK.md`). O atalho F1 "Chefe sem relíquias" / "Chefe com as 3 relíquias" conta as relíquias só naquela batalha, sem mexer no arquivo de quem joga. Padrão adotado por falta de resposta; alternativa descartada: voo livre com câmera seguindo de perto, sem créditos na tela | **PROPOSTA** | `scripts/cutscene/voo_livre.gd`, `scripts/hud/menu_de_teste.gd` |
| G-051 | 2026-11-14 | **Sons das 12 ações novas** (chefe Sol e conquista): o 1º candidato de cada uma é um som que já está no repositório, com a mesma licença e o mesmo crédito (ex.: `supernova` usa o `fire-whoosh` de `explosao_do_sol`), até Gabriel escolher na galeria (F1). As 33 escolhas dele não mudam. Padrão adotado por falta de resposta; alternativa descartada: baixar sons novos do Freesound sem a escuta dele | **PROPOSTA** | `assets/audio/sons/`, `scripts/autoload/sons.gd` |
| — | 2026-11-14 | **Pendência de arte (não é decisão):** nos clipes de voo (`Subindo`, `Caindo`, `Planar`) os braços de Ícaro são as asas e ficam na horizontal (−46° a −72°, repouso −64°); parado no ar, isso lê como pose de T. A tela inicial passou a usar `Parado`; mexer nos clipes é **PENDENTE (Gabriel)**; em 2026-11-16 Gabriel pediu a correção (ver G-054) | **respondida (G-054)** | `scripts/telas/tela_inicial.gd` |
| G-052 | 2026-11-16 | **O chefe vira o Senhor do Sol ("Sun Lord"), na estrutura do Moon Lord do Terraria** (pedido de Gabriel em 2026-11-16; o detalhe é proposta): **núcleo** (o disco do Sol), **olho** em cima e **duas mãos** dos lados, em 2D no mundo 3D (quadrados com shader e texturas do Particle Pack da Kenney, CC0). Cada parte viva ataca no seu ritmo, sobrepondo ataques: mão esquerda = lanças em leque (com a trava da mira), mão direita = orbes, olho = olhar do Sol e feixes, núcleo = chuva de raios e lajes que somem. Os atos de G-046 ficam: **arena** (só as mãos levam dano; com uma caída a outra acelera ×0,75), **subida com o fogo** (as duas mãos caídas; nada leva dano; só a chuva, no ritmo ×1,5), **alto** (o olho leva dano; caído, expõe o núcleo e vem a **fúria**: núcleo ×0,6 e herda lanças e feixes), **supernova** com o núcleo a um golpe e os dois finais pelas relíquias. Parte com casca de bronze não é alvo (a flecha passa). No olhar do Sol as outras partes esperam. Raios da chuva e feixes viram luz com volume (`RaioDeLuz`). Nome na tela: "O Senhor do Sol". Números (vidas 35/35/50/65, ritmo-base 3,0 s) medidos com o robô `sonda_do_chefe.gd` (ingênuo não vence; atento vence parte das vezes). **Substitui G-046** na estrutura do chefe (atos, supernova e finais continuam) | **SUBSTITUÍDA (G-057, G-059)** | `scripts/logica/chefe_sol.gd`, `scripts/chefe/`, `scripts/efeitos/raio_de_luz.gd`, `scripts/ajustes.gd` |
| G-053 | 2026-11-16 | **Aviso de conquista no topo, como o do Minecraft:** cartão de cerâmica escura com borda dourada que desce no canto superior direito (longe do caminho do pulo, que é o meio), com o medalhão, "Conquista!", o nome e "+N penas douradas"; entra em 0,35 s, fica 3,5 s, sobe em 0,35 s; várias juntas, uma de cada vez na ordem; toca o som `conquista`. Fica no autoload `Telas`, por cima das trocas de cena. Substitui o aviso no meio da tela | **PROPOSTA** | `scripts/logica/fila_de_conquistas.gd`, `scripts/hud/aviso_de_conquista.gd` |
| G-054 | 2026-11-16 | **A tela do final secreto sem o "quadrado cinza"** (era o `FundoDosCreditos`, um retângulo escuro translúcido que ficava vazio durante a frase): os créditos rolam direto sobre o céu, com contorno de figura negra, e começam a subir já no primeiro segundo; a frase fica na metade de Ícaro. Os créditos dos dois finais citam os packs novos (Kenney e Quaternius). **Clipes de voo** (`Subindo`, `Caindo`, `Planar`): os braços saem da horizontal (46° a 72°) para 14° a 48°, perto das alças das asas; as asas e a malha não mudam. Resolve a pendência de arte de 2026-11-14 | **PROPOSTA** | `scenes/cutscene/voo_livre.tscn`, `scripts/telas/creditos_do_jogo.gd`, `assets/models/icaro.glb` |
| G-055 | 2026-11-16 | **A linha de ataque segue Ícaro e, travada, mostra o caminho da flecha** (leitura de G-032 depois do teste de Gabriel: "mira fora do Ícaro"): enquanto a mira segue, a ponta fica no peito de Ícaro (antes ia ao ponto antecipado da flecha, até 3,5 m fora dele em movimento); nos 0,2 s da trava, a linha pula para onde a flecha vai de verdade. A flecha não mudou (a subida não foi retunada). Visual novo na paleta: vermelhão com contorno de nanquim, afina no inimigo, pontas de seta correndo para o alvo, mira com quatro dentes que fecham; travada, brasa com miolo creme pulsando | **SUBSTITUÍDA (G-057, G-058) no desenho** (o comportamento da ponta fica) | `scripts/logica/linha_de_aviso.gd`, `assets/shaders/aviso_de_ataque.gdshader` |
| G-056 | 2026-11-16 | **Modelos de packs CC0 no lugar dos feitos por script** (Gabriel: só packs gratuitos prontos): 16 trocados (plataformas, coluna, altar, cipreste, oliveira, torre, mola, flecha da Kenney; harpia e fênix com a águia, grifo com o dragão e espírito de fogo com o morcego da Quaternius), materiais renomeados para a paleta e escala da colisão, sem reesculpir. Ficam do projeto, por falta de pack livre que sirva: nuvem, espinhos, templo, ânfora, autômato, elmo, banca de Hermes, boneco de cera e as 3 relíquias | **SUBSTITUÍDA (G-057)** | `assets/models/grecia/`, `docs/CREDITOS.md` |
| G-057 | 2026-11-16 | **Decisões de Gabriel de 2026-11-16 (segunda rodada), A a L:** (A) os 16 modelos trocados por packs em G-056 **voltam** aos feitos por script de `9ce027d` (plataformas, coluna, torre, altar, oliveira, cipreste, mola, flecha, harpia, grifo, fênix, espírito de fogo), créditos e arquivos dos packs que nada mais usa saem; (B) ficam os clipes de voo de G-054, o final secreto sem o painel e o aviso de conquista; (C) trovão: ficam os 3 candidatos novos; (D) arte nova só gratuita com licença verificada, nada pago, gerado por IA ou copiado de Terraria/Hollow Knight (deles só a estrutura da luta); (E) Sun Lord redesenhado, mescla de Moon Lord e Radiance: figura de luz atrás da arena, máscara de Hélios com um olho, duas mãos com olho na palma, coração coberto por casca de bronze com meandro, contorno de figura negra; arena em eclipse; 4 fases (mãos, máscara com raio da morte que varre e as colunas protegem, coração com Olhos do Sol e orbes, ascensão com feixes girando); telegrafia branca no estilo Radiance, nunca faixa vermelha; movimento suave; vencível em 1 a 3 tentativas no Normal; (F) linha de mira fina e contínua, segue Ícaro suave, dourada → branca na trava; (G) chuva de raios sem faixa vermelha: brilho no alto, linha branca, raio que nasce acima da tela e nunca aparece cortado; (H) bolas de fogo em cometa; (I) acessibilidade: tutorial com ícones, tela "Como jogar", modo de dificuldade e pulo automático; (J) 3 modos (Fácil, Normal, Difícil), o Normal da subida igual ao de hoje, escolha no menu, em `user://opcoes.cfg`; (K) pulo automático começa desligado; (L) cutscene de abertura em quadros ilustrados e narrados (~60–90 s, pulável), personagens parados como figuras de vaso, só câmera, parallax, luz, partículas, texto e transições. **Substitui G-056** (modelos), **G-052** (estrutura do chefe), **G-055** (desenho da linha; o comportamento da ponta fica) e **G-049** (abertura) | **DECIDIDO (Gabriel)** | pedido de 2026-11-16; detalhes que ele não definiu: G-058 em diante (**PROPOSTA**) |
| G-058 | 2026-11-16 | **Detalhes dos efeitos F, G e H** (o que as decisões não definiram): a ponta da linha de mira segue o alvo com rapidez 40/s e no máximo 30 m/s (atraso de ~0,15 m andando e ~0,3 m caindo, sobre o corpo de Ícaro), na trava 60/s (chega ao ponto da flecha em ~0,1 s); fio de 7 cm seguindo e 10 cm travado, com halo e um fio de nanquim; a marca do alvo vira um ponto de luz; a faixa do grifo fica lisa, sem chevrons. Os voadores mostram a trava nos mesmos `TRAVA_DA_MIRA` do guarda, só no desenho (o ataque não muda). Chuva: o raio começa 2,5 m acima do topo da tela, acompanha a câmera a cada quadro e bate na primeira plataforma embaixo (ou passa 2,5 m do pé da tela); branco do aviso `Paleta.LUZ_DO_AVISO` (#fffcf4). Bola de fogo: cometa em shader, sem partículas na CPU (nada mexe no sorteio da subida). A tempestade da subida (aviso dourado, raio de Zeus) não mudou | **PROPOSTA** | `scripts/logica/ponta_da_linha.gd`, `scripts/efeitos/raio_do_ceu.gd`, `scripts/efeitos/cometa.gd`, `assets/shaders/aviso_de_ataque.gdshader`, `assets/shaders/cometa.gdshader` |
| G-059 | 2026-11-16 | **Detalhes do Senhor do Sol** (o que a decisão E não definiu; padrão mais perto de Moon Lord e Radiance que muda menos o resto): vidas mãos 12 cada, máscara 22, coração 12 + 10 no alto; olho da palma fechado 2,6 s, abrindo 0,8 s (o aviso: brilho e as linhas brancas do leque), aberto 2,4 s (leque de 3 bolas a 18°, 6,5 m/s; as mãos ficam na altura do coração, acima das colunas, para a flecha passar); a direita meio ciclo atrás; a mão que sobra fica fechada 70% do tempo; casca de 6 placas, cada parte caída quebra 2; a flecha na casca ou no olho fechado ricocheteia com faísca; raio da morte a cada 8,5 s (o primeiro aos 2,5 s), aviso 1,4 s com as sombras das coberturas desenhadas a partir do olho, varredura de 2,4 s em curva, de fora para o lado de Ícaro e além; lanças de luz (3 colunas, a 1ª em Ícaro) a cada 2,8 s, que seguem caindo durante o raio da morte (revisão: a decisão E diz "ao mesmo tempo"), mas nessa hora não miram Ícaro nem caem nos abrigos atrás das colunas; coração fechado 2,2 s, abrindo 0,7 s, aberto 2,6 s; 2 Olhos do Sol orbitando a 4,2 m, cada um atira a cada 4,2 s depois de um fio branco de 0,7 s; o orbe nascendo mostra um fio branco curto para Ícaro com fio branco de 0,7 s; 2 orbes a cada 6,5 s (uma flecha apaga o orbe); ascensão de 22,4 m (8 plataformas em ziguezague), o chão pisca 1,6 s e some, o coração sobe junto 6 m acima da câmera (a origem dos feixes fica à vista); 3 feixes girando a 0,26 rad/s, avisados por fios brancos 1,6 s antes de acender; no alto, o coração aberto. Eclipse: o céu vai a 85% de noite em 3 s, com a coroa do Sol; o fundo de luz e sombra do dia some. Chão da arena e lajes do alto em camada própria (`chao_firme`): o golpe não derruba Ícaro por elas. O "olhar do Sol" deixa de ser ataque; a lição "sombra" do tutorial vem com o primeiro raio da morte. Desenho só com formas (sem textura de terceiros). Robô `sonda_do_chefe.gd` no Normal (6 sementes, medido no fim do bloco 8): atento 4 de 6 (perde na ascensão 2×), ingênuo 0 de 3 (morre na máscara); Fácil 6 de 6; Difícil 0 de 6. O raio da morte não acertou nenhuma vez (as colunas protegem). Na ascensão, 3 feixes. **Substitui G-052** | **PROPOSTA** | `scripts/logica/chefe_sol.gd`, `scripts/chefe/`, `scripts/ajustes.gd`, `assets/shaders/senhor_do_sol.gdshader` |
| G-060 | 2026-11-16 | **Detalhes da acessibilidade** (decisões I e K): o tutorial mostra o ícone da tecla ou do mouse pulsando num brilho dourado e uma frase de 1 a 5 palavras; A, D, Q, E e o mouse são ícones da Kenney (Input Prompts, CC0) pintados de figura negra (o mouse sem tinta sobre um disco escuro, para o botão esquerdo continuar vermelho); Espaço, Shift e Esc são teclas de cerâmica com a palavra em português (o "SPACE" da Kenney ficava ilegível, auditoria); "segurar" tem uma barra que enche, "bater as asas" tem "×2". "Como jogar" em duas colunas (Controles: 8 linhas; O jogo: Sol, penas, fio, baús, altar, loja), aberta pela tela inicial e pela pausa, Esc ou "Voltar" fecham. Opções iguais na tela inicial (janela) e na pausa (coluna da direita): dificuldade em três botões com uma frase, pulo automático, música, efeitos, menos clarões e menos tremor, em `user://opcoes.cfg`. Na tela inicial a dificuldade fica logo abaixo de "Jogar"; mudada na pausa, vale na próxima partida. Pulo automático: pulo inteiro (soltar o Espaço não corta) | **PROPOSTA** | `scripts/interface/`, `scripts/hud/menu_de_pausa.gd`, `scripts/telas/tela_inicial.gd`, `scripts/logica/controle_do_pulo.gd`, `scripts/logica/opcoes.gd` |
| G-061 | 2026-11-16 | **Números dos modos de dificuldade** (decisão J), num ponto só (`ModoDeDificuldade`), lido pela subida e pelo chefe: Fácil: +2 penas, um golpe sim um não é absorvido (metade do dano; a pena fica), inimigos a 80% da velocidade e com os avisos 25% mais longos (mira do guarda, aviso dos voadores, flecha, mergulho, investida, bola de fogo), o chefe com 75% da vida e os tempos dele 20% mais longos; Normal: tudo × 1 e + 0 (a subida de hoje, número por número; nenhuma constante da subida mudou desde `34a3e5c`); Difícil: −1 pena, inimigos a 120% e avisos ~17% mais curtos, o chefe com 125% da vida e os tempos 15% mais curtos. O modo vale da próxima partida (lido em `Partida.nova_partida`) | **PROPOSTA** | `scripts/logica/modo_de_dificuldade.gd`, `scripts/autoload/partida.gd` |
| G-062 | 2026-11-16 | **Detalhes da abertura** (decisão L): 8 quadros (o 4º em dois: os pássaros e as asas), 69 s, todos no roteiro aprovado; figuras recortadas de 6 vasos do Met (domínio público; no quadro 3, pai e filho no alto da torre são a mesma figura de pé do vaso 254197, a menor espelhada) e passadas a figura negra por shader, paradas; o que se mexe: a câmera (aproxima 9% e desliza), o parallax (céu, cenário, figuras), a luz do céu, a poeira, as penas, as brasas, o texto e as transições; no 6º quadro a máscara do Senhor do Sol abre o olho; no 7º, o título ICARUS. Pular: segurar Espaço, Enter, Esc ou o clique por 0,9 s (anel que enche, "Segure para pular" no canto). A torre do quadro 3 e do 7º é silhueta desenhada (o `torre.glb` não entra na abertura). **Substitui G-049** | **PROPOSTA** | `scripts/cutscene/abertura.gd`, `scripts/cutscene/silhuetas_da_abertura.gd`, `assets/shaders/figura_de_vaso.gdshader`, `assets/textures/abertura/` |
| G-063 | 2026-11-17 | **O aviso dos poderes do Senhor do Sol fica na fonte** (item 1 de 2026-11-17: "as linhas brancas de carregamento devem sair"): nenhum poder do chefe mostra linha ou faixa no caminho. A parte que vai atacar (a mão, a máscara, o Olho do Sol, o coração) acende em branco e pulsa (`ParteDoSol.avisar`, toda a duração do aviso) e um som curto sobe de tom de 0,85 a 1,4 (`Sons.tocar_subindo`) até o golpe; os tempos de aviso não mudaram (mão abrindo 0,8 s, raio da morte 1,4 s, Olho do Sol 0,7 s, feixes 1,6 s, chuva 1,1 s). O leque segue mirando onde Ícaro estava quando a mão acendeu (quem se mexe escapa). O orbe nascendo é o próprio aviso. A chuva avisa com o céu acendendo no alto, no x de cada raio (a fonte). As sombras desenhadas no chão durante o aviso do raio da morte ficam: mostram o abrigo, não o caminho. **Substitui G-057 (E) e G-059 na "telegrafia branca" (as linhas)** | **PROPOSTA** | `scripts/chefe/ataques_do_sol.gd`, `scripts/autoload/sons.gd` |
| G-064 | 2026-11-17 | **O Senhor do Sol integrado ao céu** (itens 2, 4, 6 e 7: "PNG de luz cortado"): das três causas, as três eram reais (diagnóstico em `DIAGNOSTICO_PNG_CORTADO.md` da pasta de saída); a visível era o brilho dentro do quad cortado na borda (o corpo de luz mostrava duas bordas verticais). Cada parte tem a matéria (mistura alfa, recebe a névoa e, no eclipse, a tinta #9e8c9e no contorno e no bronze; o dourado passa um pouco do branco para o bloom tocar o rosto) e a luz (aditiva, energia 1,7 em HDR, acima do limiar do glow; halo que some em círculo entre 62% e 96% da meia-malha); malha 1,8 × a forma (1,3 no corpo); corpo de luz mais fraco (o eclipse lê escuro nas bordas). Também: partículas de estouro são pontos macios (eram quadrados chapados) e o raio de luz some nas beiras e nas pontas. "Menos clarões" reduz a luz | **PROPOSTA** | `assets/shaders/senhor_do_sol*.gdshader*`, `scripts/chefe/parte_do_sol.gd`, `scripts/autoload/efeitos.gd`, `assets/shaders/raio_de_luz.gdshader` |
| G-065 | 2026-11-17 | **Efeitos da chuva, da tempestade e da corrente** (itens 3, 8 e 9): a chuva de raios volta ao desenho de `34a3e5c` (coluna `RaioDeLuz` creme, dourada e brasa) sem marca vermelha e sem fio, nascendo 2,5 m acima do topo e terminando 2,5 m abaixo do pé da tela em qualquer altura de câmera (substitui G-058 no "bate na primeira plataforma" e no fio branco); o raio de Zeus da subida vira relâmpago (tronco quebrado, três galhos, miolo branco, brilho azul aditivo que tremeluz e some em 0,42 s, luz de clarão de energia 5 que acende a cena) e o aviso dele é uma nuvem escura que se fecha 8 m acima de Ícaro, clareando por dentro, e faíscas no ponto (o tronco usa os mesmos 14 sorteios do raio antigo: a subida não muda); a corrente de vento perde a coluna translúcida e ganha os riscos da ventania (partículas iguais em quantidade, vida e velocidade mínima, mais riscos em shader) | **PROPOSTA** | `scripts/efeitos/raio_do_ceu.gd`, `scripts/efeitos/relampago.gd`, `scripts/eventos/tempestade.gd`, `scenes/obstaculos/corrente_de_vento.tscn` |
| G-066 | 2026-11-17 | **Câmera da arena** (item 5: pular muito escondia o chão): na batalha do Senhor do Sol a câmera fica a 15,5 m (no jogo, 14) e enquadra pelo piso, com o piso 2,5 m acima da borda de baixo da tela, por mais que Ícaro pule; o piso é o chão da arena nas fases 1 a 3 e, na ascensão e no alto, a última plataforma em que Ícaro pisou (sobe e desce suave quando muda). Sem antecipação na arena. Com a câmera mais longe, a máscara inteira cabe na tela | **PROPOSTA** | `scripts/jogo/camera_da_subida.gd`, `scripts/chefe/batalha_do_sol.gd`, `scripts/ajustes.gd` |
| G-067 | 2026-11-17 | **Feixes em janelas** (item 10: "impossível de evitar"): os 3 feixes da ascensão e do alto acendem em ciclos: aviso de 1,6 s (o coração acende e solta pontas curtas de luz, 1,8 m, nas direções dos feixes; o som sobe de tom), 1,6 s acesos girando a 0,26 rad/s (varrem ~24°), 1,2 s apagados. O ângulo de cada janela é sorteado, mas só vale se deixar a plataforma onde Ícaro está ou a próxima livre a janela inteira (com 0,15 m de folga além do corpo); a primeira janela espera 2 s (o coração sobe antes) e a origem é o lugar para onde o coração vai (ele não muda de altura durante a janela). Teste: em toda janela, de todo piso, sobra um lugar a um pulo, e ficar parado ainda leva o golpe em pelo menos 15% das janelas. Robô atento (6 sementes, rodado no fim da sessão; veja `CURRENT_STATE.md`). **Substitui G-059** nos feixes que giravam sem parar | **PROPOSTA** | `scripts/logica/feixes_do_sol.gd`, `scripts/chefe/ataques_do_sol.gd`, `scripts/ajustes.gd` |
| G-068 | 2026-11-17 | **Os dois finais em 2D** (item 11: "o Ícaro 3D fica todo torto"): cutscenes em quadros narrados com a técnica da abertura (`QuadrosNarrados`), figuras de vaso desenhadas e paradas (`FiguraDeVaso`), sem o modelo 3D. O mito (final verdadeiro), 4 quadros (6,5 + 6,5 + 6 + 7 s): "Ícaro subiu mais alto do que qualquer um antes dele." / "Perto do Sol, a cera amoleceu e as penas se soltaram." / "E o céu o devolveu ao mar." / a frase final de sempre. As asas de ouro (final secreto), 3 quadros (6,5 + 6,5 + 7 s): "As relíquias de Dédalo seguraram a luz do Sol." / "O Sol se apagou devagar, e a cera não derreteu." / a frase de sempre. No último quadro a câmera segue deslizando e os créditos sobem à direita sobre um degradê, com o score em cima; no fim deles, ou segurando para pular, "Voltar ao início". O final verdadeiro deixa de passar pela tela de créditos separada (que saiu). **Substitui G-050** na composição do final secreto e G-019 (cutscene da queda em 3D) | **PROPOSTA** | `scripts/cutscene/final_em_quadros.gd`, `scenes/cutscene/cutscene_final.tscn`, `scenes/cutscene/voo_livre.tscn` |
| G-069 | 2026-11-17 | **Abertura refeita** (item 12: "muito travada; imagens sem sentido; as coisas embaixo não fazem sentido"): a trava era a posição dos Controls arredondada para o pixel (o pan lento andava em degraus de 1 px a cada ~4 quadros, medido no vídeo) e as silhuetas sem antialiasing; agora as camadas são Node2D, toda chave tem curva suave e a cena liga o MSAA 2D enquanto está aberta. As figuras dos vasos do Met (borrão, a mesma figura espelhada para pai e filho, a Nike como Ícaro) saem: cada frase tem uma cena desenhada no estilo (tabela no relatório e em `CURRENT_STATE.md`); a arquitetura de fundo fica em terracota escuro, as figuras pretas na frente. A grega e as ondas que ficavam atrás do texto saem; o texto lê sobre uma faixa escura. A máscara do Sol do quadro 7 é desenhada em 2D (o mesmo desenho do chefe, sem o quadrado do brilho). Os 8 quadros, os textos e os tempos de G-062 ficam. **Substitui G-062** nas figuras e no cenário de baixo | **PROPOSTA** | `scripts/cutscene/abertura.gd`, `scripts/cutscene/silhuetas_da_abertura.gd`, `assets/shaders/mascara_do_sol_2d.gdshader` |
| G-070 | 2026-11-26 | **Ícaro novo, do `AnimaçãoFinal.zip`, na íntegra** (decisões 1 e 2 de Gabriel): modelo, esqueleto, arco e clipes como vieram, em `assets/models/icaro_animado.glb`; só a parte com esqueleto entra (os 35 nós fora do `Armature`, 34 da cópia parada e o `Text`, ficam fora pela importação, `import/skip_import` no `.import`; o `.glb` e o `.blend` não foram editados; o `.blend` e o `.blend1` não entraram no repositório). Onde o modelo não tem clipe (andar, cair, planar, tomar dano, morrer) toca o `Icaro_Idle`; nenhuma animação é criada ou completada por script. O pulo (`IcaroJump`, em todo pulo: manual, segurado, automático, pula-pula) e o arco (`Icaro_Arco`, no clique) tocam por cima do Idle num `AnimationTree` com `OneShot` filtrado (pernas; ombros, braços e mãos); o quadril e as asas ficam com o Idle (nos dois clipes o quadril vem ~4,7 m para o lado, como o arquivo veio). Mesma altura (1,6 m, escala 0,298), colisão e virada de antes; `icaro.glb` continua no repositório | **DECIDIDO (Gabriel)** | `scenes/icaro/modelo_do_icaro.tscn`, `scripts/icaro/modelo_do_icaro.gd`, `scripts/logica/animacao_do_icaro.gd` |
| G-071 | 2026-11-26 | **Guarda com escudo legível** (decisão 3 de Gabriel, "ninguém sabe que o guarda tem escudo"): escudo de bronze grande com brilho na borda, do lado para onde o guarda olha; a flecha que bate nele quica com faíscas e o som do bronze; ícone de escudo sobre a cabeça; dica curta no primeiro guarda com escudo, uma vez por save. A regra do lado que bloqueia é a de G-027 (`VidaDoInimigo`), sem mudança | **DECIDIDO (Gabriel)** | `scripts/inimigos/guarda.gd`, `scripts/flecha/flecha.gd`, `scripts/hud/tutorial_na_tela.gd` |
| G-072 | 2026-11-26 | **Voo de Ouro no lugar da frase das relíquias** (decisão 4 de Gabriel): com a vida do Sol em zero, colapso e supernova; sem o requisito das relíquias (as 3, `Finais.aguenta_a_supernova`, sem mudança) a supernova derrete as asas e vem o final do mito; com ele, as relíquias saem de Ícaro, giram em volta dele e viram asas de ouro (as asas do modelo, tingidas, com brilho e partículas), ele voa livre e jogando, atravessa a supernova e dá o golpe final no coração: a cutscene das asas de ouro. Sai a frase "As relíquias de Dédalo te protegem. Agora!" e a fase "exausto" | **DECIDIDO (Gabriel)** | `scripts/logica/chefe_sol.gd`, `scripts/chefe/batalha_do_sol.gd` |
| G-073 | 2026-11-26 | **Ritmo do arco** (tuning do G-070): a flecha que já existia sai na soltura do clipe (`SOLTURA_DO_ARCO` 0,55 s, medida no arquivo: a corda fica puxada em ~0,53 s e o braço estala de 0,57 a 0,73 s), uma por puxada; o clique durante a puxada não conta; o intervalo entre flechas conta depois da soltura (a Oficina continua encurtando); segurar o clique puxa de novo. O ritmo máximo cai de 4 flechas/s para 1,25/s (0,8 s por flecha). `VELOCIDADE_DO_ARCO` (1 = o clipe como veio) acelera o clipe e a soltura juntos, se Gabriel quiser o ritmo de volta. A flecha segue o cursor como antes; o arco fica na pose do clipe (girá-lo para o cursor descolaria da mão; nada além do clipe foi feito). Os robôs das sondas criam a flecha sozinhos a cada 0,25 s: não medem este ritmo | **PROPOSTA** | `scripts/logica/arco_do_icaro.gd`, `scripts/ajustes.gd` |
| G-074 | 2026-11-26 | **A tela inicial também usa o Ícaro novo** (a mesma cena do modelo), tocando o Idle; para junto com `TELA_INICIAL_ANIMADA` | **PROPOSTA** | `scripts/telas/tela_inicial.gd` |
| G-075 | 2026-11-26 | **Detalhes do escudo** (G-071): o aspis tem 0,55 m de raio (antes 0,36), fica do lado em que o modelo olha e vira 0,9 para a câmera (antes a face apontava para o lado e a câmera o via de perfil, uma fatia de 7 cm); o aro dourado pulsa (`BRILHO_DO_ESCUDO`). O ícone sobre a cabeça é um escudete de bronze com contorno (redondo, lia como a dracma do HUD; achado da auditoria de interface), 0,9 m, a 3,05 m (`ICONE_DO_ESCUDO`). A flecha quicada volta subindo, a 45% da velocidade, e some em 0,45 s sem ferir; com a Flecha de Ártemis ela também quica (antes a bloqueada seguia em frente). Som: o `escudo_bloqueou` que já estava no repositório ("Attack Blocked", CC0, energia acima de 3 kHz). Dica: lição "escudo" do tutorial, "Escudo bloqueia de frente: acerte as costas", com o desenho do escudete e uma flecha voltando; aparece quando o guarda entra na tela, passa na frente de outra lição, fica guardada no save assim que aparece e some em 4 s; o jogo não pausa | **PROPOSTA** | `scripts/inimigos/guarda.gd`, `assets/shaders/icone_do_escudo.gdshader`, `scripts/interface/tecla_de_ceramica.gd` |
| G-076 | 2026-11-26 | **Como é o Voo de Ouro** (G-072): a supernova vem com a vida do Sol em zero (antes a um golpe: no caminho do mito é uma flecha a mais); as relíquias giram 3 s em volta de Ícaro, parado no ar; o voo é em todas as direções com WASD ou setas (ações `voar_*`; A e D da subida não mudam), sem gravidade nem plataformas; o coração sobe 70 m dentro da supernova e solta uma onda a cada 1,3 s que empurra Ícaro para longe (9 m/s) e não fere; não se morre no voo (nem por penas nem por sair da tela); o golpe final é encostar no coração (1,6 m); igual nos 3 modos. O robô que voa direto leva ~17 s. Dica "voar" (teclas W A S D de cerâmica) uma vez por save, e o aviso "Asas de ouro! Voe até o coração do Sol." sempre | **PROPOSTA** | `scripts/chefe/batalha_do_sol.gd`, `scripts/icaro/icaro.gd`, `scripts/ajustes.gd` |

## G-002 — Godot 4 + GDScript

O documento de escopo cita Python e uma engine "gamepy", que não existe com esse nome. O grupo
delegou a escolha da engine, e a escolha foi Godot 4 com GDScript, pelos motivos abaixo.

- **A disciplina exige elementos 3D, não uma linguagem.** Trocar Python por outra linguagem não
  descumpre nenhum requisito; deixar o 3D de fora descumpriria.
- **O 3D é parte real do jogo.** O Godot importa os modelos feitos no Blender e combina 3D e 2D na
  mesma cena. Os elementos 3D entram no jogo como modelos, não como imagens pré-renderizadas.
- **A maior parte do escopo já vem pronta na engine:** física de plataforma e salto, plataformas
  móveis e que quebram, parallax para os cinco cenários, telas e HUD, animações e sons.
- **GDScript é a linguagem nativa do Godot**, a mais integrada ao editor e a mais documentada, com
  sintaxe próxima da de Python.
- **Godot é gratuito e open source**, e os arquivos de projeto (cenas, recursos, configuração) são
  texto, o que funciona bem no Git com vários integrantes.

**Versão do projeto: Godot 4.7.2** (fixada em 2026-09-25). Todos os integrantes usam essa mesma
versão, porque o formato dos arquivos do projeto muda entre versões 4.x. O projeto base foi
validado nela sem janela (`--import`, `--quit` e `--check-only`, todos com código 0).

Quando esta decisão foi registrada, continuava **PENDENTE (grupo)** como os elementos 3D entram
no jogo; a decisão de engine não responde essa pergunta. O grupo a respondeu depois, em G-004.

**Nota (2026-09-25):** o documento do grupo agora também registra esta decisão. O complemento
([`GROUP_SCOPE_COMPLEMENT.md`](GROUP_SCOPE_COMPLEMENT.md), "Engine e linguagem") diz: Godot 4,
versão 4.7.2 para todos, com GDScript, no lugar do "gamepy" e do Python; os modelos 3D continuam
no Blender. A pendência sobre o 3D citada acima foi respondida em G-004.

## G-004 a G-011 — complemento do grupo

Em 2026-09-25 o grupo respondeu às pendências de [`GROUP-DECISIONS.md`](GROUP-DECISIONS.md) num
complemento ao documento de escopo, no mesmo Google Doc. Um integrante escreveu as respostas no
grupo e todos concordaram. A transcrição fiel está em
[`GROUP_SCOPE_COMPLEMENT.md`](GROUP_SCOPE_COMPLEMENT.md); a de `GROUP_SCOPE.md` fica intacta.

O complemento diz que, onde houver diferença, vale ele. Os trechos do documento original que ele
substitui:

| Documento original | Substituído por |
|---|---|
| engine 2D; o 3D complementa o visual dos cenários | G-004 — Ícaro, plataformas e inimigos em 3D; fundos em 2D |
| fases ("fases/temas", "quatro fases principais", "Quantidade de Fases") | G-005 — não há fases; o jogo é contínuo e o fundo muda ao longo da subida |
| "Vitória: completar todos os cenários e fases, alcançando o céu" | G-006 — não existe vitória; ao chegar ao céu, cutscene da queda |
| tela de vitória ("Interfaces"; "mostra a tela de vitória", em "Programação") | G-006 — o jogo termina com a cutscene; o que aparece depois é pendente |

## G-013 a G-024 — decisões finais do grupo

Confirmadas por Gabriel: G-013 a G-020 em 2026-09-25, G-021 a G-024 em 2026-09-26. O texto
consolidado do grupo está no Google Doc "Guia 1 — Icarus", que não foi transcrito aqui. Com elas,
as pendências do complemento e as de G-006, G-008, G-011 e G-012 ficam respondidas; a única que
sobra está em [`GROUP-DECISIONS.md`](GROUP-DECISIONS.md#pendente).

Os trechos anteriores que elas substituem ou completam:

| Antes | Agora |
|---|---|
| "outros bônus" nos poderes temporários (documento original) | G-017 — exatamente três poderes: velocidade, pulo alto e escudo |
| tela de derrota ("telas de vitória e derrota", em "Interfaces") | G-020 — tela preta e reinício; não existe tela de derrota desenhada |
| G-006 — o que aparece depois da cutscene final era pendente | G-019 — créditos e o score do jogador |
| G-008 — o que acontece quando um inimigo atinge Ícaro era pendente | G-018 — perde pontos, é empurrado para baixo e fica invulnerável por um instante |
| G-012 — a divisão dos outros 4 integrantes era pendente | G-013 — Modelos 3D, Visual 2D, Programação e Sons |

Valores de tempo e de pontos (duração dos poderes, pontos perdidos, tempo de invulnerabilidade)
são ajuste da Programação em teste e não entram neste registro.

## G-025 — Gabriel assume o desenvolvimento

O professor avaliou o protótipo e disse que falta muito para a nota máxima: mais mecânicas, visual
muito melhor e um tutorial dentro do jogo. Em 2026-10-31 Gabriel assumiu sozinho o desenvolvimento
e aprovou um rework completo, descrito em [`REWORK.md`](REWORK.md). Desde então as decisões
criativas são de Gabriel; as de G-001 a G-024 que o rework não substitui continuam valendo.

Cada decisão do grupo comparada com o rework:

| Decisão | Situação | O que muda |
|---|---|---|
| G-001 escopo | **SUBSTITUÍDA (G-025) em parte** | ficam a subida vertical, o salto automático, as plataformas fixa, móvel e instável, os 3 poderes temporários e os 5 cenários de Creta ao Céu. Mudam: há fases (G-005), há vitória no final secreto (G-006), a derrota leva à tela de fim de partida (G-020) e os sons podem ser de terceiros (G-024) |
| G-002 Godot 4.7.2 + GDScript | vale | — |
| G-003 Git LFS | vale | — |
| G-004 Ícaro, plataformas e inimigos em 3D; fundos em 2D | vale | os fundos 2D passam a ter camadas com parallax |
| G-005 sem fases | **SUBSTITUÍDA (G-025)** | 5 fases montadas com pedaços sorteados |
| G-006 não existe vitória | **SUBSTITUÍDA (G-025)** | chefe Sol depois do Céu; sem as 3 relíquias, final verdadeiro (a queda); com elas, final secreto, com vitória |
| G-007 pula-pula | vale | — |
| G-008 flechas e inimigos | vale | inimigos por fase; o Sol também leva dano das flechas |
| G-009 controles | **SUBSTITUÍDA (G-025) em parte** | A, D, salto automático e clique ficam; entram dash, bater as asas e planar (teclas na etapa 1) |
| G-010 sem checkpoint | vale | — |
| G-011 uma branch por integrante | **SUBSTITUÍDA (G-025)** | um desenvolvedor; o trabalho continua em branch, nunca direto na `main` |
| G-012 Gabriel e Guilherme Falcucci aprovam os Pull Requests | **SUBSTITUÍDA (G-025)** | Gabriel aprova; nada de push até o rework estar pronto e aprovado por ele |
| G-013 divisão de tarefas | **SUBSTITUÍDA (G-025)** | Gabriel faz tudo; o modelo de Ícaro é de Guilherme Falcucci e fica nos créditos |
| G-014 câmera em perspectiva | vale | câmera mais suave |
| G-015 `.glb`, minúsculo, 1 unidade = 1 metro | vale | vale também para modelos prontos da internet |
| G-016 sem limite de tempo | vale | a partida dura até morrer ou até um dos finais; cerca de 12 minutos é meta de ritmo, não limite |
| G-017 três poderes temporários | vale | continuam como itens no caminho; as bênçãos são outra coisa |
| G-018 contato tira pontos, empurra, sem barra de vida | vale até a mecânica central ser decidida | as três opções em análise trocam o "sem barra de vida" |
| G-019 final: cutscene da queda, créditos e score | **SUBSTITUÍDA (G-025)** | essa cutscene vira o final verdadeiro; entra o final secreto |
| G-020 cair: tela preta e reinício | **SUBSTITUÍDA (G-025)** | tela de fim de partida com o que ganhou; jogar de novo ou ir para a Oficina |
| G-021 low poly cartoon | vale | — |
| G-022 um fundo PNG 1920×1080 por cenário, troca com fade; janela 1920×1080 | **SUBSTITUÍDA (G-025) em parte** | fundos em camadas com parallax e céu que muda com a altura; a janela fica |
| G-023 animações com a equipe de Modelos 3D | **SUBSTITUÍDA (G-025)** | Gabriel faz as animações |
| G-024 sons autorais do FL Studio, sem licença de terceiros | **SUBSTITUÍDA (G-025)** | vale material pronto de licença livre (CC0, ou CC-BY com crédito) ou gerado do zero, com fonte e licença em `CREDITOS.md`; a música tema de Gabriel continua |
| pendência: inimigos | respondida | guardas de Minos, harpias, grifos e rajadas, espíritos de fogo e fênix, por fase |

As transcrições `GROUP_SCOPE.md` e `GROUP_SCOPE_COMPLEMENT.md` ficam intactas, como registro do
que o grupo escreveu.

## G-026 — Mecânica central: Luz e Sombra com penas

Decidida por Gabriel em 2026-10-31, depois de recusar a barra de calor e comparar com corações e
com "penas mais sequência sem dano". O Sol ilumina de cima; o que está acima de Ícaro faz sombra.
De tempos em tempos vem o olhar do Sol (aviso, depois explosão de luz): na luz direta, Ícaro perde
uma pena; na sombra, nada. As penas são a vida; sem nenhuma, Ícaro cai e a partida acaba. Os
inimigos reagem à luz. Detalhe e glossário em [`REWORK.md`](REWORK.md#mecânica-central-luz-e-sombra-com-penas--decidido-gabriel).

No mesmo dia, Gabriel decidiu também: o fio de Ariadne (carretel que salva de uma queda), as
engenhocas de Dédalo (Q e E, com recarga, achadas em baús), que a relíquia fica guardada entre
partidas e que cada pedaço tem 2 ou 3 lugares possíveis para o poder temporário, sorteados.

| Decisão | Situação | O que muda |
|---|---|---|
| G-018 contato tira pontos, empurra, sem barra de vida | **SUBSTITUÍDA (G-026) em parte** | o contato tira uma pena em vez de pontos; ficam o empurrão e a invulnerabilidade |
| G-010 sem checkpoint | vale | o fio de Ariadne não é checkpoint: volta só para a última plataforma segura, e o carretel é gasto |

## G-027 — Pulo manual, ritmo de 8 minutos, inimigos por altura, sons e pausa

Decidido por Gabriel em 2026-10-31, depois de jogar a fatia vertical de Creta. Detalhe em
[`REWORK.md`](REWORK.md#movimento--decidido-gabriel-g-027).

- **Pulo manual.** Sai o salto automático. O Espaço pula, e segurar mais tempo pula mais alto
  (soltar cedo corta a subida). No ar, um novo toque no Espaço bate as asas (1 carga por pulo) e
  segurar plana; planar só começa quando Ícaro já está caindo, e segurar o Espaço desde o chão
  para pular alto não vira planar nem gasta a carga. O dash continua no Shift. O pula-pula continua
  lançando sozinho. Ícaro agora fica parado e anda em cima das plataformas.
- **Alcance.** A regra de alcance dos pedaços conta o pulo máximo, sem asas e sem dash.
- **Ritmo.** Uma subida bem jogada até o Sol dura cerca de 8 minutos (antes, 12), uns 95 s por
  fase. Os números ficam em `scripts/ajustes.gd` e a conta em `REWORK.md`.
- **Inimigos endurecem com a altura** (tabela em `REWORK.md`): flechas para derrubar, tipos e
  quantidade por fase, inimigo de elite a partir da Cidade, piscar a cada flechada e barrinha de
  vida em quem aguenta mais de uma. Nesta etapa, só Creta é implementada.
- **Sons** escolhidos por Gabriel numa galeria de sons dentro do jogo; até haver escolha, toca o
  primeiro candidato.
- **ESC pausa** o jogo (antes fechava).

| Decisão | Situação | O que muda |
|---|---|---|
| G-001 escopo (o salto automático, que G-025 manteve) | **SUBSTITUÍDA (G-027) em parte** | o salto automático sai; o resto do que G-025 manteve de G-001 continua |
| G-009 controles (A, D, salto automático e clique, mantidos por G-025) | **SUBSTITUÍDA (G-027) em parte** | A, D e clique ficam; o Espaço pula (segurar = mais alto) e, no ar, bate as asas (toque) ou plana (segurar); Shift continua o dash; ESC pausa |
| G-016 sem limite de tempo | vale | a meta de ritmo passa de cerca de 12 para cerca de 8 minutos; continua meta, não limite |
| G-025, tabela de inimigos por fase do `REWORK.md` | **SUBSTITUÍDA (G-027)** | Creta: guardas e, na segunda metade, guardas com escudo; Cidade: os dois; Subida: harpias; Nuvens: grifos; Céu: fênix. Rajadas e espíritos de fogo não estão na tabela nova; se voltam é **PENDENTE (Gabriel)** |
| G-025, "quantidade e movimento de cada inimigo decididos na etapa de cada fase" | **SUBSTITUÍDA (G-027) em parte** | a quantidade por pedaço e as flechas para derrubar ficam decididas; o movimento continua para a etapa de cada fase |
| padrão provisório "ESC fecha o jogo" (`CURRENT_STATE.md`) | **SUBSTITUÍDA (G-027)** | ESC pausa; o menu de pausa volta ao menu inicial |
| os 30 sons da Kenney da etapa 1 | **SUBSTITUÍDA (G-027)** | reprovados por Gabriel; entram candidatos de som natural e grego antigo, escolhidos na galeria |


## G-028 — Subida completa: 10 minutos, dificuldade-alvo, inimigos por fase, relíquias e eventos

Decidido por Gabriel em 2026-11-02, depois de testar com um amigo que chegou ao céu de primeira:
Cidade, Subida, Nuvens e Céu ainda não tinham conteúdo e Creta tinha guardas de menos. Detalhe em
[`REWORK.md`](REWORK.md#inimigos-por-fase--decidido-gabriel-g-028).

- **Duração.** Uma subida bem jogada até o céu dura cerca de 10 minutos (antes, 8), uns 2 minutos
  por fase. Continua meta, não limite (G-016).
- **Dificuldade-alvo.** Quem joga bem chega ao céu lá pela 3ª a 5ª partida; a primeira partida
  normalmente não chega. Os botões de dificuldade ficam em `scripts/ajustes.gd`; a prova é Gabriel
  jogar (uma sonda só mostra a direção).
- **Batida de asas instantânea.** O Espaço apertado no ar bate as asas no mesmo quadro (sai o
  atraso de 0,12 s); continuar segurando vira planar. O pulo guardado perto do chão é protegido
  prevendo o pouso, não atrasando a batida.
- **Tabela de fases e inimigos nova** (substitui a de G-027): Creta com guarda e guarda com escudo;
  Cidade com guarda, guarda com escudo e guarda em torre; Subida com harpia; Nuvens com grifo; Céu
  com espírito de fogo e fênix. Por pedaço, de 1 a 4 inimigos conforme a fase; o olhar do Sol vem a
  cada 15, 12, 10, 8 e 6 s.
- **Inimigo de elite** a partir da Cidade, com chance que sobe por fase: borda dourada, mais
  resistente, mais dracmas.
- **Plataformas** ficam menores, mais espaçadas e com mais instáveis e móveis a cada fase, sempre
  dentro da regra de alcance. **Todo ataque inimigo é anunciado** antes de acertar.
- **Relíquias:** uma na Cidade, uma na Subida e uma nas Nuvens, guardadas entre partidas.
- **Eventos sorteados por partida:** altar de bênção (um por fase), loja de Hermes, baú de Dédalo,
  ventania e tempestade de Zeus (só no Céu). Engenhocas novas: mola portátil e boneco de cera.
  Bênçãos: entra Éolo e variações até umas 10, cada uma com raridade.

| Decisão | Situação | O que muda |
|---|---|---|
| G-027, ritmo de cerca de 8 minutos | **SUBSTITUÍDA (G-028)** | cerca de 10 minutos, uns 2 por fase |
| G-027, tabela de inimigos por fase | **SUBSTITUÍDA (G-028)** | tabela nova em `REWORK.md`, com guarda em torre, espírito de fogo e as quantidades por pedaço |
| G-027, "rajadas e espíritos de fogo: se voltam é PENDENTE" | **respondida (G-028)** | o espírito de fogo volta no Céu; a rajada vira obstáculo das Nuvens (rajada lateral), não inimigo |
| G-027, toque no ar bate as asas 0,12 s depois (proposta da etapa) | **SUBSTITUÍDA (G-028)** | a batida sai no quadro do aperto; o pouso é previsto |
| G-016 sem limite de tempo | vale | a meta passa de 8 para 10 minutos; continua meta |

## G-029 — Build de teste para os amigos, flechas param no sólido, inimigos mais difíceis

Decidido por Gabriel em 2026-11-02, depois de testar a subida completa. Ele quer um `.exe` para os
amigos jogarem e darem feedback. Detalhe em
[`REWORK.md`](REWORK.md#teste-com-amigos--decidido-gabriel-g-029).

- **Flechas param no que é sólido.** Atirar de baixo da plataforma e acertar o inimigo em cima é
  roubado: as flechas de Ícaro e as dos inimigos param em plataformas, colunas e em qualquer coisa
  sólida.
- **Inimigos mais difíceis.** O relato: morrem fácil demais, demoram para enxergar e para atirar, o
  jogador passa por eles rápido e às vezes fica parado na frente de um guarda sem ser visto nem
  acertado. Metas: ver Ícaro na luz e na linha de visão em até 0,2 s (a sombra continua
  escondendo); alcance de visão maior; aviso de ataque de uns 0,6 s, com a linha vermelha; flecha
  mais rápida, mirando onde Ícaro vai estar; parado na luz à vista de um guarda, leva uma flechada
  em uns 1 s; se mexendo ou na sombra, dá para escapar.
- **Vida nova** (flechas para derrubar): guarda 2; com escudo 3; em torre 3; harpia 4; grifo 5;
  espírito de fogo 3; fênix 5, que renasce com 3. Elite: metade a mais.
- **Dracmas também em lugares arriscados dos pedaços**, não só de inimigos.
- **Teste de fumaça que falha de verdade:** erro de script dentro de uma etapa dá código diferente
  de 0.
- **`.exe` de teste:** Windows Desktop, release, PCK embutido, sem console, sem o menu F1, com a
  versão no canto da tela inicial, fora do repositório, num `.zip` com um `LEIAME.txt`.

| Decisão | Situação | O que muda |
|---|---|---|
| G-027 e G-028, vida dos inimigos (guarda 1 a fênix 4) | **SUBSTITUÍDA (G-029)** | tabela nova em `REWORK.md` |
| G-027, tempo de mira do guarda e flecha reta no ponto atual | **SUBSTITUÍDA (G-029)** | aviso mais curto; a flecha mira onde Ícaro vai estar |
| G-028, todo ataque inimigo é anunciado | vale | o aviso encurta, a linha vermelha continua |
| G-026, "guardas não veem Ícaro na sombra" | vale; **PENDENTE (Gabriel)** o limite proposto | no `.exe` de teste, só esconde dos inimigos a sombra de algo perto; o olhar do Sol continua contando qualquer sombra (`REWORK.md`, Teste com amigos) |
| G-029, aviso de ataque com a linha vermelha | vale; **PENDENTE (Gabriel)** a trava proposta | no `.exe` de teste, a linha para de seguir Ícaro 0,2 s antes do disparo (`REWORK.md`, Teste com amigos) |

## G-030 a G-035 — decisões de 2026-11-13, a reta final

Decididas por Gabriel em 2026-11-13, depois do diagnóstico somente leitura do mesmo dia (fora do
repositório, em `C:\Users\DarkOS\Dev\tests\icarus-diagnostico-2026-11-13\RELATORIO.md`). Ele pediu tudo
de uma vez. Onde o pedido deixou lacuna de design, a sessão adotou um padrão e o registrou como
**PROPOSTA** (linhas próprias, de G-036 em diante): está no jogo, mas quem confirma é Gabriel.

- **G-030, Luz e Sombra sai da subida.** Na subida: sem olhar do Sol, sem raios, sem faixas de luz
  e sombra, sem aviso dourado, sem golpe de luz. O nó `LuzESombra`, o olhar, as caixas de sombra,
  os raios e as faixas passam a existir só na cena do chefe. As penas continuam sendo a vida; os
  golpes da subida vêm de inimigos, flechas, espinhos, raio de Zeus e quedas. A perda de dano não é
  compensada (G-034).
- **G-031, Grécia estilizada.** Low-poly com paleta de mito grego: terracota, mármore, azul do
  Egeu e dourado. Substitui G-021. Referências (só princípio, nenhum asset): Parte E do diagnóstico.
- **G-032, linha vermelha.** A linha tem de ligar o inimigo ao ponto para onde o ataque vai, com o
  comprimento, a direção e a largura certos, em qualquer ângulo.
- **G-033, tudo o que falta.** A lista é a Parte D do diagnóstico, conferida contra o `REWORK.md`.
- **G-034, dificuldade adiada.** Vale a calibragem de G-029 até o retorno dos amigos.
- **G-035, trava e limite ficam.** Deixam de ser pendência.

| Decisão | Situação | O que muda |
|---|---|---|
| G-026 mecânica central Luz e Sombra com penas | **SUBSTITUÍDA (G-030) em parte** | as penas, o golpe, o fio, as engenhocas e a relíquia guardada ficam; o olhar do Sol, a sombra e os raios saem da subida e ficam só no chefe |
| G-021 low poly cartoon, referência no Mario 64 | **HISTÓRICO**, **SUBSTITUÍDA (G-031)** | Grécia estilizada: low-poly com terracota, mármore, azul do Egeu e dourado |
| G-025, "G-021 low poly cartoon: vale" | **SUBSTITUÍDA (G-031)** | o "low poly" fica; a referência de cor e de forma passa a ser a de G-031 |
| G-028, coluna "Sol olha a cada" da tabela de fases | **SUBSTITUÍDA (G-030)** | não há olhar na subida |
| G-028, "todo ataque inimigo é anunciado" | vale | a linha do aviso é consertada (G-032) |
| G-029, pendência do limite da sombra contra inimigos | **respondida (G-035)** | fica; vale onde houver sombra (no chefe) |
| G-029, pendência da trava da mira | **respondida (G-035)** | fica, e passa a aparecer na tela (proposta em G-036) |
| G-025/`REWORK.md`, ordem das etapas 3, 4 e 5 | **SUBSTITUÍDA (G-033)** | uma reta final só, com o visual antes do chefe |

