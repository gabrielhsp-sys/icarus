class_name ModoDeDificuldade
extends RefCounted
## Os três modos de dificuldade (decisão J de 2026-11-16; números: PROPOSTA G-061), num ponto só,
## lido pela subida (penas, golpes, inimigos) e pelo Senhor do Sol (vidas e ritmo). Quem joga
## escolhe na tela inicial ou nas opções (Opcoes.dificuldade). No Normal tudo é neutro (× 1, + 0):
## a subida fica número por número igual à de antes dos modos.
##   Fácil    mais penas, metade dos golpes absorvida (golpe sim, golpe não), inimigos mais lentos
##            e com aviso mais longo, o chefe com menos vida e atacando mais espaçado;
##   Difícil  o contrário: menos penas, inimigos mais rápidos, o chefe com mais vida e mais seguido.

const MODOS := {
	"facil": {"penas": 2, "absorve": true, "velocidade": 0.8, "vida_do_chefe": 0.75, "ritmo_do_chefe": 1.2},
	"normal": {"penas": 0, "absorve": false, "velocidade": 1.0, "vida_do_chefe": 1.0, "ritmo_do_chefe": 1.0},
	"dificil": {"penas": -1, "absorve": false, "velocidade": 1.2, "vida_do_chefe": 1.25, "ritmo_do_chefe": 0.85},
}

var nome := "normal"
var velocidade := 1.0      ## multiplica a velocidade dos ataques inimigos (flechas, mergulhos, bolas)
var _penas := 0
var _absorve := false
var _vida_do_chefe := 1.0
var _ritmo_do_chefe := 1.0


static func de(qual: String) -> ModoDeDificuldade:
	var modo := ModoDeDificuldade.new()
	modo.nome = qual if MODOS.has(qual) else "normal"
	var numeros: Dictionary = MODOS[modo.nome]
	modo._penas = numeros["penas"]
	modo._absorve = numeros["absorve"]
	modo.velocidade = numeros["velocidade"]
	modo._vida_do_chefe = numeros["vida_do_chefe"]
	modo._ritmo_do_chefe = numeros["ritmo_do_chefe"]
	return modo


## As penas do começo da partida, a partir das do Normal.
func penas(no_normal: int) -> int:
	return maxi(1, no_normal + _penas)


## O aviso de um ataque inimigo (mira, mergulho): mais longo com os inimigos mais lentos.
func tempo_de_aviso(no_normal: float) -> float:
	return no_normal / velocidade


## O golpe número `golpe` (1, 2, 3...) desta partida é absorvido? No Fácil, um sim, um não.
func absorve(golpe: int) -> bool:
	return _absorve and golpe % 2 == 0


func vidas_do_chefe(no_normal: Dictionary) -> Dictionary:
	if is_equal_approx(_vida_do_chefe, 1.0):
		return no_normal.duplicate()
	var vidas := {}
	for parte: String in no_normal:
		vidas[parte] = maxi(2 if parte == "alto" else 1, roundi(no_normal[parte] * _vida_do_chefe))
	return vidas


func tempos_do_chefe(no_normal: Dictionary) -> Dictionary:
	if is_equal_approx(_ritmo_do_chefe, 1.0):
		return no_normal.duplicate()
	var tempos := {}
	for chave: String in no_normal:
		tempos[chave] = no_normal[chave] * _ritmo_do_chefe
	return tempos
