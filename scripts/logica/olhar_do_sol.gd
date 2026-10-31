class_name OlharDoSol
extends RefCounted
## O olhar do Sol (docs/REWORK.md, mecânica central): calmo por um intervalo, depois o aviso
## (tela dourada e som crescente), depois a explosão de luz, e de novo. Quem chama passa o
## tempo (avancar) e, durante a explosão, se Ícaro está na luz (exposto).

enum Estado { CALMO, AVISO, EXPLOSAO }
enum Efeito { NADA, GOLPE, BLOQUEADO_POR_ATENA }

var intervalo: float
var aviso: float
var explosao: float
## Quantos olhares a bênção de Atena ainda bloqueia.
var bloqueios_de_atena := 0
var _estado := Estado.CALMO
var _restante: float
var _ja_acertou := false


func _init(intervalo_: float, aviso_: float, explosao_: float) -> void:
	intervalo = intervalo_
	aviso = aviso_
	explosao = explosao_
	_restante = intervalo_


func estado() -> Estado:
	return _estado


func avancar(delta: float) -> void:
	_restante -= delta
	while _restante <= 0.0:
		match _estado:
			Estado.CALMO:
				_comecar_aviso(_restante + aviso)
			Estado.AVISO:
				_estado = Estado.EXPLOSAO
				_restante += explosao
			Estado.EXPLOSAO:
				_estado = Estado.CALMO
				_restante += intervalo


## Começa o aviso agora (menu de teste).
func forcar() -> void:
	_comecar_aviso(aviso)


## Fração do estado atual que já passou (0 a 1), para o aviso crescer na tela.
func fracao() -> float:
	var total: float = {Estado.CALMO: intervalo, Estado.AVISO: aviso, Estado.EXPLOSAO: explosao}[_estado]
	return clampf(1.0 - _restante / total, 0.0, 1.0)


## Chamado a cada quadro com "Ícaro está na luz direta?". Na explosão, a primeira vez na luz é
## um golpe (ou Atena bloqueia); o resto do mesmo olhar não acerta de novo.
func exposto(na_luz: bool) -> Efeito:
	if _estado != Estado.EXPLOSAO or not na_luz or _ja_acertou:
		return Efeito.NADA
	_ja_acertou = true
	if bloqueios_de_atena > 0:
		bloqueios_de_atena -= 1
		return Efeito.BLOQUEADO_POR_ATENA
	return Efeito.GOLPE


func _comecar_aviso(restante: float) -> void:
	_estado = Estado.AVISO
	_restante = restante
	_ja_acertou = false
