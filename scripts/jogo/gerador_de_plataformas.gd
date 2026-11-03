class_name GeradorDePlataformas
extends Node3D
## Põe as plataformas, os inimigos e os itens de poder das fases da partida (docs/REWORK.md):
## no começo da partida, Fases.montar sorteia os pedaços de cada fase; enquanto Ícaro sobe, o
## gerador cria o que fica até ALCANCE_DA_GERACAO_ACIMA acima da câmera e apaga o que ficou
## para baixo da tela.

const CENAS := {
	"fixa": preload("res://scenes/plataformas/plataforma_fixa.tscn"),
	"movel": preload("res://scenes/plataformas/plataforma_movel.tscn"),
	"instavel": preload("res://scenes/plataformas/plataforma_instavel.tscn"),
	"pula_pula": preload("res://scenes/plataformas/plataforma_pula_pula.tscn"),
	"desmoronavel": preload("res://scenes/plataformas/plataforma_desmoronavel.tscn"),
	"nuvem": preload("res://scenes/plataformas/plataforma_nuvem.tscn"),
}
const CENA_DOS_ESPINHOS := preload("res://scenes/obstaculos/espinhos.tscn")
const CENA_DA_CORRENTE := preload("res://scenes/obstaculos/corrente_de_vento.tscn")
const CENA_DA_RAJADA := preload("res://scenes/obstaculos/rajada_lateral.tscn")
const CENA_DA_RELIQUIA := preload("res://scenes/itens/reliquia.tscn")
const CENA_DA_BANCA := preload("res://scenes/itens/banca_de_hermes.tscn")
const CENA_DA_VENTANIA := preload("res://scenes/eventos/ventania.tscn")
const CENA_DA_TEMPESTADE := preload("res://scenes/eventos/tempestade.tscn")
## Inimigos por tipo (G-028; tabela em docs/REWORK.md). Os três guardas usam a mesma cena.
const CENAS_DOS_INIMIGOS := {
	"guarda": preload("res://scenes/inimigos/guarda.tscn"),
	"guarda_com_escudo": preload("res://scenes/inimigos/guarda.tscn"),
	"guarda_em_torre": preload("res://scenes/inimigos/guarda.tscn"),
	"harpia": preload("res://scenes/inimigos/harpia.tscn"),
	"grifo": preload("res://scenes/inimigos/grifo.tscn"),
	"espirito_de_fogo": preload("res://scenes/inimigos/espirito_de_fogo.tscn"),
	"fenix": preload("res://scenes/inimigos/fenix.tscn"),
}
const CENA_DO_ITEM := preload("res://scenes/itens/item_de_poder.tscn")
const CENA_DA_PENA := preload("res://scenes/itens/pena_solta.tscn")
const CENA_DA_DRACMA := preload("res://scenes/itens/dracma_solta.tscn")
const CENA_DA_COLUNA := preload("res://scenes/cenario/coluna.tscn")
const CENA_DO_BAU := preload("res://scenes/itens/bau.tscn")
const CENA_DO_ALTAR := preload("res://scenes/itens/altar.tscn")
const GRUPO_QUE_SE_APAGA_SOZINHO := "se_apaga_sozinho"   ## ventania e tempestade duram além da base
const LADO_DO_BAU := 0.8   ## do centro da plataforma, para o lado contrário ao da coluna
const COLUNA_ATRAS := -0.6   ## z da coluna: atrás de Ícaro, que passa na frente

var _sorteio := RandomNumberGenerator.new()
var _fases: Dictionary
## Semente fixa da partida (a sonda de dificuldade usa); negativa = sorteada.
var semente := -1
var _proximos := {"plataformas": 0, "inimigos": 0, "itens": 0, "penas": 0, "dracmas": 0, "colunas": 0, "baus": 0, "altares": 0,
	"espinhos": 0, "ventos": 0, "rajadas": 0, "reliquias": 0, "lojas": 0, "ventanias": 0, "tempestades": 0}


func _ready() -> void:
	if semente >= 0:
		_sorteio.seed = semente
	else:
		_sorteio.randomize()
	_fases = Fases.montar(_sorteio, Ajustes.PEDACOS_POR_FASE, Partida.reliquias.guardadas())


## Chamado pela cena do jogo a cada quadro, com a altura da câmera e da borda de baixo.
func atualizar(altura_da_camera: float, borda_de_baixo: float) -> void:
	var limite := altura_da_camera + Ajustes.ALCANCE_DA_GERACAO_ACIMA
	for lista in _proximos:
		var coisas: Array = _fases[lista]
		while _proximos[lista] < coisas.size() and coisas[_proximos[lista]]["y"] < limite:
			_criar(lista, coisas[_proximos[lista]])
			_proximos[lista] += 1
	for filho in get_children():
		if filho is Node3D and filho.position.y < borda_de_baixo - Ajustes.DISTANCIA_PARA_APAGAR_ABAIXO \
				and not filho.is_in_group(GRUPO_QUE_SE_APAGA_SOZINHO):
			filho.queue_free()


## A última plataforma da fase (menu de teste: pular para o fim da fase), como {"x", "y"}.
func fim_da_fase(fase: int) -> Dictionary:
	var ultima := {}
	for p in _fases["plataformas"]:
		if p["fase"] == fase and p["y"] < (fase + 1) * Ajustes.PEDACOS_POR_FASE * Pedacos.ALTURA - 0.01:
			ultima = p
	return ultima


## A plataforma mais baixa que não quebra, acima de `altura_minima` (o fio de Ariadne volta
## para ela quando a última plataforma segura de Ícaro já ficou para trás).
func plataforma_segura_acima(altura_minima: float) -> Plataforma:
	var melhor: Plataforma = null
	for filho in get_children():
		var plataforma := filho as Plataforma
		if plataforma == null or not plataforma.segura() or plataforma.global_position.y < altura_minima:
			continue
		if melhor == null or plataforma.global_position.y < melhor.global_position.y:
			melhor = plataforma
	return melhor


func _criar(lista: String, coisa: Dictionary) -> void:
	var fator := Dificuldade.fator(coisa["y"], Ajustes.ALTURA_DO_CEU, Ajustes.EXPOENTE_DA_DIFICULDADE)
	var no: Node3D
	match lista:
		"plataformas":
			no = CENAS[coisa["tipo"]].instantiate()
			no.largura = coisa.get("largura", Plataforma.LARGURA_DA_CENA)
			if no is PlataformaMovel:
				no.velocidade = Dificuldade.valor(
					Ajustes.VELOCIDADE_DA_PLATAFORMA_MOVEL_NO_COMECO, Ajustes.VELOCIDADE_DA_PLATAFORMA_MOVEL_NO_FIM, fator)
		"inimigos":
			no = CENAS_DOS_INIMIGOS[coisa["tipo"]].instantiate()
			no.tipo = coisa["tipo"]
			no.elite = coisa["elite"]
		"itens":
			no = CENA_DO_ITEM.instantiate()
			var tipos := Ajustes.DURACAO_DOS_PODERES.keys()
			no.tipo = tipos[_sorteio.randi_range(0, tipos.size() - 1)]
		"penas":
			no = CENA_DA_PENA.instantiate()
		"dracmas":
			no = CENA_DA_DRACMA.instantiate()
		"altares":
			no = CENA_DO_ALTAR.instantiate()
		"espinhos":
			no = CENA_DOS_ESPINHOS.instantiate()
			no.largura = coisa["largura"]
		"ventos":
			no = CENA_DA_CORRENTE.instantiate()
			no.altura = coisa["altura"]
		"reliquias":
			no = CENA_DA_RELIQUIA.instantiate()
			no.id = coisa["id"]
			no.desafio = coisa["desafio"]
		"lojas":
			no = CENA_DA_BANCA.instantiate()
		"ventanias":
			no = CENA_DA_VENTANIA.instantiate()
			no.lado = coisa["lado"]
			no.position = Vector3(0.0, coisa["y"], 0.0)
			add_child(no)
			return
		"tempestades":
			no = CENA_DA_TEMPESTADE.instantiate()
			no.altura = coisa["altura"]
			no.position = Vector3(0.0, coisa["y"], 0.0)
			add_child(no)
			return
		"rajadas":
			no = CENA_DA_RAJADA.instantiate()
			no.altura = coisa["altura"]
			no.lado = coisa["lado"]
			no.position = Vector3(0.0, coisa["y"], 0.0)
			add_child(no)
			return
		"colunas":
			no = CENA_DA_COLUNA.instantiate()
			no.position = Vector3(coisa["x"] + Ajustes.LADO_DO_SOL * Ajustes.DESLOCAMENTO_DA_COLUNA, coisa["y"], COLUNA_ATRAS)
			add_child(no)
			return
		"baus":
			no = CENA_DO_BAU.instantiate()
			no.position = Vector3(coisa["x"] - Ajustes.LADO_DO_SOL * LADO_DO_BAU, coisa["y"], 0.0)
			add_child(no)
			return
	no.position = Vector3(coisa["x"], coisa["y"], 0.0)
	add_child(no)
