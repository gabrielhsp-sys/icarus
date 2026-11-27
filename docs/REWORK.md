# Rework do Icarus

Design aprovado por Gabriel em 2026-10-31, quando ele assumiu sozinho o desenvolvimento (G-025 em
[`DECISIONS.md`](DECISIONS.md)). O professor avaliou o protótipo e pediu mais mecânicas, um visual
muito melhor e um tutorial dentro do jogo; este documento é a resposta.

**Este é o documento de design que vale.** Onde ele difere de `GROUP_SCOPE.md`,
`GROUP_SCOPE_COMPLEMENT.md` ou das decisões do grupo (G-001 a G-024), vale ele; a lista do que foi
substituído está em [`DECISIONS.md`](DECISIONS.md#g-025--gabriel-assume-o-desenvolvimento). As
decisões criativas agora são de Gabriel: uma sessão de agente não para por "decisão do grupo"; para
só nos itens marcados **PENDENTE (Gabriel)** abaixo.

**Decisões de 2026-11-13 (G-030 a G-035), a reta final.** Luz e Sombra saiu inteira da subida e
ficou só na batalha do chefe Sol (G-030); a direção visual é Grécia estilizada (G-031, no lugar do
cartoon de G-021); a linha vermelha do aviso foi consertada (G-032); tudo o que faltava entra de
uma vez (G-033); a dificuldade fica **ADIADA** até o retorno dos amigos (G-034); a trava da mira e
o limite de 6 m da sombra ficam (G-035). Onde o pedido deixou lacuna, vale um padrão marcado
**PROPOSTA** (lista em [`DECISIONS.md`](DECISIONS.md), de G-036 em diante): está no jogo, mas quem
confirma é Gabriel.

Números marcados *inicial, ajustar jogando* são ponto de partida para teste, não valor final. Os
números de jogo ficam em `scripts/ajustes.gd`.

## Glossário

Os termos que o código, os docs e as conversas usam com um sentido só. Definem o que a coisa **é**;
como funciona fica nas seções seguintes. Em _Evitar_, as palavras que não se usam para o mesmo
conceito.

**Partida**
Uma tentativa completa, do começo em Creta até Ícaro morrer ou um dos finais. Tudo o que é ganho
só para ela (dracmas, bênçãos, poderes temporários) se perde quando ela acaba.
_Evitar_: run, corrida, jogo (para uma tentativa).

**Fase**
Um dos 5 trechos em ordem fixa de uma partida: Terra/Creta, Cidade, Subida, Nuvens e Céu. Cada fase
tem seus pedaços, seus inimigos e seu fundo; o chefe Sol vem depois da última.
_Evitar_: nível, mundo, bioma. "Cenário" fica só para o fundo visual de uma fase.

**Pedaço**
Um bloco de plataformas desenhado à mão para uma fase, com o lugar de inimigos, itens e eventos.
Uma fase é uma sequência de pedaços sorteados no começo de cada partida.
_Evitar_: trecho, chunk, sala, segmento.

**Bênção**
Uma melhoria dada por um deus do Olimpo, escolhida 1 entre 3 num altar, que dura até o fim da
partida. Tem raridade (comum, rara, épica) e algumas combinam entre si.
_Evitar_: poder (reservado ao poder temporário), upgrade, buff, perk.

**Poder temporário**
Um dos 3 itens do caminho (velocidade, pulo alto, escudo) que vale por alguns segundos.
_Evitar_: bênção, power-up.

**Relíquia**
Um dos 3 objetos de Dédalo escondidos em caminhos laterais ou atrás de desafios, um na Cidade, um
na Subida e um nas Nuvens. Com as 3, Ícaro aguenta a supernova do Sol e entra o final secreto.
_Evitar_: item, artefato, colecionável.

**Relíquia guardada**
Uma relíquia já achada em alguma partida: fica com o jogador para sempre (entre partidas), aparece
no HUD e no menu inicial e não aparece mais no caminho.
_Evitar_: relíquia salva, relíquia desbloqueada.

**Pena**
Uma das penas das asas de Ícaro, que são a vida dele na partida. Cada golpe arranca uma; sem
nenhuma, Ícaro cai e a partida acaba.
_Evitar_: vida, coração, HP. Não confundir com a pena dourada.

**Golpe**
O que arranca uma pena: um inimigo que encosta no meio do ataque, uma flecha inimiga, espinhos, o
raio de Zeus e, só na batalha do chefe, a luz do Sol (G-030).
_Evitar_: dano (fica para o efeito na tela), hit.

**Olhar do Sol**
Um dos ataques do chefe Sol (desde G-030 não existe mais na subida): o Sol avisa (tela dourada e
som crescente) e solta uma explosão de luz que dá um golpe em Ícaro se ele estiver na luz direta.
_Evitar_: flash, onda. Até G-029 era o evento que se repetia na partida inteira.

**Sombra**
Só na batalha do chefe (G-030): a região que uma coisa (plataforma, coluna, nuvem, escudo) tira da
luz direta do Sol. Na sombra de algo a até 6 m (G-035), o olhar do Sol não acerta.
_Evitar_: esconderijo. Na subida não há sombra: o que existe é a cobertura.

**Cobertura**
O que fica entre Ícaro e um perigo que vem em linha reta: uma plataforma, uma coluna, uma torre.
Tapa a visão dos guardas, para flechas e abriga do raio de Zeus. Não depende de luz.
_Evitar_: sombra (reservada ao chefe), esconderijo.

**Carga de asa**
Um uso do dash ou do bater de asas: cada um tem 1 por pulo e recarrega quando Ícaro pousa. Planar
não gasta carga. Não tem relação com as penas.
_Evitar_: estamina, energia, mana.

**Fio de Ariadne**
O fio que, numa queda para fora da tela, puxa Ícaro de volta para a última plataforma segura. Cada
uso gasta um carretel.
_Evitar_: checkpoint, vida extra.

**Carretel**
Uma carga do fio de Ariadne. A partida começa com 1; a Oficina pode dar mais.
_Evitar_: rolo, novelo, vida.

**Engenhoca**
Uma invenção de Dédalo achada num baú e usada com Q ou E, com tempo de recarga (gancho, mola
portátil, escudo de bronze, boneco de cera). Dura até o fim da partida.
_Evitar_: habilidade, gadget, ferramenta, item. Não confundir com relíquia nem com poder
temporário.

**Dracma**
A moeda da partida, gasta na loja de Hermes; some quando a partida acaba.
_Evitar_: moeda, ouro.

**Pena dourada**
A moeda permanente, ganha nas partidas e nas conquistas e gasta na Oficina de Dédalo.
_Evitar_: pena (sozinha, que é a pena das asas, a vida), ponto.

**Inimigo de elite**
Uma variação mais resistente de qualquer inimigo, com borda dourada, que dá mais dracmas. Aparece
a partir da Cidade, com chance maior a cada fase.
_Evitar_: chefe (reservado ao Sol), mini-chefe, inimigo forte.

**Evento**
Uma coisa especial sorteada por partida num lugar da subida, fora dos pedaços comuns: altar de
bênção, loja de Hermes, baú de Dédalo, ventania ou tempestade de Zeus.
_Evitar_: encontro, sala especial.

**Loja de Hermes**
O evento em que Hermes vende, por dracmas, uma bênção, uma engenhoca ou penas.
_Evitar_: mercado, vendedor, shop.

### Resolvidos em 2026-10-31

- **Relíquia entre partidas:** fica guardada entre partidas. **DECIDIDO (Gabriel)**.
- **Carga de asa × pena:** coisas separadas; as ações de asa não gastam penas. **DECIDIDO
  (Gabriel)**.

## Conceito

Indie roguelite de subida. Cada partida sobe pelas 5 fases até o chefe Sol. Uma partida bem jogada
até o Sol dura cerca de 10 minutos (*inicial, ajustar jogando*): uns 2 minutos por fase, mais o
chefe. **DECIDIDO (Gabriel), G-028** (antes, 8 minutos em G-027 e 12 no começo do rework).

**Dificuldade-alvo — DECIDIDO (Gabriel), G-028.** Quem joga bem chega ao céu lá pela 3ª a 5ª
partida; a primeira partida normalmente não chega. Os botões de dificuldade ficam em
`scripts/ajustes.gd` (inimigos por pedaço, tempo dos avisos, chance de elite, tamanho das
plataformas); quem confirma é Gabriel jogando. **ADIADA (G-034):** nada é retunado até o retorno
dos amigos que testaram o `.exe`; a saída do olhar do Sol (G-030) não foi compensada.

As fases são montadas com pedaços desenhados à mão e sorteados, no estilo de Dead Cells.

## Ritmo

Mais fácil e mais lento que o protótipo: plataformas espaçadas e bem posicionadas, mais controle no
ar, câmera suave e menos inimigos nas fases baixas. As medições antes e depois da etapa 0 estão em
[Ritmo medido](#ritmo-medido).

## Penas, e Luz e Sombra só no chefe — DECIDIDO (Gabriel), G-026 e G-030

As penas foram decididas em 2026-10-31 (a barra de calor, os corações e "penas mais sequência sem
dano" ficaram de fora). Em 2026-11-13 (G-030), Luz e Sombra **saiu inteira da subida**.

- as penas são a vida: sem nenhuma, Ícaro cai e a partida acaba;
- **na subida não há olhar do Sol, raios de sol nem faixas de luz e sombra**; nada na subida tira
  pena por luz, e os inimigos não dependem de luz para ver ou atacar;
- **na batalha do chefe Sol** a mecânica inteira existe: o Sol ilumina de cima; plataformas,
  colunas, a nuvem de Poseidon e o escudo de bronze fazem sombra; o olhar do Sol avisa (tela
  dourada e som crescente) e explode em luz; na luz direta, Ícaro perde uma pena; na sombra de
  algo a até 6 m (G-035), nada acontece;
- a supernova é luz total; as 3 relíquias protegem as penas.

Até G-029 isto era a "mecânica central" da partida inteira (olhar a cada 15 a 6 s por fase,
guardas cegos na sombra, harpias que só atacavam na luz). Esse texto fica no Git.

O contato do protótipo (G-018) fica assim: o inimigo que encosta dá um golpe (tira uma pena em vez
de pontos), empurra Ícaro e deixa ele invulnerável por um instante.

## Fio de Ariadne — DECIDIDO (Gabriel)

Um carretel que, numa queda para fora da tela, puxa Ícaro de volta para a última plataforma segura
e é gasto. A partida começa com 1; a Oficina pode dar mais.

## Engenhocas de Dédalo — DECIDIDO (Gabriel)

Duas habilidades ativas, em Q e E, com tempo de recarga, achadas em baús. Exemplos: gancho, mola
portátil, escudo de bronze (sombra portátil), boneco de cera (isca).

## Movimento — DECIDIDO (Gabriel), G-027

- **pulo manual** (sai o salto automático do escopo original): o Espaço pula, e segurar mais tempo
  pula mais alto; soltar cedo corta a subida. Ícaro fica parado e anda em cima das plataformas;
- tolerâncias no estilo de Celeste, em `scripts/ajustes.gd`: dá para pular até um instante depois
  de sair da borda (`TOLERANCIA_DA_BORDA`), e o Espaço apertado um instante antes de pousar ainda
  vale (`TOLERANCIA_DO_POUSO`); soltar cedo multiplica a subida por `CORTE_DO_PULO`;
- no ar: um novo aperto no Espaço bate as asas (pulo extra) **no mesmo quadro** e continuar
  segurando plana (cai devagar). **DECIDIDO (Gabriel), G-028** (antes a batida saía 0,12 s depois,
  para não engolir o pulo guardado). Perto do chão, o aperto que vai pousar dentro da tolerância do
  pouso vale como pulo guardado: o jogo prevê o pouso (raio para baixo) em vez de atrasar a batida.
  Planar só começa quando Ícaro já está caindo; segurar o Espaço desde o chão para pular alto não
  vira planar nem gasta a carga;
- dash continua no Shift (como na etapa 1, funciona também no chão; a carga volta no pouso);
- o pula-pula continua lançando sozinho;
- dash e bater asas gastam carga de asa: 1 de cada por pulo, recarregadas ao pousar; planar não
  gasta. Nenhum pedaço exige dash ou asas: a regra de alcance conta o pulo máximo, sem asas e sem
  dash.

## Plataformas

- já existem: fixa, móvel, instável e pula-pula;
- uma instável nunca é seguida de uma móvel (da instável não dá para esperar). **DECIDIDO
  (Gabriel)**;
- novas (G-028): coluna grega que desmorona e espinhos de bronze na Cidade, corrente de vento que
  empurra para cima na Subida, nuvem que some depois de pisada e rajada de vento lateral nas
  Nuvens;
- subindo, as plataformas ficam menores, mais espaçadas e com mais instáveis e móveis, sempre
  dentro da regra de alcance. **DECIDIDO (Gabriel), G-028**.

## Coletáveis

- **dracmas**: moeda da partida;
- **penas douradas**: moeda permanente.

## Bênçãos do Olimpo

Escolher 1 entre 3 em altares. Raridades comum, rara e épica; algumas combinam.

| Deus | Tema |
|---|---|
| Hermes | velocidade, dash |
| Zeus | flechas com raio em cadeia |
| Ártemis | mais flechas, flechas que atravessam |
| Atena | escudo, invulnerabilidade |
| Éolo | planar, vento a favor |
| Poseidon | proteção |

Na etapa 1, o altar no meio de Creta oferece 3 destas 5, e o jogador escolhe 1:

| Bênção | Efeito | Raridade (dado, sem efeito ainda) |
|---|---|---|
| Hermes | dash maior | comum |
| Zeus | a flecha solta um raio que pula entre os inimigos | rara |
| Ártemis | uma flecha a mais | comum |
| Atena | bloqueia um olhar do Sol (desde G-030, só na batalha do chefe; proposta G-038) | épica |
| Poseidon | nuvem quando Ícaro leva um golpe: cobertura na subida, sombra no chefe (proposta G-038) | rara |

Os 3 poderes temporários atuais (velocidade, pulo alto, escudo) continuam como itens no caminho.
Cada pedaço tem 2 ou 3 lugares possíveis para eles, e a partida sorteia um (às vezes nenhum), em
vez de um lugar fixo. **DECIDIDO (Gabriel)**.

## Eventos sorteados — DECIDIDO (Gabriel), G-028

Sorteados a cada partida:

- **altar de bênção**: um por fase;
- **loja de Hermes**: vende bênção, engenhoca e penas por dracmas;
- **baú de Dédalo**: dá uma engenhoca;
- **ventania**: vento que empurra Ícaro para um lado por um tempo;
- **tempestade de Zeus**, só no Céu: raios anunciados que caem em pontos marcados.

Engenhocas novas: **mola portátil** (cria uma plataforma pula-pula por alguns segundos) e **boneco
de cera** (isca que atrai os inimigos por alguns segundos). Bênçãos: entra **Éolo** (planar melhor
e rajadas a favor) e variações das existentes até umas 10, cada uma com raridade.

## História e inimigos

Dédalo e Ícaro fogem da torre do rei Minos. Abertura curta no estilo de cerâmica grega de figuras
negras.

### Inimigos por fase — DECIDIDO (Gabriel), G-028

Substitui a tabela de G-027 (abaixo, mantida como histórico). Todo ataque inimigo é anunciado
antes de acertar, como a linha vermelha do guarda.

| Fase | Ambiente e plataformas | Inimigos (flechas para derrubar) | Por pedaço |
|---|---|---|---|
| Creta | o que já existe | guarda 1; guarda com escudo 2 | 1 a 2 |
| Cidade | telhados e aquedutos; colunas que desmoronam; espinhos de bronze | guarda 1; com escudo 2; guarda em torre 2 (atira de longe) | 2 |
| Subida | penhascos; correntes de vento que empurram para cima | harpia 3 (mergulha com aviso) | 2 a 3 |
| Nuvens | nuvens que somem depois de pisadas; rajadas de vento laterais | grifo 4 (investe na horizontal com aviso) | 3 |
| Céu | plataformas pequenas | espírito de fogo 2 (persegue e cospe bola de fogo com aviso); fênix 4 que renasce uma vez com 2 | 3 a 4 |

Desde G-030 a coluna "Sol olha a cada" (15, 12, 10, 8 e 6 s) saiu: não há olhar na subida, e
"só ataca na luz" e "mais forte na luz" deixaram de valer (proposta G-037).

- a partir da Cidade, há chance de um **inimigo de elite** (glossário): borda dourada, mais
  resistente, mais dracmas; a chance sobe com a fase;
- o espírito de fogo volta (resolve a pendência de G-027); a rajada virou obstáculo das Nuvens.

### Teste com amigos — DECIDIDO (Gabriel), G-029

Números *inicial, ajustar jogando*; onde esta seção difere da tabela acima, vale esta.

- **Sólidos param flechas:** as de Ícaro e as dos inimigos param em plataformas, colunas e em
  qualquer coisa sólida. Um inimigo em cima de uma plataforma não pode ser acertado por baixo dela.
- **Vida** (flechas para derrubar): guarda 2; com escudo 3; em torre 3; harpia 4; grifo 5; espírito
  de fogo 3; fênix 5, que renasce com 3. Elite: metade a mais.
- **Visão:** ver Ícaro na linha de visão em até 0,2 s, com alcance maior. Desde G-030 não há sombra
  na subida: o que tapa a visão é a cobertura (plataforma, coluna, torre).
- **DECIDIDO (Gabriel), G-035: o limite da sombra contra inimigos fica**, e vale onde houver sombra
  (hoje, na batalha do chefe). Era pendência; o texto da proposta: no `.exe` de teste, dos inimigos só
  esconde a sombra de algo perto (até `ALCANCE_DA_SOMBRA_CONTRA_INIMIGOS`); o olhar do Sol continua
  contando qualquer sombra. É proposta da sessão de 2026-11-02, porque com o raio sem limite 74% dos
  lugares perto dos guardas contavam como sombra, inclusive a de plataformas fora da tela, e o guarda
  ficava cego com Ícaro bem na frente. Gabriel decide se fica; com um número bem alto, volta como era.
- **Ataque:** aviso de uns 0,6 s, com a linha vermelha até onde a flecha vai. Flecha mais rápida,
  mirando onde Ícaro vai estar (`ANTECIPACAO_DA_MIRA` deixa uma folga para escapar). Recarga menor,
  para o guarda não ficar parado depois de atirar. Parado na luz à vista de um guarda, leva uma
  flechada em uns 1 s; se mexendo ou na sombra, dá para escapar.
- **DECIDIDO (Gabriel), G-035: a trava da mira fica.** Era pendência; desde G-032 ela aparece na
  tela (a linha muda ao travar; proposta G-036). O texto da proposta: no `.exe` de teste, nos últimos `TRAVA_DA_MIRA` segundos
  do aviso a linha vermelha para de seguir Ícaro, e a flecha vai aonde ela apontou: é a hora de sair
  da frente. É proposta da sessão de 2026-11-02, porque sem ela quem se mexia ainda levava de 81% a
  95% das flechas (Sonda do guarda). Gabriel decide se fica; com `TRAVA_DA_MIRA = 0`, a linha segue
  até o disparo.
- **Dracmas** também em lugares arriscados dos pedaços, não só de inimigos.
- **Build de teste:** um `.exe` de Windows, em release, sem o menu F1, com a versão no canto da tela
  inicial, para os amigos dizerem de qual versão é o feedback.

### Inimigos por altura — G-027 (SUBSTITUÍDA (G-028))

Os inimigos endurecem com a altura. Na etapa 1 só Creta é implementada.

| Inimigo | Flechas para derrubar |
|---|---|
| guarda de Minos | 1 |
| guarda com escudo | 2; bloqueia a flecha que vem de frente |
| harpia | 3 |
| grifo | 4 |
| fênix | 4, e renasce uma vez com 2 |

| Fase | Inimigos | Por pedaço |
|---|---|---|
| Terra/Creta | guardas e, na segunda metade, guardas com escudo | 0 a 1 |
| Cidade | guardas e guardas com escudo | 1 a 2 |
| Subida | harpias | 2 |
| Nuvens | grifos | 2 a 3 |
| Céu | fênix | 3 |

- a partir da Cidade, há chance de um **inimigo de elite**: borda dourada, mais forte, mais dracmas;
- *proposta desta etapa, para Gabriel aprovar (números em `ajustes.gd`):* o escudo bloqueia a
  flecha de frente até 45° acima da horizontal (de cima, passa) e o guarda com escudo gira devagar
  (meia volta em 1 s), para dar para acertar as costas passando por ele;
- o inimigo pisca a cada flechada, e quem aguenta mais de uma mostra uma barrinha de vida pequena;
- rajadas e espíritos de fogo saíram da tabela; se voltam é **PENDENTE (Gabriel)**;
- o movimento de cada inimigo é decidido por Gabriel na etapa de cada fase.

## Relíquias de Dédalo

3, escondidas em caminhos laterais ou atrás de desafios. Decidem o final (abaixo). A relíquia
achada fica guardada entre partidas. **DECIDIDO (Gabriel)**.

Desde G-028: uma na Cidade, uma na Subida e uma nas Nuvens, cada uma num pedaço especial com
caminho lateral arriscado ou um desafio (por exemplo, uma sequência sem levar golpe). As
relíquias guardadas aparecem no HUD e no menu inicial e não reaparecem no caminho.

## Chefe Sol

Inspirado na luta com a Radiância de Hollow Knight.

- ataques sempre anunciados antes de acertar: lanças de luz em leque e em chuva, feixes radiais,
  orbes de fogo que perseguem, plataformas que somem;
- uma fase de subida em que o fogo sobe por baixo e Ícaro sobe pelas plataformas, e a fase final
  lá no alto;
- leva dano das flechas;
- feito quase todo de shader: coroa, distorção, raios de luz;
- com a vida em zero, o Sol colapsa e solta uma supernova (desde 2026-11-26, **DECIDIDO
  (Gabriel)**, G-072; antes, "quando está quase morto"):
  - **sem as 3 relíquias:** a supernova derrete as asas, Ícaro cai e entra o **final verdadeiro**
    (o mito): a cutscene da queda, mais os créditos;
  - **com as 3 relíquias:** o **Voo de Ouro**: as relíquias saem de Ícaro, giram em volta dele e
    viram asas de ouro; ele voa livre, jogando, uns 15 a 20 s, atravessa a supernova e dá o golpe
    final no coração; entra o **final secreto**, a cutscene das asas de ouro com os créditos. Não
    há modo jogável depois. Como é o voo: PROPOSTA G-076.

## Fora da partida

- **Conquistas:** aba no menu; cada conquista dá penas douradas;
- **Oficina de Dédalo:** melhorias permanentes compradas com penas douradas (pulo, velocidade,
  flechas, vida, bênção inicial, sorte);
- **ao morrer:** tela de fim de partida com o que ganhou, e a escolha entre jogar de novo ou ir para
  a Oficina.

## Tutorial dentro do jogo

Creta funciona como tutorial na primeira partida. Cada mecânica mostra o ícone da tecla e uma
demonstração curta na primeira vez que é necessária, e some ao ser usada. Os avisos são no estilo
de vaso grego. Desde G-027, logo no começo, um de cada vez conforme o jogador usa: A/D (andar),
Espaço (pular; segurar = mais alto), clique (atirar na direção do mouse) e ESC (pausar); depois vêm
os outros.

## Visual

O visual é matéria de Computação Gráfica; a lista das técnicas usadas entra na apresentação.

- **Grécia estilizada — DECIDIDO (Gabriel), G-031:** low-poly com paleta de mito grego (terracota,
  mármore, azul do Egeu, dourado). Substitui o "low poly cartoon" de G-021, que vira histórico;
- céu que muda com a altura, em degradê contínuo: mar Egeu embaixo, azul no meio, dourado perto do
  Sol (proposta G-043);
- fundos em camadas com parallax (um shader só) e cenário 3D de enfeite atrás do jogo;
- paleta numa fonte única, `scripts/paleta.gd`, para o mundo e a interface; contorno de nanquim nos
  personagens, inclusive no Ícaro; interface de cerâmica com seis tamanhos de fonte;
- shaders de distorção, coroa do Sol, raios de luz e névoa;
- pós-processamento: bloom, vinheta, aberração cromática no dano;
- clipes novos do Ícaro: dash, planar, bater asas, dano, derrota.

**Pendência registrada (2026-10-31):** a pose dos braços no clipe `Subindo` ficou exagerada e
ainda com defeito. **Resolvida em G-027:** os clipes foram refeitos (`Parado`, `Andar`, `Subindo`,
`Caindo`, `Planar`), com os braços de `Subindo` abertos de 72° a 86° do eixo para baixo, nunca
acima da cabeça; conferido por medida (nenhum braço encosta na cabeça, juntas presas ao corpo) e
por renders de frente e de lado.

### Técnicas de CG usadas

Lista viva para a apresentação; cada etapa acrescenta o que implementou. Desde G-030 as oito
técnicas de Luz e Sombra (shadow map, geometria só-sombra, `light()` próprio, raios de luz,
raio–caixa, bloom na explosão, shader do aviso, billboard do sol) aparecem só na batalha do chefe;
continuam na lista (proposta G-041).

| Técnica | Onde | Desde |
|---|---|---|
| toon shading em faixas, borda de luz (rim) | `assets/shaders/toon.gdshader` | protótipo |
| contorno por casca invertida (inverted hull) | `assets/shaders/contorno.gdshader` | protótipo |
| vinheta em espaço de tela | `assets/shaders/vinheta.gdshader` | protótipo |
| bloom (glow do `Environment`) | `scenes/jogo/` | protótipo |
| névoa de distância e ajuste de cor por fase | `scripts/efeitos/ambiente_da_subida.gd` | protótipo |
| animação por quadros-chave exportada do Blender (glTF) | `assets/models/icaro.glb` | protótipo; pivôs refeitos na etapa 0; 5 clipes em G-027 |
| mistura entre clipes de animação (cross-fade) | `scripts/icaro/modelo_do_icaro.gd` | etapa 0 |
| sombra em tempo real: shadow map de luz direcional em projeção ortogonal | nó `Sol` de `scenes/chefe/luz_e_sombra.tscn` (só no chefe, G-030) | etapa 1 |
| geometria só-sombra (shadow proxy): caixas invisíveis que só projetam sombra, as mesmas do teste de sombra | `scripts/chefe/faz_sombra.gd` (só no chefe, G-030) | etapa 1 |
| função de luz própria (`light()`) que ignora a normal e usa só a atenuação com sombra | `assets/shaders/luz_e_sombra.gdshader` | etapa 1 |
| raios de luz (god rays) procedurais, faixas animadas na direção do Sol | `assets/shaders/luz_e_sombra.gdshader` | etapa 1 |
| teste de visibilidade por raio contra caixas alinhadas (ray–AABB, método dos slabs) | `scripts/logica/sombra.gd` | etapa 1 |
| bloom em HDR na explosão do Sol (cores acima de 1 no glow do `Environment`) | `scripts/chefe/luz_e_sombra.gd`, `scripts/efeitos/ambiente_da_subida.gd` (só no chefe, G-030) | etapa 1 |
| efeito de tela em shader (aviso dourado e clarão) | `assets/shaders/aviso_do_sol.gdshader` | etapa 1 |
| paisagem procedural em camadas com parallax, ruído de valor e fBm, perspectiva atmosférica, céu que muda com a altura | `assets/shaders/ceu_por_altura.gdshader` (desde G-031, um shader só) | etapa 1 |
| billboard no shader de vértice (o sol sobre Ícaro) | `assets/shaders/icone_do_sol.gdshader` | etapa 1 |
| malha gerada por código: triangulação de polígono (a pena) | `scripts/efeitos/forma_de_pena.gd` | etapa 1 |
| interface desenhada por código (meandro grego, figuras negras) | `scripts/interface/painel_de_ceramica.gd`, `scripts/interface/tecla_de_ceramica.gd` | etapa 1 |
| silhuetas procedurais repetidas com `fract` e sorteio por bloco (casas, templos, arcos de aqueduto) | `assets/shaders/ceu_por_altura.gdshader` (desde G-031, um shader só) | etapa 2 (G-028) |
| ruído "ridged" (1 − \|ruído\|) para bordas de rocha afiadas, em camadas de parallax | `assets/shaders/ceu_por_altura.gdshader` (desde G-031, um shader só) | etapa 2 (G-028) |
| nuvens volumétricas falsas: fBm 2D com distorção de domínio e borda iluminada pela diferença na direção da luz | `assets/shaders/ceu_por_altura.gdshader` (desde G-031, um shader só) | etapa 2 (G-028) |
| distorção de calor (deslocamento de UV por ondas) e raios radiais por faixas angulares | `assets/shaders/ceu_por_altura.gdshader` (desde G-031, um shader só) | etapa 2 (G-028) |
| céu que vai do amanhecer (Creta) ao meio-dia ofuscante (Céu), desde G-031 um shader só, com a altura como parâmetro e cinco paradas de cor | `scripts/fundo/fundo.gd` | etapa 2 (G-028) |
| contorno por casca invertida com cor e espessura por objeto (borda dourada da elite) | `scripts/efeitos/estilo_toon.gd` | etapa 2 (G-028) |
| partículas orientadas (riscos de vento) como aviso visual de rajada e corrente | `scenes/obstaculos/` | etapa 2 (G-028) |
| transformação por base montada à mão (colunas = direção × comprimento e perpendicular × largura), no lugar de rotação seguida de escala | `scripts/logica/linha_de_aviso.gd` | reta final (G-032) |
| desenho por distância (SDF) em shader: traços que correm, faixa com setas, anel do alvo, medalhão dos itens | `assets/shaders/aviso_de_ataque.gdshader`, `assets/shaders/medalhao.gdshader` | reta final (G-031, G-032) |
| céu em degradê contínuo por altura com paradas de cor; camadas presas ao mundo com parallax; ruído 2D e fBm para nuvens | `assets/shaders/ceu_por_altura.gdshader` | reta final (G-031) |
| tonemap Filmic com ponto de branco, bloom com limiar, luz ambiente colorida, névoa por altura | `scripts/efeitos/ambiente_da_subida.gd` | reta final (G-031) |
| sombra do toon colorida (multiplica por um tom em vez de escurecer para o cinza) | `assets/shaders/toon.gdshader` | reta final (G-031) |
| sombra em tempo real da luz do mundo (um shadow map ortogonal) | `scripts/efeitos/ambiente_da_subida.gd` | reta final (G-031) |
| material por nome: a cor do modelo vem de uma paleta única, não do arquivo | `scripts/efeitos/estilo_toon.gd`, `scripts/paleta.gd` | reta final (G-031) |
| perspectiva atmosférica em 3D (cor do cenário de fundo misturada com a névoa pela distância) | `scripts/jogo/cenario_de_fundo.gd` | reta final (G-031) |
| acessório preso a um osso do esqueleto (`BoneAttachment3D`): o elmo do guarda | `scripts/inimigos/guarda.gd` | reta final (G-031) |

## Áudio

Música e efeitos sonoros para tudo: cada ação, inimigo, menu, fase e chefe. Vale material pronto de
licença livre (CC0 de preferência; CC-BY com crédito) ou gerado do zero. Fonte e licença de tudo em
[`CREDITOS.md`](CREDITOS.md).

**Galeria de sons — DECIDIDO (Gabriel), G-027.** Os sons são escolhidos por Gabriel numa galeria
dentro do jogo: para cada ação, 2 ou 3 candidatos; a escolha fica salva num arquivo do projeto e o
jogo toca o escolhido (até haver escolha, o primeiro). Direção sonora: natural e grega antiga
(corda de arco, bater de penas, pano, passos descalços em pedra, bronze, cerâmica, vento, lira para
avisos e menu); nada de som de videogame genérico. Os 30 sons da etapa 1 foram reprovados.

## Pausa — DECIDIDO (Gabriel), G-027

ESC pausa o jogo (antes fechava). O menu de pausa tem: continuar, volume da música, volume dos
efeitos, refazer o tutorial e voltar ao menu inicial. Os volumes ficam guardados entre partidas.

## Modelos

O Ícaro é de Guilherme Falcucci. Os novos podem ser modelos prontos da internet com licença livre,
low poly para combinar, convertidos para `.glb` com 1 unidade = 1 metro; ou gerados por script como
provisórios. Créditos em `docs/CREDITOS.md`.

## Modo demo

Escondido, só para teste e apresentação: escolher fase, ir direto ao chefe, ligar as relíquias.

## Publicação

Sem push até o rework estar pronto e aprovado por Gabriel.

## Ordem das etapas

| Etapa | Conteúdo |
|---|---|
| 0 | fundação: este documento, conserto do Ícaro, música audível e ritmo |
| 1 | fatia vertical em Creta: penas, Luz e Sombra, dash, asas, planar, fio de Ariadne, 2 engenhocas, altar com 5 bênçãos, guardas, tutorial, visual, sons, menu de teste |
| 1b | ajustes de Gabriel em Creta (G-027): pulo manual, clipes do Ícaro, ritmo de 8 minutos, tutorial desde o começo, pausa, guardas que acertam e guarda com escudo, galeria de sons, menu de teste ampliado |
| 2 | subida completa, relíquias e eventos (G-028): 10 minutos, inimigos e plataformas de cada fase, elite, relíquias, eventos, loja de Hermes, engenhocas e bênçãos novas, batida de asas instantânea |
| 3 | chefe Sol e os dois finais |
| 4 | Oficina e Conquistas |
| 5 | abertura, áudio completo e acabamento |

**Desde G-033 (2026-11-13)** as etapas 3, 4 e 5 viraram uma reta final só, nesta ordem: registro
das decisões; conserto da linha vermelha; saída de Luz e Sombra da subida; visual Grécia
estilizada; chefe Sol, finais, Oficina, Conquistas, abertura, tela de fim de partida, tutorial,
clipes e áudio; verificação e revisão.

## Ritmo medido

Medido na etapa 0 (2026-10-31). Todos os números do "depois" são *inicial, ajustar jogando*; ficam
em `scripts/ajustes.gd`. "Conta" é a física contínua; "medido" vem de uma sonda no jogo real (60
quadros por segundo); "robô" é um jogador automático que mira a próxima plataforma acima, tira os
inimigos e cronometra as plataformas móveis.

| Item | Antes (protótipo) | Depois (etapa 0) |
|---|---|---|
| salto | 11 m/s, gravidade 20 m/s² | 9 m/s, gravidade 12 m/s² |
| altura por pulo | 3,03 m (conta), 2,93 m (medido) | 3,38 m (conta), 3,30 m (medido) |
| tempo no ar (até a mesma altura) | 1,10 s | 1,50 s |
| velocidade lateral | 7 m/s na hora, sem aceleração | até 5 m/s; acelera 25 m/s² (0,2 s), freia 30 m/s² |
| alcance horizontal máximo (mesma altura, saindo parado) | 7,7 m no ar; até 9,2 m de centro a centro | 7,0 m no ar; até 8,5 m de centro a centro |
| distância entre plataformas seguidas | sorteio: 2,0 a 2,7 m na vertical (média medida 2,09 m), até 5 m para o lado (média 2,3 m); vão livre de 1,7 m na vertical para um Ícaro de 1,6 m | desenhada: 2,50 m na vertical em média (0,3 a 8,0 m), 3,47 m para o lado (até 7,0 m); plataformas a menos de 2,2 m na altura ficam a pelo menos 1,5 m de vão para o lado |
| altura total até o céu | 400 m (cerca de 170 plataformas) | 1350 m: 5 fases × 9 pedaços × 30 m (cerca de 540 plataformas) |
| tempo estimado da subida | conta: 0,81 s por pulo × 170 = 2,3 min sem errar; robô: 2,8 m/s (2,4 min), mas morreu antes de 225 m em 6 de 6 corridas | conta: 11,4 min (2,3 min por fase); robô: 2,0 m/s, 11,3 min para 1350 m |
| câmera | suavidade 4, antecipação 6 | suavidade 2,5, antecipação 3 |
| inimigos (por 100 m, Creta → Céu) | 1,9 · 3,2 · 4,5 · 5,7 · 7,0 | 0,2 · 1,2 · 2,6 · 4,0 · 7,2 |

**Por que o robô morria antes:** o pula-pula lançava Ícaro a 8,7 m; a câmera subia junto e nunca
desce; a próxima plataforma, 2 m acima da base, ficava abaixo da borda da tela. A regra de alcance
nova conta isso: a plataforma de destino tem de ficar à vista com Ícaro no topo do salto, acima da
borda de baixo da tela com 0,5 m de folga (até 3,8 m abaixo do topo, com a câmera atual).

**A conta dos 12 minutos.** Num pedaço, o tempo de jogo perfeito é a soma do tempo de voo de cada
salto (do quique até pousar na próxima, já descendo: `(v + √(v² − 2·g·Δy)) / g`) mais 0,75 s por
plataforma móvel (meio quique esperando ela chegar). Nos 25 pedaços desenhados, a média é 15,2 s
por pedaço (Creta 14,8 · Cidade 15,9 · Subida 14,3 · Nuvens 15,5 · Céu 15,5). Com 9 pedaços por
fase: 9 × 15,2 s = 137 s ≈ 2,3 min por fase, e 5 × 137 s = 684 s ≈ **11,4 min** até o céu. O robô,
que hesita nas móveis, subiu a 2,0 m/s: 1350 m / 2,0 m/s = 675 s ≈ 11,3 min. Com 10 pedaços por fase
seriam 12,7 min. O pedido falava em "cerca de 12 minutos, uns 2 minutos por fase", mas 5 × 2 = 10;
ficou o total de cerca de 12 min, com cerca de 2,3 min por fase. O chefe vem depois.

### Ritmo com o pulo manual (G-027)

Conta de 2026-10-31 (estimativa, ainda sem jogador cronometrado). Meta: cerca de 8 minutos bem
jogados até o céu, uns 95 s por fase.

**A altura de verdade é 1350 m (antes desta etapa).** Gabriel via "uns 5000 m": a tela não mostra
metros, mostra o score, 10 pontos por metro e sem unidade (`hud.gd`, `PONTOS_POR_METRO`); a faixa
"Subida para o céu", o 3º cenário, entra a 541 m, com "Score: 5409". Conferido com uma sonda no
jogo: a cutscene entra ao passar de 1350 m. O menu de teste (F1) passa a mostrar a altura em metros.

**Regra de alcance nova.** O alcance é o pulo máximo, sem asas e sem dash: Espaço segurado, e da
fixa e da móvel Ícaro corre e decola a 0,3 m da borda (antes contava saindo parado do centro, como
no salto automático). Da instável, que quebra logo, e do pula-pula, que lança sozinho, a conta
continua saindo parado do centro. Os 25 pedaços cumprem a regra sem mudança: ela só ficou mais
permissiva para o lado (`teste_pedacos.gd`; casos à mão em `teste_alcance.gd`).

**A conta.** O tempo de um pedaço é a soma, em cada pulo, do voo até pousar na próxima
(`(v + √(v² − 2·g·Δy)) / g`), mais o tempo no chão antes de pular de novo (o pula-pula lança na
hora), mais 0,75 s por plataforma móvel. Com o salto automático o tempo no chão era 0. Com o pulo
manual, contei 0,25 s por pulo para quem joga bem (pousar e pular de novo; a tolerância do pouso
deixa apertar antes). Média dos 25 pedaços: 18,1 s (Creta 17,9 · Cidade 19,0 · Subida 17,0 ·
Nuvens 18,4 · Céu 18,3). Para 95 s por fase: 95 / 18,1 = 5,2 → 5 pedaços, 5 × 18,1 = 90 s por
fase e 5 × 90 = 452 s ≈ **7,5 min** até o céu. Com 0 s no chão seriam 6,3 min; com 0,5 s, 8,75 min.

| Item | Antes (etapa 1, salto automático) | Depois (G-027, pulo manual) |
|---|---|---|
| pedaços por fase | 9 | 5 |
| altura por fase | 270 m | 150 m |
| altura total até o céu | 1350 m | 750 m |
| tempo no chão por pulo (conta) | 0 s (quicava na hora) | 0,25 s |
| tempo por pedaço (média) | 15,2 s | 18,1 s |
| tempo por fase | 137 s ≈ 2,3 min | 90 s |
| tempo até o céu | 11,4 min | 7,5 min (6,3 a 8,75 min) |
| alcance para o lado, 2,5 m acima (da fixa) | 5,6 m de centro a centro | 7,3 m de centro a centro |
| altura máxima do pulo | 3,38 m (salto automático) | 3,38 m (Espaço segurado); soltar cedo corta |
| altar | entrada do 5º pedaço de Creta (120 m) | entrada do 3º pedaço de Creta (60 m) |

Números *inicial, ajustar jogando*: o tempo no chão é estimativa, não medida de jogador; o próximo
passo é Gabriel jogar e cronometrar.

**O que garante o ritmo:** `teste_pedacos.gd` (alcance de toda plataforma a partir da anterior,
sem plataformas coladas, dentro das bordas, nada de móvel logo depois de instável) e
`teste_fases.gd` (sorteio por semente, cada fase só com os seus pedaços, menos inimigos nas fases
baixas). A regra de alcance está em `scripts/logica/alcance.gd`, com casos calculados à mão em
`teste_alcance.gd`. Desde a etapa 1, a regra dos pedaços (`Alcance.do_jogo`) não conta o dash nem o
bater de asas; `com_ajudas()` mostra que eles só somam alcance (para baixo, a câmera conta o topo
sem asas: quem bate as asas sobe mais e pode perder de vista a plataforma de baixo).

### Ritmo da subida completa (G-028)

Conta de 2026-11-02 sobre os pedaços de verdade (`scripts/logica/pedacos.gd`), com a mesma fórmula
do G-027: por pulo, o voo até pousar na próxima (`(v + √(v² − 2·g·Δy)) / g`), mais 0,25 s no chão
(o pula-pula lança na hora), mais 0,75 s por plataforma móvel. Acrescento os inimigos: 1,5 s por
inimigo (atirar até derrubar, ou esperar o aviso passar), com a média da tabela por pedaço. Meta:
uns 10 minutos até o céu, uns 2 por fase.

| Fase | Pedaços desenhados | Só pulos (média por pedaço) | Inimigos por pedaço (média) | Total por pedaço |
|---|---|---|---|---|
| Creta | 5 | 17,9 s | 1,5 × 1,5 s = 2,2 s | 20,2 s |
| Cidade | 6 | 16,9 s | 2 × 1,5 s = 3,0 s | 19,9 s |
| Subida | 6 | 15,2 s | 2,5 × 1,5 s = 3,8 s | 19,0 s |
| Nuvens | 6 | 15,2 s | 3 × 1,5 s = 4,5 s | 19,7 s |
| Céu | 6 | 15,8 s | 3,5 × 1,5 s = 5,2 s | 21,1 s |

| Pedaços por fase | Tempo até o céu | Por fase (Creta … Céu) |
|---|---|---|
| 5 | 500 s ≈ 8,3 min | 101 · 100 · 95 · 99 · 105 s |
| **6 (escolhido)** | **599 s ≈ 10,0 min** | **121 · 120 · 114 · 118 · 127 s** |
| 7 | 699 s ≈ 11,7 min | 141 · 140 · 133 · 138 · 148 s |

Com 6 pedaços de 30 m por fase, a subida tem 900 m (antes, 750 m). O olhar do Sol (a cada 15, 12,
10, 8 e 6 s, tabela de G-028) ainda custa uns 56 s se quem joga perde 1 s por olhar indo para a
sombra: 10,0 min sem o Sol, uns 10,9 min com ele. Os pedaços das fases altas são mais rápidos de
pular (plataformas menores e mais altas) e mais lentos de atravessar (mais inimigos), e o total
por fase ficou parecido em todas. Subindo, cresce a fração de plataformas que não são fixas
(Cidade 24%, Subida 41%, Nuvens 63%, Céu 67%) e o vão vertical médio (2,49 · 2,66 · 2,73 ·
2,76 m), conferidos por `teste_pedacos.gd`.

Números *inicial, ajustar jogando*: o tempo no chão e o custo por inimigo são estimativa, não
medida de jogador. O altar de Creta fica na entrada do 4º pedaço (90 m).

### Sonda do guarda (G-029)

Medida de 2026-11-02 com `scripts/testes/sonda_do_guarda.gd` (sementes 1 a 3, plataformas a até 12 m
dos guardas de Creta e da Cidade, sem olhar do Sol; 733 lugares antes, 764 depois, porque as dracmas
soltas mudam o sorteio). Antes é o commit `eb2943b`, com a mesma sonda. Só mostra a direção; a
dificuldade se confirma jogando.

| Medida | Antes | Depois |
|---|---|---|
| lugares em que o guarda vê Ícaro | 119 (16%) | 213 (28%) |
| lugares em que a sombra esconde | 545 (74%) | 390 (51%) |
| lugares com a linha de visão cortada | 69 (9%) | 161 (21%) |
| parado na luz: começa a mirar | 0,02 s | 0,14 s |
| parado na luz: leva a flechada | 1,99 s | 0,95 s |
| parado na luz: taxa de acerto | 100 de 106 (94%) | 155 de 155 (100%) |
| só anda, virando a cada 1,2 s: primeiro acerto | 2,36 s | 2,09 s |
| só anda: flechas que acertam | 18 de 22 (82%) | 59 de 74 (80%) |
| anda e pula sem parar: primeiro acerto | 3,42 s | 3,30 s |
| anda e pula sem parar: flechas que acertam | 11 de 15 (73%) | 26 de 63 (41%) |
| anda e pula ao ver a linha, 0,3 s antes do disparo: primeiro acerto | 3,55 s | 2,57 s |
| anda e pula ao ver a linha: flechas que acertam | 14 de 16 (88%) | 49 de 68 (72%) |

Se mexendo, o guarda começa a mirar depois de 0,5 a 1,8 s, em média: o robô sai e volta da linha de
visão. Os guardas atiram de 3 a 4 vezes mais flechas que antes, e por isso a mesma taxa dói mais.

O que mexe na taxa, com Ícaro se mexendo (`andando` e `pulando`, mesmas sementes, sem contar parado,
que continuou em 100%):

| Flecha | Antecipação | Trava | Só anda | Anda e pula |
|---|---|---|---|---|
| 20 m/s | 0,6 | sem | 81 de 85 (95%) | 38 de 47 (81%) |
| 18 m/s | 0,4 | sem | 92 de 107 (86%) | 45 de 63 (71%) |
| 20 m/s | 0,6 | 0,2 s | 59 de 74 (80%) | 26 de 63 (41%) |

Leitura: a trava é o que abre a saída; andar no mesmo nível ainda leva 4 de cada 5 flechas, e pular
escapa de mais da metade. Se ficar difícil demais, mexa primeiro em `TRAVA_DA_MIRA`, depois em
`ANTECIPACAO_DA_MIRA` e `VELOCIDADE_DA_FLECHA_INIMIGA`. A sonda de dificuldade também mostra a
direção, medida antes da trava: o robô `so_sombra`, sementes 1 e 2, foi de 499 e 405 m (G-028) para
361 e 213 m.

### Dificuldade (G-028)

Meta: quem joga bem chega ao céu lá pela 3ª a 5ª partida; a primeira normalmente não chega. Os
botões ficam listados no topo de `scripts/ajustes.gd`. Medida de 2026-11-02 com a sonda
`scripts/testes/sonda_de_dificuldade.gd` (5 partidas por robô, sementes 1 a 5; a subida tem 900 m):

| Robô | Joga como | Altura alcançada | Chegou ao céu | Golpes por partida |
|---|---|---|---|---|
| `ingenuo` | pula bem, não atira, não usa a sombra, não foge | 361 · 257 · 453 · 379 · 366 m (média 363 m) | 0 de 5 | 7 a 9 (4 a 7 do Sol) |
| `so_sombra` | igual, mas vai para a sombra no aviso do Sol | 499 · 405 · 486 · 469 · 510 m (média 474 m) | 0 de 5 | 6 a 8 (1 a 2 do Sol) |
| `sombra` | usa a sombra e atira (mira perfeita, sem tempo de reação) | 898 m | 5 de 5, em 586 a 608 s | 0 a 2 |

Leitura: quem ignora o Sol e os inimigos morre na Cidade ou na Subida. A sombra quase zera os
golpes do Sol, mas os inimigos da Subida (harpias) ainda matam quem não atira. O robô que atira
chega sempre, em uns 10 min (bate com a conta do ritmo), mas ele é bem melhor que gente: derruba
cada voador antes do fim do aviso. A dificuldade-alvo só se confirma jogando.

O que mexer primeiro, nesta ordem, se ficar fácil (ao contrário, se ficar difícil):

1. `INIMIGOS_POR_PEDACO`: subir o mínimo da Subida e das Nuvens (`[2, 3]` → `[3, 3]`) ou o máximo do
   Céu; é o que mais pesa, porque os inimigos dão quase todos os golpes de quem usa a sombra;
2. `TEMPO_DO_AVISO_DOS_VOADORES` (0,9 s) e `TEMPO_DO_AVISO_DO_GRIFO` (1,1 s): menos aviso, menos
   tempo para atirar antes do golpe;
3. `PENAS_NO_COMECO` (5) e `CHANCE_DE_PENA_SOLTA` (0,5): quantos golpes cabem numa partida;
4. ~~`INTERVALO_DO_OLHAR_POR_FASE`~~: saiu com G-030 (não há olhar na subida);
5. `CHANCE_DE_ELITE_POR_FASE` e `VIDA_DA_ELITE`;
6. `LARGURA_DAS_PLATAFORMAS_POR_FASE`: mexe no pulo; diminuir exige rodar `teste_pedacos.gd`
   (a regra de alcance foi conferida com estas larguras).
