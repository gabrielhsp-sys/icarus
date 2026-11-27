class_name VooDeOuro
extends RefCounted
## O Voo de Ouro com a câmera atrás (decisão 3 de 2026-11-27): Ícaro voa de costas para a câmera,
## pelo fundo da cena (−z), rumo ao coração do Sol. Lógica pura, em metros, relativa ao começo do
## voo: x e y são o desvio do eixo (as teclas), z é o caminho (0 no começo, −distancia no coração).

var posicao := Vector3.ZERO
var distancia: float
var _chegou := false
var _desvio := Vector2.ZERO   ## velocidade de lado e de altura (as teclas)
var _empurrao := 0.0          ## m/s para trás que a última onda deu; some aos poucos
## As ondas a caminho: {"id", "z": onde o anel está no caminho, "vao": para onde o vão está virado}.
var ondas: Array[Dictionary] = []
var _ondas_soltas := 0
var _desde_a_onda: float
var _sorteio := RandomNumberGenerator.new()


func _init(distancia_: float, semente := 0) -> void:
	distancia = distancia_
	_sorteio.seed = semente
	_desde_a_onda = Ajustes.INTERVALO_DAS_ONDAS - Ajustes.PRIMEIRA_ONDA_DO_VOO


## Um quadro do voo; `rumo` é o eixo das teclas (x para a direita, y para cima). Devolve os
## eventos do quadro: "onda" (um anel saiu do coração), "empurrou" (um anel bateu em Ícaro: ele
## volta um pouco; não fere) e "chegou" (encostou no coração: o golpe final).
func avancar(delta: float, rumo: Vector2) -> Array[String]:
	var eventos: Array[String] = []
	if _chegou:
		return eventos
	_desvio = _desvio.move_toward(rumo.limit_length(1.0) * Ajustes.VELOCIDADE_DO_VOO, Ajustes.ACELERACAO_DO_VOO * delta)
	var no_plano := (Vector2(posicao.x, posicao.y) + _desvio * delta).limit_length(Ajustes.RAIO_DO_CORREDOR)
	posicao.x = no_plano.x
	posicao.y = no_plano.y
	posicao.z -= (Ajustes.AVANCO_DO_VOO - _empurrao) * delta
	_empurrao = move_toward(_empurrao, 0.0, Ajustes.FREIO_DO_EMPURRAO * delta)
	_desde_a_onda += delta
	# perto do coração ele para de soltar ondas: uma nascida colada em Ícaro não daria tempo de desviar
	if _desde_a_onda >= Ajustes.INTERVALO_DAS_ONDAS and posicao.z > -distancia + Ajustes.SEM_ONDAS_PERTO_DO_CORACAO:
		_desde_a_onda = 0.0
		_ondas_soltas += 1
		ondas.append({"id": _ondas_soltas, "z": -distancia, "vao": _sorteio.randf_range(-PI, PI)})
		eventos.append("onda")
	for onda: Dictionary in ondas.duplicate():
		var antes: float = onda["z"]
		onda["z"] = antes + Ajustes.VELOCIDADE_DAS_ONDAS * delta
		if antes < posicao.z and onda["z"] >= posicao.z and onda_acerta(Vector2(posicao.x, posicao.y), onda["vao"]):
			_empurrao = Ajustes.EMPURRAO_DA_ONDA
			eventos.append("empurrou")
		if onda["z"] > posicao.z + Ajustes.ONDA_SOME_ATRAS:
			ondas.erase(onda)
	if posicao.z <= -distancia + Ajustes.RAIO_DO_TOQUE:
		_chegou = true
		eventos.append("chegou")
	return eventos


func chegou() -> bool:
	return _chegou


## A onda da supernova é um anel cheio, com um vão (um setor aberto) virado para `vao` (radianos,
## 0 = à direita, PI/2 = em cima). Bate em quem passa fora do vão ou perto do eixo (o miolo é fechado).
static func onda_acerta(desvio: Vector2, vao: float) -> bool:
	if desvio.length() < Ajustes.MIOLO_DA_ONDA:
		return true
	return absf(angle_difference(desvio.angle(), vao)) > deg_to_rad(Ajustes.VAO_DA_ONDA) / 2.0
