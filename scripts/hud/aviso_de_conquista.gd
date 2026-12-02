class_name AvisoDeConquista
extends Control
## O aviso de conquista (PROPOSTA G-053, como o do Minecraft): um cartão de cerâmica que desce do
## topo, no canto direito (longe do caminho do pulo, que é o meio da tela), com o medalhão, o nome
## da conquista e as penas douradas que ela deu; sobe sozinho. Várias juntas: uma de cada vez
## (FilaDeConquistas, regra com teste). Fica no autoload Telas, por cima das trocas de cena.

const LARGURA := 640.0
const ALTURA := 132.0
const MARGEM := 24.0
const BRILHO := preload("res://assets/textures/sol/star_09.png")

var fila := FilaDeConquistas.new(Ajustes.ENTRADA_DO_AVISO_DE_CONQUISTA, Ajustes.TEMPO_DO_AVISO_DE_CONQUISTA, Ajustes.SAIDA_DO_AVISO_DE_CONQUISTA)
var _cartao: PanelContainer
var _nome: Label
var _premio: Label
var _medalhao: TextureRect
var _mostrando := ""
var mostradas: Array[String] = []   ## as que já apareceram (a fumaça confere)


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	process_mode = Node.PROCESS_MODE_ALWAYS
	_cartao = PanelContainer.new()
	_cartao.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cartao.custom_minimum_size = Vector2(LARGURA, ALTURA)
	var caixa := StyleBoxFlat.new()
	caixa.bg_color = Paleta.FIGURA_NEGRA
	caixa.border_color = Paleta.DOURADO
	caixa.set_border_width_all(4)
	caixa.set_corner_radius_all(10)
	caixa.content_margin_left = 18
	caixa.content_margin_right = 22
	caixa.content_margin_top = 12
	caixa.content_margin_bottom = 12
	caixa.shadow_color = Color(0, 0, 0, 0.45)
	caixa.shadow_size = 10
	_cartao.add_theme_stylebox_override("panel", caixa)
	add_child(_cartao)
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 18)
	linha.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cartao.add_child(linha)
	var fundo_do_medalhao := PanelContainer.new()
	var circulo := StyleBoxFlat.new()
	circulo.bg_color = Paleta.TERRACOTA
	circulo.border_color = Paleta.DOURADO_CLARO
	circulo.set_border_width_all(3)
	circulo.set_corner_radius_all(48)
	fundo_do_medalhao.add_theme_stylebox_override("panel", circulo)
	fundo_do_medalhao.custom_minimum_size = Vector2(96, 96)
	fundo_do_medalhao.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	linha.add_child(fundo_do_medalhao)
	_medalhao = TextureRect.new()
	_medalhao.texture = BRILHO
	_medalhao.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_medalhao.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_medalhao.modulate = Paleta.DOURADO_CLARO
	var aditivo := CanvasItemMaterial.new()
	aditivo.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_medalhao.material = aditivo
	fundo_do_medalhao.add_child(_medalhao)
	var textos := VBoxContainer.new()
	textos.alignment = BoxContainer.ALIGNMENT_CENTER
	textos.add_theme_constant_override("separation", 0)
	textos.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	linha.add_child(textos)
	var titulo := Label.new()
	titulo.text = Textos.AVISO_DE_CONQUISTA_TITULO
	titulo.add_theme_font_override("font", TemaDoJogo.FONTE_DE_TEXTO_LEVE)
	titulo.add_theme_font_size_override("font_size", TemaDoJogo.LEGENDA)
	titulo.add_theme_color_override("font_color", Paleta.DOURADO)
	textos.add_child(titulo)
	_nome = Label.new()
	_nome.add_theme_font_override("font", TemaDoJogo.FONTE_DE_TITULO)
	_nome.add_theme_font_size_override("font_size", TemaDoJogo.DESTAQUE)
	_nome.add_theme_color_override("font_color", Paleta.CREME)
	_nome.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	textos.add_child(_nome)
	_premio = Label.new()
	_premio.add_theme_font_override("font", TemaDoJogo.FONTE_DE_TEXTO)
	_premio.add_theme_font_size_override("font_size", TemaDoJogo.LEGENDA)
	_premio.add_theme_color_override("font_color", Paleta.DOURADO_CLARO)
	textos.add_child(_premio)
	_cartao.visible = false


## A faixa com o título da fase (HUD, grupo "titulo_da_fase") ainda aparece: o aviso espera.
func _titulo_da_fase_na_tela() -> bool:
	for faixa: CanvasItem in get_tree().get_nodes_in_group("titulo_da_fase"):
		if faixa.is_visible_in_tree() and faixa.modulate.a > 0.01:
			return true
	return false


func mostrar(id: String) -> void:
	fila.entrar(id)


## O cartão está na tela agora (a fumaça confere).
func na_tela() -> bool:
	return _cartao.visible


## 2026-12-02: no clarão da supernova o aviso para e some até o branco acabar (ficava por cima dele).
func _no_clarao() -> bool:
	var telas := get_parent()
	return telas != null and telas.has_method("no_clarao") and telas.no_clarao()


func _process(delta: float) -> void:
	var no_clarao := _no_clarao()
	if not no_clarao:
		fila.avancar(delta, _titulo_da_fase_na_tela())
	var id := fila.mostrando()
	if id != _mostrando:
		_mostrando = id
		if id != "":
			mostradas.append(id)
			var conquista := Conquistas.de(id)
			_nome.text = conquista.get("nome", id)
			_premio.text = Textos.AVISO_DE_CONQUISTA_PREMIO % conquista.get("penas", 0)
			Sons.tocar("conquista")
	_cartao.visible = id != "" and not no_clarao
	var largura_da_tela := get_viewport_rect().size.x
	var descida := fila.descida()
	var suave := 1.0 - pow(1.0 - descida, 3.0)
	_cartao.position = Vector2(largura_da_tela - LARGURA - MARGEM, -ALTURA - MARGEM + (ALTURA + MARGEM * 2.0) * suave)
	_medalhao.pivot_offset = _medalhao.size / 2.0
	_medalhao.scale = Vector2.ONE * (0.9 + 0.1 * sin(Time.get_ticks_msec() / 160.0))
