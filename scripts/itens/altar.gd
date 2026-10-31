class_name Altar
extends Area3D
## Altar dos deuses (docs/REWORK.md): no meio de Creta. Ao encostar, oferece
## Ajustes.BENCAOS_NO_ALTAR bênçãos sorteadas; o jogador escolhe uma. Uma vez por altar.

var _usado := false

@onready var _chama: Node3D = $Visual/Chama


func _ready() -> void:
	add_to_group("altares")
	EstiloToon.aplicar($Visual)
	body_entered.connect(_ao_encostar)


func _process(delta: float) -> void:
	if _chama.visible:
		_chama.rotation.y += delta * 2.0
		_chama.scale = Vector3.ONE * (1.0 + sin(Time.get_ticks_msec() * 0.008) * 0.12)


func _ao_encostar(corpo: Node3D) -> void:
	if _usado or not corpo is Icaro:
		return
	var escolha := get_tree().get_first_node_in_group(EscolhaDeBencao.GRUPO) as EscolhaDeBencao
	if escolha == null:
		return
	_usado = true
	set_deferred("monitoring", false)
	_chama.visible = false
	Efeitos.estouro(global_position + Vector3(0.0, 1.2, 0.0), Color(1.0, 0.85, 0.4), 30, 5.0)
	var sorteio := RandomNumberGenerator.new()
	sorteio.randomize()
	escolha.oferecer(Partida.bencaos.sortear_oferta(sorteio, Ajustes.BENCAOS_NO_ALTAR))
