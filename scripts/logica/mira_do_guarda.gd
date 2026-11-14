class_name MiraDoGuarda
extends RefCounted
## A mira do guarda de Minos (G-027). Vigiando, ao ver Ícaro começa a mirar (a linha vermelha
## avisa); depois de `tempo_de_mira` segundos vendo, atira e recarrega. Um piscar sem ver Ícaro
## (menos que `memoria`) só pausa a mira; sumir por mais tempo cancela. Antes (etapa 1) qualquer
## quadro sem ver recomeçava a mira, e com Ícaro passando atrás de uma cobertura o guarda quase nunca atirava.
## Desde G-029, começar a mirar pede `tempo_para_ver` segundos seguidos vendo, e nos últimos
## `tempo_de_trava` segundos a mira trava (travada): é a hora de sair da frente.

enum Estado { VIGIANDO, MIRANDO, RECARREGANDO }

var estado := Estado.VIGIANDO
var _tempo_de_mira: float
var _recarga: float
var _memoria: float
var _tempo_para_ver: float
var _tempo_de_trava: float
var _vendo := 0.0
var _mirado := 0.0
var _sem_ver := 0.0
var _recarregando := 0.0


func _init(tempo_de_mira: float, recarga: float, memoria: float, tempo_para_ver := 0.0, tempo_de_trava := 0.0) -> void:
	_tempo_para_ver = tempo_para_ver
	_tempo_de_trava = tempo_de_trava
	_tempo_de_mira = tempo_de_mira
	_recarga = recarga
	_memoria = memoria


## Um quadro de `delta` segundos, vendo ou não Ícaro. Devolve true no quadro do disparo.
func passo(delta: float, ve: bool) -> bool:
	match estado:
		Estado.VIGIANDO:
			_vendo = _vendo + delta if ve else 0.0
			if ve and _vendo >= _tempo_para_ver - 0.0001:
				estado = Estado.MIRANDO
				_vendo = 0.0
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


## Nos últimos instantes da mira, ela não segue mais o alvo.
func travada() -> bool:
	return estado == Estado.MIRANDO and _tempo_de_trava > 0.0 and _mirado >= _tempo_de_mira - _tempo_de_trava - 0.0001


## Para onde atirar (G-029): onde o alvo vai estar quando a flecha chegar, se seguir como está.
## `antecipacao` de 0 (o ponto atual) a 1 (o caminho previsto inteiro).
static func ponto_previsto(saida: Vector3, alvo: Vector3, velocidade_do_alvo: Vector3, velocidade_da_flecha: float, antecipacao: float) -> Vector3:
	var voo := saida.distance_to(alvo) / velocidade_da_flecha
	return alvo + velocidade_do_alvo * voo * antecipacao
