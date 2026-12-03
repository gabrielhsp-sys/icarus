class_name CargasDeAsa
extends RefCounted
## Carga de asa (docs/REWORK.md, glossário): 1 dash e 1 bater de asas por pulo; pousar
## recarrega os dois. Planar não gasta carga. Não tem relação com as penas.

var _dash := true
var _asas := true


## Gasta o dash, se ainda houver neste pulo. Devolve se gastou.
func usar_dash() -> bool:
	if not _dash:
		return false
	_dash = false
	return true


## Gasta o bater de asas (pulo extra), se ainda houver neste pulo. Devolve se gastou.
func usar_asas() -> bool:
	if not _asas:
		return false
	_asas = false
	return true


## Ícaro pousou numa plataforma: recarrega o dash e o bater de asas.
func pousou() -> void:
	_dash = true
	_asas = true


func tem_dash() -> bool:
	return _dash


func tem_asas() -> bool:
	return _asas
