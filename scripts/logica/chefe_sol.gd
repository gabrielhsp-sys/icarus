class_name ChefeSol
extends RefCounted
## As regras do chefe Sun Lord (PROPOSTA G-052; antes, o disco único de G-046), sem cena. A
## estrutura é a do Moon Lord do Terraria: um NÚCLEO, um OLHO e duas MÃOS; cada parte viva ataca
## no seu ritmo (os ataques de partes diferentes se sobrepõem); as partes caem com flechas e a
## batalha muda de fase. Os atos continuam os de docs/REWORK.md, "Chefe Sol":
##   ARENA     só as mãos levam dano; com uma caída, a outra fica mais rápida;
##   SUBIDA    as duas mãos caídas: o fogo sobe por baixo; nada leva dano; o núcleo ataca;
##   ALTO      o olho leva dano; caído, expõe o núcleo e vem a FÚRIA (núcleo mais rápido, com
##             lanças e feixes); o núcleo a um golpe chama a SUPERNOVA;
##   SUPERNOVA sem as 3 relíquias Ícaro cai (final verdadeiro); com as 3 ele aguenta, o Sol fica
##             EXAUSTO e a próxima flecha no núcleo vence (final secreto).
## Quem desenha e anuncia cada ataque é a cena (scripts/chefe/). Os números vêm de Ajustes.

enum Ato { ARENA, SUBIDA, ALTO, SUPERNOVA, EXAUSTO, VENCIDO, ICARO_CAIU }
enum Flechada { IGNORADA, FERIU, PARTE_CAIU, MUDOU_DE_ATO, SUPERNOVA, VENCEU }
enum Desfecho { ICARO_CAI, ICARO_AGUENTA }

const PARTES := ["mao_esq", "mao_dir", "olho", "nucleo"]
## Os ataques de cada parte, por ato. "lancas": lanças de luz em leque, miradas, com a trava da
## mira; "orbes": orbes de fogo que perseguem; "olhar": o olhar do Sol (só a sombra protege);
## "feixes": feixes de luz em leque; "chuva": raios que caem em colunas marcadas;
## "plataformas": a laje em que Ícaro está (ou a mais perto) pisca e some por um tempo (G-046).
const ATAQUES := {
	Ato.ARENA: {"mao_esq": ["lancas"], "mao_dir": ["orbes"], "olho": ["olhar"], "nucleo": ["chuva"]},
	Ato.SUBIDA: {"nucleo": ["chuva"]},
	Ato.ALTO: {"olho": ["feixes", "olhar"], "nucleo": ["chuva", "plataformas"]},
}
const ATAQUES_DO_NUCLEO_NA_FURIA := ["chuva", "plataformas", "lancas", "feixes"]
## Ritmo de cada parte, em múltiplos do intervalo-base, e quando cada uma ataca pela primeira
## vez (fração do seu ritmo): as partes não começam juntas.
const RITMO := {"mao_esq": 1.0, "mao_dir": 1.0, "olho": 2.4, "nucleo": 1.3}
const PRIMEIRO_ATAQUE := {"mao_esq": 0.35, "mao_dir": 0.7, "olho": 1.0, "nucleo": 0.55}
const RITMO_DA_MAO_SOZINHA := 0.75
const RITMO_DA_FURIA := 0.6
const RITMO_NA_SUBIDA := 1.5        ## na subida o fogo já aperta: o núcleo ataca mais devagar
## A subida com o fogo: metros da arena até o alto, e de quanto em quanto fica uma plataforma.
const ALTURA_DA_SUBIDA := 42.0
const DEGRAU_DA_SUBIDA := 2.8
const LADOS_DA_SUBIDA := [-5.0, 0.0, 5.0, 0.0]   ## x de cada plataforma, em ziguezague

var ato := Ato.ARENA
var vida: int            ## soma das vidas das partes (a barra)
var vida_cheia: int
var _vidas := {}
var _intervalo: float
var _reliquias: int
var _relogio := {}
var _ultimo := {}


## vidas: flechas de cada parte {"mao_esq", "mao_dir", "olho", "nucleo"}; intervalo: o ritmo-base
## dos ataques, em segundos; reliquias: as guardadas.
func _init(vidas: Dictionary, intervalo: float, reliquias: int) -> void:
	for parte: String in PARTES:
		_vidas[parte] = int(vidas[parte])
	vida = _soma()
	vida_cheia = vida
	_intervalo = intervalo
	_reliquias = reliquias
	_reiniciar_relogios(true)


func vida_da(parte: String) -> int:
	return _vidas.get(parte, 0)


func viva(parte: String) -> bool:
	return vida_da(parte) > 0


func em_furia() -> bool:
	return ato in [Ato.ALTO, Ato.SUPERNOVA, Ato.EXAUSTO] and not viva("olho")


## As partes que levam dano agora.
func partes_vulneraveis() -> Array:
	match ato:
		Ato.ARENA:
			return ["mao_esq", "mao_dir"].filter(viva)
		Ato.ALTO:
			return ["olho"] if viva("olho") else ["nucleo"]
		Ato.EXAUSTO:
			return ["nucleo"]
	return []


func vulneravel(parte: String) -> bool:
	return parte in partes_vulneraveis()


func fracao_da_vida() -> float:
	return float(vida) / float(vida_cheia)


## Uma flecha de Ícaro acertou a parte.
func flechada(parte: String) -> Flechada:
	if not vulneravel(parte):
		return Flechada.IGNORADA
	if ato == Ato.EXAUSTO:
		_vidas["nucleo"] = 0
		vida = _soma()
		ato = Ato.VENCIDO
		return Flechada.VENCEU
	_vidas[parte] -= 1
	if parte == "nucleo" and _vidas[parte] <= 1:
		_vidas[parte] = 1
		vida = _soma()
		ato = Ato.SUPERNOVA
		return Flechada.SUPERNOVA
	vida = _soma()
	if _vidas[parte] > 0:
		return Flechada.FERIU
	if ato == Ato.ARENA and not viva("mao_esq") and not viva("mao_dir"):
		ato = Ato.SUBIDA
		_reiniciar_relogios(true)
		return Flechada.MUDOU_DE_ATO
	return Flechada.PARTE_CAIU


## Ícaro chegou ao alto da subida: começa o ato final. Devolve se mudou de ato.
func chegou_ao_alto() -> bool:
	if ato != Ato.SUBIDA:
		return false
	ato = Ato.ALTO
	_reiniciar_relogios(true)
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


## Menu de teste (F1, só debug): o alto, mãos e olho caídos, núcleo com 2 de vida (a próxima
## flecha chama a supernova), para ver os dois finais sem lutar a batalha inteira.
func pular_para_o_fim() -> void:
	if ato in [Ato.SUPERNOVA, Ato.EXAUSTO, Ato.VENCIDO, Ato.ICARO_CAIU]:
		return
	ato = Ato.ALTO
	for parte: String in ["mao_esq", "mao_dir", "olho"]:
		_vidas[parte] = 0
	_vidas["nucleo"] = 2
	vida = _soma()
	_reiniciar_relogios(true)


## Os ataques de uma parte num ato (na fúria, o núcleo herda lanças e feixes).
static func ataques_da_parte(qual_ato: Ato, parte: String, furia: bool) -> Array:
	if furia and parte == "nucleo" and qual_ato == Ato.ALTO:
		return ATAQUES_DO_NUCLEO_NA_FURIA
	return ATAQUES.get(qual_ato, {}).get(parte, [])


## Passa o tempo; devolve os ataques que começam agora: [{"ataque", "parte"}, ...]. Cada parte
## viva tem o seu relógio; a mesma parte não repete o ataque anterior quando tem outro.
func avancar(delta: float, sorteio: RandomNumberGenerator) -> Array:
	var comecam := []
	for parte: String in PARTES:
		var ataques := ataques_da_parte(ato, parte, em_furia())
		if ataques.is_empty() or not viva(parte):
			continue
		_relogio[parte] -= delta
		if _relogio[parte] > 0.0001:   # folga da conta em ponto flutuante
			continue
		_relogio[parte] += _ritmo(parte)
		var possiveis := ataques.filter(func(a: String) -> bool: return a != _ultimo.get(parte, ""))
		if possiveis.is_empty():
			possiveis = ataques
		var ataque: String = possiveis[sorteio.randi_range(0, possiveis.size() - 1)]
		_ultimo[parte] = ataque
		comecam.append({"ataque": ataque, "parte": parte})
	return comecam


## A fumaça e a captura calam os ataques por um tempo, para conferir uma coisa de cada vez.
func adiar_ataques(segundos: float) -> void:
	for parte: String in PARTES:
		_relogio[parte] = segundos


## O último ataque que cada parte fez (a fumaça confere que o chefe ataca sozinho).
func ultimos_ataques() -> Dictionary:
	return _ultimo.duplicate()


func _ritmo(parte: String) -> float:
	var ritmo: float = _intervalo * RITMO[parte]
	if ato == Ato.ARENA and parte.begins_with("mao") and not (viva("mao_esq") and viva("mao_dir")):
		ritmo *= RITMO_DA_MAO_SOZINHA
	if em_furia() and parte == "nucleo":
		ritmo *= RITMO_DA_FURIA
	if ato == Ato.SUBIDA:
		ritmo *= RITMO_NA_SUBIDA
	return ritmo


func _reiniciar_relogios(do_comeco: bool) -> void:
	for parte: String in PARTES:
		_relogio[parte] = _ritmo(parte) * (PRIMEIRO_ATAQUE[parte] if do_comeco else 1.0)


func _soma() -> int:
	var total := 0
	for parte: String in PARTES:
		total += _vidas[parte]
	return total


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
