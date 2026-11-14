# Arquitetura do protótipo

Como o protótipo está montado e onde mexer para trocar cada peça. As formas, as cores e os números
são provisórios: a ideia é que a Arte, os Sons e o ajuste fino substituam uma peça de cada vez, sem
mexer no resto.

## Idioma do código

Nomes de arquivos, cenas, nós, variáveis e funções em **português, sem acento**, com as mesmas
palavras do README: `plataforma_pula_pula`, `plataforma_instavel`, `item_de_poder`,
`cutscene_final`, `tela_inicial`, `creditos`. Comentários em português normal. O que vem do Godot
(`CharacterBody3D`, `_physics_process`…) continua em inglês.

## Mapa das cenas

Cada elemento tem a sua cena, para duas pessoas não editarem a mesma cena ao mesmo tempo.

| Cena | O que é | Script |
|---|---|---|
| `scenes/telas/tela_inicial.tscn` | tela inicial com "Jogar"; é a primeira cena do jogo | `scripts/telas/tela_inicial.gd` |
| `scenes/jogo/jogo.tscn` | a partida: junta Ícaro, câmera, plataformas, fundo e HUD, e decide o fim | `scripts/jogo/jogo.gd` |
| `scenes/icaro/icaro.tscn` | Ícaro: A e D, pulo no Espaço (regras em `ControleDoPulo`), dash, asas, planar, flechas | `scripts/icaro/icaro.gd` |
| `scenes/icaro/modelo_do_icaro.tscn` | o modelo de Ícaro (`icaro.glb`) no tamanho da colisão, com as animações em loop; usado no jogo, na cutscene e na tela inicial | `scripts/icaro/modelo_do_icaro.gd` |
| `scenes/plataformas/plataforma_fixa.tscn` | plataforma fixa | `scripts/plataformas/plataforma.gd` |
| `scenes/plataformas/plataforma_movel.tscn` | plataforma móvel (vai e volta) | `scripts/plataformas/plataforma_movel.gd` |
| `scenes/plataformas/plataforma_instavel.tscn` | plataforma instável (quebra depois de pisada) | `scripts/plataformas/plataforma_instavel.gd` |
| `scenes/plataformas/plataforma_pula_pula.tscn` | plataforma pula-pula (salto mais forte) | `scripts/plataformas/plataforma_pula_pula.gd` |
| `scenes/inimigos/inimigo.tscn` | inimigo genérico provisório | `scripts/inimigos/inimigo.gd` |
| `scenes/flecha/flecha.tscn` | flecha | `scripts/flecha/flecha.gd` |
| `scenes/itens/item_de_poder.tscn` | item de poder (velocidade, pulo alto ou escudo) | `scripts/itens/item_de_poder.gd` |
| `scenes/hud/hud.tscn` | HUD: score e poder ativo | `scripts/hud/hud.gd` |
| `scenes/fundo/fundo.tscn` | fundo 2D dos 5 cenários, com fade | `scripts/fundo/fundo.gd` |
| `scenes/cutscene/cutscene_final.tscn` | cutscene final provisória: Ícaro caindo de costas, asas queimando | `scripts/cutscene/cutscene_final.gd` |
| `scenes/telas/creditos.tscn` | créditos rolando, score e recorde; "Voltar ao início" | `scripts/telas/creditos.gd` |
| `scenes/efeitos/marca_de_altura.tscn` | linha no cenário na altura do recorde ou da partida anterior | `scripts/efeitos/marca_de_altura.gd` |
| `scenes/efeitos/vinheta.tscn` | vinheta nas bordas e flash vermelho de dano | `scripts/efeitos/vinheta.gd` |
| `scenes/itens/pena_solta.tscn` | pena solta: repõe uma pena | `scripts/itens/pena_solta.gd` |
| `scenes/itens/dracma_solta.tscn` | dracma em lugar arriscado (G-029) | `scripts/itens/dracma_solta.gd` |
| `scenes/itens/bau.tscn` | baú de Dédalo: dá uma engenhoca | `scripts/itens/bau.gd` |
| `scenes/itens/altar.tscn` | altar: abre a escolha de bênção | `scripts/itens/altar.gd` |
| `scenes/inimigos/guarda.tscn` | guarda de Minos (arqueiro parado, só vê na luz) | `scripts/inimigos/guarda.gd` |
| `scenes/inimigos/flecha_inimiga.tscn` | flecha do guarda | `scripts/inimigos/flecha_inimiga.gd` |
| `scenes/engenhocas/escudo_de_bronze.tscn` | escudo de bronze: cobertura portátil sobre Ícaro (sombra, no chefe) | `scripts/engenhocas/escudo_de_bronze.gd` |
| `scenes/cenario/coluna.tscn` | coluna grega de Creta: cenário, cobertura e sólida para flechas | `scripts/cenario/coluna.gd` |
| `scenes/cenario/nuvem_de_sombra.tscn` | nuvem de Poseidon (bênção): cobertura; sombra, no chefe | `scripts/cenario/nuvem_de_sombra.gd` |
| `MenuDePausa` (nó de `scenes/jogo/jogo.tscn`) | menu de pausa no ESC | `scripts/hud/menu_de_pausa.gd` |
| `scenes/plataformas/plataforma_desmoronavel.tscn`, `plataforma_nuvem.tscn` | coluna que desmorona (Cidade) e nuvem que some e volta (Nuvens, Céu), G-028 | `scripts/plataformas/plataforma_desmoronavel.gd`, `plataforma_nuvem.gd` |
| `scenes/obstaculos/espinhos.tscn`, `corrente_de_vento.tscn`, `rajada_lateral.tscn` | espinhos de bronze (golpe), corrente que empurra para cima, rajada lateral anunciada (G-028) | `scripts/obstaculos/` |
| `scenes/inimigos/harpia.tscn`, `grifo.tscn`, `espirito_de_fogo.tscn`, `fenix.tscn`, `bola_de_fogo.tscn` | voadores das fases altas, numa base comum com ataque anunciado (G-028) | `scripts/inimigos/inimigo_voador.gd` e um script por tipo |
| `scenes/itens/reliquia.tscn` | relíquia de Dédalo (com caminho lateral ou desafio sem golpe) | `scripts/itens/reliquia.gd` |
| `scenes/itens/banca_de_hermes.tscn` + `LojaNaTela` (criada pela cena do jogo) | loja de Hermes | `scripts/itens/banca_de_hermes.gd`, `scripts/hud/loja_na_tela.gd` |
| `scenes/eventos/ventania.tscn`, `tempestade.tscn` | eventos: vento para um lado; raios marcados no Céu (G-028) | `scripts/eventos/` |
| `scenes/engenhocas/mola_portatil.tscn`, `boneco_de_cera.tscn` | engenhocas novas: pula-pula portátil e isca (G-028) | `scripts/engenhocas/` |
| galeria de sons (aberta pelo F1) | ouvir e escolher os candidatos de cada som | `scripts/hud/galeria_de_sons.gd` |

Na cena do jogo também ficam `EscolhaDeBencao`
(`scripts/hud/escolha_de_bencao.gd`) e `MenuDeTeste` (`scripts/hud/menu_de_teste.gd`, F1, só em
build de debug). O HUD ganhou as penas, o carretel, as engenhocas, as bênçãos e o tutorial
(`scripts/hud/`).

### Cobertura (na subida) e Luz e Sombra (só no chefe, G-030)

**Na subida não há Luz e Sombra**: nenhum nó `LuzESombra`, nenhum olhar, nenhuma faixa, nenhum golpe
de luz. O que existe é a **cobertura** (`scripts/cenario/cobertura.gd`): cada plataforma, coluna,
nuvem de Poseidon e escudo de bronze tem um filho `Cobertura`, uma caixa no plano do jogo. Ela
serve a três coisas que não dependem de luz: tapa a linha de visão dos guardas
(`Cobertura.no_caminho`), abriga do raio de Zeus e é onde o gancho se prende. Coisa nova que deve
tapar: `Cobertura.anexar(no, centro, tamanho)`. Plataforma que quebra ou some chama `desligar()`.

**Na batalha do chefe** entra a cena `scenes/chefe/luz_e_sombra.tscn`
(`scripts/chefe/luz_e_sombra.gd`): a luz `Sol` com sombra em tempo real, o fundo que mostra luz e
sombra, o aviso dourado e o olhar do Sol, que é um ataque do chefe (`olhar_agora()`), não um
relógio. Ao entrar, `LuzESombra` dá a cada cobertura da arena um filho `FazSombra`
(`scripts/chefe/faz_sombra.gd`): uma caixa invisível que só projeta sombra, na camada 11, do
tamanho da cobertura, de z = 1 até atrás do fundo (z = −3). A luz `Sol` só ilumina a camada 11 e
não tem componente em z: corre paralela ao fundo. Então a sombra que aparece no fundo só pode vir
dessas caixas, e o teste de sombra (`Sombra.na_sombra`, um raio rumo ao Sol) usa as mesmas caixas.
As malhas visíveis não projetam sombra nesse fundo.

Só protege a sombra de algo a até `ALCANCE_DA_SOMBRA_CONTRA_INIMIGOS` (6 m, G-035). Ressalva medida
em 2026-11-02: o fundo fica 2 m atrás do plano do jogo e a câmera é em perspectiva; em 1 de cada 9
lugares em sombra, o fundo atrás de Ícaro mostrava luz.

O que para flecha é `Solido` (`scripts/cenario/solido.gd`): as plataformas (camada 2) e os corpos da
camada 6, "solidos", em que Ícaro não colide (coluna e torre). Coisa nova que para flecha:
`Solido.anexar(no, centro, tamanho)`.

A câmera (`scripts/jogo/camera_da_subida.gd`), o gerador de plataformas
(`scripts/jogo/gerador_de_plataformas.gd`, que põe as fases sorteadas por `Fases.montar`) e o clima da subida
(`scripts/efeitos/ambiente_da_subida.gd`, no nó `Ambiente`) são nós da cena do jogo.

### O que roda sempre (autoloads)

| Nome | Para quê | Script |
|---|---|---|
| `Partida` | score e poder ativo da partida em andamento | `scripts/autoload/partida.gd` |
| `Sons` | toca um som pelo nome | `scripts/autoload/sons.gd` |
| `Telas` | troca de tela com tela preta no meio (o ESC pausa: `scripts/hud/menu_de_pausa.gd`) | `scripts/autoload/telas.gd` |
| `Efeitos` | efeitos de resposta: tremor, hit stop, estouro, poeira, anel, número flutuante | `scripts/autoload/efeitos.gd` |

A `Partida` também guarda o recorde (veja [Onde fica o recorde](#onde-fica-o-recorde)).

### As regras do jogo (sem cenas)

As regras ficam em `scripts/logica/`, separadas das cenas, e têm testes: `placar.gd` (score),
`poderes.gd` (os três poderes), `contato.gd` (inimigo que encosta, escudo, invulnerabilidade),
`dificuldade.gd` (curva de dificuldade), `cenarios.gd` (qual cenário em cada altura),
`penas.gd` (as penas), `sombra.gd` (teste de sombra do chefe), `olhar_do_sol.gd` (o olhar do Sol
do chefe e o golpe por olhar), `ciclo_anunciado.gd` (o relógio calmo → aviso → ativo da rajada e
do olhar), `linha_de_aviso.gd` (a geometria e a aparência da linha do aviso de ataque), `cargas_de_asa.gd` (dash e asas por pulo), `fio_de_ariadne.gd`,
`engenhocas.gd` (espaços Q e E e recarga), `bencaos.gd` (oferta do altar e raridade),
`tutorial.gd` (lições ensinadas, guardadas em `user://tutorial.cfg`),
`pedacos.gd` (os pedaços desenhados à mão, por fase), `alcance.gd` (a regra de alcance: de uma
plataforma, Ícaro chega à próxima?), `fases.gd` (sorteia os pedaços de cada fase a cada partida),
`recorde.gd` e `arquivo_de_recorde.gd` (recorde e o arquivo onde ele fica), `marcas.gd` (marcas a
superar, cada uma avisa uma vez), `contador_animado.gd` (score subindo aos poucos no HUD) e
`animacao_do_icaro.gd` (qual dos 5 clipes do modelo de Ícaro toca), `controle_do_pulo.gd` (pulo
manual, tolerâncias, toque contra segurar no ar), `mira_do_guarda.gd`, `vida_do_inimigo.gd`,
`opcoes.gd` (volumes) e `catalogo_de_sons.gd` (galeria de sons). Desde G-028: `tipos_de_inimigo.gd`
(flechas, dracmas e elite de cada inimigo), `reliquias.gd` (as 3 relíquias, guardadas em
`user://reliquias.cfg`), `eventos.gd` (sorteio dos eventos da partida) e `loja_de_hermes.gd`
(oferta e compra).

### Pedaços e fases

As fases são montadas com pedaços desenhados à mão (`scripts/logica/pedacos.gd`; termos no
glossário de [`REWORK.md`](REWORK.md#glossário)). Todo pedaço tem a mesma altura (`Pedacos.ALTURA`), começa numa
plataforma fixa em (0, 0) e termina numa plataforma que alcança a entrada do próximo. A cada
partida, `Fases.montar` sorteia `PEDACOS_POR_FASE` pedaços de cada fase, sem repetir o mesmo em
seguida, e espelha alguns (x → −x). Cada lugar de inimigo recebe um inimigo com a chance da fase
(`CHANCE_DE_INIMIGO_POR_FASE`).

Ao desenhar ou mudar um pedaço, rode os testes de regra: `teste_pedacos.gd` confere, só sobre os
dados, que toda plataforma é alcançável a partir da anterior com o pulo máximo (sem asas nem dash) e o controle
no ar (`Alcance.do_jogo()`, com os números de `ajustes.gd`, incluindo a câmera que não desce), que
as plataformas não ficam coladas, que ficam dentro das bordas, e que depois de uma instável não
vem uma móvel (da instável não dá para esperar).

### Sonda de dificuldade (G-028)

`scripts/testes/sonda_de_dificuldade.gd` não faz parte dos testes: é uma ferramenta para ver a
direção de um ajuste. Um robô joga a partida de verdade (inimigos, eventos) pulando o
caminho de plataformas em arcos com o tempo de voo da física. `ingenuo` não atira; `atirador`
atira no inimigo mais perto. Até G-029 havia três robôs (`ingenuo`, `so_sombra` e `sombra`: os
dois últimos se escondiam do olhar do Sol); desde G-030, `so_sombra` vale como `ingenuo` e
`sombra` como `atirador`. Os números de 2026-11-02 e os de 2026-11-13 estão em `REWORK.md`, Dificuldade. Roda a 4×
(uns 30 a 60 s por partida) e imprime altura, fase, tempo e de onde vieram os golpes:

```bash
godot --headless --path . --script res://scripts/testes/sonda_de_dificuldade.gd -- ingenuo 1 2 3 4 5
godot --headless --path . --script res://scripts/testes/sonda_de_dificuldade.gd -- atirador 1 2 3 4 5
```

Os números são de um robô, não de gente: o robô não erra pulo, não usa asas nem dash, não pega
poderes de propósito e não foge de mergulho. A dificuldade-alvo (céu entre a 3ª e a 5ª partida de
quem joga bem) só se confirma jogando.

### Sonda do guarda (G-029)

`scripts/testes/sonda_do_guarda.gd` não faz parte dos testes: nos pedaços de verdade de Creta e da
Cidade, mede por que o guarda não vê Ícaro em cada lugar por perto, o tempo até ver e
até acertar, com Ícaro parado e se mexendo (`andando`, `pulando` e `desviando`, que pula ao ver a linha
vermelha), e a taxa de acerto. Leva uns 7 min com 3 sementes. Rode uma instância do Godot de cada vez:
duas sondas em paralelo coincidiram com o notebook travar e desligar (2026-11-02):

```bash
godot --headless --path . --script res://scripts/testes/sonda_do_guarda.gd -- 1 2 3
```

## Como gerar um `.exe` novo

Precisa dos templates oficiais da mesma versão do Godot em
`%APPDATA%\Godot\export_templates\4.7.2.stable` (só os de Windows x86_64 bastam). No Windows:

1. mude `VERSAO` em `scripts/textos.gd` (aparece no canto da tela inicial);
2. rode a validação (`CLAUDE.md`, Comandos);
3. exporte para fora do repositório (a pasta precisa existir):
   ```bash
   godot --headless --path . --export-release "Windows Desktop" C:/Users/DarkOS/Dev/builds/icarus/Icarus.exe
   ```
4. monte o `.zip` com o `Icarus.exe` e o `docs/LEIAME-TESTE.txt`, renomeado para `LEIAME.txt`.

O preset (`export_presets.cfg`) faz build de release, um `.exe` só (PCK embutido), sem janela de
console, e deixa `scripts/testes/` de fora. O menu F1 só existe em build de debug. O `.exe` não tem
assinatura.

## Onde mudar os números

Todos os números de ajuste da jogabilidade estão num arquivo só: **`scripts/ajustes.gd`**. Cada
linha tem um comentário dizendo o que ela muda. Ali estão as velocidades, a altura do salto, a
força da pula-pula, a aceleração no ar, os pontos perdidos, o tempo dos poderes e da
invulnerabilidade, quantos pedaços cada fase sorteia (e daí a altura até o céu), a chance de
inimigo por fase, a curva de dificuldade, a mistura entre os clipes de Ícaro, a câmera e os tempos de tela
preta, de fade e da cutscene. Mude, salve e rode o jogo (F5).

As animações provisórias (a plataforma instável caindo, a pula-pula afundando, Ícaro piscando, a
queda na cutscene) têm os números no próprio script, porque vão ser trocadas pela arte.

## Efeitos e como desligar

Tudo o que é apresentação (visual, game feel, recorde, textos) é provisório da Programação e não
muda nenhuma regra do grupo. Cada camada tem um liga/desliga em `scripts/ajustes.gd`, na parte
"APRESENTAÇÃO E META": `true` liga, `false` desliga. As referências de cada técnica estão em
[`GAME-FEEL.md`](GAME-FEEL.md).

| Camada | Liga/desliga em `ajustes.gd` | Onde fica |
|---|---|---|
| toon shading e contorno nos objetos 3D | `TOON_E_CONTORNO` | `scripts/efeitos/estilo_toon.gd`, `assets/shaders/toon.gdshader`, `assets/shaders/contorno.gdshader` |
| paleta por cenário (fundo provisório, luz, névoa, saturação) | `PALETA_POR_CENARIO` | `scripts/efeitos/ambiente_da_subida.gd`, `scripts/fundo/fundo.gd` |
| sol mais quente e forte na subida | `LUZ_ESQUENTA_NA_SUBIDA` | `scripts/efeitos/ambiente_da_subida.gd` |
| bloom perto do céu | `BLOOM_PERTO_DO_CEU` | `scripts/efeitos/ambiente_da_subida.gd` |
| vinheta | `VINHETA` | `scenes/efeitos/vinheta.tscn`, `assets/shaders/vinheta.gdshader` |
| partículas ao fundo | `PARTICULAS_AMBIENTE` | nó `Camera/ParticulasAmbiente` de `scenes/jogo/jogo.tscn` |
| inimigo genérico balançando | `ANIMACAO_DO_INIMIGO` | `scripts/inimigos/inimigo.gd` |
| squash & stretch de Ícaro | `SQUASH_E_STRETCH` | `scripts/icaro/icaro.gd` |
| inclinação e virada de Ícaro | `INCLINACAO_E_VIRADA` | `scripts/icaro/icaro.gd` |
| rastro no poder de velocidade | `RASTRO_NA_VELOCIDADE` | nó `Rastro` de `scenes/icaro/icaro.tscn` |
| aura na cor do poder | `AURA_DO_PODER` | nó `Aura` de `scenes/icaro/icaro.tscn` |
| poeira e afundada no pouso | `POEIRA_NO_POUSO`, `PLATAFORMA_AFUNDA` | `scripts/plataformas/plataforma.gd` |
| "boing" do pula-pula | `BOING_DO_PULA_PULA` | `scripts/plataformas/plataforma_pula_pula.gd` |
| instável treme e se parte em pedaços | `INSTAVEL_TREME_E_QUEBRA` | `scripts/plataformas/plataforma_instavel.gd` |
| câmera que antecipa a subida | `ANTECIPACAO_DA_CAMERA` | `scripts/jogo/camera_da_subida.gd` |
| tremor de tela (dano e quebra) | `TREMOR_DE_TELA`; mais fraco: `REDUZIR_TREMOR_DE_TELA` | `scripts/jogo/camera_da_subida.gd`, `Efeitos.tremer()` |
| campo de visão maior no impulso | `FOV_NO_IMPULSO` | `scripts/jogo/camera_da_subida.gd` |
| rastro na flecha | `RASTRO_NA_FLECHA` | nó `Rastro` de `scenes/flecha/flecha.tscn` |
| hit stop no acerto | `HIT_STOP` | `Efeitos.hit_stop()` |
| inimigo estoura em partículas | `ESTOURO_DO_INIMIGO` | `scripts/inimigos/inimigo.gd` |
| flash vermelho no dano | `FLASH_DE_DANO`; mais fraco: `REDUZIR_FLASHES` | `scripts/efeitos/vinheta.gd` |
| "+1" flutuando ao repor uma pena | `NUMERO_FLUTUANTE` | `Efeitos.numero_flutuante()` |
| raios de luz no fundo de luz e sombra | `RAIOS_DE_LUZ` (força em `FORCA_DOS_RAIOS_DE_LUZ`) | `assets/shaders/luz_e_sombra.gdshader` |
| tela dourada no aviso do Sol | `AVISO_DOURADO` | `assets/shaders/aviso_do_sol.gdshader` |
| clarão e bloom na explosão do Sol (só no chefe) | `CLARAO_DA_EXPLOSAO`, `BLOOM_NA_EXPLOSAO` | `scripts/chefe/luz_e_sombra.gd` |
| sol sobre Ícaro quando ele está exposto | `ICONE_DE_EXPOSTO` | nó `Exposto` de `scenes/icaro/icaro.tscn` |
| mira anunciada do guarda | `MIRA_ANUNCIADA` | `scripts/inimigos/guarda.gd` |
| paisagem de Creta e parallax | `PAISAGEM_DE_CRETA`, `PARALLAX_DO_FUNDO` | `assets/shaders/paisagem_de_creta.gdshader` |
| tutorial (refazer: `REFAZER_TUTORIAL`) | `TUTORIAL` | `scripts/hud/tutorial_na_tela.gd` |
| rastro do dash, penugem das asas | `RASTRO_DO_DASH`, `PENUGEM_DAS_ASAS` | `Efeitos.rastro_do_dash()`, `Efeitos.bater_de_asas()` |
| linha do fio e do gancho, zigue-zague do raio de Zeus | `LINHA_DO_FIO`, `RAIO_DE_ZEUS_VISIVEL` | `Efeitos.fio_de_ariadne()`, `Efeitos.raio()` |
| pena arrancada saindo voando | `PENA_ARRANCADA_VOANDO` | `Efeitos.pena_arrancada()` |
| "pop" na coleta do item | `POP_NA_COLETA` | `scripts/itens/item_de_poder.gd` |
| barra de tempo do poder | `BARRA_DO_PODER` | `scripts/hud/hud.gd` |
| recorde salvo e mostrado | `RECORDE` | `scripts/autoload/partida.gd` |
| marcas de altura no cenário | `MARCAS_DE_ALTURA` | `scripts/jogo/jogo.gd`, `scenes/efeitos/marca_de_altura.tscn` |
| faixa com o nome do cenário | `FAIXA_DO_CENARIO` | `scripts/hud/hud.gd` |
| aviso de "novo recorde!" | `AVISO_DE_NOVO_RECORDE` | `scripts/jogo/jogo.gd` |
| texto sobre a tela preta (**para o grupo aprovar**) | `TEXTO_NA_TELA_PRETA` | `scripts/autoload/telas.gd`, `Textos.tela_preta()` |
| frases do mito | `FRASES` | `scripts/textos.gd` |
| score em contagem animada | `CONTAGEM_DO_SCORE` | `scripts/hud/hud.gd` |
| créditos rolando | `CREDITOS_ROLANDO` | `scripts/telas/creditos.gd` |
| botões que respondem ao mouse | `BOTOES_VIVOS` | `scripts/interface/botao_vivo.gd` |
| título e Ícaro animados na tela inicial | `TELA_INICIAL_ANIMADA` | `scripts/telas/tela_inicial.gd` |
| música tema | `MUSICA` (volume em `VOLUME_DA_MUSICA`) | `scripts/autoload/sons.gd` |
| câmera lenta, clarão, sol crescendo e câmera que acompanha a queda na cutscene | `CAMERA_LENTA_NA_CUTSCENE` (1 = sem câmera lenta), `CLARAO_DO_SOL`, `SOL_CRESCE_NA_CUTSCENE`, `CAMERA_ACOMPANHA_A_QUEDA` | `scripts/cutscene/cutscene_final.gd` |

Os `.glb` que a equipe 3D mandar também ganham o toon e o contorno sozinhos: o estilo lê a cor e a
textura do material de cada peça. Malha com `material_override` fica com o material dela.

A antecipação e o tremor da câmera só deslocam a imagem: a altura da câmera que decide a queda e
gera as plataformas é a mesma com ou sem esses efeitos. Na cutscene, a câmera lenta faz a queda
durar `DURACAO_DA_CUTSCENE_FINAL / CAMERA_LENTA_NA_CUTSCENE` segundos reais, mais a frase final.

## Textos, fonte e tema

- **Textos:** todas as frases e rótulos do jogo estão em **`scripts/textos.gd`** (tela inicial,
  entrada de cada cenário, perto do sol, frase final, HUD, créditos, texto da tela preta). Edite
  ali. `FRASES = false` tira as frases do mito; o texto da tela preta tem o próprio liga/desliga,
  `TEXTO_NA_TELA_PRETA`.
- **Fonte:** Lilita One, de Juan Montoreano, licença SIL Open Font License 1.1
  (`assets/fonts/LilitaOne-Regular.ttf` e `assets/fonts/OFL.txt`). Veio do repositório
  `google/fonts` (pasta `ofl/lilitaone`, commit `b9f4a43`). Está nos créditos.
- **Tema da interface:** `assets/interface/tema.tres` (fonte, botões, barra). É o tema padrão do
  projeto; mude pelo editor do Godot.

## Onde fica o recorde

O recorde (melhor score, melhor altura e a altura da partida anterior) fica num arquivo do
computador de quem joga, `user://recorde.cfg`:

- Linux, Godot do Flathub: `~/.var/app/org.godotengine.Godot/data/godot/app_userdata/Icarus/recorde.cfg`
- Windows: `%APPDATA%\Godot\app_userdata\Icarus\recorde.cfg`

Apagar o arquivo zera o recorde. Os testes usam arquivos próprios e não mexem no recorde de quem
joga.

## Como trocar as peças provisórias

### Uma forma provisória por um modelo `.glb`

Todo elemento 3D tem um nó filho chamado **`Visual`** com a forma provisória. Trocar pela arte é
trocar só esse nó:

1. Exporte o modelo do Blender em `.glb` (G-015) e salve em `assets/models/` (ex.:
   `assets/models/plataforma_fixa.glb`).
2. Abra a cena do elemento (ex.: `scenes/plataformas/plataforma_fixa.tscn`).
3. Apague o nó `Visual`.
4. Arraste o `.glb` do painel FileSystem para a raiz da cena e renomeie o nó novo para `Visual`.
5. Salve a cena e rode o jogo.

A origem do modelo tem de ficar onde a forma provisória estava: **nos pés** de Ícaro e **no topo**
das plataformas. A colisão (nó `Colisao`) continua a mesma; se o modelo novo tiver outro tamanho,
ajuste também a forma dela.

As formas provisórias são `.glb` low poly feitos por script no Blender, em
`assets/models/_provisorio/`: as quatro plataformas (`plataforma_fixa.glb`, `plataforma_movel.glb`,
`plataforma_instavel.glb`, `plataforma_pula_pula.glb`), o inimigo genérico
(`inimigo_provisorio.glb`) e a flecha (`flecha_provisoria.glb`). O Ícaro provisório
(`icaro_provisorio.glb`) continua na pasta, mas nenhuma cena o usa mais.

### O modelo de Ícaro

Ícaro já usa o modelo feito por Guilherme Falcucci, `assets/models/icaro.glb`, no jogo, na
cutscene final e na tela inicial. As três usam a mesma cena, `scenes/icaro/modelo_do_icaro.tscn`
(script `scripts/icaro/modelo_do_icaro.gd`, classe `ModeloDoIcaro`): uma raiz `Node3D` sem escala
e, dentro dela, o `.glb` com o nome `Modelo`. **A escala e o deslocamento ficam só no `Transform`
desse `Modelo`**, para o modelo ter a altura da colisão (1,6) com os pés na origem. Se o modelo for
reexportado com outro tamanho ou outra origem, ajuste esse `Transform` nessa cena, e as três
acompanham.

Ele foge do passo a passo acima num ponto: o script de Ícaro mexe na escala e na rotação de
`Visual` (amassa/estica e inclinação), e a tela inicial balança o modelo. Por isso a raiz da cena
do modelo fica sem escala: no jogo e na cutscene ela é o nó `Visual`, na tela inicial é o nó
`Icaro`. Quem usa o modelo chama `tocar(clipe)`, que só troca de clipe quando o nome muda.

O código depende destes nomes do modelo:

- as animações `Parado`, `Andar`, `Subindo`, `Caindo` e `Planar` (G-027), no `AnimationPlayer` que
  o Godot cria ao importar. Elas tocam em loop (ligado por código em `modelo_do_icaro.gd`); no jogo,
  pela regra de `AnimacaoDoIcaro.clipe`, na cutscene `Caindo` e na tela inicial `Subindo`. A troca
  mistura os clipes por `TRANSICAO_ENTRE_CLIPES` segundos. Os clipes são gerados por script no
  Blender a partir do `.glb` original, com os pivôs da etapa 0 (roteiro fora do repositório, em
  `C:\Users\DarkOS\Dev\tests\icaro-clipes\clipes.py`, com `conferir.py` para medir e renderizar);
- as asas, cujo nome começa com `Asa_` (`Asa_Dir` e `Asa_Esq`): a cutscene final pinta essas malhas
  de cor de fogo. Com outros nomes, a cutscene roda, mas as asas não ficam cor de fogo.

Desde a etapa 0 do rework, cada peça animada (braços, pernas, cabeça, asas) gira em volta da junta
de verdade: ombro e quadril na média dos 10% de vértices mais altos do membro pendendo, pescoço nos
10% mais baixos da cabeça, base da asa nos 10% mais perto do centro do corpo, tudo medido na pose
em que o modelo foi feito. O lado esquerdo vem espelhado no modelo (escala negativa); a rotação dos
clipes é composta com esse espelhamento. Ao reexportar o `.glb`: trilhas NLA, sem a otimização que
apaga canais parados, e os mesmos nomes. Os testes `teste_modelo_do_icaro.gd` (troca de clipe sem
pulo de pose) e `teste_olhos_do_icaro.gd` (os dois olhos com as faces para fora) conferem o modelo
e dependem de mais três nomes: o nó `Modelo/AnimationPlayer` da cena do modelo, a peça `Braço_Dir`
e a malha `Olhos`. Um modelo novo sem esses nomes quebra só esses testes, não o jogo.

### A cor provisória do fundo por um PNG

Salve cada fundo (PNG, 1920×1080, G-022) em `assets/textures/` com exatamente este nome:

| Cenário | Arquivo |
|---|---|
| Terra (Creta) | `fundo_1_terra_creta.png` |
| Cidade | `fundo_2_cidade.png` |
| Subida para o céu | `fundo_3_subida_para_o_ceu.png` |
| Nuvens | `fundo_4_nuvens.png` |
| Céu | `fundo_5_ceu.png` |

O jogo usa o PNG quando ele existe e, quando não, um degradê provisório com a paleta do cenário
(`FUNDO_EM_CIMA` e `FUNDO_EMBAIXO` em `ajustes.gd`). Não precisa mudar código.

### Os sons: galeria, candidatos e som próprio

Desde G-027 cada ação tem uma pasta com candidatos, `assets/audio/sons/<ação>/`, e o jogo toca o
que Gabriel escolheu na **galeria de sons**; até haver escolha, toca o primeiro em ordem de nome.
A escolha fica num arquivo do projeto, `assets/audio/escolha_dos_sons.cfg` (texto, versionado; uma
linha `ação="arquivo"` por ação). Fonte e licença de cada candidato: `assets/audio/sons/fontes.cfg`
(a galeria mostra autor e licença) e a tabela de [`CREDITOS.md`](CREDITOS.md#efeitos-sonoros). As
ações estão em `NOMES`, em `scripts/autoload/sons.gd`, e o que cada uma faz tocar aparece na
galeria (`Textos.QUANDO_TOCA`). A música tema continua em `assets/audio/musica_tema.ogg`.

**Abrir a galeria:** rode o jogo pelo editor (F5) ou por `godot --path .`, comece a partida,
aperte **F1** e clique em **Galeria de sons**. Cada linha é uma ação: "Ouvir 1", "Ouvir 2"…
tocam os candidatos; "Escolher" grava a escolha e o jogo passa a usar aquele som na hora. Esc ou
"Fechar" volta ao menu de teste. A galeria só existe em build de debug; a escolha gravada vale
também no jogo exportado.

**Pôr um som próprio (FL Studio) no lugar de um candidato:**

1. Exporte do FL Studio em WAV 44,1 kHz (mono, se puder), curto e sem silêncio no começo.
2. Salve em `assets/audio/sons/<ação>/` com um nome que diga que é seu, por exemplo
   `assets/audio/sons/pulo/0_gabriel_pulo.wav` (`.ogg` e `.mp3` também servem). O `0_` põe o
   arquivo em primeiro, e ele passa a tocar enquanto a ação não tiver escolha.
3. Abra o projeto no editor do Godot (ou rode `godot --headless --path . --import`) para ele
   importar o arquivo e criar o `.import`.
4. Abra a galeria (F1), ouça e clique em "Escolher" no seu som.
5. Para tirar um candidato, apague o arquivo e o `.import` dele. Se ele era o escolhido, o jogo
   volta a tocar o primeiro da pasta.
6. Volume: os candidatos foram ajustados para conviver com a música a −16 LUFS (RMS da parte
   ativa entre −26 dBFS nos sons que repetem e −18 nos eventos, pico até −1,5 dBFS). Mantenha o
   seu numa faixa parecida; som próprio é autoral e não precisa de linha nova em `CREDITOS.md`
   além de "Gabriel (FL Studio), autoral".

Ação nova: crie a pasta com o nome, ponha o nome em `NOMES` de `sons.gd` e chame
`Sons.tocar("nome")` no código. Sem nenhum arquivo na pasta, o jogo fica em silêncio, sem erro.
`Sons.tocar_em_loop` e `Sons.parar_loop` servem ao som que repete (planar).

### As imagens dos itens de poder

O item de poder é 2D (G-017): um quadrado de frente para a câmera, com cor e letra provisórias
(V, P, E). Para usar um PNG, troque o nó `Visual` de `scenes/itens/item_de_poder.tscn` por um
`Sprite3D` com a imagem e **Billboard** ligado.

## Como rodar os testes

Dois testes, os dois sem janela. Cada um deve terminar com código 0.

```bash
# regras do jogo (score, poderes, contato, dificuldade, cenários, pedaços e alcance, modelo de Ícaro)
flatpak run org.godotengine.Godot --headless --path . --script res://scripts/testes/rodar_testes.gd

# fumaça: joga pelas cenas de verdade (tela inicial → jogo → céu → créditos → queda e reinício)
flatpak run org.godotengine.Godot --headless --path . --script res://scripts/testes/fumaca_fluxo.gd
```

No Windows, troque `flatpak run org.godotengine.Godot` pelo caminho do Godot, como no
[README](../README.md#para-quem-usa-o-terminal). Depois de criar um script novo com `class_name`, rode antes
`--headless --path . --import`.

Um teste de regra é uma função `teste_...` num arquivo `scripts/testes/teste_*.gd`. O executor
acha sozinho os arquivos novos.
