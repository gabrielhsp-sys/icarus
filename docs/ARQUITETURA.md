# Arquitetura do protótipo

Como o protótipo está montado e onde mexer para trocar cada peça. As formas, as cores e os números
são provisórios: a ideia é que a Arte, os Sons e o ajuste fino substituam uma peça de cada vez, sem
mexer no resto.

## Idioma do código

Nomes de arquivos, cenas, nós, variáveis e funções em **português, sem acento**, com as mesmas
palavras do README: `plataforma_pula_pula`, `plataforma_instavel`, `item_de_poder`,
`cutscene_final`, `tela_inicial`, `quadros_narrados`. Comentários em português normal. O que vem do Godot
(`CharacterBody3D`, `_physics_process`…) continua em inglês.

## Mapa das cenas

Cada elemento tem a sua cena, para duas pessoas não editarem a mesma cena ao mesmo tempo.

| Cena | O que é | Script |
|---|---|---|
| `scenes/telas/tela_inicial.tscn` | tela inicial com "Jogar", "Oficina", "Conquistas" e "Sair"; é a primeira cena do jogo | `scripts/telas/tela_inicial.gd` |
| `scenes/cutscene/abertura.tscn` | abertura (decisão L; refeita em 2026-11-17, G-069; ilustrada desde 2026-11-27, G-081): 8 quadros narrados (~69 s) sobre `QuadrosNarrados` (cena 2D, AnimationPlayer, camadas em Node2D, chaves com curva suave, MSAA 2D durante a cena); figuras de vaso desenhadas e paradas (`FiguraDeVaso`), cenário em silhueta (`SilhuetasDaAbertura`), texto sobre faixa escura; a máscara do Sol em 2D (`mascara_do_sol_2d.gdshader`); segurar para pular | `scripts/cutscene/abertura.gd` |
| `scenes/jogo/jogo.tscn` | a partida: junta Ícaro, câmera, plataformas, fundo e HUD, e decide o fim | `scripts/jogo/jogo.gd` |
| `scenes/icaro/icaro.tscn` | Ícaro: A e D, pulo no Espaço (regras em `ControleDoPulo`), dash, asas, planar, flechas | `scripts/icaro/icaro.gd` |
| `scenes/icaro/modelo_do_icaro.tscn` | o modelo de Ícaro (`icaro_novo.glb`, G-083) no tamanho da colisão, com as animações em loop; usado no jogo e na tela inicial (as cutscenes são 2D desde 2026-11-17) | `scripts/icaro/modelo_do_icaro.gd` |
| `scenes/plataformas/plataforma_fixa.tscn` | plataforma fixa | `scripts/plataformas/plataforma.gd` |
| `scenes/plataformas/plataforma_movel.tscn` | plataforma móvel (vai e volta) | `scripts/plataformas/plataforma_movel.gd` |
| `scenes/plataformas/plataforma_instavel.tscn` | plataforma instável (quebra depois de pisada) | `scripts/plataformas/plataforma_instavel.gd` |
| `scenes/plataformas/plataforma_pula_pula.tscn` | plataforma pula-pula (salto mais forte) | `scripts/plataformas/plataforma_pula_pula.gd` |
| `scenes/inimigos/inimigo.tscn` | inimigo genérico provisório | `scripts/inimigos/inimigo.gd` |
| `scenes/flecha/flecha.tscn` | flecha | `scripts/flecha/flecha.gd` |
| `scenes/itens/item_de_poder.tscn` | item de poder (velocidade, pulo alto ou escudo) | `scripts/itens/item_de_poder.gd` |
| `scenes/hud/hud.tscn` | HUD: score e poder ativo | `scripts/hud/hud.gd` |
| `scenes/fundo/fundo.tscn` | fundo 2D dos 5 cenários, com fade | `scripts/fundo/fundo.gd` |
| `scenes/chefe/batalha_do_sol.tscn` | batalha do Senhor do Sol (decisão E, G-059), depois do Céu, na mesma partida: arena de chão firme com duas colunas, eclipse, fases mãos → máscara → coração → ascensão → alto, supernova; decide o final pelas relíquias. Regras em `scripts/logica/chefe_sol.gd`; o corpo e as partes em `senhor_do_sol.gd` e `parte_do_sol.gd` (desenho: `assets/shaders/senhor_do_sol.gdshader`); os ataques em `ataques_do_sol.gd` (leque, lanças com `RaioDoCeu`, raio da morte com `SombrasDoRaio`, Olhos do Sol, orbes em `Cometa`, feixes girando com `RaioDeLuz`) | `scripts/chefe/batalha_do_sol.gd` |
| `scenes/chefe/luz_e_sombra.tscn` | Luz e Sombra, só no chefe (G-030): a luz do Sol, o rumo do Sol (nuvem de Poseidon, escudo de bronze) e o fundo de luz e sombra, que some no eclipse; desde a decisão E o "olhar do Sol" não é mais ataque: a sombra que vale é a das coberturas contra o raio da morte | `scripts/chefe/luz_e_sombra.gd` |
| `scenes/cutscene/cutscene_final.tscn` | final verdadeiro (2026-11-17, G-068): cutscene 2D em 4 quadros (o mito), depois os créditos rolando sobre o último quadro, com o score; "Voltar ao início" | `scripts/cutscene/final_em_quadros.gd` (`tipo = "mito"`) |
| `scenes/cutscene/voo_livre.tscn` | final secreto (G-050; 2D desde 2026-11-17, G-068): 3 quadros das asas de ouro, créditos rolando sobre o último | `scripts/cutscene/final_em_quadros.gd` (`tipo = "asas_de_ouro"`) |
| `scenes/telas/fim_de_partida.tscn` | ao morrer: altura, recorde, penas douradas e conquistas da partida; jogar de novo, Oficina ou início | `scripts/telas/fim_de_partida.gd` (base `scripts/interface/tela_de_ceramica.gd`) |
| `scenes/telas/oficina.tscn` | Oficina de Dédalo: melhorias permanentes com penas douradas (G-047) | `scripts/telas/oficina_na_tela.gd` |
| `scenes/telas/conquistas.tscn` | as 12 conquistas, ganhas e por ganhar (G-048) | `scripts/telas/conquistas_na_tela.gd` |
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

### Sessão de 2026-11-27 (Ícaro de `d4bf62e`, final real, voo atrás, pena, ilustrações): onde fica cada coisa nova

- **Ícaro** (G-077): volta o de `d4bf62e` inteiro; ver "O modelo de Ícaro" abaixo. `ArcoDoIcaro` e
  `icaro_animado.glb` ficam no repositório, fora de uso.
- **Final pelo caminho real** (G-078): fumaça `_voo_de_ouro_pelo_caminho_real` (modo rápido
  `fumaca_fluxo.gd -- final_real`), sem F1 nem `reliquias_para_teste`.
- **Voo de Ouro na vertical** (G-084, G-085; a câmera atrás de G-079 saiu): regra em `VooDeOuro`
  (`scripts/logica/voo_de_ouro.gd`: `avancar(delta, lado)` → eventos `onda`, `empurrou`, `chegou`;
  `soltar_onda`, `proxima_onda`, `onda_acerta`; a faixa é `VooDeOuro.Onda`), teste
  `teste_voo_de_ouro.gd`; cena em `BatalhaDoSol._passo_do_voo`, `_soltar_faixa`, `_malha_da_faixa`
  (`voo`, `empurroes_no_voo`); câmera em `CameraDaSubida.no_voo`; visual em `Icaro._voar` (de costas,
  `Subindo` mais rápido por `ModeloDoIcaro.tocar(clipe, velocidade)`), lado em `Icaro.lado_do_voo`.
- **Clarão sem as relíquias** (G-086): `Telas.trocar_com_clarao` (e `Telas.cortina()`, que a fumaça lê),
  chamado por `BatalhaDoSol._terminar_com_clarao`; `TEMPO_DO_CLARAO`, `CLARAO_SEGURA`, `CLARAO_SAINDO`.
- **Pena recuperável** (G-080): relógio `PenaPerdida` (teste `teste_pena_perdida.gd`); cena
  `scenes/itens/pena_recuperavel.tscn` (`PenaRecuperavel`, herda de `PenaSolta`), solta por
  `Icaro._soltar_a_pena` quando uma pena sai de verdade; halo em `PenaSolta._por_o_halo`.
- **Cutscenes ilustradas** (G-081): imagens em `assets/interface/cutscenes/<quadro>.jpg` (importadas
  em WebP com perda, 1920 px, mipmaps); `QuadrosNarrados.ilustracao(q)` e `_montar_ilustracao`; a
  chave `"imagem"` em cada quadro de `abertura.gd` e `final_em_quadros.gd` (`QUADRO_DOS_CREDITOS`);
  sem a imagem, as silhuetas.
- **Captura**: `captura_de_telas.gd -- movimento|pena <pasta>` e `-- cutscene <pasta> abertura|mito|ouro`.

### Sessão de 2026-11-26 (Ícaro animado, escudo, Voo de Ouro): onde fica cada coisa nova

- **Ícaro animado** (G-070, G-073): ver "O modelo de Ícaro" abaixo; `scripts/logica/arco_do_icaro.gd`.
- **Escudo do guarda** (G-071, G-075): montado em `Guarda._montar_escudo` (disco, umbo e aro com as
  cores da `Paleta`), posto a cada quadro em `_posicionar_escudo` do lado em que o modelo olha;
  `VidaDoInimigo.bloqueia` (a mesma regra de G-027) é perguntado pela `Flecha` antes do dano, e a
  flecha quica (`Flecha.quique`, `_quicar`); ícone `assets/shaders/icone_do_escudo.gdshader`. Teste
  `teste_escudo_do_guarda.gd`; a fumaça confere o quique e a dica.
- **Dicas na hora** (G-075, G-076): `TutorialNaTela.DICAS_NA_HORA` ("escudo" quando um guarda com
  escudo entra na tela; "voar" quando o voo de ouro começa): passam na frente, ficam guardadas ao
  aparecer, somem em `TEMPO_DA_DICA_NA_HORA`. Desenho "escudo" em `TeclaDeCeramica`.
- **Voo de Ouro** (G-072, G-076): regra em `ChefeSol` (`Fase.VOO_DE_OURO`, `tocou_o_coracao`,
  `icaro_pode_morrer`); cena em `BatalhaDoSol._comecar_o_voo_de_ouro`, `_girar_reliquias`,
  `_passo_do_voo`, `_soltar_onda`; voo em `Icaro.voar_livre`, `_voar`, `empurrar`; asas em
  `ModeloDoIcaro.asas_de_ouro`. Ações `voar_esquerda/direita/cima/baixo` (WASD e setas) em
  `project.godot`. Números na seção "Voo de Ouro" de `ajustes.gd`.
- **Captura e sondas**: `captura_de_telas.gd -- icaro|fps|voo <pasta>`; `sonda_do_chefe.gd -- atento
  reliquias=3` segue além da supernova e voa até o coração (tempo do voo, golpes no voo).

### Sessão de 2026-11-17 (visual integrado): onde fica cada coisa nova

- **Senhor do Sol integrado ao céu** (G-064): cada `ParteDoSol` tem duas malhas: a matéria
  (`assets/shaders/senhor_do_sol.gdshader`, mistura alfa, névoa, `tinta` do eclipse) e a luz
  (`senhor_do_sol_luz.gdshader`, aditiva em HDR para o bloom da cena; some em círculo antes da
  borda); o desenho comum fica em `senhor_do_sol.gdshaderinc`. Números: `ENERGIA_DA_LUZ_DO_SOL`,
  `TINTA_DO_ECLIPSE`. "Menos clarões" reduz a luz (`Efeitos.forca_do_flash`).
- **Aviso na fonte** (G-063): `AtaquesDoSol` não cria mais `AvisoDeAtaque`; a parte acende
  (`ParteDoSol.avisar`) e o som sobe de tom (`Sons.tocar_subindo`, `TOM_NO_COMECO_DO_AVISO`,
  `TOM_NO_FIM_DO_AVISO`). `AtaquesDoSol.miras_avisadas()` diz para onde a fonte acesa mira (o robô lê).
- **Chuva de raios** (G-065): `RaioDoCeu` volta ao `RaioDeLuz` de `34a3e5c`, de cima a baixo da tela
  (`RaioDoCeu.extensao`, com teste); `RaioDeLuz.apagar` apaga sem nascer de novo.
- **Raio de Zeus da subida** (G-065): `scripts/efeitos/relampago.gd` (`Relampago.cair`,
  `Relampago.avisar`), shaders `relampago`, `nuvem_de_tempestade`, `faiscas`; o tronco consome os
  mesmos 14 sorteios do raio antigo (a subida não muda). `NUVEM_DO_RAIO_ACIMA_DE_ICARO`.
- **Corrente de vento** (G-065): riscos como os da ventania (`riscos_de_vento.gdshader` e as
  partículas de sempre, com a mesma quantidade, vida e velocidade mínima).
- **Câmera da arena** (G-066): `CameraDaSubida.na_arena`, `piso`, `passo_na_arena`;
  `DISTANCIA_DA_CAMERA_NA_ARENA`, `MARGEM_DO_CHAO_NA_ARENA`; teste `teste_camera_da_arena.gd`.
- **Feixes em janelas** (G-067): `scripts/logica/feixes_do_sol.gd` (`FeixesDoSol`: ciclo aviso →
  aceso → apagado, ângulo que deixa um lugar seguro a um pulo); `FEIXES_ACESOS`, `FEIXES_APAGADOS`,
  `ESPERA_DOS_FEIXES`, `PONTA_DO_AVISO_DOS_FEIXES`, `FOLGA_DOS_FEIXES`; teste `teste_feixes_do_sol.gd`.
- **Cutscenes 2D** (G-068, G-069): `scripts/cutscene/quadros_narrados.gd` (a base),
  `figura_de_vaso.gd` (as poses), `silhuetas_da_abertura.gd` (os cenários), `final_em_quadros.gd`
  (os dois finais) e `abertura.gd`. O modelo 3D de Ícaro não entra em nenhuma.
- **Narração** (G-087): descartada por Gabriel em 2026-12-02; o módulo saiu e as cutscenes ficam só
  com texto e música (trilha da abertura "Crusade", dos finais "Ending Scene").
- **Fim dos finais** (G-089): `FinalEmQuadros.etapa` vai de `quadros` a `pontuacao` (o cartão) e a
  `creditos` (`CreditosDoJogo.blocos()`, só o grupo); `TEMPO_DO_CARTAO_DA_PONTUACAO`,
  `TEMPO_ANTES_DO_VOLTAR`, `TROCA_NOS_CREDITOS`.
- **Captura**: `captura_de_telas.gd -- visual <pasta> [grupo]` grava os 12 itens em sequências.

### Sessão de 2026-11-16 (decisões A–L): onde fica cada coisa nova

- **Linha de mira** (decisão F, G-058): `scripts/logica/ponta_da_linha.gd` (`PontaDaLinha`: a ponta
  segue o alvo suave, sem salto; na trava desliza ao ponto do golpe), desenho em
  `assets/shaders/aviso_de_ataque.gdshader` (fio fino dourado, branco na trava).
- **Chuva de raios** (decisão G): `scripts/efeitos/raio_do_ceu.gd` (`RaioDoCeu`: brilho no alto, fio
  branco, raio que acompanha o topo da câmera; geometria com teste).
- **Bolas de fogo** (decisão H): `scripts/efeitos/cometa.gd` + `assets/shaders/cometa.gdshader`.
- **Chão firme** (bloco 2/4): camada de física 7 `chao_firme`; `Icaro.CAMADA_DO_CHAO_FIRME` segura Ícaro
  mesmo logo depois do dano (as plataformas comuns deixam passar).
- **Acessibilidade** (decisões I e K, G-060): `scripts/interface/` (`IconesDeEntrada`, `IconeDeTecla`,
  `JanelaDeCeramica`, `ComoJogar`, `PainelDeOpcoes`, `JanelaDeOpcoes`); ícones em
  `assets/interface/teclas/`; pulo automático em `ControleDoPulo.pulo_automatico`.
- **Dificuldade** (decisão J, G-061): `scripts/logica/modo_de_dificuldade.gd`; `Partida.modo`, lido em
  `nova_partida` de `Sons.opcoes.dificuldade`; as sondas fixam com `modo=facil|normal|dificil`.
- **Sondas**: compare a subida com **uma semente por processo** (rodar `1 2 3` num processo só deixa
  estado de uma batalha para a outra e muda golpes e segundos).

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
(oferta e compra). Do bloco 5: `chefe_sol.gd` (atos, ataques sorteados, supernova, laje que some),
`finais.gd` (o final pelas relíquias), `oficina.gd` (penas douradas e melhorias, em
`user://oficina.cfg`), `conquistas.gd` e `feitos.gd` (as conquistas e o que a partida fez, em
`user://conquistas.cfg`).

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
4. monte o `.zip` com o `Icarus.exe` e o `docs/LEIAME.txt`.

O preset (`export_presets.cfg`) faz build de release, um `.exe` só (PCK embutido), sem janela de
console, com o ícone `assets/interface/icone/icarus.ico` (`modify_resources`: o Godot 4.7.2 grava o
ícone sem `rcedit`), e deixa de fora `scripts/testes/`, `assets/models/icaro.glb` (só o oráculo de
`teste_icaro_novo`) e `assets/models/icaro_animado.glb` (G-090). O menu F1 só existe em build de
debug. O `.exe` não tem assinatura. A janela e a barra de tarefas usam `config/icon` e
`config/windows_native_icon` do `project.godot`.

Vídeo: Forward+ (Vulkan no Windows). Sem Vulkan nem Direct3D 12, o Godot cai para o OpenGL 3.3
(`rendering_device/fallback_to_opengl3`, ligado). Teste: `Icarus.exe --rendering-driver opengl3`.
No OpenGL (Compatibility) o jogo roda; a arena do chefe perde o brilho e o céu escuro (fica branco).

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
| luz, luz ambiente, névoa e partículas que mudam com a altura (cores em `scripts/paleta.gd`) | `PALETA_POR_CENARIO` | `scripts/efeitos/ambiente_da_subida.gd` |
| sombra simples do mundo (um mapa só, ortogonal) | `SOMBRAS_DO_MUNDO` | `scripts/efeitos/ambiente_da_subida.gd` |
| cenário 3D de enfeite atrás do jogo | `CENARIO_DE_FUNDO` | `scripts/jogo/cenario_de_fundo.gd` |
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
| tremor de tela (dano e quebra) | `TREMOR_DE_TELA`; mais fraco: "Menos tremor de tela" no menu de pausa (ou `REDUZIR_TREMOR_DE_TELA`) | `scripts/jogo/camera_da_subida.gd`, `Efeitos.tremer()` |
| campo de visão maior no impulso | `FOV_NO_IMPULSO` | `scripts/jogo/camera_da_subida.gd` |
| rastro na flecha | `RASTRO_NA_FLECHA` | nó `Rastro` de `scenes/flecha/flecha.tscn` |
| hit stop no acerto | `HIT_STOP` | `Efeitos.hit_stop()` |
| inimigo estoura em partículas | `ESTOURO_DO_INIMIGO` | `scripts/inimigos/inimigo.gd` |
| flash vermelho no dano | `FLASH_DE_DANO`; mais fraco: "Menos clarões" no menu de pausa (ou `REDUZIR_FLASHES`) | `scripts/efeitos/vinheta.gd` |
| "+1" flutuando ao repor uma pena | `NUMERO_FLUTUANTE` | `Efeitos.numero_flutuante()` |
| raios de luz no fundo de luz e sombra | `RAIOS_DE_LUZ` (força em `FORCA_DOS_RAIOS_DE_LUZ`) | `assets/shaders/luz_e_sombra.gdshader` |
| tela dourada no aviso do Sol | `AVISO_DOURADO` | `assets/shaders/aviso_do_sol.gdshader` |
| clarão e bloom na explosão do Sol (só no chefe) | `CLARAO_DA_EXPLOSAO`, `BLOOM_NA_EXPLOSAO` | `scripts/chefe/luz_e_sombra.gd` |
| sol sobre Ícaro quando ele está exposto | `ICONE_DE_EXPOSTO` | nó `Exposto` de `scenes/icaro/icaro.tscn` |
| aviso de ataque (linha, faixa do grifo, trava visível) | `MIRA_ANUNCIADA` | `scripts/logica/linha_de_aviso.gd`, `scripts/efeitos/aviso_de_ataque.gd` |
| parallax das camadas do fundo | `PARALLAX_DO_FUNDO` | `assets/shaders/ceu_por_altura.gdshader` |
| tutorial (refazer: `REFAZER_TUTORIAL`) | `TUTORIAL` | `scripts/hud/tutorial_na_tela.gd` |
| rastro do dash, penugem das asas | `RASTRO_DO_DASH`, `PENUGEM_DAS_ASAS` | `Efeitos.rastro_do_dash()`, `Efeitos.bater_de_asas()` |
| linha do fio e do gancho; o relâmpago da tempestade, a chuva e os raios do chefe | `LINHA_DO_FIO`, `RAIO_DE_ZEUS_VISIVEL` | `Efeitos.fio_de_ariadne()`, `Relampago`, `RaioDoCeu`, `RaioDeLuz` (o zigue-zague de `Efeitos.raio()` fica para a flecha de Zeus) |
| cutscenes (abertura e finais): câmera e parallax, partículas, suavização (MSAA 2D) | `MOVIMENTO_NAS_CUTSCENES`, `PARTICULAS_NAS_CUTSCENES`, `SUAVIZAR_AS_CUTSCENES` | `scripts/cutscene/quadros_narrados.gd` |
| ilustrações nas cutscenes (sem elas, as silhuetas) | `ILUSTRACOES_NAS_CUTSCENES` | `scripts/cutscene/quadros_narrados.gd` |
| faixa de luz que atravessa cada ilustração | `VARREDURA_DE_LUZ` (0 desliga) | `scripts/cutscene/quadros_narrados.gd` |
| halo escuro atrás da pena solta e da recuperável | `HALO_NA_PENA` | `PenaSolta._por_o_halo()` |
| "pop" na coleta do item | `POP_NA_COLETA` | `scripts/itens/item_de_poder.gd` |
| barra de tempo do poder | `BARRA_DO_PODER` | `scripts/hud/hud.gd` |
| recorde salvo e mostrado | `RECORDE` | `scripts/autoload/partida.gd` |
| marcas de altura no cenário | `MARCAS_DE_ALTURA` | `scripts/jogo/jogo.gd`, `scenes/efeitos/marca_de_altura.tscn` |
| faixa com o nome do cenário | `FAIXA_DO_CENARIO` | `scripts/hud/hud.gd` |
| aviso de "novo recorde!" | `AVISO_DE_NOVO_RECORDE` | `scripts/jogo/jogo.gd` |
| texto sobre a tela preta (**para o grupo aprovar**) | `TEXTO_NA_TELA_PRETA` | `scripts/autoload/telas.gd`, `Textos.tela_preta()` |
| frases do mito | `FRASES` | `scripts/textos.gd` |
| score em contagem animada | `CONTAGEM_DO_SCORE` | `scripts/hud/hud.gd` |
| botões que respondem ao mouse | `BOTOES_VIVOS` | `scripts/interface/botao_vivo.gd` |
| título e Ícaro animados na tela inicial | `TELA_INICIAL_ANIMADA` | `scripts/telas/tela_inicial.gd` |
| ícone de escudo sobre o guarda com escudo | `ICONE_DO_ESCUDO` | `scripts/inimigos/guarda.gd` |
| aro do escudo do guarda pulsando | `BRILHO_DO_ESCUDO` | `scripts/inimigos/guarda.gd` |
| faíscas da flecha no escudo do guarda | `FAISCAS_NO_ESCUDO` | `scripts/inimigos/guarda.gd` |
| luz e faíscas das asas de ouro | `FAISCAS_DAS_ASAS_DE_OURO` | `scripts/icaro/modelo_do_icaro.gd` |
| luz das relíquias girando no voo de ouro | `LUZ_DAS_RELIQUIAS` | `scripts/chefe/batalha_do_sol.gd` |
| música tema | `MUSICA` (volume em `VOLUME_DA_MUSICA`) | `scripts/autoload/sons.gd` |
| créditos dos finais subindo (velocidade) | `VELOCIDADE_DOS_CREDITOS`; tempos dos quadros em `TEMPOS_DO_FINAL_DO_MITO`, `TEMPOS_DO_FINAL_DAS_ASAS` | `scripts/cutscene/final_em_quadros.gd` |

Os `.glb` que a equipe 3D mandar também ganham o toon e o contorno sozinhos: o estilo lê a cor e a
textura do material de cada peça. Malha com `material_override` fica com o material dela.

A antecipação e o tremor da câmera só deslocam a imagem: a altura da câmera que decide a queda e
gera as plataformas é a mesma com ou sem esses efeitos. Na arena do Senhor do Sol a câmera não segue
a altura de Ícaro: enquadra pelo piso (`CameraDaSubida.passo_na_arena`, G-066).

## Textos, fonte e tema

- **Textos:** todas as frases e rótulos do jogo estão em **`scripts/textos.gd`** (tela inicial,
  entrada de cada cenário, perto do sol, frase final, HUD, créditos, texto da tela preta). Edite
  ali. `FRASES = false` tira as frases do mito; o texto da tela preta tem o próprio liga/desliga,
  `TEXTO_NA_TELA_PRETA`.
- **Cores:** todas em **`scripts/paleta.gd`** (G-031): terracota, mármore, azul do Egeu, dourado e
  os tons de apoio; o céu por altura; as cores da interface. Os modelos seguem a paleta pelo NOME
  do material (`"marmore"`, `"bronze"`…): `EstiloToon` pinta pelo nome, a cor não fica no `.glb`.
- **Fontes:** Cinzel (títulos e botões) e Alegreya Sans (texto), as duas SIL Open Font License 1.1
  (`assets/fonts/`, com os dois `*-OFL.txt`), do repositório `google/fonts` (pastas `ofl/cinzel` e
  `ofl/alegreyasans`, commit `3dd7884`). A Lilita One saiu com o estilo cartum.
- **Tema da interface:** montado por código em `scripts/interface/tema_do_jogo.gd`, a partir da
  Paleta, e fundido no tema padrão do motor pelo autoload `Telas` (assim vale também nos
  `CanvasLayer`). Só há seis tamanhos de fonte: `LEGENDA` 28, `TEXTO` 34, `DESTAQUE` 42,
  `SUBTITULO` 56, `TITULO` 76 e `GIGANTE` 128. Painéis: `scripts/interface/painel_de_ceramica.gd`.
  Variações de tipo: `Titulo`, `Tinta`, `TintaDeTitulo`, `BotaoPequeno`.
- **Onde cada coisa aparece na tela:** em cima à esquerda, penas, carretel, relíquias, dracmas,
  altura, bênçãos e poder; em cima ao centro, a faixa da fase e os avisos, um de cada vez; embaixo
  à esquerda, as engenhocas (só as que Ícaro tem); no rodapé, o tutorial. O meio fica livre.

## Onde fica o recorde

O recorde (melhor score, melhor altura e a altura da partida anterior) fica num arquivo do
computador de quem joga, `user://recorde.cfg`:

- Linux, Godot do Flathub: `~/.var/app/org.godotengine.Godot/data/godot/app_userdata/Icarus/recorde.cfg`
- Windows: `%APPDATA%\Godot\app_userdata\Icarus\recorde.cfg`

Apagar o arquivo zera o recorde. Na mesma pasta ficam `tutorial.cfg`, `reliquias.cfg`,
`oficina.cfg`, `conquistas.cfg` e `opcoes.cfg`. Os testes, as sondas e a captura de telas usam
arquivos próprios e não mexem nos de quem joga: chamam `Partida.usar_arquivos_de_teste(prefixo)`
(ou, na fumaça e na captura, um `usar_arquivo_*` por arquivo). Save novo entra nessa função.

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

Desde G-031 os modelos do jogo ficam em `assets/models/grecia/` (27 `.glb` low poly feitos por
script no Blender para o projeto: plataformas, inimigos, itens, cenário e o elmo do guarda), mais
`assets/models/icaro.glb` (Guilherme Falcucci) e, em `assets/models/creta/`, o guarda e o baú da
Kenney (CC0). O roteiro que os gera fica fora do repositório (`docs/CREDITOS.md`). Um modelo novo
segue a paleta se os materiais dele tiverem o nome de uma cor de `Paleta.MATERIAIS`. Para tirar
fotos do jogo sem mão humana e comparar antes e depois:
`godot --path . --resolution 1280x720 --script res://scripts/testes/captura_de_telas.gd -- fases <pasta>`
(modos `linha`, `fases`, `interface`, `medir` e `troca`; uma instância do Godot de cada vez).

### O modelo de Ícaro

Desde 2026-11-28 (G-083) Ícaro é o modelo novo de Gabriel (`Icaro.blend` de 27/11) com os clipes de
`d4bf62e` convertidos para o repouso dele: `assets/models/icaro_novo.glb`, 31 malhas: 8 peças sob
`Corpo` (as que os clipes animam) e os acessórios presos nelas. Fonte e o script que gera o `.glb`
(Blender em background): `assets/models/fontes/` (com `.gdignore`, o Godot não importa o `.blend`). O
`preparar_icaro_novo.py` é o único `.py` do repositório: ferramenta de asset do Blender, não código do jogo
(a regra 7 do `CLAUDE.md` fala dos scripts do jogo); deixá-lo ao lado da fonte é **PROPOSTA** para Gabriel.
Antes (G-077) era o `assets/models/icaro.glb` (Guilherme Falcucci), 15 malhas em peças sob `Corpo`, com os 5 clipes `Parado`, `Andar`, `Subindo`, `Caindo` e
`Planar` (animação das peças, não de esqueleto), no jogo, na tela inicial (em `Parado`) e no Voo de
Ouro. A cena `scenes/icaro/modelo_do_icaro.tscn` (classe `ModeloDoIcaro`) tem a raiz `Node3D` sem
escala e, dentro, o `.glb` com o nome `Modelo`; **a escala (0,298) e o deslocamento ficam só no
`Transform` desse `Modelo`**, para 1,6 m com os pés na origem. O clipe vem de `AnimacaoDoIcaro.clipe`
(no chão, Parado ou Andar; no ar, Subindo ou Caindo; planando, Planar), por `ModeloDoIcaro.tocar`,
que mistura os clipes por `TRANSICAO_ENTRE_CLIPES` (a mistura parte do `RESET` da biblioteca,
`assets/models/icaro_novo_reset.tres`, o primeiro quadro do `Parado`: sem ele o braço e a perna
esquerdos davam a volta na troca de direção, G-096; se o `.glb` mudar, rode
`scripts/testes/gerar_reset_do_icaro.gd`); no voo de ouro, `Subindo` em `ASAS_BATENDO_NO_VOO`
de velocidade. O script de Ícaro mexe na escala e na rotação de `Visual` (amassa/estica, inclinação e
virada), nunca nas peças. O arco: segurar o clique solta uma flecha a cada `INTERVALO_ENTRE_FLECHAS`
(a Oficina encurta); a fumaça mede 4 flechas em 0,9 s.

O `icaro.glb` fica no repositório como oráculo de `teste_icaro_novo` (os clipes do modelo novo têm de
ser o mesmo movimento) e o `icaro_animado.glb` (G-070), fora de uso; os dois ficam fora do `.exe`. Como
os clipes foram convertidos e por que partes saíam pretas: G-083 e G-077 em `DECISIONS.md`.

### O fundo: um shader só, por altura

Desde G-031 não há mais um fundo por fase nem os cinco nomes de PNG (que nunca chegaram a existir).
O fundo é um shader, `assets/shaders/ceu_por_altura.gdshader`, posto por `scripts/fundo/fundo.gd`:
o céu é um degradê que muda com a altura (cinco paradas de cor em `Paleta.CEU_NO_ALTO`,
`CEU_NO_MEIO` e `CEU_NO_HORIZONTE`, uma no meio de cada fase) e as camadas da paisagem ficam presas
ao mundo, cada uma com o seu parallax: o chão de Creta, o mar Egeu com ilhas, as montanhas, o flanco
do Olimpo com terraços de templos, o mar de nuvens e as nuvens de perto. Para mudar uma cor, mexa em
`scripts/paleta.gd`; para mudar uma camada, no shader. A tela inicial usa o mesmo fundo, parado
(`altura_fixa`). Atrás do plano do jogo há ainda o cenário 3D de enfeite,
`scripts/jogo/cenario_de_fundo.gd` (rochedos com oliveiras, ciprestes, colunas, templos e nuvens):
não colide, não tem contorno e não projeta sombra; desliga com `CENARIO_DE_FUNDO`.

### Os sons: galeria, candidatos e som próprio

Desde G-027 cada ação tem uma pasta com candidatos, `assets/audio/sons/<ação>/`, e o jogo toca o
que Gabriel escolheu na **galeria de sons**; até haver escolha, toca o primeiro em ordem de nome.
A escolha fica num arquivo do projeto, `assets/audio/escolha_dos_sons.cfg` (texto, versionado; uma
linha `ação="arquivo"` por ação). Fonte e licença de cada candidato: `assets/audio/sons/fontes.cfg`
(a galeria mostra autor e licença) e a tabela de [`CREDITOS.md`](CREDITOS.md#efeitos-sonoros). As
ações estão em `NOMES`, em `scripts/autoload/sons.gd`, e o que cada uma faz tocar aparece na
galeria (`Textos.QUANDO_TOCA`). A música tema continua em `assets/audio/musica_tema.ogg` e toca no
menu e no jogo; a abertura e os finais tocam as trilhas `trilha_abertura` e `trilha_finais` (G-088),
que têm candidatas na galeria como os sons (`Sons.tocar_trilha`).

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

# fumaça: joga pelas cenas de verdade (tela inicial → abertura → jogo → céu → chefe → final verdadeiro
# → créditos → Oficina e Conquistas → queda e fim de partida → final secreto pelo F1 → final de ouro
# pelo caminho real; "-- combate" só o combate, "-- final_real" só o final pelo caminho real)
flatpak run org.godotengine.Godot --headless --path . --script res://scripts/testes/fumaca_fluxo.gd
```

No Windows, troque `flatpak run org.godotengine.Godot` pelo caminho do Godot, como no
[README](../README.md#para-quem-usa-o-terminal). Depois de criar um script novo com `class_name`, rode antes
`--headless --path . --import`.

Um teste de regra é uma função `teste_...` num arquivo `scripts/testes/teste_*.gd`. O executor
acha sozinho os arquivos novos.
