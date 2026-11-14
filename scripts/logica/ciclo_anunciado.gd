class_name CicloAnunciado
extends RefCounted
## Um relógio de três tempos que se repete: calmo por um intervalo, depois o aviso, depois o
## tempo ativo, e de novo. É o relógio da rajada lateral (aviso e sopro) e, por dentro, o do olhar
## do Sol do chefe (aviso e explosão). Quem chama passa o tempo (avancar) e pergunta o estado.

enum Estado { CALMO, AVISO, ATIVO }

var intervalo: float
var aviso: float
var ativo: float
var _estado := Estado.CALMO
var _restante: float
var _voltas := 0


func _init(intervalo_: float, aviso_: float, ativo_: float) -> void:
	intervalo = intervalo_
	aviso = aviso_
	ativo = ativo_
	_restante = intervalo_


func estado() -> Estado:
	return _estado


## Quantos avisos já começaram (quem usa o relógio sabe quando começou um ciclo novo).
func voltas() -> int:
	return _voltas


func avancar(delta: float) -> void:
	_restante -= delta
	while _restante <= 0.0:
		match _estado:
			Estado.CALMO:
				_comecar_aviso(_restante + aviso)
			Estado.AVISO:
				_estado = Estado.ATIVO
				_restante += ativo
			Estado.ATIVO:
				_estado = Estado.CALMO
				_restante += intervalo


## Começa o aviso agora, sem esperar o intervalo.
func forcar() -> void:
	_comecar_aviso(aviso)


## Fração do estado atual que já passou (0 a 1).
func fracao() -> float:
	var total: float = {Estado.CALMO: intervalo, Estado.AVISO: aviso, Estado.ATIVO: ativo}[_estado]
	if is_inf(total) or total <= 0.0:
		return 0.0
	return clampf(1.0 - _restante / total, 0.0, 1.0)


func _comecar_aviso(restante: float) -> void:
	_estado = Estado.AVISO
	_restante = restante
	_voltas += 1
