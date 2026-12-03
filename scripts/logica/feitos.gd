class_name Feitos
extends RefCounted
## O que aconteceu numa partida, para as conquistas (Conquistas.LISTA): cada função conta um
## acontecimento e devolve os ids das conquistas que a partida acabou de cumprir (cada uma, no
## máximo uma vez por partida). Não sabe se a conquista já foi ganha em outra partida: isso é de
## Conquistas.

const TODAS := ["primeiro_voo", "acima_das_nuvens", "perto_do_sol", "cara_a_cara", "o_mito", "asas_de_ouro",
	"herdeiro_de_dedalo", "mira_de_artemis", "intocado", "fio_da_meada", "bom_fregues", "abencoado"]
## A conquista de chegar a cada fase (índice da fase: 1 = Cidade, 3 = Nuvens, 4 = Céu).
const POR_FASE := {1: "primeiro_voo", 3: "acima_das_nuvens", 4: "perto_do_sol"}
const INIMIGOS_PARA_A_MIRA := 25
const BENCAOS_PARA_ABENCOADO := 4

var inimigos_derrubados := 0
var _altura_da_fase: float
var _fase := 0
var _golpes_na_fase := 0
var _cumpridas: Array = []


## altura_da_fase: metros de cada fase (as 5 têm a mesma altura).
func _init(altura_da_fase: float) -> void:
	_altura_da_fase = altura_da_fase


## Ícaro chegou a esta altura (a maior da partida).
func subiu(altura: float) -> Array:
	var novas := []
	var fase := floori(altura / _altura_da_fase)
	while _fase < fase:
		if _golpes_na_fase == 0:
			novas.append_array(_cumprir("intocado"))
		_fase += 1
		_golpes_na_fase = 0
		if POR_FASE.has(_fase):
			novas.append_array(_cumprir(POR_FASE[_fase]))
	return novas


func levou_golpe() -> void:
	_golpes_na_fase += 1


func derrubou_inimigo() -> Array:
	inimigos_derrubados += 1
	return _cumprir("mira_de_artemis") if inimigos_derrubados >= INIMIGOS_PARA_A_MIRA else []


func salvo_pelo_fio() -> Array:
	return _cumprir("fio_da_meada")


func comprou() -> Array:
	return _cumprir("bom_fregues")


func tem_bencaos(quantas: int) -> Array:
	return _cumprir("abencoado") if quantas >= BENCAOS_PARA_ABENCOADO else []


func tem_reliquias(quantas: int) -> Array:
	return _cumprir("herdeiro_de_dedalo") if quantas >= Finais.RELIQUIAS_PARA_O_SECRETO else []


func chegou_ao_chefe() -> Array:
	return _cumprir("cara_a_cara")


func terminou(final: Finais.Final) -> Array:
	match final:
		Finais.Final.VERDADEIRO:
			return _cumprir("o_mito")
		Finais.Final.SECRETO:
			return _cumprir("asas_de_ouro")
	return []


func _cumprir(id: String) -> Array:
	if id in _cumpridas:
		return []
	_cumpridas.append(id)
	return [id]
