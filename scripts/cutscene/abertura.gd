extends QuadrosNarrados
## A abertura (decisão L de 2026-11-16, refeita em 2026-11-17): o mito em 8 quadros ilustrados e
## narrados, ~70 s, no estilo dos vasos de figura negra, pela técnica comum de QuadrosNarrados (cena
## 2D, AnimationPlayer, personagens parados; câmera, parallax, luz, partículas, texto e transições se
## movem). Desde 2026-11-17 as figuras são silhuetas desenhadas no estilo (FiguraDeVaso), uma pose
## para cada frase (antes eram recortes de fotos de vasos que liam como borrão, a mesma figura
## espelhada para pai e filho e uma Nike no lugar de Ícaro), e o terço de baixo é do texto, sobre
## uma faixa escura (saíram as faixas de grega e as ondas que ficavam atrás dele). No quadro 7 a
## máscara do Senhor do Sol abre o olho (desenho 2D do chefe, mascara_do_sol_2d.gdshader). Aparece
## no primeiro "Jogar" (e de novo depois de refazer o tutorial); depois o jogo vai direto.
## Desde 2026-11-27 (decisão 5) cada quadro mostra a ilustração abertura_01 a abertura_08 de
## assets/interface/cutscenes/ (QuadrosNarrados.ilustracao); as silhuetas ficam como reserva.

## Cada quadro: veja QuadrosNarrados. Os tempos ficam em Ajustes.TEMPOS_DOS_QUADROS_DA_ABERTURA; as
## cores, na Paleta; o texto, em Textos.ABERTURA.
const QUADROS := [
	{"ceu": [Paleta.EGEU_FUNDO, Paleta.FIGURA_NEGRA, 1.0], "luz": [0.5, 0.36, 0.9], "cenario": "creta",
		"figuras": [], "particulas": "poeira"},
	{"ceu": [Paleta.TERRACOTA_CLARA, Paleta.TERRACOTA, 0.0], "luz": [0.5, 0.3, 0.35], "cenario": "palacio",
		"figuras": [["rei_no_trono", Vector2(720, 590), 500.0, false], ["dedalo_de_pe", Vector2(1110, 590), 500.0, true],
			["icaro_menino", Vector2(1270, 625), 430.0, true]], "particulas": "poeira"},
	{"ceu": [Paleta.TERRACOTA_CLARA, Paleta.TERRACOTA_ESCURA, 0.0], "luz": [0.5, 0.2, 0.45], "cenario": "labirinto",
		"figuras": [["dedalo_de_pe", Vector2(850, 600), 500.0, false], ["icaro_menino", Vector2(1040, 640), 430.0, true]],
		"particulas": "poeira"},
	{"ceu": [Paleta.EGEU_CLARO, Paleta.MARMORE, 0.0], "luz": [0.45, 0.15, 0.5], "cenario": "torre",
		"figuras": [["dedalo_olhando_acima", Vector2(1330, 415), 250.0, true], ["passaro", Vector2(520, 250), 170.0, false],
			["passaro", Vector2(820, 170), 130.0, false], ["passaro", Vector2(1020, 300), 110.0, true]], "particulas": ""},
	{"ceu": [Paleta.TERRACOTA_CLARA, Paleta.TERRACOTA_ESCURA, 0.0], "luz": [0.62, 0.5, 0.5], "cenario": "oficina",
		"figuras": [["dedalo_trabalhando", Vector2(840, 610), 500.0, false], ["icaro_menino", Vector2(560, 640), 420.0, false]],
		"particulas": "penas"},
	{"ceu": [Paleta.DOURADO, Paleta.EGEU, 0.0], "luz": [0.5, 0.12, 0.9], "cenario": "mar", "sol": 80.0,
		"figuras": [["dedalo_com_asas", Vector2(700, 510), 440.0, false], ["icaro_com_asas", Vector2(1230, 580), 300.0, true]],
		"particulas": ""},
	{"ceu": [Paleta.FIGURA_NEGRA, Paleta.FIGURA_NEGRA, 0.6], "luz": [0.5, 0.42, 0.6], "cenario": "",
		"figuras": [], "particulas": "brasas", "mascara": true},
	{"ceu": [Paleta.DOURADO_CLARO, Paleta.TERRACOTA_CLARA, 0.0], "luz": [0.75, 0.2, 0.7], "cenario": "beira", "sol": 60.0,
		"figuras": [["dedalo_com_asas", Vector2(230, 410), 230.0, false], ["icaro_saltando", Vector2(600, 330), 270.0, false]],
		"particulas": "penas", "titulo": true},
]
const LADO_DA_MASCARA := 640.0

var _mascara: ColorRect
var _titulo: Label


func _ready() -> void:
	tempos = Ajustes.TEMPOS_DOS_QUADROS_DA_ABERTURA
	for i in QUADROS.size():
		var q: Dictionary = QUADROS[i].duplicate()
		q["texto"] = Textos.ABERTURA[i]
		q["imagem"] = Textos.ILUSTRACAO % ("abertura_%02d" % (i + 1))
		quadros.append(q)
	pulou.connect(_ir_ao_jogo)
	montar()
	_por_a_mascara()
	Sons.tocar_trilha("trilha_abertura")   # decisão 5 de 2026-11-27: a tema sai da abertura
	tocar()


func _ir_ao_jogo() -> void:
	Partida.aprender("abertura")
	Telas.trocar_para(Telas.JOGO)


## A máscara do Sol do quadro 7, desenhada em 2D (o mesmo desenho do chefe), parada: só o olho abre.
func _por_a_mascara() -> void:
	for i in QUADROS.size():
		if not QUADROS[i].get("mascara", false) or ilustracao(quadros[i]) != null:
			continue
		_mascara = ColorRect.new()
		_mascara.name = "Mascara"
		_mascara.size = Vector2.ONE * LADO_DA_MASCARA
		_mascara.position = Vector2(-LADO_DA_MASCARA / 2.0, -LADO_DA_MASCARA / 2.0 - 120.0)
		_mascara.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var material := ShaderMaterial.new()
		material.shader = preload("res://assets/shaders/mascara_do_sol_2d.gdshader")
		material.set_shader_parameter("forma", 0)
		material.set_shader_parameter("espaco", 1.6)
		material.set_shader_parameter("abertura", 0.0)
		for par: Array in [["ouro", Paleta.DOURADO], ["ouro_claro", Paleta.DOURADO_CLARO], ["luz", Paleta.LUZ_DO_AVISO],
				["brasa", Paleta.BRASA], ["negra", Paleta.FIGURA_NEGRA]]:
			material.set_shader_parameter(par[0], Color(par[1], 1.0))
		_mascara.material = material
		_palco.get_node("Quadro%d/Figuras" % i).get_parent().add_child(_mascara)


func _montar_extras() -> void:
	_titulo = Label.new()
	_titulo.name = "Titulo"
	_titulo.text = Textos.ABERTURA_TITULO
	_titulo.set_anchors_preset(Control.PRESET_CENTER)
	_titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_titulo.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_titulo.grow_vertical = Control.GROW_DIRECTION_BOTH
	# sobre a ilustração do último quadro, o título vai para o céu (no meio, tapava o corpo de Ícaro)
	_titulo.offset_top = -330.0 if ilustracao(quadros[quadros.size() - 1]) != null else -40.0
	_titulo.add_theme_font_override("font", TemaDoJogo.FONTE_DE_TITULO)
	_titulo.add_theme_font_size_override("font_size", 150)
	_titulo.add_theme_color_override("font_color", Paleta.DOURADO_CLARO)
	_titulo.add_theme_color_override("font_outline_color", Paleta.FIGURA_NEGRA)
	_titulo.add_theme_constant_override("outline_size", 22)
	_titulo.modulate.a = 0.0
	_titulo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_titulo)


func _chaves_extras(anim: Animation, _total: float) -> void:
	for i in QUADROS.size():
		var de := inicio_do_quadro(i)
		if QUADROS[i].get("mascara", false) and ilustracao(quadros[i]) == null:
			# o olho abre devagar, com o brilho branco do aviso (a fonte), no meio do quadro
			var olho := de + _tempo(i) * 0.4
			_chaves(anim, "Palco/Quadro%d/Mascara:material:shader_parameter/abertura" % i, [[olho, 0.0], [olho + 1.4, 1.0]])
			_chaves(anim, "Palco/Quadro%d/Mascara:material:shader_parameter/aviso" % i, [[olho - 0.3, 0.0], [olho + 0.4, 1.0], [olho + 2.2, 0.0]])
		if QUADROS[i].get("titulo", false):
			_chaves(anim, "Titulo:modulate:a", [[de + 4.0, 0.0], [de + 5.5, 1.0], [de + _tempo(i), 1.0]])
