class_name ReliquiasNoHud
extends Control
## As 3 relíquias de Dédalo (G-028): um losango por relíquia, dourado se ela está guardada,
## vazio se não. Fica no HUD da partida e no menu inicial. Pulsa quando uma é achada.

const COR_DO_OURO := Color(1.0, 0.8, 0.3)
const COR_VAZIA := Color(0.1, 0.06, 0.05, 0.5)
const COR_DO_CONTORNO := Color(0.13, 0.05, 0.16)

var _pulso := 0.0


func _ready() -> void:
	custom_minimum_size = Vector2(150, 48)
	Partida.reliquia_achada.connect(func(_id: String) -> void:
		_pulso = 1.0
		queue_redraw())


func _process(delta: float) -> void:
	if _pulso > 0.0:
		_pulso = maxf(0.0, _pulso - delta * 1.5)
		queue_redraw()


func _draw() -> void:
	for i in Reliquias.TODAS.size():
		var tem := Partida.reliquias.tem(Reliquias.TODAS[i])
		var c := Vector2(24.0 + i * 48.0, 24.0)
		var r := 18.0 * (1.0 + (_pulso * 0.3 if tem else 0.0))
		var losango := PackedVector2Array([c + Vector2(0, -r), c + Vector2(r * 0.75, 0), c + Vector2(0, r), c + Vector2(-r * 0.75, 0)])
		draw_colored_polygon(losango, COR_DO_OURO if tem else COR_VAZIA)
		losango.append(losango[0])
		draw_polyline(losango, COR_DO_CONTORNO, 3.0)
