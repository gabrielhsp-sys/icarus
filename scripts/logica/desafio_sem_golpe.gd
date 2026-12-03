class_name DesafioSemGolpe
extends RefCounted
## O desafio da relíquia da Subida (G-028): subir do começo ao fim sem levar golpe. Começa quando
## Ícaro passa da altura do começo; um golpe no meio perde a relíquia nesta partida; chegar ao
## fim (com FOLGA) vence e abre o selo.

enum Estado { ESPERANDO, EM_CURSO, VENCIDO, PERDIDO }

const FOLGA := 0.5   ## metros abaixo do fim que já contam como chegar

var estado := Estado.ESPERANDO
var _comeco: float
var _fim: float


func _init(comeco: float, fim: float) -> void:
	_comeco = comeco
	_fim = fim


## Ícaro está na altura `y`. Devolve true se o estado mudou.
func subiu(y: float) -> bool:
	if estado == Estado.ESPERANDO and y >= _comeco:
		estado = Estado.EM_CURSO
		if y < _fim - FOLGA:
			return true
	if estado == Estado.EM_CURSO and y >= _fim - FOLGA:
		estado = Estado.VENCIDO
		return true
	return false


## Ícaro levou um golpe. Devolve true se isso perdeu o desafio.
func golpe() -> bool:
	if estado != Estado.EM_CURSO:
		return false
	estado = Estado.PERDIDO
	return true
