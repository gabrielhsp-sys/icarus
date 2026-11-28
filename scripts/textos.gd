class_name Textos
extends RefCounted
## TODAS as frases do jogo ficam aqui, para editar ou tirar fácil. São provisórias da
## Programação e precisam da aprovação do grupo. Desligar as frases: Ajustes.FRASES = false.
## Os nomes dos cenários vêm de Cenarios.NOMES (G-005).

## Uma delas aparece na tela inicial.
const TELA_INICIAL := [
	"Asas de cera. Coragem de sobra.",
	"Dédalo disse para não voar alto. Ícaro ouviu? Não.",
	"Sobe. Só não olha para o sol.",
	"Hoje é um ótimo dia para desobedecer o pai.",
]

## Uma por cenário, na ordem de Cenarios.NOMES, embaixo do nome ao entrar nele.
const CENARIOS := [
	"O labirinto ficou para trás.",
	"Lá embaixo, todo mundo parece pequeno.",
	"O ar esquenta. A cera também.",
	"Macio como algodão. Não pise com força.",
	"O sol está logo ali. Que mal pode fazer?",
]

## Uma aparece quando Ícaro chega perto do sol (Ajustes.FRACAO_PERTO_DO_SOL).
const PERTO_DO_SOL := [
	"Está cheirando a vela queimada...",
	"Só mais um pouquinho.",
]

## Depois da cutscene final, antes dos créditos (G-019: a arrogância leva à queda).
const FRASE_FINAL := "Quem voa perto demais do sol aprende o caminho de volta."

const NOVO_RECORDE := "Novo recorde!"
const MARCA_DO_RECORDE := "Recorde"
const MARCA_DA_ANTERIOR := "Última partida"
const VERSAO := "teste 2026-11-28"   ## canto da tela inicial; mude a cada .exe novo para os amigos (G-029)
const JOGAR := "Jogar"
const SAIR := "Sair"
const SAIR_DO_JOGO := "Sair do jogo?"
const FICAR := "Ficar"
const VOLTAR_AO_INICIO := "Voltar ao início"
const RECORDE_NA_TELA_INICIAL := "Recorde: %d m"
const ALTURA_NO_HUD := "%d m"
const RECORDE_NO_HUD := "Recorde: %d m"
const SEU_SCORE := "Seu score: %d"
const RECORDE_NOS_CREDITOS := "Recorde: %d"
const PODER_NO_HUD := "%s: %d s"
const NOMES_DOS_PODERES := {
	Poderes.Tipo.VELOCIDADE: "Velocidade",
	Poderes.Tipo.PULO_ALTO: "Pulo alto",
	Poderes.Tipo.ESCUDO: "Escudo",
}

const NOMES_DAS_ENGENHOCAS := {
	Engenhocas.Tipo.GANCHO: "Gancho",
	Engenhocas.Tipo.ESCUDO_DE_BRONZE: "Escudo de bronze",
	Engenhocas.Tipo.MOLA: "Mola portátil",
	Engenhocas.Tipo.BONECO_DE_CERA: "Boneco de cera",
}

## Bênçãos do Olimpo (docs/REWORK.md): nome, efeito curto e raridade, nas cartas do altar.
const DEUSES := {
	Bencaos.Deus.HERMES: "Hermes",
	Bencaos.Deus.ZEUS: "Zeus",
	Bencaos.Deus.ARTEMIS: "Ártemis",
	Bencaos.Deus.ATENA: "Atena",
	Bencaos.Deus.POSEIDON: "Poseidon",
	Bencaos.Deus.EOLO: "Éolo",
	Bencaos.Deus.SANDALIAS_DE_HERMES: "Sandálias de Hermes",
	Bencaos.Deus.FLECHA_DE_ARTEMIS: "Flecha de Ártemis",
	Bencaos.Deus.PENA_DE_ATENA: "Pena de Atena",
	Bencaos.Deus.MARE_DE_POSEIDON: "Maré de Poseidon",
}
const EFEITOS_DAS_BENCAOS := {
	Bencaos.Deus.HERMES: "Dash bem maior.",
	Bencaos.Deus.ZEUS: "A flecha solta um raio que pula entre os inimigos.",
	Bencaos.Deus.ARTEMIS: "Uma flecha a mais em cada tiro.",
	Bencaos.Deus.ATENA: "Bloqueia um olhar do Sol, lá no alto.",
	Bencaos.Deus.POSEIDON: "Ao levar um golpe, uma nuvem te cobre: abrigo do raio e do Sol.",
	Bencaos.Deus.EOLO: "Plana melhor; o vento a favor ajuda e o contra quase não empurra; correntes sobem mais.",
	Bencaos.Deus.SANDALIAS_DE_HERMES: "Anda mais rápido.",
	Bencaos.Deus.FLECHA_DE_ARTEMIS: "A flecha atravessa os inimigos.",
	Bencaos.Deus.PENA_DE_ATENA: "Uma pena a mais.",
	Bencaos.Deus.MARE_DE_POSEIDON: "Um carretel a mais no fio de Ariadne.",
}
const RARIDADES := {
	Bencaos.Raridade.COMUM: "comum",
	Bencaos.Raridade.RARA: "rara",
	Bencaos.Raridade.EPICA: "épica",
}
## Tutorial: a tecla (no desenho da tecla) e a frase curta de cada lição. "sol", "fio", "altar",
## "escudo" e "clique" não são teclas: viram um desenho (TeclaDeCeramica).
const LICOES := {
	"andar": ["A  D", "Andar"],
	"pular": ["Espaço", "Pular · segure: mais alto"],
	"atirar": ["clique", "Atirar"],
	"pausar": ["Esc", "Pausa"],
	"dash": ["Shift", "Dash"],
	"asas": ["Espaço", "No ar: bater as asas"],
	"planar": ["Espaço", "Caindo, segure: planar"],
	"sombra": ["sol", "Atrás da coluna!"],
	"fio": ["fio", "O fio de Ariadne te salvou"],
	"altar": ["altar", "Toque no altar: bênção"],
	"escudo": ["escudo", "Escudo bloqueia de frente: acerte as costas"],
	"voar": ["A D", "Passe pelo vão das faixas"],
}
const LICAO_DA_ENGENHOCA := {
	Engenhocas.Tipo.GANCHO: "Gancho: puxa para a plataforma",
	Engenhocas.Tipo.ESCUDO_DE_BRONZE: "Escudo de bronze: abrigo",
	Engenhocas.Tipo.MOLA: "Mola: um pula-pula",
	Engenhocas.Tipo.BONECO_DE_CERA: "Boneco de cera: isca",
}

## G-028: relíquias, loja de Hermes e eventos.
const NOMES_DAS_RELIQUIAS := {"cidade": "Compasso de Dédalo", "subida": "Esquadro de Dédalo", "nuvens": "Pena de bronze"}
const RELIQUIA_ACHADA := "Relíquia: %s!"
const RELIQUIAS_NA_TELA_INICIAL := "Relíquias de Dédalo: %d de 3"
const DESAFIO_COMECOU := "Suba sem levar golpe!"
const DESAFIO_PERDIDO := "A relíquia se partiu"
const DRACMAS_NO_HUD := "%d dracmas"
const LOJA_TITULO := "Loja de Hermes"
const LOJA_DRACMAS := "Você tem %d dracmas"
const LOJA_SAIR := "Sair"
const LOJA_VENDIDO := "  (vendido)"
const LOJA_SEM_DRACMAS := "  (faltam dracmas)"
const VENTANIA := "Ventania!"


## O texto do botão de um item da loja (LojaDeHermes.oferta).
static func item_da_loja(item: Dictionary) -> String:
	match item["tipo"]:
		"bencao":
			# Nome, raridade e preço na primeira linha; o efeito embaixo (G-031: antes era uma frase só).
			return "%s (%s)  ·  %d dracmas\n%s" % [DEUSES[item["deus"]], RARIDADES[Bencaos.RARIDADE[item["deus"]]],
				item["preco"], EFEITOS_DAS_BENCAOS[item["deus"]]]
		"engenhoca":
			return "%s  ·  %d dracmas" % [LICAO_DA_ENGENHOCA[item["engenhoca"]], item["preco"]]
	return "%d penas  ·  %d dracmas" % [item["quantas"], item["preco"]]
const PAUSA := "Pausa"
const PAUSA_CONTINUAR := "Continuar"
const PAUSA_MUSICA := "Música"
const PAUSA_EFEITOS := "Efeitos"
const PAUSA_MENOS_CLAROES := "Menos clarões"
const PAUSA_MENOS_TREMOR := "Menos tremor de tela"
const PAUSA_REFAZER_TUTORIAL := "Refazer o tutorial"
const PAUSA_MENU_INICIAL := "Voltar ao menu inicial"
const PAUSA_DICA := "Esc também continua"
const PAUSA_COMO_JOGAR := "Como jogar"
const PAUSA_OPCOES_NA_PROXIMA := "A dificuldade nova vale na próxima partida"

## Opções (decisões I, J e K de 2026-11-16): na tela inicial e na pausa.
const OPCOES := "Opções"
const OPCOES_DIFICULDADE := "Dificuldade"
const DIFICULDADES := {"facil": "Fácil", "normal": "Normal", "dificil": "Difícil"}
const DIFICULDADES_FRASE := {
	"facil": "Mais penas, golpes mais leves, inimigos mais lentos",
	"normal": "O jogo como foi pensado",
	"dificil": "Menos penas, inimigos mais rápidos, o Sol mais forte",
}
const OPCOES_PULO_AUTOMATICO := "Pulo automático (pula sozinho ao pousar)"
const VOLTAR := "Voltar"

## Como jogar (decisão I): quadros curtos, um ícone e uma linha cada.
const COMO_JOGAR := "Como jogar"
const COMO_JOGAR_CONTROLES := "Controles"
const COMO_JOGAR_O_JOGO := "O jogo"
const COMO_JOGAR_LINHAS_DOS_CONTROLES := [
	["andar", "Andar"],
	["pular", "Pular (segure: mais alto)"],
	["asas", "No ar: bater as asas"],
	["planar", "Caindo, segure: planar"],
	["atirar", "Atirar para onde o mouse aponta"],
	["dash", "Dash para o lado"],
	["engenhoca", "Usar as engenhocas"],
	["pausar", "Pausa"],
]
const COMO_JOGAR_LINHAS_DO_JOGO := [
	["sol", "Suba até o Sol"],
	["pena", "Penas são a vida: cada golpe arranca uma"],
	["fio", "Caiu? O fio de Ariadne te puxa de volta"],
	["bau", "Baús dão engenhocas: gancho, escudo, mola, boneco"],
	["altar", "No altar, escolha a bênção de um deus"],
	["dracma", "Na loja de Hermes, troque dracmas por ajuda"],
]
const GALERIA := "Galeria de sons"
const GALERIA_DICA := "Ouça os candidatos e escolha um por ação. A escolha fica salva em assets/audio/escolha_dos_sons.cfg."
const GALERIA_OUVIR := "Ouvir %d"
const GALERIA_ESCOLHER := "Escolher"
const GALERIA_ESCOLHIDO := "Escolhido"
const GALERIA_PADRAO := "Toca o 1º até você escolher"
const GALERIA_SEM_CANDIDATOS := "Sem candidatos"
const GALERIA_FECHAR := "Fechar (Esc)"
const GALERIA_FONTE := "%s · %s"   ## autor · licença do candidato
const GALERIA_SEM_FONTE := "?"
## Quando toca cada som (a galeria mostra ao lado do nome da ação).
const QUANDO_TOCA := {
	"reliquia": "Ícaro pega uma relíquia de Dédalo",
	"desafio_vencido": "o desafio da relíquia foi vencido (o selo abre)",
	"desafio_perdido": "o desafio falhou (a relíquia se parte)",
	"loja": "Ícaro chega à loja de Hermes",
	"compra": "Ícaro compra na loja",
	"ventania_aviso": "o aviso da ventania",
	"ventania": "a ventania sopra",
	"raio_aviso": "um raio da tempestade é marcado (aviso)",
	"trovao": "o raio da tempestade cai",
	"mola": "Ícaro põe a mola portátil",
	"boneco_de_cera": "Ícaro deixa o boneco de cera",
	"harpia_aviso": "a harpia grita antes de mergulhar (aviso)",
	"harpia_ataque": "a harpia mergulha",
	"harpia_derrubado": "a harpia cai",
	"grifo_aviso": "o grifo empina antes de investir (aviso)",
	"grifo_ataque": "o grifo investe na horizontal",
	"grifo_derrubado": "o grifo cai",
	"espirito_de_fogo_aviso": "o espírito de fogo carrega a bola de fogo (aviso)",
	"espirito_de_fogo_ataque": "o espírito de fogo cospe a bola de fogo",
	"espirito_de_fogo_derrubado": "o espírito de fogo se apaga",
	"fenix_aviso": "a fênix grita antes de mergulhar (aviso)",
	"fenix_ataque": "a fênix mergulha",
	"fenix_derrubado": "a fênix cai de vez",
	"fenix_cinzas": "a fênix vira brasa (vai renascer)",
	"fenix_renasce": "a fênix renasce",
	"dracmas": "Ícaro ganha dracmas (inimigo derrubado ou dracma solta)",
	"coluna_rachando": "Ícaro pisa na coluna que desmorona (ela racha)",
	"coluna_desmoronando": "a coluna que desmorona cai",
	"nuvem_sumindo": "Ícaro pisa na nuvem que some",
	"espinhos": "Ícaro encosta nos espinhos de bronze",
	"corrente_de_vento": "Ícaro entra numa corrente de vento que sobe",
	"rajada_aviso": "o aviso da rajada lateral (vento crescendo)",
	"rajada": "a rajada lateral sopra",
	"pulo": "Ícaro pula (Espaço) ou o pula-pula lança",
	"pouso": "Ícaro pousa numa plataforma",
	"passo": "cada passo andando na plataforma",
	"plataforma_quebrando": "a plataforma instável quebra",
	"flecha": "Ícaro atira",
	"flecha_inimiga": "o guarda atira",
	"acerto": "a flecha acerta um inimigo",
	"escudo_bloqueou": "o escudo do guarda bloqueia a flecha",
	"guarda_mira": "o guarda começa a mirar",
	"guarda": "o guarda cai",
	"asas": "começo da cutscene final",
	"bater_asas": "bater as asas no ar",
	"planar": "planar (repete enquanto plana)",
	"dash": "dash (Shift)",
	"dano": "golpe: Ícaro perde uma pena",
	"queda": "sem penas, Ícaro cai",
	"poder": "item de poder; o escudo absorve um inimigo",
	"pena_reposta": "uma pena solta repõe uma pena",
	"recorde": "Ícaro passa uma marca de altura",
	"bencao": "bênção escolhida no altar",
	"tutorial": "aparece uma lição do tutorial",
	"clique": "botões dos menus",
	"altar": "o altar abre a escolha de bênção",
	"bau": "o baú de Dédalo abre",
	"gancho": "o gancho é lançado (engenhoca)",
	"fio": "o fio de Ariadne puxa Ícaro de volta",
	"escudo_de_bronze": "o escudo de bronze é erguido (engenhoca)",
	"luz_bloqueada": "Atena bloqueia um olhar do Sol",
	"engenhoca_sem_alvo": "o gancho não tem plataforma ao alcance",
	"raio": "o raio de Zeus pula entre os inimigos",
	"aviso_do_sol": "aviso do olhar do Sol (crescente)",
	"explosao_do_sol": "explosão do olhar do Sol",
	"pula_pula": "quique na plataforma pula-pula",
	"onda_bateu": "no voo de ouro, uma faixa da supernova bate em Ícaro e o empurra para baixo",
	"trilha_abertura": "a música da abertura (no lugar da tema)",
	"trilha_finais": "a música dos dois finais e dos créditos (no lugar da tema)",
}
## A última linha dos créditos na tela (decisão 8 de 2026-11-27).
const CREDITOS_LINHA_FINAL := "Créditos completos de músicas, sons e ilustrações no repositório."
const MENU_DE_TESTE := "Menu de teste (F1)"
const MENU_DE_TESTE_BENCAO := "Bênção: %s"
const MENU_DE_TESTE_ENGENHOCA := "Engenhoca: %s"
const MENU_DE_TESTE_PENAS := "Repor as penas"
const MENU_DE_TESTE_SOMBRA := ["Mostrar o teste de sombra", "Esconder o teste de sombra"]
const MENU_DE_TESTE_SECOES := ["Bênçãos", "Engenhocas e penas", "Ir para a fase", "Sol, sombra e sons", "Relíquias",
	"Loja e eventos (perto de Ícaro)", "Inimigo de elite"]
const MENU_DE_TESTE_RELIQUIAS := ["Dar as 3 relíquias", "Zerar as relíquias"]
const MENU_DE_TESTE_LOJA := "Abrir a loja de Hermes"
const MENU_DE_TESTE_EVENTO := "Evento: %s"
const MENU_DE_TESTE_EVENTOS := {"altar": "altar de bênção", "bau": "baú de Dédalo", "ventania": "ventania", "tempestade": "tempestade de Zeus"}
const MENU_DE_TESTE_INIMIGOS := {"guarda": "Guarda", "guarda_com_escudo": "Com escudo", "guarda_em_torre": "Em torre", "harpia": "Harpia",
	"grifo": "Grifo", "espirito_de_fogo": "Espírito", "fenix": "Fênix"}
const MENU_DE_TESTE_FIM_DA_FASE := "Pular para o fim da fase"
const MENU_DE_TESTE_CHEFE := "Chefe Sol e finais"
const MENU_DE_TESTE_IR_AO_CHEFE := ["Chefe sem relíquias (final verdadeiro)", "Chefe com as 3 relíquias (final secreto)"]
const MENU_DE_TESTE_SOL_A_UM_GOLPE := "Sol a um golpe da supernova"
const MENU_DE_TESTE_INVENCIVEL := ["Ficar invencível", "Deixar de ser invencível"]
const MENU_DE_TESTE_MOSTRAR_MEDIDAS := ["Mostrar altura e FPS", "Esconder altura e FPS"]
const MENU_DE_TESTE_MEDIDAS := "%.0f m · %d FPS"
const MENU_DE_TESTE_GALERIA := "Galeria de sons"
const BENCAOS_NO_HUD := "Bênçãos: %s"
const BENCAO_GANHA := "Bênção: %s"
# --- Chefe Sol e finais --------------------------------------------------------------------
const NOME_DO_CHEFE := "O Senhor do Sol"   ## decisão E (2026-11-16)
const FRASE_DO_CHEFE := "Ele te viu chegar."
const FASES_DO_CHEFE := {ChefeSol.Fase.MAOS: "O Senhor do Sol: acerte o olho das mãos quando abrir",
	ChefeSol.Fase.MASCARA: "O Senhor do Sol: a máscara (o raio varre; fique atrás da coluna)",
	ChefeSol.Fase.CORACAO: "O Senhor do Sol: o coração (acerte quando ele abrir)",
	ChefeSol.Fase.ASCENSAO: "O Senhor do Sol: suba!", ChefeSol.Fase.ALTO: "O Senhor do Sol: o golpe final",
	ChefeSol.Fase.SUPERNOVA: "Supernova", ChefeSol.Fase.VOO_DE_OURO: "Voo de ouro: toque o coração do Sol",
	ChefeSol.Fase.VENCIDO: "O Sol foi vencido", ChefeSol.Fase.ICARO_CAIU: "O Sol"}
const AVISO_DA_MASCARA := "Atrás da coluna, o raio não te alcança!"
const AVISO_DO_CORACAO := "A casca se partiu! Acerte o coração quando ele abrir."
const AVISO_DA_ASCENSAO := "O chão vai sumir! Suba!"
const AVISO_DO_ALTO_DO_CHEFE := "Lá no alto. Termine isto."
const AVISO_DA_SUPERNOVA := "Supernova!"
const AVISO_ICARO_CAI := "A cera derrete..."
const AVISO_DO_VOO_DE_OURO := "Asas de ouro! Voe até o coração do Sol."
# --- Abertura e final secreto (G-049, G-050) ------------------------------------------------
## A abertura (decisão L de 2026-11-16): um texto por quadro (o roteiro da PROPOSTA do Prompt
## Architect, aprovado em estilo e tamanho; o 4º quadro tem duas partes).
const ABERTURA := [
	"Antes do céu, havia o Labirinto.",
	"Dédalo o construiu para o rei Minos. E, por conhecer o caminho, foi trancado nele com seu filho.",
	"Nenhuma porta se abre para quem conhece todas.",
	"Então Dédalo olhou para cima.",
	"Penas, fio e cera.",
	"Nem perto demais do mar, que a água pesa as penas. Nem perto demais do Sol, que o calor desfaz a cera.",
	"E lá no alto, alguém ouviu.",
	"Voe, Ícaro.",
]
## As ilustrações das cutscenes (decisão 5 de 2026-11-27), pelo nome do quadro.
const ILUSTRACAO := "res://assets/interface/cutscenes/%s.jpg"
const ABERTURA_SEGURE_PARA_PULAR := "Segure para pular"
const ABERTURA_TITULO := "ICARUS"
const ABERTURA_PULAR := "Espaço ou clique: pular"
const FRASE_DO_FINAL_SECRETO := "Desta vez, a cera aguentou. Ícaro voa livre."
## Os dois finais em quadros (2026-11-17, PROPOSTA G-068): um texto por quadro; o último é a frase
## final de cada um.
const FINAL_DO_MITO := [
	"Ícaro subiu mais alto do que qualquer um antes dele.",
	"Perto do Sol, a cera amoleceu e as penas se soltaram.",
	"E o céu o devolveu ao mar.",
	FRASE_FINAL,
]
const FINAL_DAS_ASAS := [
	"E as asas de ouro o levaram ao coração do Sol.",   # coracao_01 (2026-11-27, PROPOSTA)
	"As relíquias de Dédalo seguraram a luz do Sol.",
	"O Sol se apagou devagar, e a cera não derreteu.",
	FRASE_DO_FINAL_SECRETO,
]
# --- Fora da partida -----------------------------------------------------------------------
const FIM_TITULO := "A cera não aguentou"
const FIM_ALTURA := "Você chegou a %d m, em %s"
const FIM_NO_CHEFE := "Você chegou ao Sol"
const FIM_PENAS_DOURADAS := "+%d penas douradas  ·  você tem %d"
const FIM_CONQUISTA := "Conquista: %s (+%d)"
const FIM_JOGAR_DE_NOVO := "Jogar de novo"
const OFICINA_TITULO := "Oficina de Dédalo"
const OFICINA_FRASE := "\"Asas melhores, meu filho. Mas lembre: nem perto do Sol.\""
const OFICINA_SALDO := "%d penas douradas"
const OFICINA_PRECO := "%d penas douradas"
const OFICINA_NO_MAXIMO := "no máximo"
## id → [nome, efeito por nível]
const MELHORIAS := {
	"pulo": ["Asas mais fortes", "pulo 4% mais alto por nível"],
	"velocidade": ["Sandálias leves", "anda 5% mais rápido por nível"],
	"flechas": ["Arco de Dédalo", "atira 8% mais depressa por nível"],
	"vida": ["Penas de reserva", "uma pena a mais no começo, por nível"],
	"carretel": ["Carretel de Ariadne", "um carretel a mais no começo"],
	"bencao_inicial": ["Oferenda", "começa com uma bênção comum"],
	"sorte": ["Favor dos deuses", "bênçãos raras e épicas aparecem mais"],
}
const CONQUISTAS_TITULO := "Conquistas"
const CONQUISTAS_CONTAGEM := "%d de %d"
const CONQUISTA_GANHA := "Conquista: %s"
const AVISO_DE_CONQUISTA_TITULO := "Conquista!"
const AVISO_DE_CONQUISTA_PREMIO := "+%d penas douradas"
const TELA_INICIAL_OFICINA := "Oficina"
const TELA_INICIAL_COMO_JOGAR := "Como jogar"
const TELA_INICIAL_OPCOES := "Opções"
const TELA_INICIAL_CONQUISTAS := "Conquistas"
const TITULO_DO_ALTAR := "Os deuses oferecem uma bênção"
const DICA_DO_ALTAR := "Clique numa carta ou aperte 1, 2 ou 3"


## PROVISÓRIO, para o grupo aprovar (G-020 fala só de tela preta e reinício). Liga/desliga:
## Ajustes.TEXTO_NA_TELA_PRETA (não depende de FRASES). Sem recorde (Ajustes.RECORDE = false),
## mostra só a altura.
static func tela_preta(altura: float, melhor_altura: float, altura_foi_recorde: bool) -> String:
	if not Ajustes.RECORDE:
		return "%d m" % roundi(altura)
	if altura_foi_recorde:
		return "%d m. Nova altura recorde!" % roundi(altura)
	return "%d m  ·  recorde %d m" % [roundi(altura), roundi(melhor_altura)]


static func sortear(lista: Array) -> String:
	return lista[randi() % lista.size()] if Ajustes.FRASES and not lista.is_empty() else ""
