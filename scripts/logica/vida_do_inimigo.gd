class_name VidaDoInimigo
extends RefCounted
## Vida de um inimigo (G-027, tabela em docs/REWORK.md): quantas flechas de Ícaro ele aguenta.
## Com escudo, a flecha que vem de frente (na direção para onde ele está virado, sem vir muito
## de cima) é bloqueada. Quem aguenta mais de uma flecha mostra a barrinha de vida. A fênix
## (G-028) renasce uma vez: a flecha que a derrubaria devolve RENASCEU, com `renasce` de vida.

enum Resultado { FERIDO, DERRUBADO, BLOQUEADA, RENASCEU }


var _maximo: int
var _restante: int
var _escudo: bool
var _renasce: int


func _init(flechas: int, escudo: bool, renasce := 0) -> void:
	_maximo = flechas
	_restante = flechas
	_escudo = escudo
	_renasce = renasce


## Uma flecha de Ícaro acertou, andando na direção `direcao`, com o inimigo virado para `virado`
## (-1 = esquerda, 1 = direita).
func acertar(direcao: Vector3, virado: float) -> Resultado:
	if bloqueia(direcao, virado):
		return Resultado.BLOQUEADA
	_restante -= 1
	if _restante > 0:
		return Resultado.FERIDO
	if _renasce > 0:
		_maximo = _renasce
		_restante = _renasce
		_renasce = 0
		return Resultado.RENASCEU
	return Resultado.DERRUBADO


## O escudo segura esta flecha? (sem gastar vida: a flecha pergunta antes, para quicar)
func bloqueia(direcao: Vector3, virado: float) -> bool:
	return _escudo and _de_frente(direcao, virado)


func restante() -> int:
	return _restante


func mostra_barra() -> bool:
	return _maximo > 1


## Quanto da vida sobra, de 0 a 1 (a barrinha).
func fracao() -> float:
	return float(_restante) / float(_maximo)


## A flecha anda contra o lado para onde o inimigo olha, sem vir de cima demais.
static func _de_frente(direcao: Vector3, virado: float) -> bool:
	var plana := Vector2(direcao.x, direcao.y).normalized()
	var acima := rad_to_deg(asin(absf(plana.y)))
	return plana.x * virado < 0.0 and acima <= Ajustes.ANGULO_DO_ESCUDO
