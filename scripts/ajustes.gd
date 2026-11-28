class_name Ajustes
extends RefCounted
## Todos os números de ajuste da jogabilidade ficam aqui. São valores iniciais da
## Programação, feitos para testar e mudar: altere, rode o jogo (F5) e veja. Distâncias em
## metros (1 unidade = 1 metro, G-015), tempos em segundos, velocidades em metros por segundo.
## As animações provisórias (plataforma quebrando, pula-pula, Ícaro piscando, cutscene) têm
## os números no próprio script, porque vão ser trocadas pela arte.
##
## BOTÕES DE DIFICULDADE (G-028). Meta: quem joga bem chega ao céu lá pela 3ª a 5ª partida.
## Mexa primeiro, nesta ordem (o efeito de cada um em docs/REWORK.md, Dificuldade):
##   1. INIMIGOS_POR_PEDACO            quantos inimigos cada pedaço recebe, por fase
##   2. TEMPO_DO_AVISO_DOS_VOADORES, TEMPO_DO_AVISO_DO_GRIFO   quanto tempo para reagir
##   3. PENAS_NO_COMECO, CHANCE_DE_PENA_SOLTA   quantos golpes cabem numa partida
##   4. CHANCE_DE_ELITE_POR_FASE, VIDA_DA_ELITE  quanto a elite aparece e aguenta
##   5. LARGURA_DAS_PLATAFORMAS_POR_FASE        tamanho das plataformas (os pedaços conferem o alcance)
## Até G-029 havia mais um botão, o intervalo do olhar do Sol por fase: saiu com G-030 (o olhar
## só existe no chefe) e NÃO foi compensado: a dificuldade está adiada (G-034).
## G-029, se os guardas ficarem difíceis demais: ANTECIPACAO_DA_MIRA, VELOCIDADE_DA_FLECHA_INIMIGA e
## RECARGA_DO_GUARDA (o efeito em docs/REWORK.md, Sonda do guarda).
## Para ver a direção de um ajuste: scripts/testes/sonda_de_dificuldade.gd (ARQUITETURA.md).

# --- Ícaro -----------------------------------------------------------------------------
const VELOCIDADE_LATERAL := 5.0          ## A e D (G-009): velocidade máxima para o lado
const ACELERACAO_LATERAL := 25.0         ## m/s² ao apertar A ou D: chega ao máximo em 0,2 s
const FRENAGEM_LATERAL := 30.0           ## m/s² ao soltar ou virar: para em menos de 0,2 s
const GRAVIDADE := 12.0
const VELOCIDADE_DO_SALTO := 9.0         ## Espaço segurado (G-027); altura ≈ v² / (2 × gravidade) ≈ 3,4 m, 1,5 s no ar
const CORTE_DO_PULO := 0.45              ## soltar o Espaço subindo multiplica a velocidade para cima por isto (pulo variável)
const TOLERANCIA_DA_BORDA := 0.1         ## segundos depois de sair da borda em que o Espaço ainda pula (coyote time, Celeste)
const TOLERANCIA_DO_POUSO := 0.12        ## o Espaço apertado até isto antes de pousar pula ao pousar (jump buffer, Celeste)
const LIMITE_LATERAL := 11.0             ## Ícaro não passa de -11 m a +11 m (bordas da tela)
const LIMIAR_DE_ANDAR := 0.3            ## m/s para o lado: abaixo disto, Ícaro no chão conta como parado (clipe Parado, sem passos)
const INTERVALO_DOS_PASSOS := 0.3      ## segundos entre um som de passo e o próximo, andando
const TRANSICAO_ENTRE_CLIPES := 0.12     ## segundos de mistura entre Subindo e Caindo; 0 = troca seca

# --- Dash, bater asas e planar (docs/REWORK.md, Movimento) ------------------------------
## Dash e bater asas: 1 de cada por pulo, recarregam ao pousar (carga de asa). Nenhum pedaço
## exige os dois: a regra de alcance (scripts/logica/alcance.gd) não conta com eles.
const DISTANCIA_DO_DASH := 3.0           ## Shift: metros para o lado, quase na horizontal
const TEMPO_DO_DASH := 0.18
const VELOCIDADE_DAS_ASAS := 6.0         ## novo toque no Espaço no ar: pulo extra, cerca de 1,5 m a mais
const VELOCIDADE_DE_PLANAR := 1.8        ## segurando um aperto feito no ar, já caindo: cai no máximo a esta velocidade
const LIMIAR_DO_TOQUE := 0.18            ## no ar, o aperto bate as asas na hora (G-028); segurado além disto, já caindo, plana

# --- Poderes (G-017) --------------------------------------------------------------------
const DURACAO_DOS_PODERES := {
	Poderes.Tipo.VELOCIDADE: 8.0,
	Poderes.Tipo.PULO_ALTO: 8.0,
	Poderes.Tipo.ESCUDO: 12.0,
}
const MULTIPLICADOR_DE_VELOCIDADE := 1.6 ## poder "velocidade": anda mais rápido para os lados
const MULTIPLICADOR_DO_PULO_ALTO := 1.3  ## poder "pulo alto": salto mais alto

# --- Plataformas (G-007) ----------------------------------------------------------------
const MULTIPLICADOR_DO_PULA_PULA := 1.7  ## a plataforma pula-pula dá um impulso maior
const TEMPO_PARA_QUEBRAR := 0.4          ## plataforma instável: tempo entre ser pisada e quebrar
const AMPLITUDE_DA_PLATAFORMA_MOVEL := 2.5  ## quanto a plataforma móvel anda para cada lado
## G-028. A desmoronável e a nuvem aguentam o bastante para correr e decolar da borda (a regra de
## alcance conta assim): não ponha menos que uns 0,6 s.
const TEMPO_PARA_DESMORONAR := 1.0       ## coluna que desmorona: treme isto depois de pisada e cai
const TEMPO_DA_NUVEM := 0.9              ## nuvem: desbota isto depois de pisada e some
const TEMPO_PARA_A_NUVEM_VOLTAR := 4.0
## Corrente de vento (Subida): empurra para cima enquanto Ícaro está nela.
const LARGURA_DA_CORRENTE := 2.0
const FORCA_DA_CORRENTE := 26.0          ## m/s² para cima (a gravidade é 12)
const VELOCIDADE_MAXIMA_NA_CORRENTE := 7.0
## Rajada lateral (Nuvens): calma, aviso, sopro, e de novo.
const INTERVALO_DA_RAJADA := 4.0
const TEMPO_DO_AVISO_DA_RAJADA := 1.2
const TEMPO_DO_SOPRO_DA_RAJADA := 1.5
const FORCA_DA_RAJADA := 4.0             ## m/s para o lado no auge do sopro (Ícaro anda a 5)
const ACELERACAO_DA_RAJADA := 10.0       ## m/s² com que o arrasto cresce e some

# --- Penas: a vida de Ícaro (G-026, docs/REWORK.md) ------------------------------------
const PENAS_NO_COMECO := 5               ## cada golpe arranca uma; sem nenhuma, a partida acaba
const CHANCE_DE_PENA_SOLTA := 0.5        ## cada lugar de pena solta de um pedaço recebe uma pena com esta chance

# --- Fio de Ariadne (docs/REWORK.md) -----------------------------------------------------
const CARRETEIS_NO_COMECO := 1           ## cada queda para fora da tela que o fio salva gasta um
const TEMPO_DO_FIO := 0.6                ## segundos do puxão de volta à última plataforma segura

# --- Engenhocas de Dédalo (docs/REWORK.md): Q e E, achadas em baús ----------------------
const BAUS_EM_CRETA := 2                 ## baús sorteados entre os lugares de baú dos pedaços de Creta
const RECARGA_DAS_ENGENHOCAS := {
	Engenhocas.Tipo.GANCHO: 5.0,
	Engenhocas.Tipo.ESCUDO_DE_BRONZE: 12.0,
	Engenhocas.Tipo.MOLA: 9.0,
	Engenhocas.Tipo.BONECO_DE_CERA: 14.0,
}
const DURACAO_DA_MOLA := 4.0             ## G-028: segundos da plataforma pula-pula portátil
const LARGURA_DA_MOLA := 1.6
const DURACAO_DO_BONECO := 5.0           ## G-028: segundos em que o boneco de cera atrai os inimigos
const ALCANCE_DO_BONECO := 16.0          ## inimigos a até isto do boneco miram nele
const ALCANCE_DO_GANCHO := 9.0           ## metros até a plataforma acima mais próxima na direção do mouse
const ABERTURA_DO_GANCHO := 50.0         ## graus para cada lado da direção do mouse
const TEMPO_DO_GANCHO := 0.35            ## segundos do puxão
const DURACAO_DO_ESCUDO_DE_BRONZE := 4.0 ## segundos de cobertura portátil sobre Ícaro (sombra, no chefe)
const ALTURA_DO_ESCUDO_DE_BRONZE := 2.4  ## metros acima dos pés de Ícaro
const LARGURA_DO_ESCUDO_DE_BRONZE := 1.8

# --- Guardas de Minos (Creta): arqueiros parados que atiram em quem está à vista --------------
## Meta (G-029): parado à vista de um guarda, Ícaro leva uma flechada em uns 1 s; quem se mexe ou
## põe uma cobertura no meio escapa (scripts/testes/sonda_do_guarda.gd mede). Inimigos por altura: tabela em docs/REWORK.md.
const ALCANCE_DO_GUARDA := 20.0          ## metros: mais longe que isto, o guarda não enxerga
const TEMPO_PARA_VER := 0.15             ## G-029: segundos vendo Ícaro até começar a mirar
const TEMPO_DE_MIRA := 0.6               ## segundos vendo Ícaro, com a linha vermelha, antes do disparo
const MEMORIA_DA_MIRA := 0.4             ## sem ver Ícaro por menos que isto, a mira só pausa; por mais, cancela
const RECARGA_DO_GUARDA := 1.2           ## segundos entre um disparo e a próxima mira
const ALTURA_DA_MIRA_DO_GUARDA := 1.15   ## metros acima dos pés de Ícaro (o peito) aonde o guarda mira
const FOLGA_DA_FLECHA_INIMIGA := 0.12    ## a visão do guarda conta esta espessura da flecha (não raspa em quina)
const GIRO_DO_GUARDA_COM_ESCUDO := 3.0  ## rad/s: vira devagar (meia volta em 1 s); passar por ele e atirar logo acerta as costas
const SUBIDA_DO_QUIQUE := 0.5           ## a flecha que bate no escudo volta subindo (direção + isto em y)
const VELOCIDADE_DO_QUIQUE := 0.45       ## fração da velocidade da flecha depois do quique
const TEMPO_DO_QUIQUE := 0.45            ## segundos que a flecha quicada ainda voa (não fere ninguém)
## O escudo do guarda (2026-11-26, decisão 3): grande, do lado que bloqueia, virado para a câmera.
const RAIO_DO_ESCUDO_DO_GUARDA := 0.55   ## antes 0,36
const ALTURA_DO_ESCUDO_DO_GUARDA := 0.85
const ESCUDO_A_FRENTE := 0.45            ## metros do centro do guarda para o lado em que ele olha
const ESCUDO_PERTO_DA_CAMERA := -0.05    ## z do escudo (o corpo do guarda fica em z = -0,4)
const ESCUDO_VIRADO_PARA_A_CAMERA := 0.9 ## quanto a face vira para a câmera (0 = de perfil, como era)
const FAISCAS_DO_ESCUDO := 18
const ALTURA_DO_ICONE_DO_ESCUDO := 3.05  ## acima dos pés do guarda (a barrinha fica em 2,15; a crista vai a ~2,8)
const TAMANHO_DO_ICONE_DO_ESCUDO := 0.9
const TEMPO_DA_DICA_NA_HORA := 4.0       ## a dica do escudo e a do voo de ouro somem sozinhas
const ANGULO_DO_ESCUDO := 45.0           ## graus acima da horizontal até onde o escudo bloqueia; de mais alto, passa
const TEMPO_DO_PISCAR_DO_INIMIGO := 0.3  ## o inimigo pisca a cada flechada
const ALCANCE_DA_SOMBRA_CONTRA_INIMIGOS := 6.0  ## G-029, G-035: só o que faz sombra a até isto, no caminho até o Sol, protege Ícaro; desde G-030 o inimigo é o chefe Sol
const TRAVA_DA_MIRA := 0.2                 ## G-029: nos últimos segundos do aviso, a linha vermelha para de seguir Ícaro; é a hora de sair da frente
const ANTECIPACAO_DA_MIRA := 0.6          ## G-029: 1 = a flecha vai onde Ícaro vai estar se seguir como está; 0 = onde ele está
const VELOCIDADE_DA_FLECHA_INIMIGA := 20.0
const DURACAO_DA_FLECHA_INIMIGA := 2.0

# --- Inimigos de cada fase (G-028, tabela em docs/REWORK.md) -------------------------------
const FLECHAS_POR_INIMIGO := {
	"guarda": 2, "guarda_com_escudo": 3, "guarda_em_torre": 3, "harpia": 4, "grifo": 5,
	"espirito_de_fogo": 3, "fenix": 5,
}
const RENASCIMENTO_DA_FENIX := 3         ## a fênix renasce uma vez, com estas flechas de vida
const DRACMAS_POR_INIMIGO := {
	"guarda": 1, "guarda_com_escudo": 2, "guarda_em_torre": 2, "harpia": 3, "grifo": 4,
	"espirito_de_fogo": 2, "fenix": 5,
}
## Elite (borda dourada): aguenta esta vez mais flechas (arredondado, pelo menos 1 a mais) e dá
## esta vez mais dracmas. A chance de cada inimigo sair de elite, por fase (Creta … Céu).
const VIDA_DA_ELITE := 1.5
const DRACMAS_DA_ELITE := 3
const CHANCE_DE_ELITE_POR_FASE := [0.0, 0.08, 0.12, 0.16, 0.2]
const ESCALA_DA_ELITE := 1.2               ## a elite é um pouco maior, além da borda dourada
const DRACMAS_SOLTAS_POR_PEDACO := 2       ## G-029: dracmas em lugares arriscados do pedaço (perto de guarda, sobre espinhos, em plataforma que some)
const VALOR_DA_DRACMA_SOLTA := 2           ## dracmas que cada uma dá
const ALTURA_DA_DRACMA_SOLTA := 1.0        ## metros acima do lugar arriscado
const LADO_DA_DRACMA_SOLTA := 0.8          ## metros do guarda, para um lado sorteado
## Guarda em torre (Cidade): atira de mais longe.
const ALCANCE_DO_GUARDA_EM_TORRE := 26.0
const ALTURA_DA_TORRE := 7.1               ## do alto (onde o guarda fica) até a base; sólida para as flechas (G-029)
const LARGURA_DA_TORRE := 1.3              ## a do fuste da torre
## Voadores: todo ataque é anunciado (a linha vermelha) por este tempo antes de acertar.
const TEMPO_DO_AVISO_DOS_VOADORES := 0.6
const RECARGA_DOS_VOADORES := 1.8          ## segundos entre um ataque e o próximo aviso
const ALCANCE_DOS_VOADORES := 16.0
const VELOCIDADE_DE_VOLTA_DOS_VOADORES := 3.0
const BATIDA_DAS_ASAS_DOS_VOADORES := 9.0  ## rad/s do bater de asas (dobra atacando)
## Harpia (Subida): mergulha reto até o ponto marcado.
const ALCANCE_DA_HARPIA := 16.0
const VELOCIDADE_DO_MERGULHO := 13.0
const TEMPO_MAXIMO_DO_MERGULHO := 1.3
## Grifo (Nuvens): investe na horizontal quando Ícaro entra na faixa de altura dele.
const FAIXA_DO_GRIFO := 2.2                ## metros acima e abaixo do grifo
const ALCANCE_DO_GRIFO := 24.0
const TEMPO_DO_AVISO_DO_GRIFO := 0.6
const VELOCIDADE_DA_INVESTIDA := 15.0
## Espírito de fogo (Céu): persegue e cospe bola de fogo.
const ALCANCE_DO_ESPIRITO := 18.0
const VELOCIDADE_DO_ESPIRITO := 2.2      ## até G-029, a velocidade "na luz"; a "na sombra" (0,7) saiu com G-030
const VELOCIDADE_DA_BOLA_DE_FOGO := 8.0
## Fênix (Céu): mergulha como a harpia; renasce em brasa.
const ALCANCE_DA_FENIX := 16.0
const TEMPO_DO_RENASCIMENTO_DA_FENIX := 1.5

# --- Bênçãos do Olimpo (docs/REWORK.md): um altar no meio de Creta, 1 entre 3 ------------
const BENCAOS_NO_ALTAR := 3
## G-028: peso de cada raridade no sorteio (comum, rara, épica): a comum sai 6 vezes mais que a épica.
const PESO_DA_RARIDADE := {Bencaos.Raridade.COMUM: 6.0, Bencaos.Raridade.RARA: 3.0, Bencaos.Raridade.EPICA: 1.0}
const SANDALIAS_DE_HERMES := 1.2          ## anda esta vez mais rápido
const PENAS_A_MAIS_DE_ATENA := 1          ## Pena de Atena: uma pena a mais (e repõe)
const CARRETEIS_DA_MARE := 1              ## Maré de Poseidon: um carretel a mais
const PLANAR_DE_EOLO := 0.6               ## Éolo: cai planando a esta fração da velocidade
const VENTO_CONTRA_COM_EOLO := 0.4        ## Éolo: rajadas e ventania contra Ícaro empurram só isto (a favor, inteiras)
const CORRENTE_COM_EOLO := 1.4            ## Éolo: correntes de vento empurram mais
const DASH_DE_HERMES := 1.7              ## Hermes: o dash vai esta vez mais longe
const SALTOS_DO_RAIO_DE_ZEUS := 3        ## Zeus: quantos inimigos a mais o raio alcança, um depois do outro
const ALCANCE_DO_RAIO_DE_ZEUS := 7.0     ## metros entre um inimigo e o próximo
const ABERTURA_DAS_FLECHAS_DE_ARTEMIS := 8.0  ## Ártemis: graus entre as duas flechas
const OLHARES_BLOQUEADOS_POR_ATENA := 1      ## Atena: olhares do Sol do chefe que ela bloqueia
const DURACAO_DA_NUVEM_DE_POSEIDON := 5.0     ## Poseidon: segundos da nuvem depois de um golpe
const LARGURA_DA_NUVEM_DE_POSEIDON := 3.0
const ALTURA_DA_NUVEM_DE_POSEIDON := 2.2      ## metros acima do meio do corpo de Ícaro (no chefe, na direção do Sol)

# --- Eventos e loja de Hermes (G-028) ---------------------------------------------------
const LOJAS_POR_PARTIDA := 2              ## em fases diferentes, da Cidade ao Céu
const CHANCE_DE_BAU_POR_FASE := 0.6       ## Cidade … Céu (Creta tem os seus baús)
const CHANCE_DE_VENTANIA_POR_FASE := 0.5  ## Cidade, Subida e Nuvens
const CHANCE_DE_TEMPESTADE := 0.8         ## no Céu
## Preço da bênção na loja, por raridade (comum, rara, épica), e dos outros itens, em dracmas.
const PRECO_DA_BENCAO := {Bencaos.Raridade.COMUM: 8, Bencaos.Raridade.RARA: 12, Bencaos.Raridade.EPICA: 18}
const PRECO_DA_ENGENHOCA := 10
const PRECO_DAS_PENAS := 6
const PENAS_NA_LOJA := 2
## Ventania: ao passar pela entrada do pedaço, vento para um lado (anunciado).
const TEMPO_DO_AVISO_DA_VENTANIA := 1.5
const DURACAO_DA_VENTANIA := 8.0
const FORCA_DA_VENTANIA := 2.5            ## m/s de arrasto
const ALTURA_PARA_A_VENTANIA := 10.0      ## Ícaro passou mais que isto acima dela sem disparar: ela some
## Tempestade de Zeus (Céu): raios anunciados em pontos marcados perto de Ícaro.
const INTERVALO_DOS_RAIOS := 2.0
const TEMPO_DO_AVISO_DO_RAIO := 1.2
const NUVEM_DO_RAIO_ACIMA_DE_ICARO := 8.0  ## o aviso do raio de Zeus: a nuvem escura fica isto acima de Ícaro (perto do topo da tela)
const LARGURA_DO_RAIO := 1.4              ## metros: Ícaro dentro desta faixa leva o golpe
const ESPALHAMENTO_DOS_RAIOS := 3.0       ## metros para os lados de Ícaro onde o raio é marcado
## Relíquias (G-028): a da Subida é um desafio: chegar ao alto sem levar golpe.
const ALTURA_DO_DESAFIO := 20.0

# --- Luz e Sombra: só na batalha do chefe Sol (G-026, G-030, docs/REWORK.md) ---------
## O olhar do Sol é um ataque do chefe: não há mais intervalo por fase.
const TEMPO_DO_AVISO_DO_OLHAR := 1.5      ## tela dourada e som crescente antes da explosão
const TEMPO_DA_EXPLOSAO_DO_OLHAR := 1.0   ## durante a explosão, Ícaro na luz direta perde uma pena (uma vez por olhar)
const ANGULO_DO_SOL := 25.0               ## graus da vertical: 0 = luz bem de cima; as sombras caem inclinadas
const LADO_DO_SOL := -1.0                 ## -1 = o Sol fica à esquerda (no chefe, a sombra cai para a direita); 1 = à direita. Também põe o sol das paisagens e a coluna e o baú nos pedaços
const PROFUNDIDADE_DO_FUNDO_DE_SOMBRA := -2.0  ## z do fundo que mostra luz e sombra, atrás do plano do jogo
const ALTURA_DA_COLUNA := 4.0             ## coluna grega de Creta, em cima de uma plataforma
const LARGURA_DA_COLUNA := 0.7
const DESLOCAMENTO_DA_COLUNA := 1.0       ## do centro da plataforma para o lado do Sol

# --- Chefe Sol (docs/REWORK.md, "Chefe Sol"; regras em scripts/logica/chefe_sol.gd) --------
## Números iniciais, para ajustar jogando (a dificuldade está adiada, G-034).
## Senhor do Sol (decisão E de 2026-11-16; números: PROPOSTA G-059, medidos com o robô
## sonda_do_chefe.gd). Flechas de cada parte; "alto" é o que o coração guarda para o golpe final.
const VIDAS_DO_SENHOR_DO_SOL := {"mao_esq": 12, "mao_dir": 12, "mascara": 22, "coracao": 12, "alto": 10}
## Tempos (segundos) das fases, lidos por ChefeSol: o olho da palma fechado, abrindo (o aviso) e
## aberto (leva dano); o coração pulsando do mesmo jeito; o raio da morte, as lanças e os orbes.
const TEMPOS_DO_SENHOR_DO_SOL := {"mao_fechada": 2.6, "mao_abrindo": 0.8, "mao_aberta": 2.4,
	"coracao_fechado": 2.2, "coracao_abrindo": 0.7, "coracao_aberto": 2.6,
	"raio_da_morte": 8.5, "primeiro_raio_da_morte": 2.5,
	"lancas": 2.8, "orbes": 6.5}
## Onde fica cada parte, em relação ao coração (o coração fica ALTURA_DO_CORACAO acima do chão)
const ALTURA_DO_CORACAO := 6.2
const LUGAR_DA_MASCARA := Vector3(0.0, 4.0, 0.0)
const LUGAR_DAS_MAOS := Vector3(8.4, 0.0, 0.0)     ## a esquerda espelha o x
const TAMANHO_DA_MASCARA := 4.6
const TAMANHO_DA_MAO := 3.6
const TAMANHO_DO_CORACAO := 3.4
const TAMANHO_DO_CORPO_DE_LUZ := Vector2(30.0, 26.0)   ## a figura de luz atrás da arena
const ENERGIA_DA_LUZ_DO_SOL := 1.7       ## a luz do Senhor do Sol (aditiva) passa do branco nisto: o bloom da cena faz o brilho
const TOM_NO_COMECO_DO_AVISO := 0.85      ## o som do aviso na fonte começa neste tom
const TOM_NO_FIM_DO_AVISO := 1.4          ## e sobe até este no golpe
const ESCURIDAO_DO_ECLIPSE := 0.85        ## 0 = céu do dia, 1 = noite; o eclipse chega a isto
const TEMPO_DO_ECLIPSE := 3.0             ## o céu escurece no começo da luta
## Mãos: o leque de bolas de fogo que sai da palma aberta (o aviso: linhas brancas na palma abrindo)
const BOLAS_NO_LEQUE := 3
const ABERTURA_DO_LEQUE := 18.0           ## graus entre uma bola e a próxima
const VELOCIDADE_DA_BOLA_DO_LEQUE := 6.5
## Máscara: o raio da morte (aviso e varredura) e, ao mesmo tempo, a chuva de lanças de luz
const AVISO_DO_RAIO_DA_MORTE := 1.4
const VARREDURA_DO_RAIO_DA_MORTE := 2.4
const LARGURA_DO_RAIO_DA_MORTE := 1.1
const COLUNAS_DA_CHUVA := 3               ## a primeira cai onde Ícaro está
const TEMPO_DO_AVISO_DA_CHUVA := 1.1
const LARGURA_DA_COLUNA_DE_LUZ := 1.3
const DURACAO_DO_RAIO_DA_CHUVA := 0.6     ## o raio nasce, arde e some (RaioDeLuz)
## Coração: os Olhos do Sol que orbitam e atiram, e os orbes que perseguem
const OLHOS_DO_SOL := 2
const RAIO_DA_ORBITA := 4.2
const VOLTA_DOS_OLHOS := 0.45             ## radianos por segundo
const TIRO_DOS_OLHOS := 4.2               ## cada olho atira a cada isto (defasados)
const AVISO_DO_TIRO_DOS_OLHOS := 0.7      ## a linha branca antes do tiro
const VELOCIDADE_DA_BOLA_DOS_OLHOS := 8.0
const ORBES_POR_ATAQUE := 2
const TEMPO_DO_AVISO_DO_ORBE := 0.8       ## o orbe nasce crescendo, parado: é o aviso
const DURACAO_DO_ORBE := 5.0
const VELOCIDADE_DO_ORBE := 2.4
## Ascensão e alto: os feixes que giram em volta do coração
const FEIXES_GIRANDO := 3
const GIRO_DOS_FEIXES := 0.26             ## radianos por segundo
const AVISO_DOS_FEIXES := 1.6             ## o coração acende (e as pontas de luz mostram as direções) antes dos feixes
const FEIXES_ACESOS := 1.6                ## segundos de cada janela acesa (giram e varrem só uma fatia; item 10 de 2026-11-17)
const ESPERA_DOS_FEIXES := 2.0            ## na ascensão, a primeira janela espera isto (o coração sobe antes)
const FEIXES_APAGADOS := 1.2              ## descanso entre uma janela e o próximo aviso
const PONTA_DO_AVISO_DOS_FEIXES := 1.8    ## metros das pontas de luz que saem do coração no aviso (a fonte; não chegam em Ícaro)
const FOLGA_DOS_FEIXES := 0.15            ## o ângulo da janela deixa um lugar seguro com esta folga além do corpo
const LARGURA_DO_FEIXE := 0.8
const CORACAO_ACIMA_DO_ALTO := 7.0        ## na ascensão, o coração sobe e espera acima do alto
const CORACAO_ACIMA_DA_CAMERA := 6.0      ## e, enquanto Ícaro sobe, fica isto acima da câmera (à vista)
const AVISO_DO_CHAO_SUMINDO := 1.6        ## as lajes da arena piscam antes de sumir
## Regras do ritmo (ChefeSol): a mão que sobra fica fechada só esta fração do tempo; a direita
## começa esta fração do ciclo atrás da esquerda; o primeiro ataque de cada fase
const RITMO_DA_MAO_SOZINHA := 0.7
const DEFASAGEM_DA_MAO_DIREITA := 0.5
const PRIMEIRA_LANCA := 0.8
const PRIMEIROS_ORBES := 2.5
const OLHOS_DO_SOL_DEPOIS_DE := 0.6
## A ascensão: metros do chão da arena até o alto, o degrau e o x de cada plataforma (ziguezague)
const ALTURA_DA_ASCENSAO := 22.4
const DEGRAU_DA_ASCENSAO := 2.8
const LADOS_DA_ASCENSAO := [-4.5, 0.0, 4.5, 0.0]
## A arena: x das três lajes do chão, a largura delas e as colunas (sombra contra o raio da morte)
const CHAO_DA_ARENA := [-6.5, 0.0, 6.5]
const LARGURA_DO_CHAO_DA_ARENA := 3.6
const COLUNAS_DA_ARENA := [-6.5, 6.5]
## Acertos dos ataques do chefe: o raio de Ícaro, o alcance dos feixes, a folga da chuva e o lugar dos orbes
const RAIO_DO_ICARO := 0.35
const ALCANCE_DOS_FEIXES := 40.0
const FOLGA_DA_CHUVA := 0.3
const CHUVA_ACIMA_DA_CAMERA := 9.0
const ORBES_AO_LADO_DO_CORACAO := 2.4
const TEMPO_DA_SUPERNOVA := 3.0           ## o Sol cresce e explode em luz total
const TEMPO_DO_RESPIRO_ANTES_DO_FINAL := 1.6
## Sem as relíquias (decisão 4 de 2026-11-27): o golpe final clareia a tela até o branco total, segura
## e a cutscene do mito entra num fade do branco (números: PROPOSTA)
const TEMPO_DO_CLARAO := 1.5
const CLARAO_SEGURA := 0.5
const CLARAO_SAINDO := 0.9
# --- Voo de Ouro (decisão 4 de 2026-11-26; números: PROPOSTA) ---------------------------------
const TEMPO_DAS_RELIQUIAS := 3.0          ## as relíquias saem de Ícaro, giram em volta e viram asas
const RAIO_DAS_RELIQUIAS := 1.6           ## o maior raio da volta das relíquias
const VOLTAS_DAS_RELIQUIAS := 2.0
const BRILHO_DAS_ASAS_DE_OURO := 1.6
const SUBIDA_DO_VOO := 4.5                ## m/s: Ícaro sobe sozinho rumo ao coração (voo vertical, 2026-11-27)
const LARGURA_DO_CORREDOR := 5.5          ## m: até onde A/D levam Ícaro para cada lado do meio da arena
const LARGURA_DO_VAO := 3.0               ## m: o vão de cada faixa da onda (passar por ele não bate)
const EMPURRAO_DA_ONDA := 2.0             ## m que a faixa que bate leva Ícaro para baixo
const LENTIDAO_DEPOIS_DA_ONDA := 0.6      ## s de subida lenta depois do empurrão
const SUBIDA_LENTA := 0.3                 ## a parte da SUBIDA_DO_VOO nessa lentidão
const PRIMEIRA_ONDA_DO_VOO := 1.0         ## s do começo do voo até a primeira onda
const ONDA_SOME_ABAIXO := 10.0            ## m abaixo de Ícaro onde a faixa some (fora da tela)
const SEM_ONDAS_PERTO_DO_CORACAO := 10.0  ## m: mais perto que isto, o coração não solta onda nova
const ONDA_NASCE_ACIMA := 14.0            ## m acima de Ícaro onde a faixa aparece (pouco acima da tela)
const ESPESSURA_DA_FAIXA := 0.9           ## m: a altura da faixa desenhada
const ASAS_BATENDO_NO_VOO := 1.8          ## o clipe Subindo (as asas batendo) toca isto mais rápido no voo
const VIRADA_NO_VOO := 4.0                ## quão rápido Ícaro vira de costas para a câmera
const CAMERA_ACIMA_NO_VOO := 2.5          ## m: no voo, a câmera fica acima de Ícaro (vê as faixas que descem)
const SUAVIDADE_DA_CAMERA_NO_VOO := 4.0   ## quão rápido a câmera segue Ícaro no voo (subindo e no empurrão)
const CORACAO_NO_ALTO_DA_TELA := 0.72     ## parte da meia altura da tela acima do meio onde o coração espera
const VELOCIDADE_DO_VOO := 8.0            ## m/s de lado, para onde A/D apontam
const ACELERACAO_DO_VOO := 30.0
const ALTURA_DO_VOO := 72.0               ## m do começo do voo até o coração, no alto
const INTERVALO_DAS_ONDAS := 1.8          ## segundos entre as ondas da supernova
const VELOCIDADE_DAS_ONDAS := 6.0         ## m/s com que a faixa desce do coração
const RAIO_DO_TOQUE := 1.6                ## m antes do coração em que o voo termina: o golpe final

# --- Golpe: inimigo que encosta, flecha inimiga, raio de Zeus, luz do chefe (G-018, G-026, G-030)
const TEMPO_INVULNERAVEL := 1.5          ## Ícaro fica piscando
const EMPURRAO_PARA_BAIXO := 9.0         ## velocidade para baixo logo depois do dano
const TEMPO_SEM_QUIQUE_DEPOIS_DO_DANO := 0.3   ## Ícaro atravessa as plataformas, sem quicar

# --- Flecha (G-008) ---------------------------------------------------------------------
const VELOCIDADE_DA_FLECHA := 28.0
const DURACAO_DA_FLECHA := 1.2           ## depois disso a flecha some
const INTERVALO_ENTRE_FLECHAS := 0.25     ## segurar o clique: uma flecha a cada isto (4 por segundo)

# --- Score (G-001) ----------------------------------------------------------------------
const PONTOS_POR_METRO := 10.0

# --- Subida, fases e pedaços (docs/REWORK.md) ------------------------------------------
## Cada fase sorteia esta quantidade de pedaços (scripts/logica/pedacos.gd, 30 m cada).
## 6 pedaços (G-028): uns 2 min por fase e uns 10 min até o céu, bem jogado, contando os
## inimigos (conta em REWORK.md, Ritmo da subida completa). Antes (G-027), 5 e 7,5 min.
const PEDACOS_POR_FASE := 6
const ALTURA_DO_CEU := 5 * PEDACOS_POR_FASE * Pedacos.ALTURA  ## 5 fases; chegar aqui leva à cutscene final
const CHANCE_DE_ESPELHAR_O_PEDACO := 0.5     ## o pedaço sai com x → -x (o alcance não muda)
## G-028: quantos inimigos cada pedaço recebe, [mínimo, máximo], por fase (Creta … Céu), entre os
## lugares de inimigo do pedaço. É o primeiro botão de dificuldade.
const INIMIGOS_POR_PEDACO := [[1, 2], [2, 2], [2, 3], [3, 3], [3, 4]]
## Largura das plataformas por fase (a entrada de cada pedaço fica sempre com 3 m). Menor =
## mais difícil; os pedaços foram conferidos com estas larguras (teste_pedacos.gd).
const LARGURA_DAS_PLATAFORMAS_POR_FASE := [3.0, 2.8, 2.6, 2.4, 2.2]
const CHANCE_DE_ESCUDO_NA_CIDADE := 0.5      ## guarda em cima de plataforma na Cidade: com escudo
const CHANCE_DE_FENIX := 0.35                ## lugar no ar do Céu: fênix (senão, espírito de fogo)
const CHANCE_DE_PODER_NO_PEDACO := 0.7       ## G-026: um dos 2 ou 3 lugares de poder do pedaço recebe um poder
const EXPOENTE_DA_DIFICULDADE := 1.0     ## 1 = cresce em linha reta; 2 = mais fácil no começo
## Velocidades no chão e no céu; no meio, conforme a altura.
const VELOCIDADE_DA_PLATAFORMA_MOVEL_NO_COMECO := 1.2
const VELOCIDADE_DA_PLATAFORMA_MOVEL_NO_FIM := 2.5
const VELOCIDADE_DO_INIMIGO_NO_COMECO := 1.5
const VELOCIDADE_DO_INIMIGO_NO_FIM := 3.0
const MARGEM_DAS_PLATAFORMAS_NA_BORDA := 1.5  ## plataformas (com o vaivém da móvel) não ficam coladas na borda
const ALCANCE_DA_GERACAO_ACIMA := 14.0       ## cria plataformas até esta distância acima da câmera
const DISTANCIA_PARA_APAGAR_ABAIXO := 12.0   ## apaga o que ficou esta distância abaixo da tela
const MARGEM_DA_QUEDA := 1.0                 ## Ícaro abaixo da borda de baixo da tela + isto = caiu

# --- Câmera (G-014) ---------------------------------------------------------------------
const CAMPO_DE_VISAO_DA_CAMERA := 55.0   ## graus, perspectiva
const DISTANCIA_DA_CAMERA := 14.0
const CAMERA_ACIMA_DE_ICARO := 3.0       ## a câmera mira um pouco acima de Ícaro
const DISTANCIA_DA_CAMERA_NA_ARENA := 15.5  ## na arena do Senhor do Sol a câmera fica mais longe: cabem o chão e a máscara
const MARGEM_DO_CHAO_NA_ARENA := 2.5        ## o chão da arena (ou, na ascensão, a última plataforma pisada) fica isto acima da borda de baixo
const SUAVIDADE_DA_CAMERA := 2.5

# --- Telas, fundos e cutscene -----------------------------------------------------------
const TEMPO_DA_TELA_PRETA := 0.4         ## escurecer e clarear ao trocar de tela (a queda usa TEMPO_DA_TELA_PRETA_AO_CAIR)
const TEMPO_DO_FADE_DO_FUNDO := 1.5      ## troca entre cenários (G-022)


# =======================================================================================
# APRESENTAÇÃO E META — provisório da Programação (branch feat/vibe-indie)
# Nada daqui muda regra do grupo (G-001 a G-024). Cada camada tem liga/desliga: true liga,
# false desliga. Onde cada efeito fica no código: docs/ARQUITETURA.md.
# =======================================================================================

# --- Acessibilidade ---------------------------------------------------------------------
## Quem joga liga "menos clarões" e "menos tremor" no menu de pausa (guardado em user://opcoes.cfg);
## estas duas forçam para todo mundo.
const REDUZIR_TREMOR_DE_TELA := false    ## true = tremor bem mais fraco
const REDUZIR_FLASHES := false           ## true = sem clarões fortes (dano, sol na cutscene)
const FATOR_DO_TREMOR_REDUZIDO := 0.3    ## multiplica o tremor quando REDUZIR_TREMOR_DE_TELA
const FATOR_DOS_FLASHES_REDUZIDOS := 0.3  ## multiplica os clarões quando REDUZIR_FLASHES

# --- Identidade visual (G-031: Grécia estilizada; as CORES ficam em scripts/paleta.gd) ---
const TOON_E_CONTORNO := true            ## sombreamento em faixas + contorno de nanquim nos objetos 3D
const FAIXAS_DE_SOMBRA := 3.0
const SOMBRA_MINIMA := 0.6               ## brilho da faixa mais escura (0 = preto, 1 = sem sombra); a cor dela é Paleta.SOMBRA_DO_TOON
const BORDA_DE_LUZ := 0.16               ## luz na borda dos objetos (rim), para separar do fundo
const ESPESSURA_DO_CONTORNO := 0.03      ## metros, no cenário (plataformas, colunas, itens)
const ESPESSURA_DO_CONTORNO_DOS_PERSONAGENS := 0.05   ## metros, em Ícaro e nos inimigos
const PALETA_POR_CENARIO := true         ## luz, luz ambiente, névoa e partículas mudam com a altura (Paleta)
const LUZ_ESQUENTA_NA_SUBIDA := true     ## o sol fica mais forte perto do céu
const ENERGIA_DA_LUZ_NO_CHAO := 1.0
const ENERGIA_DA_LUZ_NO_CEU := 1.15      ## até G-029 era 1,7: somado ao bloom, estourava o branco no Céu
const ENERGIA_DA_LUZ_AMBIENTE := 0.55
const BRANCO_DO_TONEMAP := 1.6           ## tonemap Filmic: o que passar disto vira branco; segura os claros
const SATURACAO := 1.08
const CONTRASTE := 1.04
const SOMBRAS_DO_MUNDO := true           ## a luz do mundo projeta sombra simples (um mapa só, ortogonal): Ícaro e inimigos nas plataformas
const OPACIDADE_DAS_SOMBRAS_DO_MUNDO := 0.55
const BLOOM_PERTO_DO_CEU := true
const BLOOM_COMECA_EM := 0.7             ## fração da subida (0 a 1) em que o brilho começa
const BLOOM_NO_CEU := 0.35               ## até G-029 era 1,2
const LIMIAR_DO_BLOOM := 1.0             ## só o que é mais claro que isto brilha
const VINHETA := true
const FORCA_DA_VINHETA := 0.3
const PARTICULAS_AMBIENTE := true        ## poeira, pó e nuvenzinhas ao fundo, sem colisão
const CENARIO_DE_FUNDO := true           ## ilhas de ruína, templos, oliveiras e nuvens em 3D atrás do plano do jogo (só enfeite)
const PARALLAX_DO_FUNDO := true          ## as camadas da paisagem descem em ritmos diferentes quando a câmera sobe
## Os 8 seguintes e ICONE_DE_EXPOSTO são da batalha do chefe (G-030); na subida não fazem nada.
const RAIOS_DE_LUZ := true               ## faixas de luz na direção do Sol, no fundo de luz e sombra
const FORCA_DOS_RAIOS_DE_LUZ := 0.6      ## 0 = luz lisa
const OPACIDADE_DA_LUZ_E_SOMBRA := 0.2   ## quanto o fundo de luz e sombra clareia (luz) ou escurece (sombra)
const AVISO_DOURADO := true              ## tela dourada no aviso do olhar do Sol
const CLARAO_DA_EXPLOSAO := true         ## clarão branco-dourado na explosão (mais fraco com REDUZIR_FLASHES)
const BRILHO_DA_LUZ_NA_EXPLOSAO := 2.5   ## a luz do fundo passa do branco (HDR) e brilha no bloom
const BLOOM_NA_EXPLOSAO := true
const BLOOM_DA_EXPLOSAO := 1.4           ## brilho (glow) somado no auge da explosão
const TRAUMA_NA_EXPLOSAO := 0.3
const QUANTIDADE_DE_PARTICULAS_AMBIENTE := 26
const DENSIDADE_DA_NEVOA := 0.006

# --- Game feel: Ícaro -------------------------------------------------------------------
const SQUASH_E_STRETCH := true
const ESTICAR_NO_SALTO := 1.25           ## escala vertical no salto (1 = sem efeito)
const AMASSAR_NO_POUSO := 0.72
const INCLINACAO_E_VIRADA := true
const INCLINACAO_MAXIMA := 0.35          ## radianos para o lado em que anda
const VIRADA_MAXIMA := 0.6               ## radianos: vira o corpo para o lado em que anda
const RASTRO_NA_VELOCIDADE := true
const AURA_DO_PODER := true
const RASTRO_DO_DASH := true             ## partículas para trás no dash
const PENUGEM_DAS_ASAS := true           ## penugem e anel ao bater as asas
const LINHA_DO_FIO := true               ## linha do fio de Ariadne e do gancho durante o puxão
const RAIO_DE_ZEUS_VISIVEL := true       ## zigue-zague do raio de Zeus (o efeito de jogo vale sem ele)
const ICONE_DE_EXPOSTO := true           ## sol pequeno sobre Ícaro quando ele está na luz durante o olhar do Sol
const ANIMACAO_DO_INIMIGO := true        ## o inimigo genérico balança e inclina (sem mudar a colisão)
const MIRA_ANUNCIADA := true             ## linha vermelha do guarda até Ícaro antes do disparo

# --- Game feel: plataformas -------------------------------------------------------------
const POEIRA_NO_POUSO := true
const PLATAFORMA_AFUNDA := true
const QUANTO_A_PLATAFORMA_AFUNDA := 0.15
const BOING_DO_PULA_PULA := true
const INSTAVEL_TREME_E_QUEBRA := true
const TREMIDA_DA_INSTAVEL := 0.06        ## metros

# --- Game feel: câmera ------------------------------------------------------------------
const TREMOR_DE_TELA := true
const TRAUMA_NO_DANO := 0.55             ## 0 a 1; o tremor é trauma², com ruído, e o trauma cai
const TRAUMA_NA_QUEBRA := 0.25
const QUEDA_DO_TRAUMA := 1.6             ## quanto trauma some por segundo
const TREMOR_MAXIMO := 0.5               ## metros de deslocamento com trauma 1
const ANTECIPACAO_DA_CAMERA := true
const ANTECIPACAO := 0.18                ## segundos de subida que a câmera olha à frente
const SUAVIDADE_DA_ANTECIPACAO := 3.0    ## a antecipação só desloca a imagem; não muda a altura usada para decidir a queda
const FREQUENCIA_DO_TREMOR := 2.5
const SUAVIDADE_DO_FOV := 8.0
const FOV_NO_IMPULSO := true
const FOV_EXTRA_NO_PULA_PULA := 6.0      ## graus, some aos poucos
const FOV_EXTRA_NA_VELOCIDADE := 4.0     ## graus, enquanto o poder de velocidade durar
const QUEDA_DO_FOV_EXTRA := 10.0         ## graus por segundo

# --- Game feel: combate, dano e poderes -------------------------------------------------
const RASTRO_NA_FLECHA := true
const HIT_STOP := true
const DURACAO_DO_HIT_STOP := 0.06        ## segundos quase parados quando a flecha acerta
const ESCALA_DO_TEMPO_NO_HIT_STOP := 0.05
const ESTOURO_DO_INIMIGO := true
const FLASH_DE_DANO := true
const FORCA_DO_FLASH_DE_DANO := 0.85     ## 0 a 1
const NUMERO_FLUTUANTE := true           ## "+1" subindo quando uma pena solta repõe uma pena
# A pena recuperável (decisão 4 de 2026-11-27; números: PROPOSTA)
const TEMPO_DA_PENA_PERDIDA := 3.0       ## s que a pena arrancada fica no ar até sumir
const HALO_DA_PENA := 1.6                ## m: o halo escuro atrás da pena solta e da recuperável (contraste no céu claro)
const HALO_NA_PENA := true               ## false = sem o halo atrás da pena
const PISCA_DA_PENA_PERDIDA := 1.0       ## s finais em que ela pisca
const RITMO_DO_PISCA_DA_PENA := 0.2      ## s de um pisca (acesa 60%, apagada 40%)
const ESPERA_DA_PENA_PERDIDA := 0.35    ## s em que ela sai de Ícaro e ainda não dá para pegar
const LUGAR_DA_PENA_PERDIDA := Vector3(1.4, 1.5, 0.3)  ## m do pé de Ícaro (x: para trás de Ícaro, o lado contrário ao que ele olha)
const POP_NA_COLETA := true
const BARRA_DO_PODER := true

# --- Vontade de jogar de novo -----------------------------------------------------------
const RECORDE := true                    ## salva e mostra recorde de score e de altura
const MARCAS_DE_ALTURA := true           ## linha no cenário na altura do recorde e da partida anterior
const DISTANCIA_MINIMA_ENTRE_MARCAS := 2.0  ## metros: a marca da anterior só aparece se estiver longe da do recorde
const FAIXA_DO_CENARIO := true           ## nome do cenário ao entrar nele
const TEMPO_DA_FAIXA_DO_CENARIO := 2.4
const ENTRADA_DO_AVISO_DE_CONQUISTA := 0.35   ## G-053: o cartão desce do topo
const TEMPO_DO_AVISO_DE_CONQUISTA := 3.5     ## e fica à vista
const SAIDA_DO_AVISO_DE_CONQUISTA := 0.35
const TEMPO_DO_AVISO := 1.4              ## "Novo recorde!" e a frase perto do sol
const AVISO_DE_NOVO_RECORDE := true
const TEXTO_NA_TELA_PRETA := true        ## PROVISÓRIO, para o grupo aprovar: altura e recorde ao cair
const TEMPO_DO_TEXTO_NA_TELA_PRETA := 0.55
const TEMPO_DO_FADE_DO_TEXTO := 0.1
const TEMPO_DA_TELA_PRETA_AO_CAIR := 0.2 ## escurecer e clarear no reinício (a troca de tela usa TEMPO_DA_TELA_PRETA)

# --- Tutorial (docs/REWORK.md): cada mecânica, na primeira vez que é necessária -------------
const TUTORIAL := true                   ## false = sem avisos de tutorial
const ICONE_DO_ESCUDO := true            ## ícone de escudo sobre a cabeça do guarda com escudo (2026-11-26)
const BRILHO_DO_ESCUDO := true           ## o aro do escudo do guarda pulsa (false = aro parado, dourado)
const FAISCAS_NO_ESCUDO := true          ## faíscas quando a flecha bate no escudo do guarda
const FAISCAS_DAS_ASAS_DE_OURO := true   ## luz e faíscas nas asas de ouro (o ouro das asas fica)
const LUZ_DAS_RELIQUIAS := true          ## luz das relíquias girando no começo do voo de ouro
const REFAZER_TUTORIAL := false          ## true = esquece o que já foi ensinado e ensina tudo de novo
const PULOS_ANTES_DAS_LICOES_DE_ASA := 4 ## dash, asas e planar entram na fila do tutorial depois destes pulos
const TEMPO_DA_LICAO_DO_FIO := 3.5       ## a lição do fio some sozinha depois deste tempo

# --- Interface e texto ------------------------------------------------------------------
const FRASES := true                     ## frases curtas do mito (texto em scripts/textos.gd)
const CONTAGEM_DO_SCORE := true
const RAPIDEZ_DA_CONTAGEM := 8.0
const TEMPO_DO_CARTAO_DA_PONTUACAO := 4.5   ## s do cartão "Seu score / Recorde" antes dos créditos (2026-11-27, PROPOSTA)
const TEMPO_ANTES_DO_VOLTAR := 4.0       ## s dos créditos na tela antes do "Voltar ao início"
const TROCA_NOS_CREDITOS := 1.0          ## s de cada troca (ilustração → pontuação → créditos)
const BOTOES_VIVOS := true               ## botão cresce ao passar o mouse
const TELA_INICIAL_ANIMADA := true       ## título e Ícaro se mexendo na tela inicial
const MUSICA := true                     ## música tema em loop (assets/audio/musica_tema.ogg)
const VOLUME_DA_MUSICA := 0.0            ## em dB; 0 = volume do arquivo, negativo abaixa
const FRACAO_PERTO_DO_SOL := 0.9         ## fração da subida em que aparece a frase "perto do sol"

# --- Finais (2026-11-17: cutscenes 2D em quadros, FinalEmQuadros; os tempos ficam com os da abertura)

# --- Modos de dificuldade (decisão J; PROPOSTA G-061; lidos por ModoDeDificuldade) -----------
## penas: somadas às do começo; absorve: golpe sim, golpe não; velocidade: dos ataques inimigos
## (o aviso deles dura 1/velocidade); vida_do_chefe e ritmo_do_chefe: multiplicam as vidas e os
## tempos do Senhor do Sol. No Normal, tudo neutro: a subida não muda.
const MODOS_DE_DIFICULDADE := {
	"facil": {"penas": 2, "absorve": true, "velocidade": 0.8, "vida_do_chefe": 0.75, "ritmo_do_chefe": 1.2},
	"normal": {"penas": 0, "absorve": false, "velocidade": 1.0, "vida_do_chefe": 1.0, "ritmo_do_chefe": 1.0},
	"dificil": {"penas": -1, "absorve": false, "velocidade": 1.2, "vida_do_chefe": 1.25, "ritmo_do_chefe": 0.85},
}

# --- Abertura (decisão L; PROPOSTA G-062; scripts/cutscene/abertura.gd) ------------------------
const TEMPOS_DOS_QUADROS_DA_ABERTURA := [8.0, 10.0, 8.0, 6.5, 6.5, 10.0, 8.0, 11.0]   ## segundos de cada quadro (~69 s)
const TRANSICAO_DA_ABERTURA := 0.9        ## segundos da passagem entre dois quadros
const FOLGA_DEPOIS_DA_FALA := 0.8        ## s: com a narração gravada, o quadro dura a fala mais isto (PROPOSTA)
const MUSICA_DEBAIXO_DA_VOZ := -12.0     ## dB que a música abaixa enquanto a voz da narração fala (PROPOSTA)
const TEMPO_PARA_PULAR_A_ABERTURA := 0.9  ## segurar Espaço, Enter, Esc ou o clique por isto pula
const MOVIMENTO_NAS_CUTSCENES := true      ## a câmera aproxima e desliza e as camadas fazem parallax (abertura e finais)
const PARTICULAS_NAS_CUTSCENES := true     ## poeira, penas e brasas nos quadros
const SUAVIZAR_AS_CUTSCENES := true        ## MSAA 2D durante a cena: as silhuetas andam sem degrau de pixel
const DERIVA_DO_ULTIMO_QUADRO := 90.0     ## nos finais, a câmera segue deslizando no último quadro por isto, sob os créditos
const TEMPOS_DO_FINAL_DO_MITO := [6.5, 6.5, 6.0, 7.0, 2.5]       ## segundos de cada quadro do final verdadeiro (o último: creditos_01, até os créditos subirem)
const TEMPOS_DO_FINAL_DAS_ASAS := [5.0, 6.5, 6.5, 7.0, 2.5]       ## segundos de cada quadro do final secreto (coracao_01, ouro_01 a 03, creditos_01)
const APROXIMACAO_DA_ABERTURA := 1.09     ## a câmera de cada quadro aproxima até isto
# Ilustrações das cutscenes (decisão 5 de 2026-11-27; números: PROPOSTA)
const ILUSTRACOES_NAS_CUTSCENES := true    ## false = os quadros voltam às silhuetas desenhadas
const ILUSTRACAO_NA_TELA := 0.9            ## a ilustração inteira (com a moldura) ocupa isto da tela no começo do quadro
const APROXIMACAO_DAS_ILUSTRACOES := 1.07  ## e cresce até isto (0,9 × 1,07 ≈ 96%: nada é cortado)
const DESLIZE_DAS_ILUSTRACOES := 14.0      ## px que o quadro desliza de lado (menos que a margem que sobra)
const VARREDURA_DE_LUZ := 0.22             ## força da faixa de luz que atravessa cada ilustração (0 = sem)

