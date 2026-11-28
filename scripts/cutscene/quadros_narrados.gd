class_name QuadrosNarrados
extends Control
## Uma cena 2D de quadros ilustrados e narrados (a técnica da abertura, decisão L de 2026-11-16),
## usada pela abertura e pelos dois finais (2026-11-17). Cada quadro: céu (shader), luz, cenário
## em silhueta (SilhuetasDaAbertura), figuras paradas de vaso (FiguraDeVaso), partículas e um texto
## embaixo, sobre uma faixa escura que garante a leitura. Os personagens ficam PARADOS: o que se
## mexe é a câmera (aproxima e desliza), o parallax entre céu, cenário e figuras, a luz, as
## partículas, o texto e as transições. Tudo num AnimationPlayer, desenhado em 1920 × 1080 e
## encaixado na janela sem esticar.
##
## Fluidez (2026-11-17, Gabriel: "muito travada"): o que se move são Node2D (posição em ponto
## flutuante), não Controls: a posição de Control é arredondada para o pixel
## (gui/common/snap_controls_to_pixels) e o pan lento andava em degraus de 1 px a cada ~4 quadros,
## medido no vídeo. Toda chave usa curva de entrada e saída suave (TRANSICAO_SUAVE), nada linear.
## As silhuetas são polígonos sem antialiasing: parados, a borda só anda de pixel em pixel (o mesmo
## degrau, medido de novo depois da troca para Node2D); por isso a cena liga o MSAA 2D da janela
## enquanto está aberta e devolve o valor de antes ao sair.
## Segurar Espaço, Enter, Esc ou o clique por TEMPO_PARA_PULAR segundos pula (`pular`).
##
## Ilustrações (decisão 5 de 2026-11-27): o quadro com "imagem" (uma ilustração de
## assets/interface/cutscenes/) mostra a ilustração INTEIRA, com a moldura que veio nela, sobre o
## fundo escuro; o quadro inteiro aproxima devagar (cresce de ILUSTRACAO_NA_TELA até × APROXIMACAO_DAS_
## ILUSTRACOES, sem cortar nada), uma faixa de luz atravessa a ilustração (recortada por ela) e as
## partículas vêm por cima. Sem a imagem (ou com ILUSTRACOES_NAS_CUTSCENES desligado), o quadro
## volta ao céu, às silhuetas e às figuras de vaso.
##
## Narração (decisão 5 de 2026-11-27): o quadro que tem a fala gravada (Narracao, pelo nome da
## ilustração) dura a fala mais a folga; a voz começa com o quadro e a música abaixa enquanto ela
## fala. Sem o arquivo, o quadro segue como antes.

signal pulou

const LARGURA := 1920.0
const ALTURA := 1080.0
const CENTRO := Vector2(LARGURA, ALTURA) / 2.0
const TEMPO_PARA_PULAR := Ajustes.TEMPO_PARA_PULAR_A_ABERTURA
const TRANSICAO := Ajustes.TRANSICAO_DA_ABERTURA
const TRANSICAO_SUAVE := -1.8      ## a curva das chaves (negativa: entra e sai devagar)
const ACOES_DE_PULAR := ["ui_accept", "ui_cancel", "asas", "atirar"]

## Cada quadro (dicionário): "ceu" [alto, baixo, estrelas], "luz" [x, y, força] (0 a 1 na tela),
## "cenario" (tipo de SilhuetasDaAbertura, "" sem), "figuras" [[pose, centro, altura, espelhar,
## asas_de_ouro], ...], "particulas" ("poeira", "penas", "brasas", "penas_de_ouro" ou ""),
## "sol" (raio em px de um sol desenhado; 0 sem), "texto", "imagem" (caminho da ilustração; opcional).
var quadros: Array = []
var tempos: Array = []
## Os finais mantêm o último quadro na tela (a câmera segue deslizando devagar) e, no fim dos
## quadros, chamam _quadros_acabaram (os créditos) em vez de fechar com o véu e pular.
var manter_o_ultimo := false
var _pulou := false
var _segurado := 0.0
var _inicios: Array[float] = []
var _animacao: AnimationPlayer
var _palco: Node2D
var _texto: Label
var _faixa: TextureRect
var _veu: ColorRect
var _aviso_de_pular: Label
var _anel: Control
var _msaa_antes := Viewport.MSAA_DISABLED
var _falas := {}   ## índice do quadro -> a fala gravada (AudioStream)
var _voz: AudioStreamPlayer


## A subclasse preenche `quadros` e `tempos` e chama isto no _ready.
func montar() -> void:
	_msaa_antes = get_viewport().msaa_2d
	if Ajustes.SUAVIZAR_AS_CUTSCENES:
		get_viewport().msaa_2d = Viewport.MSAA_4X
	tree_exiting.connect(func() -> void:
		get_viewport().msaa_2d = _msaa_antes
		_abaixar_musica(false))
	_preparar_as_falas()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fundo := ColorRect.new()   # o escuro em volta das ilustrações
	fundo.name = "Fundo"
	fundo.color = Paleta.FIGURA_NEGRA
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	fundo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fundo)
	_palco = Node2D.new()
	_palco.name = "Palco"
	add_child(_palco)
	var tempo := 0.0
	for i in quadros.size():
		_inicios.append(tempo)
		_palco.add_child(_montar_quadro(i, quadros[i]))
		tempo += tempos[i]
	_montar_tela()
	_montar_animacao(tempo)
	resized.connect(_encaixar)
	_encaixar()


func _tempo(i: int) -> float:
	return tempos[i]


## As falas gravadas (Narracao): o quadro com fala passa a durar a fala mais a folga.
func _preparar_as_falas() -> void:
	tempos = tempos.duplicate()   # os tempos vêm de constantes (somente leitura)
	_voz = AudioStreamPlayer.new()
	_voz.name = "Voz"
	_voz.bus = "Efeitos"   # Sons.BARRAMENTO_DOS_EFEITOS
	_voz.finished.connect(func() -> void: _abaixar_musica(false))
	add_child(_voz)
	for i in quadros.size():
		var caminho := Narracao.arquivo(Narracao.quadro_da_imagem(quadros[i].get("imagem", "")))
		if caminho == "":
			continue
		var fala := load(caminho) as AudioStream
		if fala == null:
			continue
		_falas[i] = fala
		tempos[i] = Narracao.duracao_do_quadro(tempos[i], fala.get_length())


## A voz do quadro i começa (chamada pela animação no início do quadro) e a música abaixa.
func _falar(i: int) -> void:
	if not _falas.has(i):
		return
	_voz.stream = _falas[i]
	_voz.play()
	_abaixar_musica(true)


func tem_fala(i: int) -> bool:
	return _falas.has(i)


## Esta classe é compilada antes dos autoloads (a fumaça a carrega cedo): o Sons vem pelo caminho.
func _abaixar_musica(sim: bool) -> void:
	var sons := get_node_or_null("/root/Sons")
	if sons != null:
		sons.abaixar_musica(sim)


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
		_segurado = 0.0
		pular()


## Segurou para pular (ou os quadros acabaram): a subclasse decide para onde vai.
func pular() -> void:
	if _pulou:
		return
	_pulou = true
	if _voz != null:
		_voz.stop()
		_abaixar_musica(false)
	pulou.emit()


## A captura e a fumaça vão direto a um ponto (segundos) ou a um quadro.
func ir_para(segundos: float) -> void:
	_animacao.seek(segundos, true)


func inicio_do_quadro(i: int) -> float:
	return _inicios[i]


func quantos_quadros() -> int:
	return quadros.size()


## A ilustração do quadro, se ele tem uma e ela existe no projeto (senão, as silhuetas).
static func ilustracao(q: Dictionary) -> Texture2D:
	var caminho: String = q.get("imagem", "")
	if not Ajustes.ILUSTRACOES_NAS_CUTSCENES or caminho == "" or not ResourceLoader.exists(caminho):
		return null
	return load(caminho) as Texture2D


func duracao() -> float:
	return _animacao.get_animation("quadros").length


func segurado() -> float:
	return _segurado


# --- montagem ----------------------------------------------------------------------------

## O quadro é um Node2D no centro da tela (escala em volta do centro); as camadas ficam em -CENTRO.
func _montar_quadro(i: int, q: Dictionary) -> Node2D:
	var quadro := Node2D.new()
	quadro.name = "Quadro%d" % i
	quadro.position = CENTRO
	quadro.modulate.a = 0.0
	var imagem := ilustracao(q)
	if imagem != null:
		quadro.add_child(_montar_ilustracao(imagem))
		if q["particulas"] != "":
			var particulas := _particulas(q["particulas"])
			particulas.position -= CENTRO
			quadro.add_child(particulas)
		return quadro
	var ceu := ColorRect.new()
	ceu.name = "Ceu"
	ceu.size = Vector2(LARGURA, ALTURA) * 1.3
	ceu.position = -Vector2(LARGURA, ALTURA) * 0.65
	ceu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var material_do_ceu := ShaderMaterial.new()
	material_do_ceu.shader = preload("res://assets/shaders/ceu_da_abertura.gdshader")
	material_do_ceu.set_shader_parameter("alto", q["ceu"][0])
	material_do_ceu.set_shader_parameter("baixo", q["ceu"][1])
	material_do_ceu.set_shader_parameter("estrelas", q["ceu"][2])
	material_do_ceu.set_shader_parameter("luz", Vector2(q["luz"][0], q["luz"][1]))
	material_do_ceu.set_shader_parameter("forca_da_luz", q["luz"][2])
	material_do_ceu.set_shader_parameter("cor_da_luz", Paleta.CREME if q["ceu"][2] > 0.5 else Paleta.DOURADO_CLARO)
	ceu.material = material_do_ceu
	quadro.add_child(ceu)
	if q.get("sol", 0.0) > 0.0:
		quadro.add_child(_sol(q))
	var cenario := Node2D.new()
	cenario.name = "Cenario"
	cenario.position = -CENTRO
	var silhuetas := SilhuetasDaAbertura.new()
	silhuetas.tipo = q["cenario"]
	cenario.add_child(silhuetas)
	quadro.add_child(cenario)
	var figuras := Node2D.new()
	figuras.name = "Figuras"
	figuras.position = -CENTRO
	quadro.add_child(figuras)
	for k in q["figuras"].size():
		var f: Array = q["figuras"][k]
		var figura := FiguraDeVaso.new()
		figura.name = "Figura%d" % k
		figura.pose = f[0]
		figura.espelhar = f[3]
		figura.asas_de_ouro = f[4] if f.size() > 4 else false
		figura.size = Vector2(f[2] * FiguraDeVaso.CAIXA.x / FiguraDeVaso.CAIXA.y, f[2])
		figura.position = (f[1] as Vector2) - figura.size / 2.0
		figura.modulate.a = 0.0
		figuras.add_child(figura)
	if q["particulas"] != "":
		var p := _particulas(q["particulas"])
		p.position -= CENTRO
		quadro.add_child(p)
	return quadro


## A ilustração inteira, centrada, em ILUSTRACAO_NA_TELA da tela (sem distorcer), com a faixa de
## luz que a atravessa recortada por ela (clip_children). Sprite2D: posição em ponto flutuante.
func _montar_ilustracao(imagem: Texture2D) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.name = "Ilustracao"
	sprite.texture = imagem
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var tamanho := imagem.get_size()
	sprite.scale = Vector2.ONE * minf(LARGURA / tamanho.x, ALTURA / tamanho.y) * Ajustes.ILUSTRACAO_NA_TELA
	sprite.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	var degrade := Gradient.new()
	degrade.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	degrade.colors = PackedColorArray([Color(1, 1, 1, 0), Color(Paleta.CREME, Ajustes.VARREDURA_DE_LUZ), Color(1, 1, 1, 0)])
	var faixa := GradientTexture2D.new()
	faixa.gradient = degrade
	faixa.fill_from = Vector2(0.0, 0.5)
	faixa.fill_to = Vector2(1.0, 0.5)
	faixa.width = 256
	faixa.height = 16
	var brilho := Sprite2D.new()
	brilho.name = "Brilho"
	brilho.texture = faixa
	brilho.scale = Vector2(tamanho.x * 0.35 / 256.0, tamanho.y * 1.8 / 16.0)
	brilho.rotation = 0.35
	brilho.position = Vector2(-tamanho.x, 0.0)
	var aditivo := CanvasItemMaterial.new()
	aditivo.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	brilho.material = aditivo
	brilho.visible = Ajustes.VARREDURA_DE_LUZ > 0.0
	sprite.add_child(brilho)
	return sprite


## Um sol desenhado: disco claro com halo macio (um gradiente redondo, sem borda reta).
func _sol(q: Dictionary) -> Node2D:
	var sol := Node2D.new()
	sol.name = "Sol"
	sol.position = Vector2(q["luz"][0] * LARGURA, q["luz"][1] * ALTURA) - CENTRO
	var raio: float = q["sol"]
	var halo := TextureRect.new()
	halo.texture = _gota(256, [Color(Paleta.DOURADO_CLARO, 0.9), Color(Paleta.DOURADO, 0.35), Color(Paleta.DOURADO, 0.0)])
	halo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	halo.size = Vector2.ONE * raio * 5.0
	halo.position = -halo.size / 2.0
	halo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sol.add_child(halo)
	var disco := TextureRect.new()
	disco.texture = _gota(256, [Color(Paleta.CREME, 1.0), Color(Paleta.DOURADO_CLARO, 1.0), Color(Paleta.DOURADO_CLARO, 0.0)], [0.0, 0.86, 1.0])
	disco.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	disco.size = Vector2.ONE * raio * 2.1
	disco.position = -disco.size / 2.0
	disco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sol.add_child(disco)
	return sol


func _particulas(tipo: String) -> CPUParticles2D:
	var p := CPUParticles2D.new()
	p.name = "Particulas"
	p.emitting = false
	p.position = CENTRO
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = CENTRO
	p.texture = _gota(24, [Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	match tipo:
		"poeira":
			p.amount = 46
			p.lifetime = 7.0
			p.gravity = Vector2(4.0, -6.0)
			p.scale_amount_min = 0.15
			p.scale_amount_max = 0.45
			p.color = Color(Paleta.CREME, 0.35)
		"penas", "penas_de_ouro":
			p.amount = 22
			p.lifetime = 7.0
			p.emission_rect_extents = Vector2(LARGURA / 2.0, 20.0)
			p.position = Vector2(LARGURA / 2.0, -40.0)
			p.gravity = Vector2(10.0, 50.0)
			p.angular_velocity_min = -60.0
			p.angular_velocity_max = 60.0
			p.texture = _pena()
			p.scale_amount_min = 0.7
			p.scale_amount_max = 1.2
			p.color = Color(Paleta.DOURADO_CLARO if tipo == "penas_de_ouro" else Paleta.FIGURA_NEGRA, 0.9)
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


## Um ponto redondo e macio (partícula, halo do sol). `cores` vão do centro à borda.
static func _gota(lado: int, cores: Array, posicoes: Array = []) -> Texture2D:
	var gradiente := Gradient.new()
	gradiente.remove_point(1)
	gradiente.set_color(0, cores[0])
	for i in range(1, cores.size()):
		gradiente.add_point(posicoes[i] if not posicoes.is_empty() else float(i) / (cores.size() - 1), cores[i])
	var textura := GradientTexture2D.new()
	textura.gradient = gradiente
	textura.fill = GradientTexture2D.FILL_RADIAL
	textura.fill_from = Vector2(0.5, 0.5)
	textura.fill_to = Vector2(0.5, 0.0)
	textura.width = lado
	textura.height = lado
	return textura


## Uma pena pequena (partícula das penas que caem), desenhada numa imagem.
static func _pena() -> Texture2D:
	var imagem := Image.create(32, 32, false, Image.FORMAT_RGBA8)
	for y in 32:
		for x in 32:
			var u := (x - 16.0) / 4.0
			var v := (y - 16.0) / 14.0
			var a := clampf(1.2 - (u * u + v * v), 0.0, 1.0)
			imagem.set_pixel(x, y, Color(1, 1, 1, a))
	return ImageTexture.create_from_image(imagem)


func _montar_tela() -> void:
	# a faixa escura embaixo: o texto lê sobre qualquer quadro (no lugar das gregas e ondas que
	# ficavam atrás do texto; Gabriel: "as coisas embaixo não fazem sentido")
	_faixa = TextureRect.new()
	_faixa.name = "Faixa"
	var degrade := Gradient.new()
	degrade.set_color(0, Color(Paleta.FIGURA_NEGRA, 0.0))
	# 2026-11-27 (auditoria das ilustrações): mais alta e mais escura; sobre um piso claro a frase
	# ficava no limite
	degrade.set_color(1, Color(Paleta.FIGURA_NEGRA, 0.88))
	var textura := GradientTexture2D.new()
	textura.gradient = degrade
	textura.fill_from = Vector2(0.5, 0.0)
	textura.fill_to = Vector2(0.5, 1.0)
	_faixa.texture = textura
	_faixa.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_faixa.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_faixa.offset_top = -340.0
	_faixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_faixa.modulate.a = 0.0
	add_child(_faixa)
	_texto = Label.new()
	_texto.name = "Texto"
	_texto.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_texto.offset_top = -210.0
	_texto.offset_bottom = -80.0
	_texto.offset_left = 220.0
	_texto.offset_right = -220.0
	_texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_texto.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_texto.add_theme_font_override("font", TemaDoJogo.FONTE_DE_TITULO)
	_texto.add_theme_font_size_override("font_size", TemaDoJogo.DESTAQUE)
	_texto.add_theme_color_override("font_color", Paleta.CREME)
	_texto.add_theme_color_override("font_outline_color", Paleta.FIGURA_NEGRA)
	_texto.add_theme_constant_override("outline_size", 10)
	_texto.modulate.a = 0.0
	_texto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_texto)
	_montar_extras()
	_veu = ColorRect.new()
	_veu.name = "Veu"
	_veu.color = Paleta.FIGURA_NEGRA
	_veu.set_anchors_preset(Control.PRESET_FULL_RECT)
	_veu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_veu)
	# o aviso de pular, no canto de cima (o texto fica embaixo), com o anel que enche
	var canto := HBoxContainer.new()
	canto.name = "Pular"
	canto.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	canto.offset_left = -480.0
	canto.offset_top = 28.0
	canto.offset_right = -36.0
	canto.offset_bottom = 84.0
	canto.alignment = BoxContainer.ALIGNMENT_END
	canto.add_theme_constant_override("separation", 12)
	canto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# uma pílula escura atrás do aviso: lê sobre céu claro (auditoria do bloco 7)
	var pilula := Panel.new()
	pilula.name = "FundoDoPular"
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(Paleta.FIGURA_NEGRA, 0.55)
	estilo.set_corner_radius_all(28)
	pilula.add_theme_stylebox_override("panel", estilo)
	pilula.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	pilula.offset_left = -470.0
	pilula.offset_top = 22.0
	pilula.offset_right = -24.0
	pilula.offset_bottom = 90.0
	pilula.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(pilula)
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


## A subclasse põe o que é dela (o título, os créditos) entre o texto e o véu.
func _montar_extras() -> void:
	pass


## A subclasse acrescenta chaves (o olho que abre, o título, os créditos).
func _chaves_extras(_anim: Animation, _total: float) -> void:
	pass


## A animação inteira: cada quadro entra e sai em transição, a câmera aproxima e desliza, o
## cenário e as figuras deslizam em velocidades diferentes (parallax), as figuras aparecem, o texto
## entra e sai, as partículas ligam; no fim, `pular`.
func _montar_animacao(total: float) -> void:
	_animacao = AnimationPlayer.new()
	_animacao.name = "Animacao"
	add_child(_animacao)
	var anim := Animation.new()
	anim.length = total + 1.0
	for i in quadros.size():
		var q: Dictionary = quadros[i]
		var de: float = _inicios[i]
		var ate: float = de + _tempo(i)
		var caminho := "Palco/Quadro%d" % i
		var lado := -1.0 if i % 2 == 0 else 1.0
		var fica := manter_o_ultimo and i == quadros.size() - 1
		if fica:
			ate = de + _tempo(i) + Ajustes.DERIVA_DO_ULTIMO_QUADRO   # a câmera segue devagar sob os créditos
			_chaves(anim, caminho + ":modulate:a", [[maxf(0.0, de - TRANSICAO * 0.5), 0.0], [de + TRANSICAO * 0.5, 1.0]])
		else:
			_chaves(anim, caminho + ":modulate:a", [[maxf(0.0, de - TRANSICAO * 0.5), 0.0], [de + TRANSICAO * 0.5, 1.0],
				[ate - TRANSICAO * 0.5, 1.0], [ate + TRANSICAO * 0.5, 0.0]])
		var movimento := 1.0 if Ajustes.MOVIMENTO_NAS_CUTSCENES else 0.0
		var imagem := ilustracao(q)
		if imagem != null:
			# a ilustração inteira: o quadro cresce devagar (sem cortar), desliza pouco, a luz passa
			_chaves(anim, caminho + ":scale", [[de, Vector2.ONE], [ate + TRANSICAO * 0.5, Vector2.ONE.lerp(Vector2.ONE * Ajustes.APROXIMACAO_DAS_ILUSTRACOES, movimento)]])
			_chaves(anim, caminho + ":position", [[de, CENTRO + Vector2(lado * Ajustes.DESLIZE_DAS_ILUSTRACOES, 0.0) * movimento],
				[ate + TRANSICAO * 0.5, CENTRO + Vector2(-lado * Ajustes.DESLIZE_DAS_ILUSTRACOES, -4.0) * movimento]])
			var largura := imagem.get_size().x
			var luz_de := de + minf(1.0, _tempo(i) * 0.15)
			_chaves(anim, caminho + "/Ilustracao/Brilho:position", [[luz_de, Vector2(-largura, 0.0)], [luz_de + minf(4.5, _tempo(i) * 0.7), Vector2(largura, 0.0)]])
			if q["particulas"] != "" and Ajustes.PARTICULAS_NAS_CUTSCENES:
				_chave_discreta(anim, caminho + "/Particulas:emitting", maxf(0.0, de - 0.5), true)
			_chave_discreta(anim, "Texto:text", de, q.get("texto", ""))
			_chaves(anim, "Texto:modulate:a", [[de + 0.4, 0.0], [de + 1.2, 1.0], [de + _tempo(i) - 0.6, 1.0], [de + _tempo(i) - 0.1, 0.0]])
			continue
		_chaves(anim, caminho + ":scale", [[de, Vector2.ONE], [ate + TRANSICAO * 0.5, Vector2.ONE.lerp(Vector2.ONE * Ajustes.APROXIMACAO_DA_ABERTURA, movimento)]])
		_chaves(anim, caminho + ":position", [[de, CENTRO + Vector2(lado * 24.0, 0.0) * movimento], [ate + TRANSICAO * 0.5, CENTRO + Vector2(-lado * 24.0, -10.0) * movimento]])
		_chaves(anim, caminho + "/Cenario:position", [[de, -CENTRO + Vector2(lado * 30.0, 8.0) * movimento], [ate, -CENTRO + Vector2(-lado * 30.0, 0.0) * movimento]])
		_chaves(anim, caminho + "/Figuras:position", [[de, -CENTRO + Vector2(lado * 60.0, 0.0) * movimento], [ate, -CENTRO + Vector2(-lado * 60.0, -6.0) * movimento]])
		for k in q["figuras"].size():
			_chaves(anim, caminho + "/Figuras/Figura%d:modulate:a" % k, [[de + 0.2 + k * 0.3, 0.0], [de + 1.6 + k * 0.3, 1.0]])
		if q["particulas"] != "" and Ajustes.PARTICULAS_NAS_CUTSCENES:
			_chave_discreta(anim, caminho + "/Particulas:emitting", maxf(0.0, de - 0.5), true)
		var fim_do_texto := de + _tempo(i)
		_chave_discreta(anim, "Texto:text", de, q.get("texto", ""))
		_chaves(anim, "Texto:modulate:a", [[de + 0.4, 0.0], [de + 1.2, 1.0], [fim_do_texto - 0.6, 1.0], [fim_do_texto - 0.1, 0.0]])
	_chaves(anim, "Faixa:modulate:a", [[0.0, 0.0], [1.0, 1.0]])
	if manter_o_ultimo:
		_chaves(anim, "Veu:color:a", [[0.0, 1.0], [1.2, 0.0]])
		anim.length = total + Ajustes.DERIVA_DO_ULTIMO_QUADRO
	else:
		_chaves(anim, "Veu:color:a", [[0.0, 1.0], [1.2, 0.0], [total - 0.8, 0.0], [total + 0.6, 1.0]])
	_chaves_extras(anim, total)
	if not _falas.is_empty():
		var falas := anim.add_track(Animation.TYPE_METHOD)
		anim.track_set_path(falas, NodePath("."))
		for i: int in _falas:
			anim.track_insert_key(falas, _inicios[i] + 0.3, {"method": "_falar", "args": [i]})
	var fim := anim.add_track(Animation.TYPE_METHOD)
	anim.track_set_path(fim, NodePath("."))
	anim.track_insert_key(fim, total - 0.2 if manter_o_ultimo else total + 0.7,
		{"method": "_quadros_acabaram" if manter_o_ultimo else "pular", "args": []})
	var biblioteca := AnimationLibrary.new()
	biblioteca.add_animation("quadros", anim)
	_animacao.add_animation_library("", biblioteca)


## Os finais pulam duas vezes (aos créditos, depois ao "Voltar ao início").
func _deixar_pular_de_novo() -> void:
	_pulou = false


## Os finais: os quadros acabaram, o último fica e os créditos sobem.
func _quadros_acabaram() -> void:
	pular()


func tocar() -> void:
	_animacao.play("quadros")


## Chaves de valor com curva suave (começa e termina devagar, nada linear). Quando a faixa já
## existe (o texto repete o caminho), as chaves entram nela.
func _chaves(anim: Animation, caminho: String, chaves: Array) -> void:
	var faixa := anim.find_track(NodePath(caminho), Animation.TYPE_VALUE)
	if faixa < 0:
		faixa = anim.add_track(Animation.TYPE_VALUE)
		anim.track_set_path(faixa, NodePath(caminho))
		anim.track_set_interpolation_type(faixa, Animation.INTERPOLATION_LINEAR)
	for chave: Array in chaves:
		var k := anim.track_insert_key(faixa, chave[0], chave[1], TRANSICAO_SUAVE)
		anim.track_set_key_transition(faixa, k, TRANSICAO_SUAVE)


func _chave_discreta(anim: Animation, caminho: String, tempo: float, valor: Variant) -> void:
	var faixa := anim.find_track(NodePath(caminho), Animation.TYPE_VALUE)
	if faixa < 0:
		faixa = anim.add_track(Animation.TYPE_VALUE)
		anim.track_set_path(faixa, NodePath(caminho))
		anim.value_track_set_update_mode(faixa, Animation.UPDATE_DISCRETE)
	anim.track_insert_key(faixa, tempo, valor)
