class_name PenaRecuperavel
extends PenaSolta
## A pena recuperável (decisão 4 de 2026-11-27): a pena que um golpe arranca sai de Ícaro e fica
## flutuando perto de onde ele foi atingido; encostar devolve 1 pena. Pisca no último segundo e some
## (o relógio é PenaPerdida). É a mesma pena da PenaSolta (a do HUD), não a dracma nem a relíquia.
## Não colide com flecha (camada dos itens, só enxerga Ícaro) nem tapa a mira.

var _vida := PenaPerdida.new()


## Sai do peito de Ícaro (`de`) e vai para o lugar onde fica no ar.
func soltar(de: Vector3, para: Vector3) -> void:
	global_position = de
	create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT) \
		.tween_property(self, "global_position", para, Ajustes.ESPERA_DA_PENA_PERDIDA)


func _process(delta: float) -> void:
	_vida.avancar(delta)
	visible = _vida.visivel()
	if _vida.sumiu():
		queue_free()
		return
	super(delta)


func _ao_encostar(corpo: Node3D) -> void:
	if not corpo is Icaro or not _vida.pode_pegar() or not Partida.repor_pena():
		return
	_vida.pegar()
	_coletada()
