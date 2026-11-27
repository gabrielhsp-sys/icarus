class_name ArcoDoIcaro
extends RefCounted
## FORA DE USO desde 2026-11-27 (G-077: volta o Ícaro de d4bf62e e o tiro a cada
## INTERVALO_ENTRE_FLECHAS, em Icaro._atirar); fica no repositório, com o teste, como era.
## O arco de Ícaro (2026-11-26): o clique puxa o arco (o clipe Icaro_Arco do Ícaro animado) e a
## flecha sai na soltura do clipe, uma por puxada. O clique no meio da puxada não conta. Depois da
## soltura vem o intervalo entre flechas (a Oficina o encurta); segurar o clique puxa de novo.

var _soltura: float
var _puxada := -1.0    ## segundos desde o começo da puxada; -1 = sem puxar
var _espera := 0.0
var _intervalo := 0.0


## soltura: segundos do começo do clipe até a corda soltar (Ajustes.SOLTURA_DO_ARCO, já dividido
## pela velocidade do clipe).
func _init(soltura: float) -> void:
	_soltura = soltura


## O clique: começa a puxar, se não estiver puxando nem esperando o intervalo. `intervalo` vale
## depois desta soltura.
func pedir(intervalo: float) -> bool:
	if _puxada >= 0.0 or _espera > 0.0:
		return false
	_puxada = 0.0
	_intervalo = intervalo
	return true


## Passa o tempo; verdadeiro no quadro em que a corda solta (é a hora de a flecha sair).
func avancar(delta: float) -> bool:
	_espera = maxf(0.0, _espera - delta)
	if _puxada < 0.0:
		return false
	_puxada += delta
	if _puxada < _soltura - 0.0001:
		return false
	_puxada = -1.0
	_espera = _intervalo
	return true


func puxando() -> bool:
	return _puxada >= 0.0
