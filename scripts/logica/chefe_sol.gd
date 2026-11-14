class_name ChefeSol
extends RefCounted
## As regras da batalha do chefe Sol (docs/REWORK.md, "Chefe Sol"; inspirada na Radiância de
## Hollow Knight), sem cena. Três atos: a ARENA (o Sol leva dano das flechas); a SUBIDA (o fogo
## sobe por baixo e Ícaro sobe pelas plataformas; o Sol não leva dano); e o ALTO (o ato final).
## A um golpe da vitória vem a SUPERNOVA: sem as 3 relíquias Ícaro cai (final verdadeiro); com as
## 3 ele aguenta, o Sol fica EXAUSTO e a próxima flecha vence (final secreto).
## Os ataques são sorteados entre os do ato, um a cada intervalo, sem repetir o anterior; quem
## desenha e anuncia cada ataque é a cena (scripts/chefe/). Os números vêm de Ajustes.

enum Ato { ARENA, SUBIDA, ALTO, SUPERNOVA, EXAUSTO, VENCIDO, ICARO_CAIU }
enum Flechada { IGNORADA, FERIU, MUDOU_DE_ATO, SUPERNOVA, VENCEU }
enum Desfecho { ICARO_CAI, ICARO_AGUENTA }

## Os ataques de cada ato. "lancas": lanças de luz em leque, miradas, com a trava da mira;
## "chuva": lanças de luz que caem em colunas marcadas; "olhar": o olhar do Sol (só a sombra
## protege); "orbes": orbes de fogo que perseguem; "feixes": feixes radiais; "plataformas": a laje
## em que Ícaro está (ou a mais perto) pisca e some por um tempo (só no alto, G-046).
const ATAQUES_POR_ATO := {
	Ato.ARENA: ["lancas", "chuva", "olhar"],
	Ato.SUBIDA: ["orbes", "chuva"],
	Ato.ALTO: ["feixes", "lancas", "olhar", "orbes", "plataformas"],
}
## A subida com o fogo: metros da arena até o alto, e de quanto em quanto fica uma plataforma.
const ALTURA_DA_SUBIDA := 42.0
const DEGRAU_DA_SUBIDA := 2.8
const LADOS_DA_SUBIDA := [-5.0, 0.0, 5.0, 0.0]   ## x de cada plataforma, em ziguezague

var ato := Ato.ARENA
var vida: int
var _vida_cheia: int
var _vida_no_fim_da_arena: int
var _intervalo: float
var _reliquias: int
var _ate_o_ataque: float
var _ultimo_ataque := ""


## vida_cheia: flechas para vencer; fracao_da_arena: fração da vida em que a arena acaba e
## começa a subida; intervalo: segundos entre um ataque e o próximo; reliquias: as guardadas.
func _init(vida_cheia: int, fracao_da_arena: float, intervalo: float, reliquias: int) -> void:
	_vida_cheia = vida_cheia
	vida = vida_cheia
	_vida_no_fim_da_arena = roundi(vida_cheia * fracao_da_arena)
	_intervalo = intervalo
	_reliquias = reliquias
	_ate_o_ataque = intervalo


## O Sol leva dano das flechas agora?
func vulneravel() -> bool:
	return ato in [Ato.ARENA, Ato.ALTO, Ato.EXAUSTO]


func fracao_da_vida() -> float:
	return float(vida) / float(_vida_cheia)


## Uma flecha de Ícaro acertou o Sol.
func flechada() -> Flechada:
	if not vulneravel():
		return Flechada.IGNORADA
	vida -= 1
	if ato == Ato.EXAUSTO:
		vida = 0
		ato = Ato.VENCIDO
		return Flechada.VENCEU
	if ato == Ato.ARENA and vida <= _vida_no_fim_da_arena:
		ato = Ato.SUBIDA
		_ate_o_ataque = _intervalo
		return Flechada.MUDOU_DE_ATO
	if ato == Ato.ALTO and vida <= 1:
		vida = 1
		ato = Ato.SUPERNOVA
		return Flechada.SUPERNOVA
	return Flechada.FERIU


## Ícaro chegou ao alto da subida: começa o ato final. Devolve se mudou de ato.
func chegou_ao_alto() -> bool:
	if ato != Ato.SUBIDA:
		return false
	ato = Ato.ALTO
	_ate_o_ataque = _intervalo
	return true


## A supernova (luz total) acabou: as 3 relíquias protegem as penas, ou Ícaro cai.
func supernova_acabou() -> Desfecho:
	if ato != Ato.SUPERNOVA:
		return Desfecho.ICARO_AGUENTA if ato in [Ato.EXAUSTO, Ato.VENCIDO] else Desfecho.ICARO_CAI
	if Finais.aguenta_a_supernova(_reliquias):
		ato = Ato.EXAUSTO
		return Desfecho.ICARO_AGUENTA
	ato = Ato.ICARO_CAIU
	return Desfecho.ICARO_CAI


## Menu de teste (F1, só debug): pula para o ato final com 2 de vida (a próxima flecha chama a
## supernova), para ver os dois finais sem lutar a batalha inteira.
func pular_para_o_fim() -> void:
	if ato in [Ato.SUPERNOVA, Ato.EXAUSTO, Ato.VENCIDO, Ato.ICARO_CAIU]:
		return
	ato = Ato.ALTO
	vida = 2
	_ate_o_ataque = _intervalo


## Passa o tempo; devolve o ataque que começa agora ("" = nenhum). Um por intervalo, sorteado
## entre os do ato, sem repetir o anterior.
func avancar(delta: float, sorteio: RandomNumberGenerator) -> String:
	var ataques: Array = ATAQUES_POR_ATO.get(ato, [])
	if ataques.is_empty():
		return ""
	_ate_o_ataque -= delta
	if _ate_o_ataque > 0.0001:   # folga da conta em ponto flutuante: 3,0 - 2,9 - 0,1 não dá 0 exato
		return ""
	_ate_o_ataque = _intervalo
	var possiveis := ataques.filter(func(a: String) -> bool: return a != _ultimo_ataque)
	_ultimo_ataque = possiveis[sorteio.randi_range(0, possiveis.size() - 1)]
	return _ultimo_ataque


## Qual das lajes (x de cada uma) some no ataque "plataformas": a mais perto de Ícaro. -1 sem lajes.
static func laje_que_some(x_do_icaro: float, lajes: Array[float]) -> int:
	var melhor := -1
	for i in lajes.size():
		if melhor < 0 or absf(lajes[i] - x_do_icaro) < absf(lajes[melhor] - x_do_icaro):
			melhor = i
	return melhor


## As plataformas da subida com o fogo, de baixo para cima, como os pedaços as descrevem
## ({"tipo", "x", "y"}; y a partir do chão da arena). Seguem a regra de alcance (teste).
static func plataformas_da_subida() -> Array:
	var lista := []
	var quantas := floori(ALTURA_DA_SUBIDA / DEGRAU_DA_SUBIDA)
	for i in range(1, quantas + 1):
		lista.append({"tipo": "fixa", "x": LADOS_DA_SUBIDA[(i - 1) % LADOS_DA_SUBIDA.size()], "y": i * DEGRAU_DA_SUBIDA})
	return lista
