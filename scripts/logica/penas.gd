class_name Penas
extends RefCounted
## As penas das asas de Ícaro, que são a vida dele na partida (docs/REWORK.md, glossário).
## Cada golpe arranca uma; uma pena solta no caminho repõe uma, até o máximo.

var maximo: int
var _atual: int


func _init(maximo_: int) -> void:
	maximo = maximo_
	_atual = maximo_


func atual() -> int:
	return _atual


## Sem nenhuma pena, Ícaro cai e a partida acaba.
func acabaram() -> bool:
	return _atual == 0


## Um golpe: arranca uma pena.
func arrancar() -> void:
	_atual = maxi(0, _atual - 1)


## Pena de Atena (G-028): uma pena a mais no máximo, já reposta.
func aumentar_maximo(quantas: int) -> void:
	maximo += quantas
	_atual = mini(_atual + quantas, maximo)


## Uma pena solta: repõe uma, até o máximo. Sem penas Ícaro já caiu, e ela não conta.
## Devolve se repôs.
func repor() -> bool:
	if _atual == 0 or _atual == maximo:
		return false
	_atual += 1
	return true
