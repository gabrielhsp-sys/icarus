class_name TeclaDeCeramica
extends Control
## A tecla do tutorial em figura negra: uma tecla preta com a letra em terracota. Os nomes
## "sol", "fio", "altar", "clique" (o mouse), "pena", "bau", "dracma" e "escudo" viram um desenho em vez de
## uma tecla (desde 2026-11-16 as teclas de verdade são os ícones da Kenney, IconeDeTecla).

const DESENHOS := ["sol", "fio", "altar", "clique", "pena", "bau", "dracma", "escudo"]

var tecla := ""


func _ready() -> void:
	custom_minimum_size = Vector2(maxf(84.0, 40.0 + tecla.length() * 24.0), 84.0) if not tecla in DESENHOS else Vector2(84, 84)


func _draw() -> void:
	var preto := PainelDeCeramica.PRETO
	var terracota := PainelDeCeramica.TERRACOTA
	var c := size / 2.0
	match tecla:
		"sol":
			draw_circle(c, 22.0, preto)
			for i in 12:
				var a := TAU * i / 12.0
				draw_line(c + Vector2(cos(a), sin(a)) * 28.0, c + Vector2(cos(a), sin(a)) * 40.0, preto, 5.0)
		"fio":
			draw_rect(Rect2(c + Vector2(-24, -30), Vector2(48, 10)), preto)
			draw_rect(Rect2(c + Vector2(-24, 20), Vector2(48, 10)), preto)
			draw_rect(Rect2(c + Vector2(-16, -20), Vector2(32, 40)), preto)
			for i in 4:
				draw_line(c + Vector2(-16, -14 + i * 10), c + Vector2(16, -10 + i * 10), terracota, 2.0)
		"altar":
			draw_rect(Rect2(c + Vector2(-26, 4), Vector2(52, 30)), preto)
			draw_rect(Rect2(c + Vector2(-32, -4), Vector2(64, 10)), preto)
			draw_colored_polygon(PackedVector2Array([c + Vector2(-12, -6), c + Vector2(0, -38), c + Vector2(12, -6)]), preto)
		"pena":
			draw_line(c + Vector2(-18, 30), c + Vector2(18, -30), preto, 4.0)
			draw_colored_polygon(PackedVector2Array([c + Vector2(18, -32), c + Vector2(-6, -18), c + Vector2(-16, 14),
				c + Vector2(-8, 18), c + Vector2(10, -4), c + Vector2(22, -26)]), preto)
		"bau":
			draw_rect(Rect2(c + Vector2(-30, -6), Vector2(60, 34)), preto)
			draw_rect(Rect2(c + Vector2(-30, -26), Vector2(60, 16)), preto)
			draw_rect(Rect2(c + Vector2(-6, -12), Vector2(12, 14)), terracota)
		"escudo":
			# o escudete do ícone sobre a cabeça do guarda, e uma flecha que bate nele e volta
			var escudo := PackedVector2Array([c + Vector2(-8, -30), c + Vector2(34, -30), c + Vector2(34, 4),
				c + Vector2(13, 32), c + Vector2(-8, 4)])
			draw_colored_polygon(escudo, preto)
			draw_line(c + Vector2(13, -24), c + Vector2(13, 22), terracota, 5.0)
			draw_line(c + Vector2(-12, -2), c + Vector2(-40, -2), preto, 6.0)            # a haste
			draw_colored_polygon(PackedVector2Array([c + Vector2(-12, -2), c + Vector2(-22, -10), c + Vector2(-22, 6)]), preto)
			draw_line(c + Vector2(-26, -14), c + Vector2(-38, -26), preto, 4.0)          # o rastro do quique
			draw_line(c + Vector2(-38, -26), c + Vector2(-30, -26), preto, 4.0)
		"dracma":
			draw_circle(c, 30.0, preto)
			draw_arc(c, 22.0, 0.0, TAU, 32, terracota, 3.0)
			draw_colored_polygon(PackedVector2Array([c + Vector2(0, -14), c + Vector2(10, 10), c + Vector2(-10, 10)]), terracota)
		"clique":
			# O mouse, com o botão esquerdo pintado.
			var corpo := Rect2(c + Vector2(-22, -34), Vector2(44, 68))
			draw_rect(corpo, preto)
			draw_rect(Rect2(corpo.position + Vector2(4, 4), Vector2(16, 24)), terracota)
			draw_line(c + Vector2(0, -34), c + Vector2(0, -6), terracota, 3.0)
			draw_line(c + Vector2(-22, -6), c + Vector2(22, -6), terracota, 3.0)
		_:
			var caixa := Rect2(Vector2(4, 8), size - Vector2(8, 12))
			draw_rect(caixa, preto)
			draw_rect(Rect2(caixa.position + Vector2(6, 6), caixa.size - Vector2(12, 16)), Color(Paleta.CREME, 0.08))
			var fonte := get_theme_default_font()
			var tamanho := TemaDoJogo.DESTAQUE if tecla.length() <= 1 else TemaDoJogo.TEXTO
			draw_string(fonte, Vector2(0, c.y + tamanho * 0.36), tecla, HORIZONTAL_ALIGNMENT_CENTER, size.x, tamanho, terracota)
