class_name ControleDoPulo
extends RefCounted
## Pulo manual (G-027, docs/REWORK.md, Movimento). Recebe, a cada quadro de física, se Ícaro está
## no chão, se o Espaço está apertado e a velocidade vertical, e devolve o que fazer.

enum Acao { NADA, PULAR, CORTAR, BATER_ASAS }

var cargas: CargasDeAsa
## Decisão K (2026-11-16): ligado, Ícaro pula sozinho (pulo inteiro) sempre que está no chão; o
## resto do controle (bater as asas, planar, dash) não muda. Começa desligado (Opcoes).
var pulo_automatico := false
## Segurando um aperto feito no ar, já caindo: cai devagar. Planar não gasta carga.
var planando := false
var _tolerancia_da_borda: float
var _tolerancia_do_pouso: float
var _limiar_do_toque: float   ## segurando no ar além disto, já caindo, plana
var _espaco_antes := false
var _no_chao_antes := false
var _fora_do_chao := INF   ## segundos desde que saiu do chão sem pular (INF = pulou ou nunca pisou)
var _desde_o_toque := INF  ## segundos desde o último aperto no ar ainda não usado (INF = nenhum)
var _segurado_no_ar := -1.0  ## segundos com o Espaço apertado desde um aperto no ar (-1 = não é aperto no ar)
var _asas_guardadas := false  ## aperto no ar com pouso previsto: vira pulo ao pousar, ou bater de asas se não pousar
var _cortavel := false   ## subindo de um pulo manual: soltar o Espaço corta a subida


func _init(cargas_: CargasDeAsa, tolerancia_da_borda: float, tolerancia_do_pouso: float, limiar_do_toque: float) -> void:
	cargas = cargas_
	_tolerancia_da_borda = tolerancia_da_borda
	_tolerancia_do_pouso = tolerancia_do_pouso
	_limiar_do_toque = limiar_do_toque


## pouso_previsto: Ícaro vai pousar dentro da tolerância do pouso (vai_pousar, com um raio para
## baixo). Aí o aperto no ar é pulo guardado, não bater de asas (G-028).
func passo(delta: float, no_chao: bool, espaco: bool, vy: float, pouso_previsto := false) -> Acao:
	var apertou := espaco and not _espaco_antes
	_espaco_antes = espaco
	var acao := _decidir(delta, no_chao, espaco, apertou, vy, pouso_previsto)
	planando = not no_chao and _segurado_no_ar >= _limiar_do_toque and vy < 0.0
	return acao


## Ícaro foi lançado sem o Espaço (o pula-pula lança sozinho): não é pulo manual, então soltar o
## Espaço não corta a subida e a tolerância da borda acaba.
func lancado() -> void:
	_fora_do_chao = INF
	_desde_o_toque = INF
	_cortavel = false
	_segurado_no_ar = -1.0
	_asas_guardadas = false


## Caindo (ou subindo) a `vy`, com o chão a `distancia` metros embaixo dos pés: pousa antes de
## `tolerancia` segundos? Conta a queda livre: −vy·t + g·t²/2.
static func vai_pousar(distancia: float, vy: float, gravidade: float, tolerancia: float) -> bool:
	return distancia <= -vy * tolerancia + gravidade * tolerancia * tolerancia / 2.0


func _decidir(delta: float, no_chao: bool, espaco: bool, apertou: bool, vy: float, pouso_previsto: bool) -> Acao:
	_fora_do_chao = 0.0 if no_chao else _fora_do_chao + delta
	_desde_o_toque = 0.0 if apertou else _desde_o_toque + delta
	if no_chao and not _no_chao_antes:
		cargas.pousou()   # só no pouso: um dash gasto no chão volta no próximo pouso
	_no_chao_antes = no_chao
	var automatico := pulo_automatico and no_chao and not espaco
	var pede_pulo := apertou or (no_chao and _desde_o_toque <= _tolerancia_do_pouso) or automatico
	if pede_pulo and _fora_do_chao <= _tolerancia_da_borda:
		_fora_do_chao = INF
		_desde_o_toque = INF
		_cortavel = not automatico   # o pulo automático é inteiro: soltar o Espaço não corta
		_segurado_no_ar = -1.0
		_asas_guardadas = false
		return Acao.PULAR
	if no_chao:
		_asas_guardadas = false
	if apertou:
		_segurado_no_ar = 0.0
		# G-028: o aperto no ar bate as asas no mesmo quadro. Se o pouso está previsto, vale como
		# pulo guardado; se Ícaro não pousar a tempo, bate as asas ao fim da tolerância.
		if not no_chao and pouso_previsto:
			_asas_guardadas = true
		elif not no_chao and cargas.usar_asas():
			_desde_o_toque = INF
			return Acao.BATER_ASAS
	elif espaco and _segurado_no_ar >= 0.0:
		_segurado_no_ar += delta
	elif not espaco and _segurado_no_ar >= 0.0:
		_segurado_no_ar = -1.0
	if _asas_guardadas and _desde_o_toque > _tolerancia_do_pouso:
		_asas_guardadas = false
		if cargas.usar_asas():
			_desde_o_toque = INF
			return Acao.BATER_ASAS
	if _cortavel and (vy <= 0.0 or no_chao):
		_cortavel = false
	if _cortavel and not espaco:
		_cortavel = false
		return Acao.CORTAR
	return Acao.NADA
