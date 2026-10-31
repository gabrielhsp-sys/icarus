# Créditos

Fonte e licença de tudo o que entra no jogo (`CLAUDE.md`, regra 7; [`REWORK.md`](REWORK.md)). Asset
novo só entra com uma linha aqui.

| Asset | Arquivo | Autor | Licença / origem |
|---|---|---|---|
| modelo de Ícaro | `assets/models/icaro.glb` | Guilherme Falcucci | do grupo; animações e pontos de giro refeitos por Gabriel |
| formas provisórias (plataformas, inimigo, flecha) | `assets/models/_provisorio/` | geradas por script no Blender | do projeto |
| música tema | `assets/audio/musica_tema.ogg` | Gabriel (FL Studio) | autoral |
| fonte Lilita One | `assets/fonts/LilitaOne-Regular.ttf` | Juan Montoreano | SIL Open Font License 1.1 (`assets/fonts/OFL.txt`) |
| guarda de Minos | `assets/models/creta/guarda.glb` (+ `guarda_colormap.png`, extraída pelo Godot) | Kenney, [Mini Dungeon](https://kenney.nl/assets/mini-dungeon), `character-human.glb` | CC0 1.0, conferida no `License.txt` do pacote; escala no nó raiz para 1,75 m de altura, origem no centro da base, nó raiz `guarda`, as 32 animações mantidas |
| baú | `assets/models/creta/bau.glb` (+ `bau_colormap.png`) | Kenney, [Mini Dungeon](https://kenney.nl/assets/mini-dungeon), `chest.glb` | CC0 1.0; 0,8 m de altura, origem na base, nó raiz `bau`, animações `open`, `close`, `open-close` |
| coluna grega (dórica) | `assets/models/creta/coluna.glb` | gerada por script no Blender (provisória) | do projeto. A coluna pronta do Mini Dungeon (0,5 × 1,1 m) teria 1,8 m de largura com 4 m de altura |
| altar grego | `assets/models/creta/altar.glb` | gerado por script no Blender (provisório) | do projeto. O `altar-stone` do Graveyard Kit parecia um túmulo |
| efeitos sonoros (30 arquivos, tabela abaixo) | `assets/audio/*.ogg` (menos `musica_tema.ogg`) | Kenney (www.kenney.nl) | CC0 1.0 (domínio público), conferida no `License.txt` de cada pacote; crédito opcional, dado aqui |

## Efeitos sonoros

Todos de pacotes da Kenney, licença [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/),
baixados em 2026-10-31 das páginas abaixo. Tratamento comum: mono, 44,1 kHz, Ogg Vorbis; volume
normalizado pelo RMS da parte ativa (portão em −50 dBFS) para um alvo por tipo, com o pico limitado
a −1,5 dBFS, para conviverem com a música tema (−16 LUFS): sons repetidos (pulo, flecha, asas,
planar) entre −30 e −23 dBFS, comuns entre −24 e −19, eventos (golpe, aviso e explosão do Sol)
entre −19 e −17. O nome do arquivo é o nome em `Sons.NOMES`.

| Som | Quando toca | Origem | Tratamento além do comum |
|---|---|---|---|
| `pulo` | cada salto automático | [Impact Sounds](https://kenney.nl/assets/impact-sounds), `impactSoft_medium_000.ogg` | — |
| `pula_pula` | quique forte na plataforma pula-pula | [Interface Sounds](https://kenney.nl/assets/interface-sounds), `pluck_002.ogg` | — |
| `dash` | dash (Shift) | [Sci-fi Sounds](https://kenney.nl/assets/sci-fi-sounds), `thrusterFire_001.ogg` | recorte de 0,4 s, passa-altas 600 Hz, fades |
| `bater_asas` | bater as asas (Espaço) | [RPG Audio](https://kenney.nl/assets/rpg-audio), `cloth2.ogg` | — |
| `asas` | Ícaro começa a andar para o lado | [RPG Audio](https://kenney.nl/assets/rpg-audio), `cloth1.ogg` | — |
| `planar` | planar (repete enquanto plana) | [Sci-fi Sounds](https://kenney.nl/assets/sci-fi-sounds), `thrusterFire_004.ogg` | trecho de 3 s, passa-baixas 900 Hz, fades (repete) |
| `dano` | golpe: pena perdida | [Impact Sounds](https://kenney.nl/assets/impact-sounds), `impactPunch_medium_000.ogg` | — |
| `pena_reposta` | pena solta repõe uma pena | [Interface Sounds](https://kenney.nl/assets/interface-sounds), `confirmation_001.ogg` | — |
| `aviso_do_sol` | aviso do olhar do Sol (crescente) | [Sci-fi Sounds](https://kenney.nl/assets/sci-fi-sounds), `forceField_000.ogg` | invertido e esticado para 1,5 s (crescente) |
| `explosao_do_sol` | explosão do olhar do Sol | [Sci-fi Sounds](https://kenney.nl/assets/sci-fi-sounds), `lowFrequency_explosion_000.ogg` | — |
| `luz_bloqueada` | Atena bloqueia o olhar | [Impact Sounds](https://kenney.nl/assets/impact-sounds), `impactPlate_heavy_000.ogg` | — |
| `flecha` | Ícaro atira | [RPG Audio](https://kenney.nl/assets/rpg-audio), `knifeSlice.ogg` | — |
| `flecha_inimiga` | guarda atira | [RPG Audio](https://kenney.nl/assets/rpg-audio), `knifeSlice2.ogg` | — |
| `guarda_mira` | guarda começa a mirar | [RPG Audio](https://kenney.nl/assets/rpg-audio), `creak1.ogg` | — |
| `guarda` | guarda atingido | [Impact Sounds](https://kenney.nl/assets/impact-sounds), `impactPunch_heavy_000.ogg` | — |
| `acerto` | flecha acerta um inimigo | [Impact Sounds](https://kenney.nl/assets/impact-sounds), `impactPunch_medium_002.ogg` | — |
| `bau` | baú abre | [RPG Audio](https://kenney.nl/assets/rpg-audio), `doorOpen_2.ogg` | recorte de 0,9 s |
| `altar` | altar abre a escolha | [Interface Sounds](https://kenney.nl/assets/interface-sounds), `glass_001.ogg` | — |
| `bencao` | bênção escolhida | [Digital Audio](https://kenney.nl/assets/digital-audio), `powerUp7.ogg` | — |
| `gancho` | gancho lançado | [RPG Audio](https://kenney.nl/assets/rpg-audio), `drawKnife3.ogg` | — |
| `escudo_de_bronze` | escudo de bronze erguido | [Impact Sounds](https://kenney.nl/assets/impact-sounds), `impactPlate_medium_000.ogg` | — |
| `engenhoca_sem_alvo` | gancho sem plataforma ao alcance | [Interface Sounds](https://kenney.nl/assets/interface-sounds), `error_004.ogg` | — |
| `fio` | fio de Ariadne puxa Ícaro | [RPG Audio](https://kenney.nl/assets/rpg-audio), `beltHandle2.ogg` | — |
| `raio` | raio de Zeus | [Digital Audio](https://kenney.nl/assets/digital-audio), `zap1.ogg` | — |
| `tutorial` | lição do tutorial aparece | [Interface Sounds](https://kenney.nl/assets/interface-sounds), `question_001.ogg` | — |
| `clique` | botões do menu | [Interface Sounds](https://kenney.nl/assets/interface-sounds), `click_003.ogg` | — |
| `queda` | Ícaro sem penas cai | [Digital Audio](https://kenney.nl/assets/digital-audio), `phaserDown2.ogg` | — |
| `plataforma_quebrando` | plataforma instável quebra | [Impact Sounds](https://kenney.nl/assets/impact-sounds), `impactPlank_medium_000.ogg` | — |
| `recorde` | marca de altura superada | [Digital Audio](https://kenney.nl/assets/digital-audio), `powerUp9.ogg` | — |
| `poder` | item de poder | [Digital Audio](https://kenney.nl/assets/digital-audio), `powerUp1.ogg` | — |
