# Rework do Icarus

Design aprovado por Gabriel em 2026-10-31, quando ele assumiu sozinho o desenvolvimento (G-025 em
[`DECISIONS.md`](DECISIONS.md)). O professor avaliou o protótipo e pediu mais mecânicas, um visual
muito melhor e um tutorial dentro do jogo; este documento é a resposta.

**Este é o documento de design que vale.** Onde ele difere de `GROUP_SCOPE.md`,
`GROUP_SCOPE_COMPLEMENT.md` ou das decisões do grupo (G-001 a G-024), vale ele; a lista do que foi
substituído está em [`DECISIONS.md`](DECISIONS.md#g-025--gabriel-assume-o-desenvolvimento). As
decisões criativas agora são de Gabriel: uma sessão de agente não para por "decisão do grupo"; para
só nos itens marcados **PENDENTE (Gabriel)** abaixo.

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
Um dos 3 objetos de Dédalo escondidos em caminhos laterais ou atrás de desafios. Com as 3, Ícaro
aguenta a supernova do Sol e entra o final secreto.
_Evitar_: item, artefato, colecionável.

**Carga de asa**
O recurso que o dash, o bater de asas e o planar gastam. Quanto existe, quanto cada ação gasta e
como recarrega dependem da mecânica central, ainda **PENDENTE (Gabriel)**.
_Evitar_: estamina, energia, mana.

**Dracma**
A moeda da partida, gasta na loja de Hermes; some quando a partida acaba.
_Evitar_: moeda, ouro.

**Pena dourada**
A moeda permanente, ganha nas partidas e nas conquistas e gasta na Oficina de Dédalo.
_Evitar_: pena (sozinha, que pode ser a pena das asas da mecânica central), ponto.

### Em aberto no glossário

- **Relíquia entre partidas:** a relíquia achada fica guardada para as próximas partidas, ou só
  vale na partida em que foi achada? O design diz "com as 3 relíquias" na supernova, sem dizer em
  qual partida foram achadas. **PENDENTE (Gabriel)**, decide antes da etapa 2.
- **Carga de asa × pena:** se a mecânica central for "penas nas asas como vida", a carga de asa e
  as penas podem ser a mesma coisa (gastar asa custa vida) ou coisas separadas. Fica junto da
  mecânica central.

## Conceito

Indie roguelite de subida. Cada partida sobe pelas 5 fases até o chefe Sol. Uma partida bem jogada
até o Sol dura cerca de 12 minutos (*inicial, ajustar jogando*): uns 2 minutos por fase, mais o
chefe.

As fases são montadas com pedaços desenhados à mão e sorteados, no estilo de Dead Cells.

## Ritmo

Mais fácil e mais lento que o protótipo: plataformas espaçadas e bem posicionadas, mais controle no
ar, câmera suave e menos inimigos nas fases baixas. As medições antes e depois da etapa 0 estão em
[Ritmo medido](#ritmo-medido).

## Mecânica central — PENDENTE (Gabriel)

Gabriel recusou a barra de calor. Em análise:

1. penas nas asas como vida;
2. corações clássicos;
3. penas mais uma sequência sem dano.

Não implementar antes da decisão. Até lá vale o contato do protótipo (G-018: perde pontos, é
empurrado e fica invulnerável por um instante).

## Movimento

- salto automático, mantido;
- dash no ar, bater as asas (pulo extra) e planar;
- o custo e a recarga de cada um dependem da mecânica central (gastam carga de asa).

## Plataformas

- já existem: fixa, móvel, instável e pula-pula;
- novas: nuvem que some, coluna grega que desmorona, corrente de vento e espinhos de bronze.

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

Os 3 poderes temporários atuais (velocidade, pulo alto, escudo) continuam como itens no caminho.

## Eventos sorteados

Altar, loja de Hermes, baú de Dédalo, ventania, tempestade de Zeus.

## História e inimigos

Dédalo e Ícaro fogem da torre do rei Minos. Abertura curta no estilo de cerâmica grega de figuras
negras.

| Fase | Inimigos |
|---|---|
| Terra/Creta | guardas de Minos |
| Cidade | guardas de Minos |
| Subida | harpias |
| Nuvens | grifos e rajadas |
| Céu | espíritos de fogo e fênix |

Quantidade e movimento de cada inimigo: decididos por Gabriel na etapa de cada fase.

## Relíquias de Dédalo

3, escondidas em caminhos laterais ou atrás de desafios. Decidem o final (abaixo).

## Chefe Sol

Inspirado na luta com a Radiância de Hollow Knight.

- ataques sempre anunciados antes de acertar: lanças de luz em leque e em chuva, feixes radiais,
  orbes de fogo que perseguem, plataformas que somem;
- uma fase de subida em que o fogo sobe por baixo e Ícaro sobe pelas plataformas, e a fase final
  lá no alto;
- leva dano das flechas;
- feito quase todo de shader: coroa, distorção, raios de luz;
- quando está quase morto, solta uma supernova:
  - **sem as 3 relíquias:** Ícaro cai a um golpe da vitória e entra o **final verdadeiro**: a
    cutscene da queda que já existe, mais os créditos;
  - **com as 3 relíquias:** Ícaro aguenta, vence e ganha as asas de ouro, e entra o **final
    secreto**: uma cutscene nova em que ele voa livre ao fundo enquanto os créditos sobem. Não há
    modo jogável depois.

## Fora da partida

- **Conquistas:** aba no menu; cada conquista dá penas douradas;
- **Oficina de Dédalo:** melhorias permanentes compradas com penas douradas (pulo, velocidade,
  flechas, vida, bênção inicial, sorte);
- **ao morrer:** tela de fim de partida com o que ganhou, e a escolha entre jogar de novo ou ir para
  a Oficina.

## Tutorial dentro do jogo

Creta funciona como tutorial na primeira partida. Cada mecânica mostra o ícone da tecla e uma
demonstração curta na primeira vez que é necessária, e some ao ser usada. Os avisos são no estilo
de vaso grego.

## Visual

O visual é matéria de Computação Gráfica; a lista das técnicas usadas entra na apresentação.

- low poly cartoon, mantido;
- céu que muda com a altura;
- fundos em camadas com parallax;
- shaders de distorção, coroa do Sol, raios de luz e névoa;
- pós-processamento: bloom, vinheta, aberração cromática no dano;
- clipes novos do Ícaro: dash, planar, bater asas, dano, derrota.

### Técnicas de CG usadas

Lista viva para a apresentação; cada etapa acrescenta o que implementou.

| Técnica | Onde | Desde |
|---|---|---|
| toon shading em faixas, borda de luz (rim) | `assets/shaders/toon.gdshader` | protótipo |
| contorno por casca invertida (inverted hull) | `assets/shaders/contorno.gdshader` | protótipo |
| vinheta em espaço de tela | `assets/shaders/vinheta.gdshader` | protótipo |
| bloom (glow do `Environment`) | `scenes/jogo/` | protótipo |
| névoa de distância e ajuste de cor por fase | `scripts/efeitos/ambiente_da_subida.gd` | protótipo |
| animação por quadros-chave exportada do Blender (glTF) | `assets/models/icaro.glb` | protótipo; pivôs refeitos na etapa 0 |
| mistura entre clipes de animação (cross-fade) | `scripts/icaro/modelo_do_icaro.gd` | etapa 0 |

## Áudio

Música e efeitos sonoros para tudo: cada ação, inimigo, menu, fase e chefe. Vale material pronto de
licença livre (CC0 de preferência; CC-BY com crédito) ou gerado do zero. Fonte e licença de tudo em
[`CREDITOS.md`](CREDITOS.md).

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
| 1 | fatia vertical em Creta: mecânica central, dash, asas, planar, tutorial, 4 a 6 bênçãos, guardas, visual, sons |
| 2 | subida completa, relíquias e eventos |
| 3 | chefe Sol e os dois finais |
| 4 | Oficina e Conquistas |
| 5 | abertura, áudio completo e acabamento |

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

**O que garante o ritmo:** `teste_pedacos.gd` (alcance de toda plataforma a partir da anterior,
sem plataformas coladas, dentro das bordas, nada de móvel logo depois de instável) e
`teste_fases.gd` (sorteio por semente, cada fase só com os seus pedaços, menos inimigos nas fases
baixas). A regra de alcance está em `scripts/logica/alcance.gd`, com casos calculados à mão em
`teste_alcance.gd`.
