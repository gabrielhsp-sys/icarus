class_name PenasNoHud
extends Control
## As penas de Ícaro no HUD: uma pena desenhada por pena que ele tem; as perdidas ficam só no
## contorno. A pena arrancada solta do HUD e cai girando; a reposta cresce no lugar.

const TAMANHO := 64.0                 ## comprimento de cada pena, em pixels
const ESPACO := 46.0
const INCLINACAO := -0.45             ## radianos
const COR_DO_CONTORNO := Paleta.FIGURA_NEGRA
const COR_DA_FALTA := Color(Paleta.FIGURA_NEGRA, 0.4)

var _escala: Array[float] = []
var _caindo: Array[Dictionary] = []   ## {"x", "y", "giro", "vy", "alfa"}


func _ready() -> void:
	custom_minimum_size = Vector2(ESPACO * Ajustes.PENAS_NO_COMECO + 20.0, TAMANHO + 12.0)
	for i in Ajustes.PENAS_NO_COMECO:
		_escala.append(1.0)
	Partida.pena_perdida.connect(_ao_perder)
	Partida.pena_reposta.connect(_ao_repor)


func _process(delta: float) -> void:
	# A Pena de Atena (G-028) aumenta o máximo durante a partida.
	while _escala.size() < Partida.penas.maximo:
		_escala.append(0.2)
		custom_minimum_size.x = ESPACO * _escala.size() + 20.0
	for i in _escala.size():
		_escala[i] = lerpf(_escala[i], 1.0, 1.0 - exp(-10.0 * delta))
	for pena in _caindo:
		pena["vy"] += 900.0 * delta
		pena["y"] += pena["vy"] * delta
		pena["x"] += 60.0 * delta
		pena["giro"] += 5.0 * delta
		pena["alfa"] = maxf(0.0, pena["alfa"] - 1.2 * delta)
	_caindo = _caindo.filter(func(p: Dictionary) -> bool: return p["alfa"] > 0.0)
	queue_redraw()


func _draw() -> void:
	var atual := Partida.penas.atual()
	for i in mini(Partida.penas.maximo, _escala.size()):   # o máximo pode crescer antes do _process (modo Fácil)
		var base := _base(i)
		var forma := FormaDePena.contorno(base, TAMANHO * _escala[i], INCLINACAO)
		if i < atual:
			draw_colored_polygon(forma, FormaDePena.COR_DA_PENA)
			draw_polyline(_fechado(forma), COR_DO_CONTORNO, 3.0, true)
			draw_line(base, base + Vector2(0, -TAMANHO * 0.9).rotated(INCLINACAO), FormaDePena.COR_DA_HASTE, 2.5, true)
		else:
			draw_polyline(_fechado(forma), COR_DA_FALTA, 2.0, true)
	for pena in _caindo:
		var forma := FormaDePena.contorno(Vector2(pena["x"], pena["y"]), TAMANHO, INCLINACAO + pena["giro"])
		draw_colored_polygon(forma, Color(FormaDePena.COR_DA_PENA, pena["alfa"]))


func _base(i: int) -> Vector2:
	return Vector2(18.0 + i * ESPACO, TAMANHO + 4.0)


func _fechado(forma: PackedVector2Array) -> PackedVector2Array:
	var fechado := forma.duplicate()
	fechado.append(forma[0])
	return fechado


func _ao_perder() -> void:
	var i := Partida.penas.atual()
	if i >= _escala.size():
		return
	var base := _base(i)
	_caindo.append({"x": base.x, "y": base.y, "giro": 0.0, "vy": -320.0, "alfa": 1.0})


func _ao_repor() -> void:
	var i := Partida.penas.atual() - 1
	if i >= 0 and i < _escala.size():
		_escala[i] = 1.6
