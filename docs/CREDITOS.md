# Créditos

Fonte e licença de tudo o que entra no jogo (`CLAUDE.md`, regra 7; [`REWORK.md`](REWORK.md)). Asset
novo só entra com uma linha aqui.

| Asset | Arquivo | Autor | Licença / origem |
|---|---|---|---|
| modelo de Ícaro | `assets/models/icaro.glb` | Guilherme Falcucci | do grupo; pontos de giro refeitos na etapa 0 e os 5 clipes (`Parado`, `Andar`, `Subindo`, `Caindo`, `Planar`) em G-027, por script no Blender |
| formas provisórias (plataformas, inimigo, flecha) | `assets/models/_provisorio/` | geradas por script no Blender | do projeto |
| música tema | `assets/audio/musica_tema.ogg` | Gabriel (FL Studio) | autoral |
| fonte Lilita One | `assets/fonts/LilitaOne-Regular.ttf` | Juan Montoreano | SIL Open Font License 1.1 (`assets/fonts/OFL.txt`) |
| guarda de Minos | `assets/models/creta/guarda.glb` (+ `guarda_colormap.png`, extraída pelo Godot) | Kenney, [Mini Dungeon](https://kenney.nl/assets/mini-dungeon), `character-human.glb` | CC0 1.0, conferida no `License.txt` do pacote; escala no nó raiz para 1,75 m de altura, origem no centro da base, nó raiz `guarda`, as 32 animações mantidas |
| baú | `assets/models/creta/bau.glb` (+ `bau_colormap.png`) | Kenney, [Mini Dungeon](https://kenney.nl/assets/mini-dungeon), `chest.glb` | CC0 1.0; 0,8 m de altura, origem na base, nó raiz `bau`, animações `open`, `close`, `open-close` |
| coluna grega (dórica) | `assets/models/creta/coluna.glb` | gerada por script no Blender (provisória) | do projeto. A coluna pronta do Mini Dungeon (0,5 × 1,1 m) teria 1,8 m de largura com 4 m de altura |
| altar grego | `assets/models/creta/altar.glb` | gerado por script no Blender (provisório) | do projeto. O `altar-stone` do Graveyard Kit parecia um túmulo |
| inimigos das fases altas (G-028): harpia, grifo, espírito de fogo, fênix; torre do guarda | `assets/models/subida/{harpia,grifo,espirito_de_fogo,fenix,torre}.glb` | gerados por script no Blender (provisórios, 200 a 830 triângulos) | do projeto. Asas em nós próprios (`Asa_Esq`, `Asa_Dir`, origem no ombro), batidas por código; frente em +X. Roteiro fora do repositório: `C:\Users\bonaz\Dev\tests\icarus-subida-modelos\modelos.py` |
| plataformas e obstáculos novos (G-028): coluna que desmorona, nuvem, espinhos de bronze, mola portátil | `assets/models/subida/{plataforma_desmoronavel,nuvem,espinhos,mola_portatil}.glb` | gerados por script no Blender (provisórios) | do projeto. Topo das plataformas em y = 0, 3 m de largura (o jogo encolhe pela fase) |
| banca de Hermes, boneco de cera, relíquias (compasso, esquadro, pena de bronze) | `assets/models/subida/{banca_de_hermes,boneco_de_cera,reliquia_*}.glb` | gerados por script no Blender (provisórios) | do projeto |
| efeitos sonoros (candidatos da galeria, tabela abaixo) | `assets/audio/sons/<ação>/*.ogg` | autores do Freesound (tabela abaixo) | CC0 1.0 ou CC-BY 4.0, conferida na página de cada som |

## Efeitos sonoros

Desde G-027 os sons são candidatos escolhidos na galeria de sons (F1); os 30 da Kenney da etapa 1
foram reprovados por Gabriel e saíram. Todos vêm do [Freesound](https://freesound.org), com a
licença conferida na página de cada som em 2026-10-31: CC0 1.0 (domínio público) ou CC-BY 4.0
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
| `aviso_do_sol` | `1_freesound_23127.ogg` | [reverse cymbal.wav](https://freesound.org/people/John%20Rayson/sounds/23127/) | John%20Rayson | CC0 1.0 | -19.0 / -1.6 |
| `aviso_do_sol` | `2_freesound_774635.ogg` | [Reverse Cymbal Shiny](https://freesound.org/people/loganzsound/sounds/774635/) | loganzsound | CC0 1.0 | -18.6 / -3.4 |
| `aviso_do_sol` | `3_freesound_646424.ogg` | [Avicii Cymbal Transition.wav](https://freesound.org/people/Cloud-10/sounds/646424/) | Cloud-10 | CC0 1.0 | -20.5 / -1.3 |
| `bater_asas` | `1_freesound_389633.ogg` | [Wing Flap 2.wav](https://freesound.org/people/_stubb/sounds/389633/) | _stubb | CC0 1.0 | -28.4 / -11.7 |
| `bater_asas` | `2_freesound_389634.ogg` | [Wing Flap 1.wav](https://freesound.org/people/_stubb/sounds/389634/) | _stubb | CC0 1.0 | -27.3 / -8.1 |
| `bau` | `1_freesound_573654.ogg` | [Wooden Chest Open.wav](https://freesound.org/people/The_Frisbee_of_Peace/sounds/573654/) | The_Frisbee_of_Peace | CC0 1.0 | -26.0 / -2.1 |
| `bau` | `2_freesound_422975.ogg` | [SFXWoodenObjectOpen.wav](https://freesound.org/people/WakuWakuWakuWaku/sounds/422975/) | WakuWakuWakuWaku | CC0 1.0 | -22.9 / -2.3 |
| `bau` | `3_freesound_377552.ogg` | [Wooden Creak](https://freesound.org/people/Mafon2/sounds/377552/) | Mafon2 | CC0 1.0 | -24.6 / -2.3 |
| `bencao` | `1_freesound_444491.ogg` | [Short Choir](https://freesound.org/people/Breviceps/sounds/444491/) | Breviceps | CC0 1.0 | -20.6 / -7.9 |
| `clique` | `1_freesound_321083.ogg` | [Wooden Click](https://freesound.org/people/BenjaminNelan/sounds/321083/) | BenjaminNelan | CC0 1.0 | -26.1 / -9.5 |
| `clique` | `2_freesound_822567.ogg` | [Small Wood Piece Sound](https://freesound.org/people/qubodup/sounds/822567/) | qubodup | CC0 1.0 | -25.8 / -6.6 |
| `clique` | `3_freesound_840321.ogg` | [Wooden Short Click!](https://freesound.org/people/Robo9418/sounds/840321/) | Robo9418 | CC0 1.0 | -27.6 / -2.4 |
| `dano` | `1_freesound_90164.ogg` | [gruntsound.wav](https://freesound.org/people/snaginneb/sounds/90164/) | snaginneb | CC0 1.0 | -17.9 / -3.6 |
| `dano` | `2_freesound_667697.ogg` | [Strong_Male_Grunt1(2).wav](https://freesound.org/people/EvilOldScratch/sounds/667697/) | EvilOldScratch | CC0 1.0 | -18.4 / -11.0 |
| `dano` | `3_freesound_442602.ogg` | [[Ow] Sound](https://freesound.org/people/Topschool/sounds/442602/) | Topschool | CC0 1.0 | -17.7 / -6.3 |
| `dash` | `1_freesound_494797.ogg` | [Jacket/Cloth Rustle 9](https://freesound.org/people/brandondelehoy/sounds/494797/) | brandondelehoy | CC0 1.0 | -26.1 / -10.5 |
| `dash` | `2_freesound_496188.ogg` | [Whoosh (Clothing Drag)](https://freesound.org/people/JonasTisell/sounds/496188/) | JonasTisell | CC0 1.0 | -26.8 / -8.0 |
| `dash` | `3_freesound_719636.ogg` | [Fast whoosh, bamboo swoosh through air, version 1](https://freesound.org/people/zapsplat.com/sounds/719636/) | zapsplat.com | CC0 1.0 | -25.8 / -10.0 |
| `engenhoca_sem_alvo` | `1_freesound_742356.ogg` | [SingleKnock_Wood](https://freesound.org/people/NoisyRedFox/sounds/742356/) | NoisyRedFox | CC0 1.0 | -20.1 / -5.6 |
| `escudo_bloqueou` | `1_freesound_523760.ogg` | [Attack Blocked.wav](https://freesound.org/people/LilMati/sounds/523760/) | LilMati | CC0 1.0 | -21.1 / -7.5 |
| `escudo_de_bronze` | `1_freesound_164265.ogg` | [Metallic Sound Pack 4.wav](https://freesound.org/people/soniktec/sounds/164265/) | soniktec | CC0 1.0 | -23.5 / -3.5 |
| `escudo_de_bronze` | `2_freesound_337875.ogg` | [small-metal-hit-12.wav](https://freesound.org/people/newagesoup/sounds/337875/) | newagesoup | CC0 1.0 | -21.3 / -2.2 |
| `escudo_de_bronze` | `3_freesound_636104.ogg` | [SHIELDGET WEAR.wav](https://freesound.org/people/fonografico/sounds/636104/) | fonografico | CC0 1.0 | -20.9 / -2.0 |
| `explosao_do_sol` | `1_freesound_244926.ogg` | [fire-whoosh.wav](https://freesound.org/people/hnhnh/sounds/244926/) | hnhnh | CC0 1.0 | -18.0 / -10.6 |
| `explosao_do_sol` | `2_freesound_178886.ogg` | [red whoosh gladiator 04.wav](https://freesound.org/people/martian/sounds/178886/) | martian | CC0 1.0 | -18.0 / -2.4 |
| `explosao_do_sol` | `3_freesound_457209.ogg` | [Fire-Bottle_AUDIO.mp3](https://freesound.org/people/RedVulpus/sounds/457209/) | RedVulpus | CC0 1.0 | -17.9 / -7.9 |
| `fio` | `1_freesound_429215.ogg` | [14 - Polea.wav](https://freesound.org/people/MichaelGillighan/sounds/429215/) | MichaelGillighan | CC0 1.0 | -21.3 / -2.3 |
| `fio` | `2_freesound_554238.ogg` | [Cord String Pull 3.wav](https://freesound.org/people/killianm97/sounds/554238/) | killianm97 | CC0 1.0 | -25.7 / -1.8 |
| `fio` | `3_freesound_472287.ogg` | [01-Tension.wav](https://freesound.org/people/ZeritFreeman/sounds/472287/) | ZeritFreeman | CC0 1.0 | -25.3 / -13.3 |
| `flecha` | `1_freesound_536068.ogg` | [Bow Release Hit](https://freesound.org/people/EminYILDIRIM/sounds/536068/) | EminYILDIRIM | CC0 1.0 | -25.3 / -9.3 |
| `flecha` | `2_freesound_384918.ogg` | [Bow Release (Bow and Arrow) 3](https://freesound.org/people/Ali_6868/sounds/384918/) | Ali_6868 | CC0 1.0 | -24.1 / -13.3 |
| `flecha` | `3_freesound_179996.ogg` | [Arrow Release and Hit.wav](https://freesound.org/people/calvarychurchatlanta/sounds/179996/) | calvarychurchatlanta | CC0 1.0 | -27.6 / -1.4 |
| `flecha_inimiga` | `1_freesound_802449.ogg` | [Stick - Reverse Whooshes (flying object)](https://freesound.org/people/Sadiquecat/sounds/802449/) | Sadiquecat | CC0 1.0 | -24.7 / -9.6 |
| `flecha_inimiga` | `2_freesound_394186.ogg` | [Slingshot Fly by 2.wav](https://freesound.org/people/saturdaysoundguy/sounds/394186/) | saturdaysoundguy | CC0 1.0 | -26.4 / -3.2 |
| `flecha_inimiga` | `3_freesound_590617.ogg` | [SFX_WHOOSHYKORN_rising_17.wav](https://freesound.org/people/MrFossy/sounds/590617/) | MrFossy | CC0 1.0 | -25.1 / -12.1 |
| `gancho` | `1_freesound_541975.ogg` | [grappling hook](https://freesound.org/people/16bitstudios/sounds/541975/) | 16bitstudios | CC0 1.0 | -20.9 / -6.6 |
| `gancho` | `2_freesound_473583.ogg` | [Whoosh_Rope.wav](https://freesound.org/people/Nox_Sound/sounds/473583/) | Nox_Sound | CC0 1.0 | -20.9 / -4.4 |
| `gancho` | `3_freesound_841835.ogg` | [Rope Swinging](https://freesound.org/people/Robo9418/sounds/841835/) | Robo9418 | CC0 1.0 | -21.1 / -6.0 |
| `guarda` | `1_freesound_547209.ogg` | [Voice_AdultMale_PainGrunts_09.wav](https://freesound.org/people/MrFossy/sounds/547209/) | MrFossy | CC0 1.0 | -20.9 / -6.0 |
| `guarda` | `2_freesound_413186.ogg` | [male_hurt9.ogg](https://freesound.org/people/micahlg/sounds/413186/) | micahlg | CC0 1.0 | -21.1 / -9.2 |
| `guarda` | `3_freesound_863709.ogg` | [Damage Hurt ooh!](https://freesound.org/people/gunpowderstudios/sounds/863709/) | gunpowderstudios | CC0 1.0 | -19.8 / -10.0 |
| `guarda_mira` | `1_freesound_649337.ogg` | [Bow_draw_fast02.wav](https://freesound.org/people/SonoFxAudio/sounds/649337/) | SonoFxAudio | CC-BY 4.0 | -26.0 / -9.0 |
| `luz_bloqueada` | `1_freesound_653750.ogg` | [Titan Metal.mp3](https://freesound.org/people/Streetpoptunez/sounds/653750/) | Streetpoptunez | CC0 1.0 | -18.0 / -7.3 |
| `luz_bloqueada` | `2_freesound_138489.ogg` | [Shield Hit 2](https://freesound.org/people/JustInvoke/sounds/138489/) | JustInvoke | CC0 1.0 | -17.7 / -7.0 |
| `luz_bloqueada` | `3_freesound_370203.ogg` | [shield guard](https://freesound.org/people/nekoninja/sounds/370203/) | nekoninja | CC0 1.0 | -18.4 / -1.0 |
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
| `raio` | `1_freesound_567945.ogg` | [200817 Thunder, pretty close crack 4pm.flac](https://freesound.org/people/TRP/sounds/567945/) | TRP | CC0 1.0 | -19.0 / -2.0 |
| `raio` | `2_freesound_840628.ogg` | [Closeup Thunder Strike 01](https://freesound.org/people/loganzsound/sounds/840628/) | loganzsound | CC0 1.0 | -18.0 / -2.7 |
| `raio` | `3_freesound_2689.ogg` | [th_loud.wav](https://freesound.org/people/Pingel/sounds/2689/) | Pingel | CC0 1.0 | -18.4 / -1.6 |
| `recorde` | `1_freesound_490831.ogg` | [harp glissando](https://freesound.org/people/PhonosUPF/sounds/490831/) | PhonosUPF | CC0 1.0 | -20.8 / -3.8 |
| `recorde` | `2_freesound_372488.ogg` | [Harp Arpeggio](https://freesound.org/people/SSS_Samples/sounds/372488/) | SSS_Samples | CC-BY 3.0 | -20.5 / -7.7 |
| `tutorial` | `1_freesound_722897.ogg` | [Lyre harp single note](https://freesound.org/people/Biggertigger2006/sounds/722897/) | Biggertigger2006 | CC0 1.0 | -20.9 / -12.0 |
| `tutorial` | `2_freesound_643562.ogg` | [Ukulele top &quot;above&quot; strings plucked](https://freesound.org/people/el_boss/sounds/643562/) | el_boss | CC0 1.0 | -22.7 / -2.3 |

