class_name FilaDeConquistas
extends RefCounted
## A fila do aviso de conquista (PROPOSTA G-053): uma conquista por vez, na ordem em que vieram;
## cada uma desce (entrar), fica (parado) e sobe (sair) sozinha. Regra pura; quem desenha é
## AvisoDeConquista. `descida()` vai de 0 (escondido acima da tela) a 1 (todo à vista).

var _entrar: float
var _parado: float
var _sair: float
var _fila: Array[String] = []
var _atual := ""
var _tempo := 0.0


func _init(entrar: float, parado: float, sair: float) -> void:
	_entrar = entrar
	_parado = parado
	_sair = sair


## Chegou uma conquista. A mesma que já está na tela ou na fila não entra de novo.
func entrar(id: String) -> void:
	if id == _atual or id in _fila:
		return
	if _atual == "":
		_atual = id
		_tempo = 0.0
	else:
		_fila.append(id)


## Passa o tempo. Um quadro longo termina a de agora e chama a próxima (que começa do zero).
## `segurar` (a faixa com o título da fase está na tela): a que ainda não começou a descer espera;
## a que já desceu segue normalmente.
func avancar(delta: float, segurar := false) -> void:
	if _atual == "" or (segurar and _tempo == 0.0):
		return
	_tempo += delta
	if _tempo >= _entrar + _parado + _sair:
		_atual = _fila.pop_front() if not _fila.is_empty() else ""
		_tempo = 0.0


func mostrando() -> String:
	return _atual


func esperando() -> int:
	return _fila.size()


func na_fila(id: String) -> bool:
	return id == _atual or id in _fila


func descida() -> float:
	if _atual == "":
		return 0.0
	if _tempo < _entrar:
		return _tempo / _entrar
	if _tempo < _entrar + _parado:
		return 1.0
	return clampf(1.0 - (_tempo - _entrar - _parado) / _sair, 0.0, 1.0)
