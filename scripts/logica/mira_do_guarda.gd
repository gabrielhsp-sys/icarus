class_name MiraDoGuarda
extends RefCounted
## A mira do guarda de Minos (G-027). Vigiando, ao ver Ícaro começa a mirar (a linha vermelha
## avisa); depois de `tempo_de_mira` segundos vendo, atira e recarrega. Um piscar sem ver Ícaro
## (menos que `memoria`) só pausa a mira; sumir por mais tempo cancela. Antes (etapa 1) qualquer
## quadro sem ver recomeçava a mira, e com Ícaro passando pela sombra o guarda quase nunca atirava.

enum Estado { VIGIANDO, MIRANDO, RECARREGANDO }

var estado := Estado.VIGIANDO
var _tempo_de_mira: float
var _recarga: float
var _memoria: float
var _mirado := 0.0
var _sem_ver := 0.0
var _recarregando := 0.0


func _init(tempo_de_mira: float, recarga: float, memoria: float) -> void:
	_tempo_de_mira = tempo_de_mira
	_recarga = recarga
	_memoria = memoria


## Um quadro de `delta` segundos, vendo ou não Ícaro. Devolve true no quadro do disparo.
func passo(delta: float, ve: bool) -> bool:
	match estado:
		Estado.VIGIANDO:
			if ve:
				estado = Estado.MIRANDO
				_mirado = 0.0
				_sem_ver = 0.0
		Estado.MIRANDO:
			if ve:
				_sem_ver = 0.0
				_mirado += delta
				if _mirado >= _tempo_de_mira - 0.0001:
					estado = Estado.RECARREGANDO
					_recarregando = _recarga
					return true
			else:
				_sem_ver += delta
				if _sem_ver > _memoria:
					estado = Estado.VIGIANDO
		Estado.RECARREGANDO:
			_recarregando -= delta
			if _recarregando <= 0.0:
				estado = Estado.VIGIANDO
	return false


## Quanto da mira já passou, de 0 a 1 (a linha vermelha fica mais forte).
func progresso() -> float:
	return clampf(_mirado / _tempo_de_mira, 0.0, 1.0) if estado == Estado.MIRANDO else 0.0
