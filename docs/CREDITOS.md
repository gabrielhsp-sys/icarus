# Créditos

Fonte e licença de tudo o que entra no jogo (`CLAUDE.md`, regra 7; [`REWORK.md`](REWORK.md)). Asset
novo só entra com uma linha aqui.

**Desde a decisão 8 de Gabriel (2026-11-27), a tela de créditos do jogo mostra só o grupo e os
integrantes, pela divisão de áreas de 2026-09-25 (G-013).** O resto fica só neste arquivo, e a
última linha da tela aponta para cá:
- músicas, sons e modelos de terceiros (Kenney);
- fontes;
- as ilustrações geradas com Gemini.

O jogo é feito com Godot 4.7.2 e Blender.

| Asset | Arquivo | Autor | Licença / origem |
|---|---|---|---|
| modelo de Ícaro (desde 2026-11-28, G-083) | `assets/models/icaro_novo.glb`; fonte `assets/models/fontes/icaro_novo.blend` e o script que a prepara, `preparar_icaro_novo.py` | `Icaro.blend` enviado por Gabriel em 2026-11-27 (Blender 5.2); nos créditos do jogo, "Ícaro modelado por Guilherme Falcucci" (texto-base de Gabriel, decisão 8) | do grupo. Preparado por script no Blender, sem mexer na forma: peças renomeadas e presas no `Corpo`, escala negativa aplicada, normais recalculadas para fora, subdivisão no nível 1; os 5 clipes são os do `icaro.glb`, convertidos para o repouso novo (G-083) |
| modelo de Ícaro de antes (até 2026-11-28; fica como oráculo de `teste_icaro_novo`, fora do `.exe`) | `assets/models/icaro.glb` | Guilherme Falcucci | feito por ele quando o jogo era trabalho do grupo; a malha é a dele, sem alteração; pontos de giro refeitos na etapa 0 e os 5 clipes (`Parado`, `Andar`, `Subindo`, `Caindo`, `Planar`) em G-027, por script no Blender; em 2026-11-16 os braços dos 3 clipes de voo saíram da horizontal (G-054), malha conferida igual (15 malhas, mesmos vértices) |
| Ícaro animado (de 2026-11-26 a 2026-11-27, G-070; fora de uso desde G-077) | `assets/models/icaro_animado.glb` | `AnimaçãoFinal.zip` que Gabriel enviou em 2026-11-20 (`Icaro_Godot.glb`, 65.867.624 bytes); autoria do modelo e das animações: **needs-verification** (perguntar a Gabriel quem fez e de onde vieram os clipes) | usado como veio, sem edição no arquivo; a cópia parada e o objeto `Text` ficam fora pela importação. O esqueleto é o do Mixamo (ossos `mixamorig:*`, clipe `mixamo.com`): se os clipes vieram do Mixamo (Adobe), valem os termos de uso do Mixamo (uso em jogo permitido; sem licença CC): **needs-verification**. O `.blend` e o `.blend1` não entraram no repositório |
| ilustrações das cutscenes (desde 2026-11-27, G-081) | `assets/interface/cutscenes/abertura_01.jpg` a `abertura_08.jpg`, `coracao_01.jpg`, `ouro_01.jpg` a `ouro_03.jpg`, `mito_01.jpg` a `mito_04.jpg`, `creditos_01.jpg` (17 arquivos, 2752 × 1536, com a moldura que veio em cada uma) | geradas com Gemini (Google) a partir de prompts de Gabriel; enviadas por ele em 2026-11-27 | **exceção decidida por Gabriel (2026-11-27, decisão 5):** imagem gerada por IA é permitida **só** nas ilustrações das cutscenes, com crédito: "Ilustrações das cutscenes geradas com Gemini (Google) a partir de prompts de Gabriel". Desde a decisão 8 (2026-11-27) a linha não está mais na tela de créditos: fica aqui e no `LEIAME.txt` do zip. Para o resto do jogo continua valendo: só packs gratuitos, nada pago, nada gerado por IA. Os termos de uso do Gemini para imagens geradas: **needs-verification** |
| música tema | `assets/audio/musica_tema.ogg` | Gabriel (FL Studio) | autoral |
| trilhas da abertura e dos finais (decisões 5 a 7 de 2026-11-27; 3 candidatas por momento na galeria do F1, tabela abaixo) | `assets/audio/sons/trilha_abertura/*.ogg`, `assets/audio/sons/trilha_finais/*.ogg` | Kevin MacLeod, Matthew Pablo e nene | CC-BY 4.0, CC-BY 3.0 e CC0 1.0, conferidas na página de origem em 2026-11-28 |
| fonte Cinzel (títulos e botões) | `assets/fonts/Cinzel.ttf` (variável) | Natanael Gama (The Cinzel Project Authors) | SIL Open Font License 1.1 (`assets/fonts/Cinzel-OFL.txt`); baixada de `google/fonts`, pasta `ofl/cinzel`, commit `3dd7884`, em 2026-11-13, sem alteração |
| fonte Alegreya Sans (texto) | `assets/fonts/AlegreyaSans-Medium.ttf`, `AlegreyaSans-Bold.ttf` | Juan Pablo del Peral, Huerta Tipográfica (The Alegreya Sans Project Authors) | SIL Open Font License 1.1 (`assets/fonts/AlegreyaSans-OFL.txt`); `google/fonts`, pasta `ofl/alegreyasans`, mesmo commit, sem alteração |
| guarda de Minos | `assets/models/creta/guarda.glb` (+ `guarda_colormap.png`, extraída pelo Godot) | Kenney, [Mini Dungeon](https://kenney.nl/assets/mini-dungeon), `character-human.glb` | CC0 1.0, conferida no `License.txt` do pacote; escala no nó raiz para 1,75 m de altura, origem no centro da base, nó raiz `guarda`, as 32 animações mantidas. Desde G-031 usa por cima o elmo de `assets/models/grecia/elmo.glb` (do projeto) |
| baú | `assets/models/creta/bau.glb` (+ `bau_colormap.png`) | Kenney, [Mini Dungeon](https://kenney.nl/assets/mini-dungeon), `chest.glb` | CC0 1.0; 0,8 m de altura, origem na base, nó raiz `bau`, animações `open`, `close`, `open-close` |
| brilho do medalhão das conquistas | `assets/textures/sol/star_09.png` | Kenney, [Particle Pack](https://kenney.nl/assets/particle-pack) (versão "Black background") | CC0 1.0 (página e `License.txt`); sem alteração; a cor vem da paleta. As outras quatro texturas do pack (halo, chama, sigilo, redemoinho), usadas pelo Senhor do Sol antigo, saíram do repositório em 2026-11-16: o chefe novo é desenhado só com formas (`assets/shaders/senhor_do_sol.gdshader`, do projeto) |
| ícones das teclas A, D, Q, E e do mouse (tutorial, "Como jogar") | `assets/interface/teclas/tecla_a.png`, `tecla_d.png`, `tecla_q.png`, `tecla_e.png`, `mouse_esquerdo.png` | Kenney, [Input Prompts](https://kenney.nl/assets/input-prompts) 1.5A (pasta `Keyboard & Mouse/Double`, 128 × 128) | CC0 1.0, conferida na página e no `License.txt` do pacote (baixado em 2026-11-16, "Continue without donating"); sem alteração no desenho (renomeados de `keyboard_a.png`, `keyboard_d.png`, `keyboard_q.png`, `keyboard_e.png`, `mouse_left.png`, para os nomes ficarem em português); a cor vem da paleta no desenho (IconeDeTecla). Espaço, Shift e Esc são teclas de cerâmica do projeto, com a palavra em português |
| modelos "Grécia estilizada" (G-031), 27 arquivos (em 2026-11-16, 16 deles foram trocados por modelos de packs da Kenney e da Quaternius e, no mesmo dia, voltaram a estes por decisão de Gabriel; os arquivos dos packs saíram do repositório): 6 plataformas (`plataforma_fixa`, `_movel`, `_instavel`, `_pula_pula`, `_desmoronavel`, `nuvem`); cenário (`coluna`, `templo`, `oliveira`, `cipreste`, `anfora`, `altar`, `torre`); inimigos (`harpia`, `grifo`, `espirito_de_fogo`, `fenix`, `automato`) e o `elmo` do guarda; itens (`flecha`, `espinhos`, `mola_portatil`, `boneco_de_cera`, `banca_de_hermes`, `reliquia_compasso`, `reliquia_esquadro`, `reliquia_pena_de_bronze`) | `assets/models/grecia/*.glb` | gerados por script no Blender 5.2, em 2026-11-13, para o projeto | do projeto; nenhum asset de fora. 42 a 838 triângulos; os 27 passaram no `validate_glb.py`. Materiais com o nome das cores de `scripts/paleta.gd`. Asas em nós próprios (`Asa_Esq`, `Asa_Dir`, origem no ombro); frente em +X; topo das plataformas em y = 0. Roteiro fora do repositório: `C:\Users\DarkOS\Dev\tests\icarus-reta-final-2026-11-13\modelos\modelos_gregos.py`. Substituem os 23 provisórios de G-027 e G-028 (que saíram do repositório) |
| fundo e cenário de enfeite | `assets/shaders/ceu_por_altura.gdshader`, `scripts/jogo/cenario_de_fundo.gd` | do projeto | shader procedural e primitivas, sem textura e sem imagem gerada por IA |
| efeitos sonoros (candidatos da galeria, tabela abaixo) | `assets/audio/sons/<ação>/*.ogg` | autores do Freesound (tabela abaixo) | CC0 1.0 ou CC-BY 4.0, conferida na página de cada som |

## Sons com crédito obrigatório (CC-BY)

Dos candidatos da galeria, 8 arquivos de 7 autores pedem atribuição: 7 em CC-BY 4.0 e 1 em CC-BY
3.0. Autor, título e licença foram conferidos de novo na página de cada som em 2026-11-13 (todas
as 8 páginas abriram e batem com `assets/audio/sons/fontes.cfg`). O crédito também aparece dentro
do jogo, na tela de créditos e na galeria de sons. Nenhum foi alterado além do tratamento descrito
abaixo (mono, corte de silêncio, volume).

| Ação | Arquivo | Título | Autor | Licença | Página |
|---|---|---|---|---|---|
| `grifo_ataque` | `1_freesound_483095.ogg` | Dragon_Wing.wav | Brsjak | [CC-BY 4.0](https://creativecommons.org/licenses/by/4.0/) | https://freesound.org/people/Brsjak/sounds/483095/ |
| `grifo_ataque` | `2_freesound_48647.ogg` | wings low.aiff | franchus | [CC-BY 4.0](https://creativecommons.org/licenses/by/4.0/) | https://freesound.org/people/franchus/sounds/48647/ |
| `guarda_mira` | `1_freesound_649337.ogg` | Bow_draw_fast02.wav | SonoFxAudio | [CC-BY 4.0](https://creativecommons.org/licenses/by/4.0/) | https://freesound.org/people/SonoFxAudio/sounds/649337/ |
| `harpia_ataque` | `2_freesound_62260.ogg` | whoosh.wav | Benboncan | [CC-BY 4.0](https://creativecommons.org/licenses/by/4.0/) | https://freesound.org/people/Benboncan/sounds/62260/ |
| `harpia_ataque` | `3_freesound_492538.ogg` | Imperius - Wings Swing - 02.wav | SoundFlakes | [CC-BY 4.0](https://creativecommons.org/licenses/by/4.0/) | https://freesound.org/people/SoundFlakes/sounds/492538/ |
| `plataforma_quebrando` | `2_freesound_729212.ogg` | Rock/Stone/Pebbles falling 1/3 | TechspiredMinds | [CC-BY 4.0](https://creativecommons.org/licenses/by/4.0/) | https://freesound.org/people/TechspiredMinds/sounds/729212/ |
| `plataforma_quebrando` | `3_freesound_729214.ogg` | stonefall3 | TechspiredMinds | [CC-BY 4.0](https://creativecommons.org/licenses/by/4.0/) | https://freesound.org/people/TechspiredMinds/sounds/729214/ |
| `recorde` | `2_freesound_372488.ogg` | Harp Arpeggio | SSS_Samples | [CC-BY 3.0](https://creativecommons.org/licenses/by/3.0/) | https://freesound.org/people/SSS_Samples/sounds/372488/ |

O pedido de 2026-11-13 falava em "7 sons CC-BY": são os 7 em CC-BY 4.0; o oitavo (CC-BY 3.0) já
estava na tabela de baixo e entra aqui pelo mesmo motivo.
- "Meta Laser", de qubodup ([Freesound](https://freesound.org/people/qubodup/sounds/212763/)), CC-BY 4.0: `assets/audio/sons/chefe_feixe/0c_freesound_212763.ogg` (2026-11-16)
- "Magical Whoosh.m4a", de JalynCatbtg ([Freesound](https://freesound.org/people/JalynCatbtg/sounds/632200/)), CC-BY 4.0: `assets/audio/sons/chefe_orbe/0c_freesound_632200.ogg` (2026-11-16)
- "Electric Buzz Shock", de visualasylum ([Freesound](https://freesound.org/people/visualasylum/sounds/329778/)), CC-BY 4.0: `assets/audio/sons/raio/0c_freesound_329778.ogg` (2026-11-16)
- "Buzzing, A", de Moulaythami ([Freesound](https://freesound.org/people/Moulaythami/sounds/574540/)), CC-BY 4.0: `assets/audio/sons/raio_aviso/0a_freesound_574540.ogg` (2026-11-16)
- "Laser weapon charging arc.wav", de delta_omega_muon ([Freesound](https://freesound.org/people/delta_omega_muon/sounds/130072/)), CC-BY 4.0: `assets/audio/sons/raio_aviso/0b_freesound_130072.ogg` (2026-11-16)

## Trilhas da abertura e dos finais

Decisões 5 a 7 de Gabriel (2026-11-27): a tema sai da abertura e dos finais. Cada momento tem 3
candidatas gratuitas na galeria do F1 (o mesmo esquema dos sons); a candidata 1 toca até Gabriel
escolher. Nada pago e nada gerado por IA:
- as do Incompetech foram publicadas entre 2007 e 2015;
- Kevin MacLeod declara que não publica no Incompetech música feita com o Suno;
- as do OpenGameArt são de 2012 e 2016.

Licença, autor e data conferidos na página de origem em 2026-11-28:
- Incompetech: o catálogo `pieces.json` da própria página, com a licença "Creative Commons: By Attribution 4.0 License";
- OpenGameArt: o campo "License(s)" de cada página.

**Mudanças (pedidas pela CC-BY):** só os primeiros 2:30 de cada faixa, com um fade de 6 s no fim;
loudness nivelada perto da música tema (−16 LUFS); convertidas para Ogg Vorbis.

| Momento | Arquivo | Título | Autor | Licença | Publicada | Página |
|---|---|---|---|---|---|---|
| abertura | `1_incompetech_crusade.ogg` | Crusade | Kevin MacLeod (incompetech.com) | [CC-BY 4.0](https://creativecommons.org/licenses/by/4.0/) | 2011-12-07 | https://incompetech.com/music/royalty-free/index.html?isrc=USUAN1100884 |
| abertura | `2_incompetech_five_armies.ogg` | Five Armies | Kevin MacLeod (incompetech.com) | [CC-BY 4.0](https://creativecommons.org/licenses/by/4.0/) | 2011-11-06 | https://incompetech.com/music/royalty-free/index.html?isrc=USUAN1100875 |
| abertura | `3_opengameart_the_fall_of_arcana.ogg` | The Fall of Arcana (Epic Game Theme Music) | Matthew Pablo | [CC-BY 3.0](https://creativecommons.org/licenses/by/3.0/) | 2012-10-15 | https://opengameart.org/content/the-fall-of-arcana-epic-game-theme-music |
| finais | `1_opengameart_ending_scene_orquestral.ogg` | Ending Scene (versão orquestral) | nene | [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/) | 2016-10-02 | https://opengameart.org/content/ending-scene |
| finais | `2_incompetech_dreams_become_real.ogg` | Dreams Become Real | Kevin MacLeod (incompetech.com) | [CC-BY 4.0](https://creativecommons.org/licenses/by/4.0/) | 2015-04-21 | https://incompetech.com/music/royalty-free/index.html?isrc=USUAN1500027 |
| finais | `3_incompetech_eternal_hope.ogg` | Eternal Hope | Kevin MacLeod (incompetech.com) | [CC-BY 4.0](https://creativecommons.org/licenses/by/4.0/) | 2007-01-01 | https://incompetech.com/music/royalty-free/index.html?isrc=USUAN1100238 |

Crédito pedido pelo Incompetech, para cada faixa usada:

> "<Título>" Kevin MacLeod (incompetech.com), Licensed under Creative Commons: By Attribution 4.0
> License, http://creativecommons.org/licenses/by/4.0/

A narração (decisão 5) será gravada por Gabriel, voz autoral. O roteiro está em
[`ROTEIRO_NARRACAO.md`](ROTEIRO_NARRACAO.md).

## Efeitos sonoros

Desde G-027 os sons são candidatos escolhidos na galeria de sons (F1); os 30 da Kenney da etapa 1
foram reprovados por Gabriel e saíram. Todos vêm do [Freesound](https://freesound.org), com a
licença conferida na página de cada som em 2026-10-31 (e em 2026-11-02 para as 33 ações de G-028; em 2026-11-16 para os 27 candidatos novos de `chefe_orbe`, dos raios e da `ventania`, com critério medido: taxa ≥ 44,1 kHz, sem clique, chiado, sopro nem clipe): CC0 1.0 (domínio público) ou CC-BY 4.0
(crédito obrigatório, dado aqui e na galeria). O arquivo é a prévia de alta qualidade do Freesound
(MP3), tratada: mono, 44,1 kHz, Ogg Vorbis, silêncio do começo e do fim cortado, duração limitada
por ação, volume pelo RMS da parte ativa (portão em −50 dBFS) para conviver com a música tema
(−16 LUFS): −26 dBFS nos sons que repetem (passo, pulo, pouso, flecha, asas, planar, dash, clique),
−21 nos comuns e −18 nos eventos (golpe, queda, Sol, raio), com o pico limitado a −1,5 dBFS. Os
mesmos dados, por arquivo, ficam em `assets/audio/sons/fontes.cfg`. Busca, filtro e tratamento
feitos por script (fora do repositório). Som próprio de Gabriel: `ARQUITETURA.md`.

| Ação | Arquivo (`assets/audio/sons/<ação>/`) | Título no Freesound | Autor | Licença | RMS ativo / pico (dBFS) |
|---|---|---|---|---|---|
| `acerto` | `1_freesound_521552.ogg` | [Arrow Impact](https://freesound.org/people/omerbhatti34/sounds/521552/) | omerbhatti34 | CC0 1.0 | -21.1 / -7.1 |
| `acerto` | `2_freesound_205938.ogg` | [Arrow Impact](https://freesound.org/people/Twisted_Euphoria/sounds/205938/) | Twisted_Euphoria | CC0 1.0 | -22.8 / -2.4 |
| `acerto` | `3_freesound_443575.ogg` | [11 Toing Flecha.wav](https://freesound.org/people/checholio/sounds/443575/) | checholio | CC0 1.0 | -21.5 / -4.8 |
| `altar` | `1_freesound_667284.ogg` | [Stone Scrape](https://freesound.org/people/alegemaate/sounds/667284/) | alegemaate | CC0 1.0 | -21.1 / -2.0 |
| `altar` | `2_freesound_700537.ogg` | [stone_slab3.wav](https://freesound.org/people/NistuGgner/sounds/700537/) | NistuGgner | CC0 1.0 | -21.3 / -12.7 |
| `altar` | `3_freesound_667283.ogg` | [Stone Scrape 2](https://freesound.org/people/alegemaate/sounds/667283/) | alegemaate | CC0 1.0 | -23.5 / -1.9 |
| `asas` | `1_freesound_244982.ogg` | [Wing Flap (Flag Flapping) 5a](https://freesound.org/people/ani_music/sounds/244982/) | ani_music | CC0 1.0 | -20.9 / -3.9 |
| `asas` | `2_freesound_561009.ogg` | [Light Wing Flap](https://freesound.org/people/TurboFool/sounds/561009/) | TurboFool | CC0 1.0 | -21.2 / -10.8 |
| `asas` | `3_freesound_561364.ogg` | [Wing Flap Heavy (prototype).mp3](https://freesound.org/people/GearArcanaNo37/sounds/561364/) | GearArcanaNo37 | CC0 1.0 | -20.4 / -5.4 |
| `aviso_do_sol` | `1_freesound_23127.ogg` | [reverse cymbal.wav](https://freesound.org/people/John%20Rayson/sounds/23127/) | John Rayson | CC0 1.0 | -19.0 / -1.6 |
| `aviso_do_sol` | `2_freesound_774635.ogg` | [Reverse Cymbal Shiny](https://freesound.org/people/loganzsound/sounds/774635/) | loganzsound | CC0 1.0 | -18.6 / -3.4 |
| `aviso_do_sol` | `3_freesound_646424.ogg` | [Avicii Cymbal Transition.wav](https://freesound.org/people/Cloud-10/sounds/646424/) | Cloud-10 | CC0 1.0 | -20.5 / -1.3 |
| `bater_asas` | `1_freesound_389633.ogg` | [Wing Flap 2.wav](https://freesound.org/people/_stubb/sounds/389633/) | _stubb | CC0 1.0 | -28.4 / -11.7 |
| `bater_asas` | `2_freesound_389634.ogg` | [Wing Flap 1.wav](https://freesound.org/people/_stubb/sounds/389634/) | _stubb | CC0 1.0 | -27.3 / -8.1 |
| `bau` | `1_freesound_573654.ogg` | [Wooden Chest Open.wav](https://freesound.org/people/The_Frisbee_of_Peace/sounds/573654/) | The_Frisbee_of_Peace | CC0 1.0 | -26.0 / -2.1 |
| `bau` | `2_freesound_422975.ogg` | [SFXWoodenObjectOpen.wav](https://freesound.org/people/WakuWakuWakuWaku/sounds/422975/) | WakuWakuWakuWaku | CC0 1.0 | -22.9 / -2.3 |
| `bau` | `3_freesound_377552.ogg` | [Wooden Creak](https://freesound.org/people/Mafon2/sounds/377552/) | Mafon2 | CC0 1.0 | -24.6 / -2.3 |
| `bencao` | `1_freesound_444491.ogg` | [Short Choir](https://freesound.org/people/Breviceps/sounds/444491/) | Breviceps | CC0 1.0 | -20.6 / -7.9 |
| `boneco_de_cera` | `1_freesound_445117.ogg` | [Cartoon Splat](https://freesound.org/people/Breviceps/sounds/445117/) | Breviceps | CC0 1.0 | -21.1 / -3.2 |
| `boneco_de_cera` | `2_freesound_445109.ogg` | [Mud Splat](https://freesound.org/people/Breviceps/sounds/445109/) | Breviceps | CC0 1.0 | -21.0 / -1.5 |
| `boneco_de_cera` | `3_freesound_445118.ogg` | [Cartoon - Splat!](https://freesound.org/people/Breviceps/sounds/445118/) | Breviceps | CC0 1.0 | -21.0 / -4.2 |
| `clique` | `1_freesound_321083.ogg` | [Wooden Click](https://freesound.org/people/BenjaminNelan/sounds/321083/) | BenjaminNelan | CC0 1.0 | -26.1 / -9.5 |
| `clique` | `2_freesound_822567.ogg` | [Small Wood Piece Sound](https://freesound.org/people/qubodup/sounds/822567/) | qubodup | CC0 1.0 | -25.8 / -6.6 |
| `clique` | `3_freesound_840321.ogg` | [Wooden Short Click!](https://freesound.org/people/Robo9418/sounds/840321/) | Robo9418 | CC0 1.0 | -27.6 / -2.4 |
| `coluna_desmoronando` | `1_freesound_232137.ogg` | [rock falling 010.wav](https://freesound.org/people/yottasounds/sounds/232137/) | yottasounds | CC0 1.0 | -18.0 / -2.4 |
| `coluna_desmoronando` | `2_freesound_655368.ogg` | [rock slide.wav](https://freesound.org/people/21100495/sounds/655368/) | 21100495 | CC0 1.0 | -21.4 / -1.1 |
| `coluna_desmoronando` | `3_freesound_462690.ogg` | [recording-stenen-1546781927-fake (online-audio-converter.com).mp3](https://freesound.org/people/bjschoen/sounds/462690/) | bjschoen | CC0 1.0 | -21.9 / -1.2 |
| `coluna_rachando` | `1_freesound_489905.ogg` | [RockCrack03](https://freesound.org/people/falcospizaetus/sounds/489905/) | falcospizaetus | CC0 1.0 | -23.7 / -1.9 |
| `coluna_rachando` | `2_freesound_703248.ogg` | [Fall debris (crash)](https://freesound.org/people/xkeril/sounds/703248/) | xkeril | CC0 1.0 | -21.1 / -5.6 |
| `coluna_rachando` | `3_freesound_539973.ogg` | [Flint Strike](https://freesound.org/people/Za-Games/sounds/539973/) | Za-Games | CC0 1.0 | -22.1 / -1.1 |
| `compra` | `1_freesound_497942.ogg` | [3.3) Coins clinking.wav](https://freesound.org/people/16FPanskaLipovska_Katerina/sounds/497942/) | 16FPanskaLipovska_Katerina | CC0 1.0 | -21.7 / -1.4 |
| `compra` | `2_freesound_497937.ogg` | [3) Coins in glass.WAV](https://freesound.org/people/16FPanskaLipovska_Katerina/sounds/497937/) | 16FPanskaLipovska_Katerina | CC0 1.0 | -22.0 / -1.5 |
| `compra` | `3_freesound_583993.ogg` | [Shaking coin bundle](https://freesound.org/people/theoratkin/sounds/583993/) | theoratkin | CC0 1.0 | -20.5 / -8.7 |
| `corrente_de_vento` | `1_freesound_726317.ogg` | [wind 6](https://freesound.org/people/ZIP.Creates/sounds/726317/) | ZIP.Creates | CC0 1.0 | -21.1 / -6.9 |
| `corrente_de_vento` | `2_freesound_738085.ogg` | [WindGust](https://freesound.org/people/phuonglamb/sounds/738085/) | phuonglamb | CC0 1.0 | -21.1 / -9.4 |
| `corrente_de_vento` | `3_freesound_146932.ogg` | [Wind Gust](https://freesound.org/people/crashoverride6/sounds/146932/) | crashoverride6 | CC0 1.0 | -21.1 / -7.7 |
| `dano` | `1_freesound_90164.ogg` | [gruntsound.wav](https://freesound.org/people/snaginneb/sounds/90164/) | snaginneb | CC0 1.0 | -17.9 / -3.6 |
| `dano` | `2_freesound_667697.ogg` | [Strong_Male_Grunt1(2).wav](https://freesound.org/people/EvilOldScratch/sounds/667697/) | EvilOldScratch | CC0 1.0 | -18.4 / -11.0 |
| `dano` | `3_freesound_442602.ogg` | [[Ow] Sound](https://freesound.org/people/Topschool/sounds/442602/) | Topschool | CC0 1.0 | -17.7 / -6.3 |
| `dash` | `1_freesound_494797.ogg` | [Jacket/Cloth Rustle 9](https://freesound.org/people/brandondelehoy/sounds/494797/) | brandondelehoy | CC0 1.0 | -26.1 / -10.5 |
| `dash` | `2_freesound_496188.ogg` | [Whoosh (Clothing Drag)](https://freesound.org/people/JonasTisell/sounds/496188/) | JonasTisell | CC0 1.0 | -26.8 / -8.0 |
| `dash` | `3_freesound_719636.ogg` | [Fast whoosh, bamboo swoosh through air, version 1](https://freesound.org/people/zapsplat.com/sounds/719636/) | zapsplat.com | CC0 1.0 | -25.8 / -10.0 |
| `desafio_perdido` | `1_freesound_623130.ogg` | [Ceramic_Break.wav](https://freesound.org/people/Brsjak/sounds/623130/) | Brsjak | CC0 1.0 | -24.9 / -1.0 |
| `desafio_perdido` | `2_freesound_524999.ogg` | [ceramic cup shatters on tile floor](https://freesound.org/people/geraldfiebig/sounds/524999/) | geraldfiebig | CC0 1.0 | -18.8 / -0.5 |
| `desafio_perdido` | `3_freesound_128286.ogg` | [Plate Stack Hit.aif](https://freesound.org/people/rebeat/sounds/128286/) | rebeat | CC0 1.0 | -19.2 / -2.0 |
| `desafio_vencido` | `1_freesound_653784.ogg` | [Red Wing String.mp3](https://freesound.org/people/Streetpoptunez/sounds/653784/) | Streetpoptunez | CC0 1.0 | -17.9 / -9.8 |
| `desafio_vencido` | `2_freesound_148772.ogg` | [piano_string_hit_short 5](https://freesound.org/people/Daphne_in_Wonderland/sounds/148772/) | Daphne_in_Wonderland | CC0 1.0 | -18.0 / -3.2 |
| `desafio_vencido` | `3_freesound_213794.ogg` | [School bell tone.mp3](https://freesound.org/people/austin1234575/sounds/213794/) | austin1234575 | CC0 1.0 | -17.9 / -3.8 |
| `dracmas` | `1_freesound_362761.ogg` | [coin spinning on ceramic plate.wav](https://freesound.org/people/tec_studio/sounds/362761/) | tec_studio | CC0 1.0 | -21.3 / -1.2 |
| `dracmas` | `2_freesound_232557.ogg` | [Coins in the machine.wav](https://freesound.org/people/ArnyDnD/sounds/232557/) | ArnyDnD | CC0 1.0 | -21.5 / -1.8 |
| `dracmas` | `3_freesound_400116.ogg` | [Natural Metal Coin Sound 5.wav](https://freesound.org/people/The-Sacha-Rush/sounds/400116/) | The-Sacha-Rush | CC0 1.0 | -25.3 / -1.4 |
| `engenhoca_sem_alvo` | `1_freesound_742356.ogg` | [SingleKnock_Wood](https://freesound.org/people/NoisyRedFox/sounds/742356/) | NoisyRedFox | CC0 1.0 | -20.1 / -5.6 |
| `escudo_bloqueou` | `1_freesound_523760.ogg` | [Attack Blocked.wav](https://freesound.org/people/LilMati/sounds/523760/) | LilMati | CC0 1.0 | -21.1 / -7.5 |
| `escudo_de_bronze` | `1_freesound_164265.ogg` | [Metallic Sound Pack 4.wav](https://freesound.org/people/soniktec/sounds/164265/) | soniktec | CC0 1.0 | -23.5 / -3.5 |
| `escudo_de_bronze` | `2_freesound_337875.ogg` | [small-metal-hit-12.wav](https://freesound.org/people/newagesoup/sounds/337875/) | newagesoup | CC0 1.0 | -21.3 / -2.2 |
| `escudo_de_bronze` | `3_freesound_636104.ogg` | [SHIELDGET WEAR.wav](https://freesound.org/people/fonografico/sounds/636104/) | fonografico | CC0 1.0 | -20.9 / -2.0 |
| `espinhos` | `1_freesound_434896.ogg` | [Sword Impact](https://freesound.org/people/TheBuilder15/sounds/434896/) | TheBuilder15 | CC0 1.0 | -18.3 / -3.5 |
| `espinhos` | `2_freesound_259563.ogg` | [knife throw.wav](https://freesound.org/people/nicktermer/sounds/259563/) | nicktermer | CC0 1.0 | -18.7 / -1.8 |
| `espinhos` | `3_freesound_524215.ogg` | [Schwing 1](https://freesound.org/people/magnuswaker/sounds/524215/) | magnuswaker | CC0 1.0 | -18.4 / -1.4 |
| `espirito_de_fogo_ataque` | `1_freesound_683179.ogg` | [Fireball](https://freesound.org/people/NearTheAtmoshphere/sounds/683179/) | NearTheAtmoshphere | CC0 1.0 | -21.0 / -6.1 |
| `espirito_de_fogo_ataque` | `2_freesound_171255.ogg` | [Sliding Trailer Woosh](https://freesound.org/people/qubodup/sounds/171255/) | qubodup | CC0 1.0 | -21.1 / -5.4 |
| `espirito_de_fogo_ataque` | `3_freesound_260555.ogg` | [Basic Fire Whoosh 2](https://freesound.org/people/LookIMadeAThing/sounds/260555/) | LookIMadeAThing | CC0 1.0 | -21.0 / -7.9 |
| `espirito_de_fogo_aviso` | `1_freesound_187344.ogg` | [Stove Range Igniting Clicking.wav](https://freesound.org/people/baidonovan/sounds/187344/) | baidonovan | CC0 1.0 | -28.9 / -1.6 |
| `espirito_de_fogo_aviso` | `2_freesound_398448.ogg` | [Match Ignite (No Strike)](https://freesound.org/people/brachern/sounds/398448/) | brachern | CC0 1.0 | -21.8 / -1.7 |
| `espirito_de_fogo_aviso` | `3_freesound_787500.ogg` | [Lighter Ignite/Release](https://freesound.org/people/RealSquink/sounds/787500/) | RealSquink | CC0 1.0 | -22.2 / -1.3 |
| `espirito_de_fogo_derrubado` | `1_freesound_831929.ogg` | [Flamethrower](https://freesound.org/people/1bob/sounds/831929/) | 1bob | CC0 1.0 | -21.4 / -4.6 |
| `espirito_de_fogo_derrubado` | `2_freesound_155660.ogg` | [cig_extinguish.wav](https://freesound.org/people/the_semen_incident/sounds/155660/) | the_semen_incident | CC0 1.0 | -22.4 / -1.6 |
| `espirito_de_fogo_derrubado` | `3_freesound_666289.ogg` | [Water steaming on hot surface #2](https://freesound.org/people/Ekrcoaster/sounds/666289/) | Ekrcoaster | CC0 1.0 | -21.2 / -6.0 |
| `explosao_do_sol` | `1_freesound_244926.ogg` | [fire-whoosh.wav](https://freesound.org/people/hnhnh/sounds/244926/) | hnhnh | CC0 1.0 | -18.0 / -10.6 |
| `explosao_do_sol` | `2_freesound_178886.ogg` | [red whoosh gladiator 04.wav](https://freesound.org/people/martian/sounds/178886/) | martian | CC0 1.0 | -18.0 / -2.4 |
| `explosao_do_sol` | `3_freesound_457209.ogg` | [Fire-Bottle_AUDIO.mp3](https://freesound.org/people/RedVulpus/sounds/457209/) | RedVulpus | CC0 1.0 | -17.9 / -7.9 |
| `fenix_ataque` | `1_freesound_530355.ogg` | [Fire.wav](https://freesound.org/people/danielpodlovics/sounds/530355/) | danielpodlovics | CC0 1.0 | -20.9 / -7.5 |
| `fenix_ataque` | `2_freesound_412558.ogg` | [Combust.wav](https://freesound.org/people/GrimGrum/sounds/412558/) | GrimGrum | CC0 1.0 | -21.0 / -3.6 |
| `fenix_ataque` | `3_freesound_739487.ogg` | [Fire Trap](https://freesound.org/people/qubodup/sounds/739487/) | qubodup | CC0 1.0 | -21.1 / -6.5 |
| `fenix_aviso` | `1_freesound_813114.ogg` | [Crow Call](https://freesound.org/people/qubodup/sounds/813114/) | qubodup | CC0 1.0 | -18.3 / -4.7 |
| `fenix_aviso` | `2_freesound_813115.ogg` | [Crow Caw](https://freesound.org/people/qubodup/sounds/813115/) | qubodup | CC0 1.0 | -18.1 / -4.8 |
| `fenix_aviso` | `3_freesound_845743.ogg` | [Fowl - Chachalaca, Loud Calls](https://freesound.org/people/TheKingOfGeeks360/sounds/845743/) | TheKingOfGeeks360 | CC0 1.0 | -18.8 / -1.1 |
| `fenix_cinzas` | `1_freesound_714566.ogg` | [Fire Crackling - Cozy Campfire & Fireplace SFX](https://freesound.org/people/LilMati/sounds/714566/) | LilMati | CC0 1.0 | -23.4 / -1.3 |
| `fenix_cinzas` | `2_freesound_422851.ogg` | [Fire_Crackle_01.wav](https://freesound.org/people/IPaddeh/sounds/422851/) | IPaddeh | CC0 1.0 | -27.5 / -1.9 |
| `fenix_cinzas` | `3_freesound_650574.ogg` | [fire crackling loop.wav](https://freesound.org/people/soundofsong/sounds/650574/) | soundofsong | CC0 1.0 | -25.4 / -1.4 |
| `fenix_derrubado` | `1_freesound_186932.ogg` | [fire_explosion.wav](https://freesound.org/people/ReadeOnly/sounds/186932/) | ReadeOnly | CC0 1.0 | -18.2 / -1.2 |
| `fenix_derrubado` | `2_freesound_855898.ogg` | [Fire Explosion](https://freesound.org/people/qubodup/sounds/855898/) | qubodup | CC0 1.0 | -18.3 / -1.3 |
| `fenix_derrubado` | `3_freesound_335034.ogg` | [Laser shots](https://freesound.org/people/cabled_mess/sounds/335034/) | cabled_mess | CC0 1.0 | -18.3 / -1.9 |
| `fenix_renasce` | `1_freesound_637533.ogg` | [flame burst ignite bbq barbecue.flac](https://freesound.org/people/kyles/sounds/637533/) | kyles | CC0 1.0 | -18.2 / -2.4 |
| `fenix_renasce` | `2_freesound_739473.ogg` | [WD-40 quarter Full - Flame thrower 7](https://freesound.org/people/Sadiquecat/sounds/739473/) | Sadiquecat | CC0 1.0 | -18.1 / -3.6 |
| `fenix_renasce` | `3_freesound_751151.ogg` | [Gas Stove Ignition 3](https://freesound.org/people/C-V/sounds/751151/) | C-V | CC0 1.0 | -26.7 / -1.1 |
| `fio` | `1_freesound_429215.ogg` | [14 - Polea.wav](https://freesound.org/people/MichaelGillighan/sounds/429215/) | MichaelGillighan | CC0 1.0 | -21.3 / -2.3 |
| `fio` | `2_freesound_554238.ogg` | [Cord String Pull 3.wav](https://freesound.org/people/killianm97/sounds/554238/) | killianm97 | CC0 1.0 | -25.7 / -1.8 |
| `fio` | `3_freesound_472287.ogg` | [01-Tension.wav](https://freesound.org/people/ZeritFreeman/sounds/472287/) | ZeritFreeman | CC0 1.0 | -25.3 / -13.3 |
| `flecha_inimiga` | `1_freesound_802449.ogg` | [Stick - Reverse Whooshes (flying object)](https://freesound.org/people/Sadiquecat/sounds/802449/) | Sadiquecat | CC0 1.0 | -24.7 / -9.6 |
| `flecha_inimiga` | `2_freesound_394186.ogg` | [Slingshot Fly by 2.wav](https://freesound.org/people/saturdaysoundguy/sounds/394186/) | saturdaysoundguy | CC0 1.0 | -26.4 / -3.2 |
| `flecha_inimiga` | `3_freesound_590617.ogg` | [SFX_WHOOSHYKORN_rising_17.wav](https://freesound.org/people/MrFossy/sounds/590617/) | MrFossy | CC0 1.0 | -25.1 / -12.1 |
| `flecha` | `1_freesound_536068.ogg` | [Bow Release Hit](https://freesound.org/people/EminYILDIRIM/sounds/536068/) | EminYILDIRIM | CC0 1.0 | -25.3 / -9.3 |
| `flecha` | `2_freesound_384918.ogg` | [Bow Release (Bow and Arrow) 3](https://freesound.org/people/Ali_6868/sounds/384918/) | Ali_6868 | CC0 1.0 | -24.1 / -13.3 |
| `flecha` | `3_freesound_179996.ogg` | [Arrow Release and Hit.wav](https://freesound.org/people/calvarychurchatlanta/sounds/179996/) | calvarychurchatlanta | CC0 1.0 | -27.6 / -1.4 |
| `gancho` | `1_freesound_541975.ogg` | [grappling hook](https://freesound.org/people/16bitstudios/sounds/541975/) | 16bitstudios | CC0 1.0 | -20.9 / -6.6 |
| `gancho` | `2_freesound_473583.ogg` | [Whoosh_Rope.wav](https://freesound.org/people/Nox_Sound/sounds/473583/) | Nox_Sound | CC0 1.0 | -20.9 / -4.4 |
| `gancho` | `3_freesound_841835.ogg` | [Rope Swinging](https://freesound.org/people/Robo9418/sounds/841835/) | Robo9418 | CC0 1.0 | -21.1 / -6.0 |
| `grifo_ataque` | `1_freesound_483095.ogg` | [Dragon_Wing.wav](https://freesound.org/people/Brsjak/sounds/483095/) | Brsjak | CC-BY 4.0 | -21.2 / -2.1 |
| `grifo_ataque` | `2_freesound_48647.ogg` | [wings low.aiff](https://freesound.org/people/franchus/sounds/48647/) | franchus | CC-BY 4.0 | -21.0 / -5.7 |
| `grifo_aviso` | `1_freesound_697363.ogg` | [Eagle s.mp3](https://freesound.org/people/GrayEpic/sounds/697363/) | GrayEpic | CC0 1.0 | -18.1 / -4.4 |
| `grifo_aviso` | `2_freesound_774252.ogg` | [Red Tailed Hawk Cry](https://freesound.org/people/loganzsound/sounds/774252/) | loganzsound | CC0 1.0 | -18.2 / -4.0 |
| `grifo_aviso` | `3_freesound_333832.ogg` | [Demonic Woman Scream.wav](https://freesound.org/people/nick121087/sounds/333832/) | nick121087 | CC0 1.0 | -18.1 / -3.3 |
| `grifo_derrubado` | `1_freesound_270383.ogg` | [lion_growls.wav](https://freesound.org/people/stratcat322/sounds/270383/) | stratcat322 | CC0 1.0 | -18.7 / -3.5 |
| `grifo_derrubado` | `2_freesound_516829.ogg` | [Lion Growl.wav](https://freesound.org/people/LilMati/sounds/516829/) | LilMati | CC0 1.0 | -18.0 / -5.1 |
| `grifo_derrubado` | `3_freesound_536761.ogg` | [Growl.ogg](https://freesound.org/people/egomassive/sounds/536761/) | egomassive | CC0 1.0 | -18.0 / -7.8 |
| `guarda_mira` | `1_freesound_649337.ogg` | [Bow_draw_fast02.wav](https://freesound.org/people/SonoFxAudio/sounds/649337/) | SonoFxAudio | CC-BY 4.0 | -26.0 / -9.0 |
| `guarda` | `1_freesound_547209.ogg` | [Voice_AdultMale_PainGrunts_09.wav](https://freesound.org/people/MrFossy/sounds/547209/) | MrFossy | CC0 1.0 | -20.9 / -6.0 |
| `guarda` | `2_freesound_413186.ogg` | [male_hurt9.ogg](https://freesound.org/people/micahlg/sounds/413186/) | micahlg | CC0 1.0 | -21.1 / -9.2 |
| `guarda` | `3_freesound_863709.ogg` | [Damage Hurt ooh!](https://freesound.org/people/gunpowderstudios/sounds/863709/) | gunpowderstudios | CC0 1.0 | -19.8 / -10.0 |
| `harpia_ataque` | `1_freesound_240476.ogg` | [wings.wav](https://freesound.org/people/Godowan/sounds/240476/) | Godowan | CC0 1.0 | -21.3 / -1.4 |
| `harpia_ataque` | `2_freesound_62260.ogg` | [whoosh.wav](https://freesound.org/people/Benboncan/sounds/62260/) | Benboncan | CC-BY 4.0 | -21.1 / -4.9 |
| `harpia_ataque` | `3_freesound_492538.ogg` | [Imperius - Wings Swing - 02.wav](https://freesound.org/people/SoundFlakes/sounds/492538/) | SoundFlakes | CC-BY 4.0 | -21.0 / -2.6 |
| `harpia_aviso` | `1_freesound_646975.ogg` | [Screeching Harpies](https://freesound.org/people/huw2k8/sounds/646975/) | huw2k8 | CC0 1.0 | -18.2 / -2.9 |
| `harpia_aviso` | `2_freesound_436572.ogg` | [Corella screech x2](https://freesound.org/people/magicthighs/sounds/436572/) | magicthighs | CC0 1.0 | -18.1 / -3.5 |
| `harpia_aviso` | `3_freesound_429212.ogg` | [11 - Gritos.wav](https://freesound.org/people/MichaelGillighan/sounds/429212/) | MichaelGillighan | CC0 1.0 | -18.1 / -2.6 |
| `harpia_derrubado` | `1_freesound_607902.ogg` | [SquawkSFX.mp3](https://freesound.org/people/JackWilDesign/sounds/607902/) | JackWilDesign | CC0 1.0 | -21.1 / -7.2 |
| `harpia_derrubado` | `2_freesound_875522.ogg` | [Macaw Squawks](https://freesound.org/people/loganzsound/sounds/875522/) | loganzsound | CC0 1.0 | -21.1 / -6.7 |
| `harpia_derrubado` | `3_freesound_727396.ogg` | [Cartoon Chicken Loud Single Screaming Squawk sound effect](https://freesound.org/people/Mastersoundboy2005/sounds/727396/) | Mastersoundboy2005 | CC0 1.0 | -21.0 / -11.5 |
| `loja` | `1_freesound_485776.ogg` | [Heavy Money Bag - 5.wav](https://freesound.org/people/SpaceJoe/sounds/485776/) | SpaceJoe | CC0 1.0 | -21.0 / -2.9 |
| `loja` | `2_freesound_393910.ogg` | [Money Collect 3](https://freesound.org/people/Pogmog/sounds/393910/) | Pogmog | CC0 1.0 | -21.3 / -9.0 |
| `loja` | `3_freesound_729088.ogg` | [dropping a coin bag 3.0](https://freesound.org/people/digital.arts.MA/sounds/729088/) | digital.arts.MA | CC0 1.0 | -22.2 / -1.5 |
| `luz_bloqueada` | `1_freesound_653750.ogg` | [Titan Metal.mp3](https://freesound.org/people/Streetpoptunez/sounds/653750/) | Streetpoptunez | CC0 1.0 | -18.0 / -7.3 |
| `luz_bloqueada` | `2_freesound_138489.ogg` | [Shield Hit 2](https://freesound.org/people/JustInvoke/sounds/138489/) | JustInvoke | CC0 1.0 | -17.7 / -7.0 |
| `luz_bloqueada` | `3_freesound_370203.ogg` | [shield guard](https://freesound.org/people/nekoninja/sounds/370203/) | nekoninja | CC0 1.0 | -18.4 / -1.0 |
| `mola` | `1_freesound_646695.ogg` | [Creaking Wooden Floor (9)](https://freesound.org/people/SoundDesignForYou/sounds/646695/) | SoundDesignForYou | CC0 1.0 | -21.2 / -1.8 |
| `mola` | `2_freesound_778462.ogg` | [Wooden_Door_Squeak_04](https://freesound.org/people/BlondPanda/sounds/778462/) | BlondPanda | CC0 1.0 | -21.0 / -8.8 |
| `mola` | `3_freesound_506665.ogg` | [Wood Creak Single V10](https://freesound.org/people/Rudmer_Rotteveel/sounds/506665/) | Rudmer_Rotteveel | CC0 1.0 | -21.5 / -4.0 |
| `nuvem_sumindo` | `1_freesound_521052.ogg` | [Whoosh_StutterMuted_ER_SFX_14.wav](https://freesound.org/people/Alex_hears_things/sounds/521052/) | Alex_hears_things | CC0 1.0 | -21.6 / -2.7 |
| `nuvem_sumindo` | `2_freesound_742833.ogg` | [Woosh - Metal tea strainer 4 - slowed down](https://freesound.org/people/Sadiquecat/sounds/742833/) | Sadiquecat | CC0 1.0 | -20.8 / -12.0 |
| `nuvem_sumindo` | `3_freesound_701104.ogg` | [Whoosh stereo light (transition)](https://freesound.org/people/xkeril/sounds/701104/) | xkeril | CC0 1.0 | -21.4 / -4.3 |
| `passo` | `1_freesound_444619.ogg` | [Barefoot steps on tile](https://freesound.org/people/vintage2005/sounds/444619/) | vintage2005 | CC0 1.0 | -31.8 / -11.1 |
| `passo` | `2_freesound_395654.ogg` | [Walking barefoot on wooden deck.MP3](https://freesound.org/people/SoundsForHim/sounds/395654/) | SoundsForHim | CC0 1.0 | -26.7 / -15.3 |
| `passo` | `3_freesound_403601.ogg` | [Human_Steps_Barefoot_Laminate.wav](https://freesound.org/people/LamaMakesMusic/sounds/403601/) | LamaMakesMusic | CC0 1.0 | -28.5 / -2.7 |
| `pena_reposta` | `1_freesound_688555.ogg` | [Feathersound2.wav](https://freesound.org/people/d4nhardt/sounds/688555/) | d4nhardt | CC0 1.0 | -21.3 / -4.1 |
| `pena_reposta` | `2_freesound_473784.ogg` | [40.Pluma_siendo_recogida.wav](https://freesound.org/people/Kriptonauta001/sounds/473784/) | Kriptonauta001 | CC0 1.0 | -20.9 / -9.3 |
| `pena_reposta` | `3_freesound_473754.ogg` | [06.Pluma_Arrastrada.wav](https://freesound.org/people/Kriptonauta001/sounds/473754/) | Kriptonauta001 | CC0 1.0 | -20.9 / -9.3 |
| `planar` | `1_freesound_862367.ogg` | [wind_loop](https://freesound.org/people/peoplearehappy/sounds/862367/) | peoplearehappy | CC0 1.0 | -26.0 / -19.4 |
| `planar` | `2_freesound_841982.ogg` | [WIND_loop](https://freesound.org/people/kevinklang/sounds/841982/) | kevinklang | CC0 1.0 | -26.2 / -7.6 |
| `planar` | `3_freesound_558427.ogg` | [Foley_Object_Chimes_Loop_Mono_01.wav](https://freesound.org/people/Nox_Sound/sounds/558427/) | Nox_Sound | CC0 1.0 | -26.8 / -7.2 |
| `plataforma_quebrando` | `1_freesound_583310.ogg` | [Tile Breaking](https://freesound.org/people/Fission9/sounds/583310/) | Fission9 | CC0 1.0 | -22.0 / -1.8 |
| `plataforma_quebrando` | `2_freesound_729212.ogg` | [Rock/Stone/Pebbles falling 1/3](https://freesound.org/people/TechspiredMinds/sounds/729212/) | TechspiredMinds | CC-BY 4.0 | -22.6 / -2.2 |
| `plataforma_quebrando` | `3_freesound_729214.ogg` | [stonefall3](https://freesound.org/people/TechspiredMinds/sounds/729214/) | TechspiredMinds | CC-BY 4.0 | -23.4 / -1.9 |
| `poder` | `1_freesound_490834.ogg` | [harp metal](https://freesound.org/people/PhonosUPF/sounds/490834/) | PhonosUPF | CC0 1.0 | -21.4 / -2.1 |
| `poder` | `2_freesound_691805.ogg` | [G4 soft - kalimba](https://freesound.org/people/hollandm/sounds/691805/) | hollandm | CC0 1.0 | -24.1 / -2.0 |
| `poder` | `3_freesound_88269.ogg` | [Multi-hit.wav](https://freesound.org/people/ttptp/sounds/88269/) | ttptp | CC0 1.0 | -21.5 / -1.8 |
| `pouso` | `1_freesound_449949.ogg` | [Jumping, wearing pants, barefoot, wood floor, no landing sound](https://freesound.org/people/wareya/sounds/449949/) | wareya | CC0 1.0 | -28.2 / -17.7 |
| `pouso` | `2_freesound_197400.ogg` | [01-13 Footsteps, Tile, Male Barefoot, Jumping.wav](https://freesound.org/people/SpliceSound/sounds/197400/) | SpliceSound | CC0 1.0 | -27.3 / -4.7 |
| `pouso` | `3_freesound_554738.ogg` | [jumps on floor.wav](https://freesound.org/people/dynamique/sounds/554738/) | dynamique | CC0 1.0 | -27.5 / -4.3 |
| `pula_pula` | `1_freesound_345635.ogg` | [Frame drum_oneshot_RAW_15.wav](https://freesound.org/people/cabled_mess/sounds/345635/) | cabled_mess | CC0 1.0 | -20.6 / -6.0 |
| `pula_pula` | `2_freesound_638088.ogg` | [rd-6 l tom.wav](https://freesound.org/people/laffik/sounds/638088/) | laffik | CC0 1.0 | -20.2 / -7.9 |
| `pula_pula` | `3_freesound_702074.ogg` | [lo clap](https://freesound.org/people/ImATaco/sounds/702074/) | ImATaco | CC0 1.0 | -22.9 / -4.1 |
| `pulo` | `1_freesound_445670.ogg` | [37-cloth.wav](https://freesound.org/people/tilano408/sounds/445670/) | tilano408 | CC0 1.0 | -31.1 / -16.0 |
| `pulo` | `2_freesound_445651.ogg` | [22-cloth sound.wav](https://freesound.org/people/tilano408/sounds/445651/) | tilano408 | CC0 1.0 | -28.4 / -19.2 |
| `pulo` | `3_freesound_718668.ogg` | [Wrapping cloth](https://freesound.org/people/ChuckleNutsDev/sounds/718668/) | ChuckleNutsDev | CC0 1.0 | -26.3 / -8.8 |
| `queda` | `1_freesound_682473.ogg` | [Whoosh](https://freesound.org/people/SimoSC/sounds/682473/) | SimoSC | CC0 1.0 | -19.1 / -1.9 |
| `queda` | `2_freesound_840813.ogg` | [Distorted Whoosh Impactful](https://freesound.org/people/SoundEffectsForAll/sounds/840813/) | SoundEffectsForAll | CC0 1.0 | -17.2 / -7.8 |
| `raio_aviso` | `1_freesound_582631.ogg` | [Long Crackle 04.wav](https://freesound.org/people/ironcross32/sounds/582631/) | ironcross32 | CC0 1.0 | -21.3 / -1.9 |
| `raio_aviso` | `2_freesound_607405.ogg` | [Static 2](https://freesound.org/people/colorsCrimsonTears/sounds/607405/) | colorsCrimsonTears | CC0 1.0 | -21.8 / -1.6 |
| `raio_aviso` | `3_freesound_522116.ogg` | [magnets crackling together](https://freesound.org/people/gecop/sounds/522116/) | gecop | CC0 1.0 | -25.6 / -1.7 |
| `raio` | `1_freesound_567945.ogg` | [200817 Thunder, pretty close crack 4pm.flac](https://freesound.org/people/TRP/sounds/567945/) | TRP | CC0 1.0 | -19.0 / -2.0 |
| `raio` | `2_freesound_840628.ogg` | [Closeup Thunder Strike 01](https://freesound.org/people/loganzsound/sounds/840628/) | loganzsound | CC0 1.0 | -18.0 / -2.7 |
| `raio` | `3_freesound_2689.ogg` | [th_loud.wav](https://freesound.org/people/Pingel/sounds/2689/) | Pingel | CC0 1.0 | -18.4 / -1.6 |
| `rajada_aviso` | `1_freesound_558736.ogg` | [brush-rising-woosh-muffle-000212_0029S3_D 057-062 069-100 003-007.wav](https://freesound.org/people/Gerent/sounds/558736/) | Gerent | CC0 1.0 | -20.9 / -4.7 |
| `rajada_aviso` | `2_freesound_233507.ogg` | [Tanger_park_birds_wind.wav](https://freesound.org/people/ggc9/sounds/233507/) | ggc9 | CC0 1.0 | -21.2 / -6.7 |
| `rajada_aviso` | `3_freesound_618039.ogg` | [swoosh with fade.wav](https://freesound.org/people/story_22/sounds/618039/) | story_22 | CC0 1.0 | -21.1 / -1.6 |
| `rajada` | `1_freesound_731722.ogg` | [strong wind and little blossom branches](https://freesound.org/people/37735i6/sounds/731722/) | 37735i6 | CC0 1.0 | -18.1 / -4.0 |
| `rajada` | `2_freesound_826580.ogg` | [audiomass-output (3)](https://freesound.org/people/Zaccattack/sounds/826580/) | Zaccattack | CC0 1.0 | -18.1 / -5.3 |
| `rajada` | `3_freesound_785947.ogg` | [Trailer Vortex Boom](https://freesound.org/people/modusmogulus/sounds/785947/) | modusmogulus | CC0 1.0 | -18.0 / -6.8 |
| `recorde` | `1_freesound_490831.ogg` | [harp glissando](https://freesound.org/people/PhonosUPF/sounds/490831/) | PhonosUPF | CC0 1.0 | -20.8 / -3.8 |
| `recorde` | `2_freesound_372488.ogg` | [Harp Arpeggio](https://freesound.org/people/SSS_Samples/sounds/372488/) | SSS_Samples | CC-BY 3.0 | -20.5 / -7.7 |
| `reliquia` | `1_freesound_735168.ogg` | [Item Pickup Chime](https://freesound.org/people/Irolan/sounds/735168/) | Irolan | CC0 1.0 | -18.0 / -2.9 |
| `reliquia` | `2_freesound_6239.ogg` | [electro0018.aiff](https://freesound.org/people/Rodcencko/sounds/6239/) | Rodcencko | CC0 1.0 | -18.1 / -5.3 |
| `reliquia` | `3_freesound_72940.ogg` | [piano harp down 2.wav](https://freesound.org/people/3bagbrew/sounds/72940/) | 3bagbrew | CC0 1.0 | -18.0 / -5.0 |
| `trovao` | `1_freesound_160155.ogg` | [Bike'n'Thunder 4](https://freesound.org/people/unfa/sounds/160155/) | unfa | CC0 1.0 | -19.4 / -1.2 |
| `trovao` | `2_freesound_778371.ogg` | [Rolling_Distant_Thunder_In_Heavy_Rain_03](https://freesound.org/people/BlondPanda/sounds/778371/) | BlondPanda | CC0 1.0 | -18.1 / -1.9 |
| `trovao` | `3_freesound_338090.ogg` | [Thunder Clap 2](https://freesound.org/people/jzielke011/sounds/338090/) | jzielke011 | CC0 1.0 | -18.0 / -7.2 |
| `tutorial` | `1_freesound_722897.ogg` | [Lyre harp single note](https://freesound.org/people/Biggertigger2006/sounds/722897/) | Biggertigger2006 | CC0 1.0 | -20.9 / -12.0 |
| `tutorial` | `2_freesound_643562.ogg` | [Ukulele top &quot;above&quot; strings plucked](https://freesound.org/people/el_boss/sounds/643562/) | el_boss | CC0 1.0 | -22.7 / -2.3 |
| `ventania_aviso` | `1_freesound_767148.ogg` | [Wind howling](https://freesound.org/people/paf60/sounds/767148/) | paf60 | CC0 1.0 | -21.0 / -10.5 |
| `ventania_aviso` | `2_freesound_113176.ogg` | [wind_howling_04.wav](https://freesound.org/people/Fasolt/sounds/113176/) | Fasolt | CC0 1.0 | -21.0 / -9.7 |
| `ventania_aviso` | `3_freesound_693460.ogg` | [wind3.wav](https://freesound.org/people/HYPERBLOODHELL/sounds/693460/) | HYPERBLOODHELL | CC0 1.0 | -21.2 / -8.8 |
| `ventania` | `1_freesound_533424.ogg` | [perciana fuerte .wav](https://freesound.org/people/laurasduque98/sounds/533424/) | laurasduque98 | CC0 1.0 | -19.8 / -1.3 |
| `ventania` | `2_freesound_363858.ogg` | [Viento.wav](https://freesound.org/people/Juanma1008/sounds/363858/) | Juanma1008 | CC0 1.0 | -18.7 / -1.0 |
| `ventania` | `3_freesound_533085.ogg` | [wind and palm](https://freesound.org/people/MYSSYF/sounds/533085/) | MYSSYF | CC0 1.0 | -18.4 / -1.6 |
| `sol_ferido` | `1_freesound_521552.ogg` (o mesmo de `acerto`, G-051) | [Arrow Impact](https://freesound.org/people/omerbhatti34/sounds/521552/) | omerbhatti34 | CC0 1.0 | -21.1 / -7.1 |
| `sol_vencido` | `1_freesound_653784.ogg` (o mesmo de `desafio_vencido`, G-051) | [Red Wing String.mp3](https://freesound.org/people/Streetpoptunez/sounds/653784/) | Streetpoptunez | CC0 1.0 | -17.9 / -9.8 |
| `supernova` | `1_freesound_244926.ogg` (o mesmo de `explosao_do_sol`, G-051) | [fire-whoosh.wav](https://freesound.org/people/hnhnh/sounds/244926/) | hnhnh | CC0 1.0 | -18.0 / -10.6 |
| `onda_bateu` | `1_freesound_785947.ogg` (o mesmo de `rajada`, 2026-11-27) | [Trailer Vortex Boom](https://freesound.org/people/modusmogulus/sounds/785947/) | modusmogulus | CC0 1.0 | -18.0 / -6.8 |
| `chefe_fogo` | `1_freesound_683179.ogg` (o mesmo de `espirito_de_fogo_ataque`, G-051) | [Fireball](https://freesound.org/people/NearTheAtmoshphere/sounds/683179/) | NearTheAtmoshphere | CC0 1.0 | -21.0 / -6.1 |
| `chefe_lanca_aviso` | `1_freesound_649337.ogg` (o mesmo de `guarda_mira`, G-051) | [Bow_draw_fast02.wav](https://freesound.org/people/SonoFxAudio/sounds/649337/) | SonoFxAudio | CC-BY 4.0 | -26.0 / -9.0 |
| `chefe_lanca` | `1_freesound_802449.ogg` (o mesmo de `flecha_inimiga`, G-051) | [Stick - Reverse Whooshes (flying object)](https://freesound.org/people/Sadiquecat/sounds/802449/) | Sadiquecat | CC0 1.0 | -24.7 / -9.6 |
| `chefe_chuva_aviso` | `1_freesound_582631.ogg` (o mesmo de `raio_aviso`, G-051) | [Long Crackle 04.wav](https://freesound.org/people/ironcross32/sounds/582631/) | ironcross32 | CC0 1.0 | -21.3 / -1.9 |
| `chefe_chuva` | `1_freesound_567945.ogg` (o mesmo de `raio`, G-051) | [200817 Thunder, pretty close crack 4pm.flac](https://freesound.org/people/TRP/sounds/567945/) | TRP | CC0 1.0 | -19.0 / -2.0 |
| `chefe_feixe_aviso` | `1_freesound_23127.ogg` (o mesmo de `aviso_do_sol`, G-051) | [reverse cymbal.wav](https://freesound.org/people/John%20Rayson/sounds/23127/) | John Rayson | CC0 1.0 | -19.0 / -1.6 |
| `chefe_feixe` | `2_freesound_178886.ogg` (o mesmo de `explosao_do_sol`, G-051) | [red whoosh gladiator 04.wav](https://freesound.org/people/martian/sounds/178886/) | martian | CC0 1.0 | -18.0 / -2.4 |
| `chefe_orbe` | `1_freesound_187344.ogg` (o mesmo de `espirito_de_fogo_aviso`, G-051) | [Stove Range Igniting Clicking.wav](https://freesound.org/people/baidonovan/sounds/187344/) | baidonovan | CC0 1.0 | -28.9 / -1.6 |
| `conquista` | `1_freesound_490831.ogg` (o mesmo de `recorde`, G-051) | [harp glissando](https://freesound.org/people/PhonosUPF/sounds/490831/) | PhonosUPF | CC0 1.0 | -20.8 / -3.8 |
| `chefe_chuva` | `0a_freesound_871030.ogg` | [Lightning 8bit style](https://freesound.org/people/Robo9418/sounds/871030/) | Robo9418 | CC0 1.0 | -18.7 / -2.5 |
| `chefe_chuva` | `0b_freesound_195439.ogg` | [strike 3 sec.wav](https://freesound.org/people/Littlebrojay/sounds/195439/) | Littlebrojay | CC0 1.0 | -18.0 / -4.8 |
| `chefe_chuva` | `0c_freesound_38245.ogg` | [thunder2.wav](https://freesound.org/people/nednednerb/sounds/38245/) | nednednerb | CC0 1.0 | -20.5 / -1.3 |
| `chefe_chuva_aviso` | `0a_freesound_878599.ogg` | [Power Up Charge](https://freesound.org/people/Qvantor/sounds/878599/) | Qvantor | CC0 1.0 | -21.0 / -9.4 |
| `chefe_chuva_aviso` | `0b_freesound_558679.ogg` | [Sci-Fi Charge Up.wav](https://freesound.org/people/Hemplock/sounds/558679/) | Hemplock | CC0 1.0 | -20.9 / -11.1 |
| `chefe_chuva_aviso` | `0c_freesound_172631.ogg` | [Power Up Charge [Remix of LegoLunatic's Charged laser 151243]](https://freesound.org/people/qubodup/sounds/172631/) | qubodup | CC0 1.0 | -21.0 / -7.0 |
| `chefe_feixe` | `0a_freesound_369516.ogg` | [Energy Blast](https://freesound.org/people/Kinoton/sounds/369516/) | Kinoton | CC0 1.0 | -18.2 / -4.3 |
| `chefe_feixe` | `0b_freesound_397676.ogg` | [Beam 1](https://freesound.org/people/SieuAmThanh/sounds/397676/) | SieuAmThanh | CC0 1.0 | -18.1 / -1.5 |
| `chefe_feixe` | `0c_freesound_212763.ogg` | [Meta Laser](https://freesound.org/people/qubodup/sounds/212763/) | qubodup | CC-BY 4.0 | -18.2 / -2.3 |
| `chefe_feixe_aviso` | `0a_freesound_701702.ogg` | [laser-charge.wav](https://freesound.org/people/StavSounds/sounds/701702/) | StavSounds | CC0 1.0 | -21.0 / -5.4 |
| `chefe_feixe_aviso` | `0b_freesound_610361.ogg` | [Charge up](https://freesound.org/people/BrickDeveloper171/sounds/610361/) | BrickDeveloper171 | CC0 1.0 | -21.1 / -12.9 |
| `chefe_feixe_aviso` | `0c_freesound_455385.ogg` | [recharge sound](https://freesound.org/people/thomasomas/sounds/455385/) | thomasomas | CC0 1.0 | -22.3 / -2.0 |
| `chefe_orbe` | `0a_freesound_867421.ogg` | [Fireball](https://freesound.org/people/Aldurim/sounds/867421/) | Aldurim | CC0 1.0 | -21.2 / -1.3 |
| `chefe_orbe` | `0b_freesound_714744.ogg` | [Interface, magic, fireball, bell, spell](https://freesound.org/people/FALL-E/sounds/714744/) | FALL-E | CC0 1.0 | -21.2 / -4.6 |
| `chefe_orbe` | `0c_freesound_632200.ogg` | [Magical Whoosh.m4a](https://freesound.org/people/JalynCatbtg/sounds/632200/) | JalynCatbtg | CC-BY 4.0 | -21.1 / -1.8 |
| `raio` | `0a_freesound_160421.ogg` | [Electrical Shock (Zap).wav](https://freesound.org/people/BigKahuna360/sounds/160421/) | BigKahuna360 | CC0 1.0 | -21.1 / -5.5 |
| `raio` | `0b_freesound_707648.ogg` | [Electric bug racket buzz](https://freesound.org/people/Sadiquecat/sounds/707648/) | Sadiquecat | CC0 1.0 | -21.4 / -1.5 |
| `raio` | `0c_freesound_329778.ogg` | [Electric Buzz Shock](https://freesound.org/people/visualasylum/sounds/329778/) | visualasylum | CC-BY 4.0 | -21.7 / -1.5 |
| `raio_aviso` | `0a_freesound_574540.ogg` | [Buzzing, A](https://freesound.org/people/Moulaythami/sounds/574540/) | Moulaythami | CC-BY 4.0 | -21.0 / -2.6 |
| `raio_aviso` | `0b_freesound_130072.ogg` | [Laser weapon charging arc.wav](https://freesound.org/people/delta_omega_muon/sounds/130072/) | delta_omega_muon | CC-BY 4.0 | -20.9 / -5.6 |
| `raio_aviso` | `0c_freesound_733736.ogg` | [50Hz  electrical mains hum](https://freesound.org/people/chungus43A/sounds/733736/) | chungus43A | CC0 1.0 | -20.9 / -13.5 |
| `trovao` | `0a_freesound_534023.ogg` | [Thunderclap](https://freesound.org/people/Fission9/sounds/534023/) | Fission9 | CC0 1.0 | -18.6 / -1.5 |
| `trovao` | `0b_freesound_475841.ogg` | [heavy rain with huge thunder nearby](https://freesound.org/people/rionka/sounds/475841/) | rionka | CC0 1.0 | -18.0 / -5.3 |
| `trovao` | `0c_freesound_696550.ogg` | [thunder11](https://freesound.org/people/saha213131/sounds/696550/) | saha213131 | CC0 1.0 | -18.7 / -1.3 |
| `ventania` | `0a_freesound_567887.ogg` | [Strong Wind Sound Scape](https://freesound.org/people/rentless/sounds/567887/) | rentless | CC0 1.0 | -18.0 / -4.9 |
| `ventania` | `0b_freesound_353953.ogg` | [Sample these leaves.mp3](https://freesound.org/people/Moo_Wonders/sounds/353953/) | Moo_Wonders | CC0 1.0 | -18.1 / -4.9 |
| `ventania` | `0c_freesound_376535.ogg` | [Strong Wind Recorded with Soundfield Microphone Manchester 1](https://freesound.org/people/keirofinch/sounds/376535/) | keirofinch | CC0 1.0 | -18.1 / -4.7 |

