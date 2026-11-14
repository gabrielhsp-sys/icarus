class_name EscolhaDeBencao
extends CanvasLayer
## A escolha no altar (docs/REWORK.md): 3 cartas de cerâmica com as bênçãos sorteadas; o jogo
## pausa até o jogador clicar numa ou apertar 1, 2 ou 3. A escolhida vale até o fim da partida.

signal escolhida(deus: Bencaos.Deus)

const GRUPO := "escolha_de_bencao"
const LADO_DA_CARTA := Vector2(440, 520)
## A linha por dentro da borda da carta: nenhuma na comum, azul na rara, dourada na épica.
const COR_DA_RARIDADE := {
	Bencaos.Raridade.COMUM: Color(0, 0, 0, 0),
	Bencaos.Raridade.RARA: Paleta.MARMORE,
	Bencaos.Raridade.EPICA: Paleta.DOURADO_CLARO,
}

var _oferta: Array = []
var _cartas: Array[Control] = []
var _raiz: Control


func _ready() -> void:
	add_to_group(GRUPO)
	layer = 5
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false


## Abre a escolha com as bênçãos sorteadas (Bencaos.sortear_oferta) e pausa o jogo.
func oferecer(oferta: Array) -> void:
	if oferta.is_empty():
		return
	_oferta = oferta
	_montar()
	visible = true
	get_tree().paused = true
	Sons.tocar("altar")


func esta_aberta() -> bool:
	return visible


func escolher(indice: int) -> void:
	if not visible or indice < 0 or indice >= _oferta.size():
		return
	var deus: Bencaos.Deus = _oferta[indice]
	visible = false
	get_tree().paused = false
	if _raiz != null:
		_raiz.queue_free()
		_raiz = null
	Sons.tocar("bencao")
	escolhida.emit(deus)


func _unhandled_input(evento: InputEvent) -> void:
	if not visible or not evento is InputEventKey or not evento.pressed:
		return
	var numero: int = (evento as InputEventKey).physical_keycode - KEY_1
	if numero >= 0 and numero < _oferta.size():
		get_viewport().set_input_as_handled()
		escolher(numero)


func _process(delta: float) -> void:
	for carta in _cartas:
		if not is_instance_valid(carta):
			continue
		var alvo := 1.06 if carta.get_global_rect().has_point(carta.get_global_mouse_position()) else 1.0
		carta.scale = carta.scale.lerp(Vector2.ONE * alvo, 1.0 - exp(-14.0 * delta))


func _montar() -> void:
	_cartas.clear()
	_raiz = Control.new()
	_raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_raiz)
	var escuro := ColorRect.new()
	escuro.color = Color(Paleta.FIGURA_NEGRA, 0.78)
	escuro.set_anchors_preset(Control.PRESET_FULL_RECT)
	_raiz.add_child(escuro)
	var linhas := VBoxContainer.new()
	linhas.set_anchors_preset(Control.PRESET_FULL_RECT)
	linhas.alignment = BoxContainer.ALIGNMENT_CENTER
	linhas.add_theme_constant_override("separation", 36)
	_raiz.add_child(linhas)
	var titulo := _rotulo(Textos.TITULO_DO_ALTAR, TemaDoJogo.SUBTITULO, Paleta.DOURADO_CLARO, 12)
	titulo.add_theme_font_override("font", TemaDoJogo.fonte_de_titulo())
	linhas.add_child(titulo)
	var fileira := HBoxContainer.new()
	fileira.alignment = BoxContainer.ALIGNMENT_CENTER
	fileira.add_theme_constant_override("separation", 48)
	linhas.add_child(fileira)
	for i in _oferta.size():
		fileira.add_child(_carta(i, _oferta[i]))
	linhas.add_child(_rotulo(Textos.DICA_DO_ALTAR, TemaDoJogo.TEXTO, Paleta.CREME, 8))


func _carta(indice: int, deus: Bencaos.Deus) -> Control:
	var carta := PainelDeCeramica.new()
	carta.cor_de_dentro = COR_DA_RARIDADE[Bencaos.RARIDADE[deus]]
	# Largura e altura fixas (G-031): antes a carta de nome curto ficava estreita e as de nome
	# longo, largas, com o texto do efeito quebrando diferente em cada uma.
	carta.custom_minimum_size = LADO_DA_CARTA
	carta.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	carta.mouse_filter = Control.MOUSE_FILTER_STOP
	carta.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	carta.resized.connect(func() -> void: carta.pivot_offset = carta.size / 2.0)
	carta.gui_input.connect(func(evento: InputEvent) -> void:
		if evento is InputEventMouseButton and evento.pressed and evento.button_index == MOUSE_BUTTON_LEFT:
			escolher(indice))
	var dentro := VBoxContainer.new()
	dentro.alignment = BoxContainer.ALIGNMENT_CENTER
	dentro.add_theme_constant_override("separation", 14)
	dentro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	carta.add_child(dentro)
	dentro.add_child(_rotulo(str(indice + 1), TemaDoJogo.DESTAQUE, PainelDeCeramica.PRETO, 0))
	var nome := _rotulo(Textos.DEUSES[deus], TemaDoJogo.SUBTITULO, PainelDeCeramica.PRETO, 0)
	nome.add_theme_font_override("font", TemaDoJogo.fonte_de_titulo())
	nome.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nome.custom_minimum_size = Vector2(LADO_DA_CARTA.x - 80.0, 0)
	dentro.add_child(nome)
	# A raridade numa etiqueta preta, com a cor da raridade (creme sobre terracota media 2,73:1).
	var etiqueta := PanelContainer.new()
	etiqueta.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	etiqueta.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var caixa := StyleBoxFlat.new()
	caixa.bg_color = PainelDeCeramica.PRETO
	caixa.content_margin_left = 18.0
	caixa.content_margin_right = 18.0
	caixa.content_margin_top = 2.0
	caixa.content_margin_bottom = 4.0
	etiqueta.add_theme_stylebox_override("panel", caixa)
	etiqueta.add_child(_rotulo(Textos.RARIDADES[Bencaos.RARIDADE[deus]], TemaDoJogo.LEGENDA, Paleta.RARIDADE[Bencaos.RARIDADE[deus]], 0))
	dentro.add_child(etiqueta)
	var efeito := _rotulo(Textos.EFEITOS_DAS_BENCAOS[deus], TemaDoJogo.TEXTO, PainelDeCeramica.PRETO, 0)
	efeito.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	efeito.custom_minimum_size = Vector2(LADO_DA_CARTA.x - 80.0, 0)
	dentro.add_child(efeito)
	_cartas.append(carta)
	return carta


func _rotulo(texto: String, tamanho: int, cor: Color, contorno: int) -> Label:
	var rotulo := Label.new()
	rotulo.text = texto
	rotulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rotulo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rotulo.add_theme_font_size_override("font_size", tamanho)
	rotulo.add_theme_color_override("font_color", cor)
	# Sem contorno, o do tema (escuro, 12 px) engrossa e borra o texto preto sobre a terracota.
	rotulo.add_theme_constant_override("outline_size", contorno)
	if contorno > 0:
		rotulo.add_theme_color_override("font_outline_color", PainelDeCeramica.PRETO)
	return rotulo
