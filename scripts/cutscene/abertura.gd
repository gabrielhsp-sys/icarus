extends Control
## A abertura (decisão L de 2026-11-16, no lugar dos três quadros de G-049): o mito em quadros
## ilustrados e narrados, ~70 s, no estilo dos vasos de figura negra. Cena 2D própria, fora do
## mundo 3D, toda conduzida por um AnimationPlayer (sem vídeo). As figuras são recortes de vasos
## gregos em domínio público (Met Open Access; créditos em docs/CREDITOS.md) passados para figura
## negra por shader (figura_de_vaso.gdshader), e o cenário é silhueta de paisagem e arquitetura
## (SilhuetasDaAbertura). Os personagens ficam PARADOS, como num vaso: o que se mexe é a câmera
## (aproxima e desliza), o parallax entre céu, cenário e figuras, a luz, as partículas (poeira,
## penas, brasas), o texto e as transições. Segurar Espaço, Enter, Esc ou o clique por
## TEMPO_PARA_PULAR segundos pula (o aviso "Segure para pular" fica no canto). Aparece no primeiro
## "Jogar" (e de novo depois de refazer o tutorial); depois o jogo vai direto.

const LARGURA := 1920.0
const ALTURA := 1080.0
const TEMPO_PARA_PULAR := Ajustes.TEMPO_PARA_PULAR_A_ABERTURA
const TRANSICAO := Ajustes.TRANSICAO_DA_ABERTURA
const PASTA := "res://assets/textures/abertura/"
const ACOES_DE_PULAR := ["ui_accept", "ui_cancel", "asas", "atirar"]

## Cada quadro: céu (alto, baixo, estrelas), luz (x, y, força), cenário, figuras (textura, centro
## em 1920 × 1080, altura, inverter = figuras vermelhas, espelhar) e partículas. Os tempos ficam em
## Ajustes.TEMPOS_DOS_QUADROS_DA_ABERTURA; as cores, na Paleta.
const QUADROS := [
	{"ceu": [Paleta.EGEU_FUNDO, Paleta.FIGURA_NEGRA, 1.0], "luz": [0.5, 0.43, 0.95], "cenario": "creta",
		"figuras": [["labirinto_teseu_e_minotauro", Vector2(960, 470), 470.0, false, false]], "particulas": "poeira"},
	{"ceu": [Paleta.TERRACOTA_CLARA, Paleta.TERRACOTA, 0.0], "luz": [0.6, 0.4, 0.35], "cenario": "labirinto",
		"figuras": [["minos_no_trono", Vector2(960, 460), 640.0, false, false]], "particulas": "poeira"},
	{"ceu": [Paleta.TERRACOTA_CLARA, Paleta.TERRACOTA_ESCURA, 0.0], "luz": [0.25, 0.25, 0.4], "cenario": "torre",
		"figuras": [["figura_de_pe", Vector2(1310, 395), 270.0, false, false], ["figura_de_pe", Vector2(1450, 420), 210.0, false, true]],
		"particulas": "poeira"},
	{"ceu": [Paleta.EGEU_CLARO, Paleta.MARMORE, 0.0], "luz": [0.5, 0.1, 0.5], "cenario": "mar",
		"figuras": [["passaro", Vector2(560, 300), 260.0, false, false], ["passaro", Vector2(1240, 220), 190.0, false, true],
			["passaro", Vector2(1560, 420), 150.0, false, false], ["dedalo", Vector2(960, 700), 420.0, false, false]], "particulas": ""},
	{"ceu": [Paleta.TERRACOTA_CLARA, Paleta.TERRACOTA_ESCURA, 0.0], "luz": [0.5, 0.45, 0.45], "cenario": "",
		"figuras": [["asas_de_nike", Vector2(960, 520), 760.0, true, false]], "particulas": "penas"},
	{"ceu": [Paleta.DOURADO, Paleta.EGEU, 0.0], "luz": [0.5, 0.12, 0.9], "cenario": "mar",
		"figuras": [["helios_no_carro", Vector2(960, 400), 560.0, false, false]], "particulas": "poeira"},
	{"ceu": [Paleta.FIGURA_NEGRA, Paleta.FIGURA_NEGRA, 0.6], "luz": [0.5, 0.45, 0.6], "cenario": "",
		"figuras": [], "particulas": "brasas", "mascara": true},
	{"ceu": [Paleta.DOURADO_CLARO, Paleta.TERRACOTA_CLARA, 0.0], "luz": [0.75, 0.2, 0.7], "cenario": "beira",
		"figuras": [["asas_de_nike", Vector2(330, 360), 300.0, true, false]], "particulas": "penas", "titulo": true},
]

var _pulou := false
var _segurado := 0.0
var _inicios: Array[float] = []
var _animacao: AnimationPlayer
var _palco: Control
var _mascara: ParteDoSol
var _aviso_de_pular: Label
var _anel: Control


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_palco = Control.new()
	_palco.name = "Palco"
	_palco.size = Vector2(LARGURA, ALTURA)
	_palco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_palco)
	var tempo := 0.0
	for i in QUADROS.size():
		_inicios.append(tempo)
		_palco.add_child(_montar_quadro(i, QUADROS[i]))
		tempo += _tempo(i)
	_montar_tela()
	_montar_animacao(tempo)
	resized.connect(_encaixar)
	_encaixar()
	Sons.tocar_musica()
	_animacao.play("abertura")


func _tempo(i: int) -> float:
	return Ajustes.TEMPOS_DOS_QUADROS_DA_ABERTURA[i]


## O palco é desenhado em 1920 × 1080 e encaixa na janela (sem esticar).
func _encaixar() -> void:
	var escala := minf(size.x / LARGURA, size.y / ALTURA)
	_palco.scale = Vector2.ONE * escala
	_palco.position = (size - Vector2(LARGURA, ALTURA) * escala) / 2.0


func _process(delta: float) -> void:
	var apertando := ACOES_DE_PULAR.any(func(acao: String) -> bool: return Input.is_action_pressed(acao))
	_segurado = _segurado + delta if apertando else maxf(0.0, _segurado - delta * 2.0)
	_aviso_de_pular.modulate.a = lerpf(_aviso_de_pular.modulate.a, 1.0 if apertando else 0.55, 1.0 - exp(-6.0 * delta))
	_anel.queue_redraw()
	if _segurado >= TEMPO_PARA_PULAR:
		pular()


## Pula a abertura e vai ao jogo (também é o que acontece no fim dela).
func pular() -> void:
	if _pulou:
		return
	_pulou = true
	Partida.aprender("abertura")
	Telas.trocar_para(Telas.JOGO)


## A captura e a fumaça vão direto a um ponto (segundos) ou a um quadro.
func ir_para(segundos: float) -> void:
	_animacao.seek(segundos, true)


func inicio_do_quadro(i: int) -> float:
	return _inicios[i]


func quantos_quadros() -> int:
	return QUADROS.size()


func duracao() -> float:
	return _animacao.get_animation("abertura").length


func segurado() -> float:
	return _segurado


# --- montagem ----------------------------------------------------------------------------

func _montar_quadro(i: int, q: Dictionary) -> Control:
	var quadro := Control.new()
	quadro.name = "Quadro%d" % i
	quadro.size = Vector2(LARGURA, ALTURA)
	quadro.pivot_offset = Vector2(LARGURA, ALTURA) / 2.0
	quadro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	quadro.modulate.a = 0.0
	var ceu := ColorRect.new()
	ceu.name = "Ceu"
	ceu.size = Vector2(LARGURA, ALTURA) * 1.2
	ceu.position = -Vector2(LARGURA, ALTURA) * 0.1
	ceu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var material_do_ceu := ShaderMaterial.new()
	material_do_ceu.shader = preload("res://assets/shaders/ceu_da_abertura.gdshader")
	material_do_ceu.set_shader_parameter("alto", q["ceu"][0])
	material_do_ceu.set_shader_parameter("baixo", q["ceu"][1])
	material_do_ceu.set_shader_parameter("estrelas", q["ceu"][2])
	material_do_ceu.set_shader_parameter("luz", Vector2(q["luz"][0], q["luz"][1]))
	material_do_ceu.set_shader_parameter("forca_da_luz", q["luz"][2])
	# à noite, a luz é a lua (creme) atrás do friso: a figura negra lê sobre ela
	material_do_ceu.set_shader_parameter("cor_da_luz", Paleta.CREME if q["ceu"][2] > 0.5 else Paleta.DOURADO_CLARO)
	ceu.material = material_do_ceu
	quadro.add_child(ceu)
	var cenario := SilhuetasDaAbertura.new()
	cenario.name = "Cenario"
	cenario.tipo = q["cenario"]
	quadro.add_child(cenario)
	var figuras := Control.new()
	figuras.name = "Figuras"
	figuras.size = Vector2(LARGURA, ALTURA)
	figuras.mouse_filter = Control.MOUSE_FILTER_IGNORE
	quadro.add_child(figuras)
	for k in q["figuras"].size():
		var f: Array = q["figuras"][k]
		figuras.add_child(_figura("Figura%d" % k, f[0], f[1], f[2], f[3], f[4]))
	if q.get("mascara", false):
		quadro.add_child(_montar_mascara())
	if q["particulas"] != "":
		quadro.add_child(_particulas(q["particulas"]))
	return quadro


func _figura(nome: String, arquivo: String, centro: Vector2, altura: float, inverter: bool, espelhar: bool) -> TextureRect:
	var textura: Texture2D = load(PASTA + arquivo + ".png")
	var figura := TextureRect.new()
	figura.name = nome
	figura.texture = textura
	figura.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	figura.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	figura.flip_h = espelhar
	var largura := altura * textura.get_width() / textura.get_height()
	figura.size = Vector2(largura, altura)
	figura.position = centro - figura.size / 2.0
	figura.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var material := ShaderMaterial.new()
	material.shader = preload("res://assets/shaders/figura_de_vaso.gdshader")
	material.set_shader_parameter("tinta", Paleta.FIGURA_NEGRA)
	material.set_shader_parameter("inverter", inverter)
	material.set_shader_parameter("limiar", 0.42 if inverter else 0.34)
	material.set_shader_parameter("revelar", 0.0)
	figura.material = material
	return figura


## A máscara do Sol (a mesma do Senhor do Sol), num mundo 3D pequeno só dela.
func _montar_mascara() -> Control:
	var vista := SubViewportContainer.new()
	vista.name = "Mascara"
	vista.stretch = true
	vista.size = Vector2(620, 620)
	vista.position = Vector2(LARGURA / 2.0 - 310.0, 150.0)
	vista.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mundo := SubViewport.new()
	mundo.transparent_bg = true
	mundo.own_world_3d = true
	vista.add_child(mundo)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 5.4
	camera.position = Vector3(0.0, 0.0, 6.0)
	mundo.add_child(camera)
	_mascara = ParteDoSol.criar("mascara", 5.0)
	_mascara.parada = true   # personagem parado, como num vaso: só o olho abre (decisão L)
	mundo.add_child(_mascara)
	_mascara.definir_abertura(0.0)
	return vista


func _particulas(tipo: String) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.name = "Particulas"
	p.emitting = false
	p.position = Vector2(LARGURA / 2.0, ALTURA / 2.0)
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(LARGURA / 2.0, ALTURA / 2.0)
	p.texture = _gota()
	match tipo:
		"poeira":
			p.amount = 46
			p.lifetime = 7.0
			p.gravity = Vector2(4.0, -6.0)
			p.scale_amount_min = 0.15
			p.scale_amount_max = 0.45
			p.color = Color(Paleta.CREME, 0.35)
		"penas":
			p.amount = 26
			p.lifetime = 7.0
			p.emission_rect_extents = Vector2(LARGURA / 2.0, 20.0)
			p.position = Vector2(LARGURA / 2.0, -40.0)
			p.gravity = Vector2(10.0, 55.0)
			p.angular_velocity_min = -60.0
			p.angular_velocity_max = 60.0
			p.scale_amount_min = 0.6
			p.scale_amount_max = 1.2
			p.color = Color(Paleta.CREME, 0.9)
		"brasas":
			p.amount = 60
			p.lifetime = 4.0
			p.position = Vector2(LARGURA / 2.0, ALTURA + 30.0)
			p.emission_rect_extents = Vector2(LARGURA / 2.0, 20.0)
			p.gravity = Vector2(0.0, -120.0)
			p.scale_amount_min = 0.2
			p.scale_amount_max = 0.6
			p.color = Color(Paleta.BRASA, 0.9)
	return p


## Uma gota macia (partícula) de poeira, brasa e pena.
func _gota() -> Texture2D:
	var gradiente := Gradient.new()
	gradiente.set_color(0, Color(1, 1, 1, 1))
	gradiente.set_color(1, Color(1, 1, 1, 0))
	var textura := GradientTexture2D.new()
	textura.gradient = gradiente
	textura.fill = GradientTexture2D.FILL_RADIAL
	textura.fill_from = Vector2(0.5, 0.5)
	textura.fill_to = Vector2(0.5, 0.0)
	textura.width = 24
	textura.height = 24
	return textura


func _montar_tela() -> void:
	var texto := Label.new()
	texto.name = "Texto"
	texto.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	texto.offset_top = -230.0
	texto.offset_bottom = -90.0
	texto.offset_left = 160.0
	texto.offset_right = -160.0
	texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texto.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texto.add_theme_font_override("font", TemaDoJogo.FONTE_DE_TITULO)
	texto.add_theme_font_size_override("font_size", TemaDoJogo.DESTAQUE)
	texto.add_theme_color_override("font_color", Paleta.CREME)
	texto.add_theme_color_override("font_outline_color", Paleta.FIGURA_NEGRA)
	texto.add_theme_constant_override("outline_size", 12)
	texto.modulate.a = 0.0
	texto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(texto)
	var titulo := Label.new()
	titulo.name = "Titulo"
	titulo.text = Textos.ABERTURA_TITULO
	titulo.set_anchors_preset(Control.PRESET_CENTER)
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.grow_horizontal = Control.GROW_DIRECTION_BOTH
	titulo.grow_vertical = Control.GROW_DIRECTION_BOTH
	titulo.add_theme_font_override("font", TemaDoJogo.FONTE_DE_TITULO)
	titulo.add_theme_font_size_override("font_size", 150)
	titulo.add_theme_color_override("font_color", Paleta.DOURADO_CLARO)
	titulo.add_theme_color_override("font_outline_color", Paleta.FIGURA_NEGRA)
	titulo.add_theme_constant_override("outline_size", 22)
	titulo.modulate.a = 0.0
	titulo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(titulo)
	var veu := ColorRect.new()
	veu.name = "Veu"
	veu.color = Paleta.FIGURA_NEGRA
	veu.set_anchors_preset(Control.PRESET_FULL_RECT)
	veu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(veu)
	# o aviso de pular, no canto, com o anel que enche enquanto segura
	var canto := HBoxContainer.new()
	canto.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	canto.offset_left = -480.0
	canto.offset_top = -86.0
	canto.offset_right = -36.0
	canto.offset_bottom = -30.0
	canto.alignment = BoxContainer.ALIGNMENT_END
	canto.add_theme_constant_override("separation", 12)
	canto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(canto)
	_aviso_de_pular = Label.new()
	_aviso_de_pular.name = "AvisoDePular"
	_aviso_de_pular.text = Textos.ABERTURA_SEGURE_PARA_PULAR
	_aviso_de_pular.add_theme_font_size_override("font_size", TemaDoJogo.LEGENDA)
	_aviso_de_pular.add_theme_color_override("font_color", Paleta.CREME)
	_aviso_de_pular.add_theme_color_override("font_outline_color", Paleta.FIGURA_NEGRA)
	_aviso_de_pular.add_theme_constant_override("outline_size", 6)
	_aviso_de_pular.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_aviso_de_pular.modulate.a = 0.55
	canto.add_child(_aviso_de_pular)
	canto.add_child(IconeDeTecla.criar("Espaço", false, false, 48.0))
	_anel = Control.new()
	_anel.custom_minimum_size = Vector2(48, 48)
	_anel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_anel.draw.connect(func() -> void:
		var c := _anel.size / 2.0
		_anel.draw_arc(c, 18.0, 0.0, TAU, 32, Color(Paleta.CREME, 0.3), 5.0)
		var f := clampf(_segurado / TEMPO_PARA_PULAR, 0.0, 1.0)
		if f > 0.0:
			_anel.draw_arc(c, 18.0, -PI / 2.0, -PI / 2.0 + TAU * f, 32, Paleta.DOURADO_CLARO, 5.0))
	canto.add_child(_anel)


## A animação inteira: cada quadro entra e sai em transição, a câmera aproxima e desliza, o
## cenário e as figuras deslizam em velocidades diferentes (parallax), as figuras aparecem como
## tinta, o texto entra e sai, as partículas ligam; no fim, o título e o jogo.
func _montar_animacao(total: float) -> void:
	_animacao = AnimationPlayer.new()
	_animacao.name = "Animacao"
	add_child(_animacao)
	var anim := Animation.new()
	anim.length = total + 1.0
	for i in QUADROS.size():
		var q: Dictionary = QUADROS[i]
		var de: float = _inicios[i]
		var ate: float = de + _tempo(i)
		var caminho := "Palco/Quadro%d" % i
		var lado := -1.0 if i % 2 == 0 else 1.0
		_chaves(anim, caminho + ":modulate:a", [[maxf(0.0, de - TRANSICAO * 0.5), 0.0], [de + TRANSICAO * 0.5, 1.0],
			[ate - TRANSICAO * 0.5, 1.0], [ate + TRANSICAO * 0.5, 0.0]])
		_chaves(anim, caminho + ":scale", [[de, Vector2.ONE], [ate + TRANSICAO * 0.5, Vector2.ONE * Ajustes.APROXIMACAO_DA_ABERTURA]])
		_chaves(anim, caminho + ":position", [[de, Vector2(lado * 24.0, 0.0)], [ate + TRANSICAO * 0.5, Vector2(-lado * 24.0, -10.0)]])
		_chaves(anim, caminho + "/Cenario:position", [[de, Vector2(lado * 30.0, 8.0)], [ate, Vector2(-lado * 30.0, 0.0)]])
		_chaves(anim, caminho + "/Figuras:position", [[de, Vector2(lado * 70.0, 0.0)], [ate, Vector2(-lado * 70.0, -6.0)]])
		for k in q["figuras"].size():
			_chaves(anim, caminho + "/Figuras/Figura%d:material:shader_parameter/revelar" % k,
				[[de + 0.3 + k * 0.25, 0.0], [de + 2.0 + k * 0.25, 1.0]])
		if q["particulas"] != "":
			_chave_discreta(anim, caminho + "/Particulas:emitting", maxf(0.0, de - 0.5), true)
		if q.get("mascara", false):
			var metodo := anim.add_track(Animation.TYPE_METHOD)
			anim.track_set_path(metodo, NodePath("."))
			anim.track_insert_key(metodo, de + _tempo(i) * 0.45, {"method": "_abrir_o_olho", "args": []})
		# o texto do quadro
		_chave_discreta(anim, "Texto:text", de, Textos.ABERTURA[i])
		_chaves(anim, "Texto:modulate:a", [[de + 0.4, 0.0], [de + 1.2, 1.0], [ate - 0.6, 1.0], [ate - 0.1, 0.0]])
		if q.get("titulo", false):
			_chaves(anim, "Titulo:modulate:a", [[de + 4.0, 0.0], [de + 5.5, 1.0], [ate, 1.0]])
	_chaves(anim, "Veu:color:a", [[0.0, 1.0], [1.2, 0.0], [total - 0.8, 0.0], [total + 0.6, 1.0]])
	var fim := anim.add_track(Animation.TYPE_METHOD)
	anim.track_set_path(fim, NodePath("."))
	anim.track_insert_key(fim, total + 0.7, {"method": "pular", "args": []})
	var biblioteca := AnimationLibrary.new()
	biblioteca.add_animation("abertura", anim)
	_animacao.add_animation_library("", biblioteca)


## Chaves de valor com curva suave (começa e termina devagar, nada linear). Quando a faixa já
## existe (o texto repete o caminho), as chaves entram nela.
func _chaves(anim: Animation, caminho: String, chaves: Array) -> void:
	var faixa := anim.find_track(NodePath(caminho), Animation.TYPE_VALUE)
	if faixa < 0:
		faixa = anim.add_track(Animation.TYPE_VALUE)
		anim.track_set_path(faixa, NodePath(caminho))
		anim.track_set_interpolation_type(faixa, Animation.INTERPOLATION_CUBIC)
	for chave: Array in chaves:
		anim.track_insert_key(faixa, chave[0], chave[1])


func _chave_discreta(anim: Animation, caminho: String, tempo: float, valor: Variant) -> void:
	var faixa := anim.find_track(NodePath(caminho), Animation.TYPE_VALUE)
	if faixa < 0:
		faixa = anim.add_track(Animation.TYPE_VALUE)
		anim.track_set_path(faixa, NodePath(caminho))
		anim.value_track_set_update_mode(faixa, Animation.UPDATE_DISCRETE)
	anim.track_insert_key(faixa, tempo, valor)


## O olho da máscara do Sol abre (quadro 6: "E lá no alto, alguém ouviu").
func _abrir_o_olho() -> void:
	if is_instance_valid(_mascara):
		_mascara.avisar()
		_mascara.definir_abertura(1.0)
