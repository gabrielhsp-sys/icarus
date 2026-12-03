class_name PenaPerdida
extends RefCounted
## O relógio da pena recuperável (decisão 4 de 2026-11-27): a pena que um golpe arranca fica
## TEMPO_DA_PENA_PERDIDA segundos no ar e some; encostar nela (depois de ESPERA_DA_PENA_PERDIDA, o
## tempo de ela sair de Ícaro) a pega uma vez.

var _tempo := 0.0
var _pega := false


func avancar(delta: float) -> void:
	_tempo += delta


func sumiu() -> bool:
	return _pega or _tempo >= Ajustes.TEMPO_DA_PENA_PERDIDA


func pode_pegar() -> bool:
	return not sumiu() and _tempo >= Ajustes.ESPERA_DA_PENA_PERDIDA


## Encostou: devolve se pegou agora (quem chama repõe a pena).
func pegar() -> bool:
	if not pode_pegar():
		return false
	_pega = true
	return true


## No último PISCA_DA_PENA_PERDIDA segundo ela pisca (acesa, apagada...): vai sumir.
func visivel() -> bool:
	var falta := Ajustes.TEMPO_DA_PENA_PERDIDA - _tempo
	if falta > Ajustes.PISCA_DA_PENA_PERDIDA:
		return true
	return fmod(_tempo, Ajustes.RITMO_DO_PISCA_DA_PENA) < Ajustes.RITMO_DO_PISCA_DA_PENA * 0.6
