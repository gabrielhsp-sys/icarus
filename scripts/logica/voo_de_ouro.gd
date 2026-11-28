class_name VooDeOuro
extends RefCounted
## O Voo de Ouro na vertical (decisões 2 e 3 de Gabriel, 2026-11-27): com a câmera de lado, como na
## escalada, Ícaro sobe sozinho rumo ao coração do Sol, no alto; A/D (ou setas) movem para os lados.
## Lógica pura, em metros, relativa ao começo do voo: x é o lado, y a altura subida (o coração fica
## em y = altura).

## Uma onda da supernova: uma faixa horizontal na altura `y`, com um vão centrado em `vao` (x).
class Onda:
	var id: int
	var y: float
	var vao: float
	var passou := false   ## já cruzou a altura de Ícaro (bate uma vez só)


var posicao := Vector2.ZERO
var altura: float
var ondas: Array[Onda] = []
var _chegou := false
var _velocidade_do_lado := 0.0
var _empurrao := 0.0   ## s que ainda faltam do empurrão para baixo
var _lento := 0.0      ## s que ainda faltam da subida lenta depois do empurrão
var _ondas_soltas := 0
var _desde_a_onda: float
var _com_ondas: bool
var _sorteio := RandomNumberGenerator.new()


func _init(altura_: float, semente := 0, com_ondas := true) -> void:
	altura = altura_
	_com_ondas = com_ondas
	_sorteio.seed = semente
	_desde_a_onda = Ajustes.INTERVALO_DAS_ONDAS - Ajustes.PRIMEIRA_ONDA_DO_VOO


## Um quadro do voo; `lado` é o eixo de A/D (−1 esquerda, 1 direita). Devolve os eventos do quadro:
## "onda" (uma faixa nova desceu do alto), "empurrou" (uma faixa bateu fora do vão: Ícaro desce uns 2 m com ela e sobe devagar um
## instante; não fere) e "chegou" (encostou no coração: o golpe final).
func avancar(delta: float, lado: float) -> Array[String]:
	var eventos: Array[String] = []
	if _chegou:
		return eventos
	_velocidade_do_lado = move_toward(_velocidade_do_lado, clampf(lado, -1.0, 1.0) * Ajustes.VELOCIDADE_DO_VOO,
		Ajustes.ACELERACAO_DO_VOO * delta)
	posicao.x = clampf(posicao.x + _velocidade_do_lado * delta, -Ajustes.LARGURA_DO_CORREDOR, Ajustes.LARGURA_DO_CORREDOR)
	_desde_a_onda += delta
	# a faixa nasce um pouco acima da tela e desce; perto do coração não nasce mais nenhuma
	if _com_ondas and _desde_a_onda >= Ajustes.INTERVALO_DAS_ONDAS and posicao.y < altura - Ajustes.SEM_ONDAS_PERTO_DO_CORACAO:
		_desde_a_onda = 0.0
		var meio_vao := Ajustes.LARGURA_DO_VAO / 2.0
		soltar_onda(minf(altura, posicao.y + Ajustes.ONDA_NASCE_ACIMA),
			_sorteio.randf_range(-Ajustes.LARGURA_DO_CORREDOR + meio_vao, Ajustes.LARGURA_DO_CORREDOR - meio_vao))
		eventos.append("onda")
	# a passagem é medida antes dos dois andarem: comparar a faixa de antes com Ícaro já movido
	# perdia a faixa que cruzava dentro do passo do próprio Ícaro (28% das ondas no voo antigo)
	var acima_antes := {}
	for onda in ondas:
		acima_antes[onda] = onda.y > posicao.y
	posicao.y += _subida() * delta
	_empurrao = maxf(0.0, _empurrao - delta)
	if _empurrao == 0.0:
		_lento = maxf(0.0, _lento - delta)
	for onda in ondas.duplicate():
		onda.y -= Ajustes.VELOCIDADE_DAS_ONDAS * delta
		if not onda.passou and acima_antes[onda] and onda.y <= posicao.y:
			onda.passou = true
			if onda_acerta(posicao.x, onda.vao):
				_empurrao = Ajustes.EMPURRAO_DA_ONDA / Ajustes.VELOCIDADE_DAS_ONDAS
				_lento = Ajustes.LENTIDAO_DEPOIS_DA_ONDA
				eventos.append("empurrou")
		if onda.y < posicao.y - Ajustes.ONDA_SOME_ABAIXO:
			ondas.erase(onda)
	if posicao.y >= altura - Ajustes.RAIO_DO_TOQUE:
		_chegou = true
		eventos.append("chegou")
	return eventos


func chegou() -> bool:
	return _chegou


## Solta uma faixa na altura `y` com o vão centrado em `vao` (x).
func soltar_onda(y: float, vao: float) -> Onda:
	var onda := Onda.new()
	_ondas_soltas += 1
	onda.id = _ondas_soltas
	onda.y = y
	onda.vao = vao
	ondas.append(onda)
	return onda


## A próxima faixa acima de Ícaro (a que ainda não passou por ele), ou null.
func proxima_onda() -> Onda:
	var proxima: Onda = null
	for onda in ondas:
		if not onda.passou and (proxima == null or onda.y < proxima.y):
			proxima = onda
	return proxima


## Bate quem está fora do vão da faixa.
static func onda_acerta(x: float, vao: float) -> bool:
	return absf(x - vao) > Ajustes.LARGURA_DO_VAO / 2.0


## m/s para cima: durante o empurrão, desce junto com a faixa; depois, sobe devagar um instante.
func _subida() -> float:
	if _empurrao > 0.0:
		return -Ajustes.VELOCIDADE_DAS_ONDAS
	if _lento > 0.0:
		return Ajustes.SUBIDA_DO_VOO * Ajustes.SUBIDA_LENTA
	return Ajustes.SUBIDA_DO_VOO
