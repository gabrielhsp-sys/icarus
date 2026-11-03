class_name DracmaSolta
extends Area3D
## Dracma solta num lugar arriscado do pedaço (G-029): ao encostar, Ícaro ganha dracmas.

const COR := Color(1.0, 0.8, 0.25)

var _tempo := 0.0

@onready var _visual: Node3D = $Visual


func _ready() -> void:
	_tempo = randf() * TAU
	EstiloToon.aplicar(_visual)
	body_entered.connect(_ao_encostar)


func _process(delta: float) -> void:
	_tempo += delta
	_visual.position.y = sin(_tempo * 2.5) * 0.12
	_visual.rotation.y = _tempo * 3.0


func _ao_encostar(corpo: Node3D) -> void:
	if not corpo is Icaro:
		return
	Partida.ganhar_dracmas(Ajustes.VALOR_DA_DRACMA_SOLTA)
	Sons.tocar("dracmas")
	Efeitos.numero_flutuante(global_position + Vector3(0.0, 0.8, 0.5), "+%d" % Ajustes.VALOR_DA_DRACMA_SOLTA, COR)
	if Ajustes.POP_NA_COLETA:
		Efeitos.estouro(global_position, COR, 12, 3.0)
	set_deferred("monitoring", false)
	queue_free()
