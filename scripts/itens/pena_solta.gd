class_name PenaSolta
extends Area3D
## Pena solta no caminho (docs/REWORK.md): ao encostar, repõe uma pena de Ícaro. Com as penas
## cheias, fica onde está.

var _tempo := 0.0

@onready var _visual: MeshInstance3D = $Visual


func _ready() -> void:
	_tempo = randf() * TAU
	_visual.mesh = FormaDePena.malha(FormaDePena.COR_DA_PENA, 0.6)
	body_entered.connect(_ao_encostar)


func _process(delta: float) -> void:
	_tempo += delta
	_visual.position.y = sin(_tempo * 2.0) * 0.18
	_visual.rotation.z = -0.5 + sin(_tempo * 1.3) * 0.25
	_visual.rotation.y = sin(_tempo * 1.7) * 0.6
	# Penas cheias: a pena espera; quando Ícaro perder uma, ainda dá para pegar.
	if monitoring:
		for corpo in get_overlapping_bodies():
			_ao_encostar(corpo)


func _ao_encostar(corpo: Node3D) -> void:
	if not corpo is Icaro or not Partida.repor_pena():
		return
	Sons.tocar("pena_reposta")
	Efeitos.numero_flutuante(global_position + Vector3(0.0, 0.8, 0.5), "+1", Color(1.0, 0.9, 0.45))
	if Ajustes.POP_NA_COLETA:
		Efeitos.estouro(global_position, FormaDePena.COR_DA_PENA, 14, 3.0)
		Efeitos.anel(global_position, Color(1.0, 0.95, 0.7, 0.9), 2.0)
	set_deferred("monitoring", false)
	queue_free()
