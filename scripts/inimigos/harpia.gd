class_name Harpia
extends InimigoVoador
## Harpia (Subida, G-028). Só ataca Ícaro na luz (na sombra ela não o vê). Ao vê-lo,
## grita e marca a linha do mergulho (aviso); depois mergulha reto até o ponto marcado e volta
## devagar para o ninho. A fênix mergulha igual, mas sem olhar a luz.

var _mergulho := 0.0


func _ve() -> bool:
	return global_position.distance_to(_ponto) <= _alcance() and not _luz.esconde_dos_inimigos(_icaro.centro())


func _alcance() -> float:
	return Ajustes.ALCANCE_DA_HARPIA


func _comecar_ataque() -> void:
	_mergulho = 0.0
	Sons.tocar(tipo + "_ataque")


## Mergulha até passar do ponto marcado (ou até o tempo máximo).
func _mover_atacando(delta: float) -> bool:
	_mergulho += delta
	var rumo := (_alvo_do_ataque - centro())
	var passo := Ajustes.VELOCIDADE_DO_MERGULHO * delta
	if rumo.length() <= passo or _mergulho >= Ajustes.TEMPO_MAXIMO_DO_MERGULHO:
		return false
	global_position += rumo.normalized() * passo
	_virado = signf(rumo.x) if absf(rumo.x) > 0.1 else _virado
	return true
