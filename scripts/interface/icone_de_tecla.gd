class_name IconeDeTecla
extends Control
## Um ícone de tecla ou do mouse (IconesDeEntrada) ou um desenho de cerâmica (TeclaDeCeramica:
## sol, fio, altar, pena, baú, dracma), pintado em figura negra. `pulsar`: a tecla pulsa e brilha
## em dourado para chamar o olho (o tutorial). `segurar`: uma barra embaixo enche e esvazia,
## mostrando que é para manter apertado.

const TAMANHO := 84.0
## Teclas com nome (Espaço, Shift, Esc) são teclas de cerâmica largas, com a palavra em português
## (auditoria do bloco 5: o "SPACE" da Kenney num quadrado ficava ilegível).
static func _proporcao(qual: String) -> float:
	if IconesDeEntrada.textura(qual) != null or qual in TeclaDeCeramica.DESENHOS:
		return 1.0
	return maxf(1.0, 0.55 + 0.3 * qual.length())

var nome := ""
var pulsar := false
var segurar := false
var dobrar := false   ## apertar de novo (no ar: bater as asas)
var cor := PainelDeCeramica.PRETO
var _textura: Texture2D
var _desenho: TeclaDeCeramica
var _tempo := 0.0


static func criar(qual: String, pulsando := false, segurando := false, tamanho := TAMANHO) -> IconeDeTecla:
	var icone := IconeDeTecla.new()
	icone.nome = qual
	icone.pulsar = pulsando
	icone.segurar = segurando
	icone.custom_minimum_size = Vector2(tamanho * _proporcao(qual), tamanho)
	icone.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return icone


func _ready() -> void:
	_textura = IconesDeEntrada.textura(nome)
	if _textura == null:
		_desenho = TeclaDeCeramica.new()
		_desenho.tecla = nome
		_desenho.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_desenho)
		_desenho.custom_minimum_size = Vector2.ZERO   # o tamanho é o deste ícone, não o da tecla solta
		_desenho.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pivot_offset = custom_minimum_size / 2.0


func _process(delta: float) -> void:
	_tempo += delta
	if pulsar:
		var batida := 0.5 + 0.5 * sin(_tempo * TAU * 1.1)
		scale = Vector2.ONE * (1.0 + 0.07 * batida)
	queue_redraw()


func _draw() -> void:
	var lado := minf(size.x, size.y)
	var largura := lado * _proporcao(nome)
	var caixa := Rect2((size - Vector2(largura, lado)) / 2.0, Vector2(largura, lado))
	if pulsar:   # brilho dourado atrás da tecla, respirando
		var batida := 0.5 + 0.5 * sin(_tempo * TAU * 1.1)
		var brilho := StyleBoxFlat.new()
		brilho.bg_color = Color(Paleta.DOURADO_CLARO, 0.25 + 0.3 * batida)
		brilho.set_corner_radius_all(int(lado * 0.25))
		draw_style_box(brilho, caixa.grow(lado * 0.07))
	if _textura != null:
		if nome.begins_with("mouse_"):
			# o mouse sem tinta sobre um fundo escuro: o botão destacado continua visível
			draw_circle(size / 2.0, lado * 0.46, cor)
			draw_texture_rect(_textura, caixa, false)
		else:
			draw_texture_rect(_textura, caixa, false, cor)
	if dobrar:   # dois toques: "×2" no canto
		draw_string(get_theme_default_font(), caixa.position + Vector2(largura - lado * 0.05, lado * 0.98), "×2",
			HORIZONTAL_ALIGNMENT_LEFT, -1, int(lado * 0.36), cor)
	if segurar:
		var cheio := fmod(_tempo, 1.6) / 1.2
		var barra := Rect2(caixa.position + Vector2(lado * 0.12, lado * 0.92), Vector2(lado * 0.76, lado * 0.08))
		draw_rect(barra, Color(cor, 0.35))
		draw_rect(Rect2(barra.position, Vector2(barra.size.x * clampf(cheio, 0.0, 1.0), barra.size.y)), Paleta.DOURADO_CLARO)
