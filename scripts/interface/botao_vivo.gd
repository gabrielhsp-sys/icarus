extends Button
## Botão que responde ao mouse e ao foco: cresce um pouco, sem inclinar nem quicar (G-031: o
## bounce era do cartum; a cerâmica é sóbria). Ajustes.BOTOES_VIVOS.
## O som "clique" toca ao apertar (em silêncio sem arquivo).


func _ready() -> void:
	resized.connect(func() -> void: pivot_offset = size / 2.0)
	pivot_offset = size / 2.0
	mouse_entered.connect(_realcar.bind(true))
	mouse_exited.connect(_realcar.bind(false))
	focus_entered.connect(_realcar.bind(true))
	focus_exited.connect(_realcar.bind(false))
	pressed.connect(func() -> void: Sons.tocar("clique"))


func _realcar(sim: bool) -> void:
	if not Ajustes.BOTOES_VIVOS:
		return
	create_tween().tween_property(self, "scale", Vector2(1.04, 1.04) if sim else Vector2.ONE, 0.12) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
