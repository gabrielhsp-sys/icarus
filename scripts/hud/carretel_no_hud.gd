class_name CarretelNoHud
extends Control
## O carretel do fio de Ariadne no HUD: um carretel desenhado com fio dourado e quantos restam.
## Gasto, fica só o contorno.

const COR_DO_CONTORNO := Paleta.FIGURA_NEGRA
const COR_DA_MADEIRA := Paleta.TERRACOTA_ESCURA
const COR_DO_FIO := Paleta.DOURADO_CLARO

var _escala := 1.0
var _mostrado := -1


func _ready() -> void:
	custom_minimum_size = Vector2(140.0, 54.0)


func _process(delta: float) -> void:
	var carreteis := Partida.fio.carreteis()
	if _mostrado >= 0 and carreteis != _mostrado:
		_escala = 1.5
	_mostrado = carreteis
	_escala = lerpf(_escala, 1.0, 1.0 - exp(-8.0 * delta))
	queue_redraw()


func _draw() -> void:
	var tem := Partida.fio.carreteis() > 0
	var c := Vector2(26.0, 27.0)
	draw_set_transform(c, 0.0, Vector2.ONE * _escala)
	var madeira := COR_DA_MADEIRA if tem else Color(COR_DO_CONTORNO, 0.25)
	draw_rect(Rect2(-17, -20, 34, 7), madeira)
	draw_rect(Rect2(-17, 13, 34, 7), madeira)
	if tem:
		draw_rect(Rect2(-12, -13, 24, 26), COR_DO_FIO)
		for i in 4:
			draw_line(Vector2(-12, -9 + i * 6), Vector2(12, -7 + i * 6), Paleta.DOURADO, 2.0)
	draw_rect(Rect2(-17, -20, 34, 40), COR_DO_CONTORNO, false, 3.0)
	draw_set_transform(Vector2.ZERO)
	var fonte := get_theme_default_font()
	draw_string_outline(fonte, Vector2(52, 40), "× %d" % Partida.fio.carreteis(), HORIZONTAL_ALIGNMENT_LEFT, -1, TemaDoJogo.TEXTO, 8, COR_DO_CONTORNO)
	draw_string(fonte, Vector2(52, 40), "× %d" % Partida.fio.carreteis(), HORIZONTAL_ALIGNMENT_LEFT, -1, TemaDoJogo.TEXTO, COR_DO_FIO if tem else Color(Paleta.CREME, 0.5))
