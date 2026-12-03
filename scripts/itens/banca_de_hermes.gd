class_name BancaDeHermes
extends Area3D
## A loja de Hermes (G-028): a banca na entrada de um pedaço. Encostar abre a loja (LojaNaTela),
## com a oferta sorteada uma vez por banca. Dá para voltar e comprar o que sobrou.

var loja: LojaDeHermes
var _perto := false


func _ready() -> void:
	EstiloToon.aplicar($Visual)
	var sorteio := RandomNumberGenerator.new()
	sorteio.randomize()
	loja = LojaDeHermes.new(sorteio, Partida.bencaos, Partida.engenhocas)


func _physics_process(_delta: float) -> void:
	var perto := false
	for corpo in get_overlapping_bodies():
		if corpo is Icaro:
			perto = true
	if perto and not _perto:
		abrir()
	_perto = perto


func abrir() -> void:
	var tela := get_tree().get_first_node_in_group(LojaNaTela.GRUPO) as LojaNaTela
	if tela != null and not get_tree().paused:
		Sons.tocar("loja")
		tela.abrir(loja)
