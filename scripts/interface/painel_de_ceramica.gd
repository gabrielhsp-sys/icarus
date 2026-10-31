class_name PainelDeCeramica
extends MarginContainer
## Painel no estilo da cerâmica grega de figuras negras: fundo terracota, borda preta e uma
## faixa de meandro (a "grega") em cima e embaixo. Usado no tutorial e nas cartas do altar.
## O conteúdo vai como filho; as margens deixam espaço para as faixas.

const TERRACOTA := Color(0.80, 0.42, 0.20)
const TERRACOTA_ESCURA := Color(0.66, 0.31, 0.13)
const PRETO := Color(0.09, 0.05, 0.04)
const CREME := Color(0.96, 0.86, 0.66)
const FAIXA := 22.0   ## altura da faixa de meandro

## Cor de uma linha fina por dentro da borda (raridade das cartas); transparente = sem linha.
@export var cor_de_dentro := Color(0, 0, 0, 0)


func _ready() -> void:
	for lado in ["left", "right"]:
		add_theme_constant_override("margin_" + lado, 28)
	for lado in ["top", "bottom"]:
		add_theme_constant_override("margin_" + lado, int(FAIXA) + 22)
	resized.connect(queue_redraw)


func _draw() -> void:
	var caixa := Rect2(Vector2.ZERO, size)
	draw_rect(caixa, TERRACOTA)
	# Brilho do verniz: uma faixa mais clara no alto.
	draw_rect(Rect2(6, 6, size.x - 12, size.y * 0.35), Color(1, 1, 1, 0.06))
	draw_rect(Rect2(Vector2(0, size.y - 8), Vector2(size.x, 8)), TERRACOTA_ESCURA)
	_meandro(Rect2(10, 10, size.x - 20, FAIXA))
	_meandro(Rect2(10, size.y - 10 - FAIXA, size.x - 20, FAIXA))
	draw_rect(caixa, PRETO, false, 5.0)
	if cor_de_dentro.a > 0.0:
		draw_rect(caixa.grow(-FAIXA - 16.0), cor_de_dentro, false, 3.0)


## Meandro: o desenho em gancho que se repete, em preto, numa faixa.
func _meandro(faixa: Rect2) -> void:
	draw_rect(faixa, PRETO)
	var h := faixa.size.y
	var unidade := h * 1.1
	var quantas := floori(faixa.size.x / unidade)
	var sobra := (faixa.size.x - quantas * unidade) / 2.0
	var traco := maxf(2.0, h * 0.13)
	for i in quantas:
		var o := faixa.position + Vector2(sobra + i * unidade, 0.0)
		var m := h * 0.18
		var pontos := PackedVector2Array([
			o + Vector2(m, h - m), o + Vector2(m, m), o + Vector2(unidade - m, m),
			o + Vector2(unidade - m, h * 0.62), o + Vector2(unidade * 0.38, h * 0.62),
			o + Vector2(unidade * 0.38, h * 0.42),
		])
		draw_polyline(pontos, TERRACOTA, traco)
		draw_line(o + Vector2(m, h - m), o + Vector2(unidade + m, h - m), TERRACOTA, traco)
