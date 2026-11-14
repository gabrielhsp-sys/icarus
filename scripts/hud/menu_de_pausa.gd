class_name MenuDePausa
extends CanvasLayer
## Menu de pausa (G-027): o ESC pausa a partida e abre este painel de cerâmica com continuar,
## volume da música e dos efeitos (guardados entre partidas, Sons.definir_volume), refazer o
## tutorial e voltar ao menu inicial. ESC de novo continua. Não abre por cima da escolha de
## bênção nem do menu de teste, que já pausam o jogo.

const BOTAO_VIVO := preload("res://scripts/interface/botao_vivo.gd")

var _raiz: Control
var _continuar: Button
var _musica: HSlider
var _efeitos: HSlider
var _menos_claroes: CheckButton
var _menos_tremor: CheckButton


func _ready() -> void:
	layer = 7
	process_mode = Node.PROCESS_MODE_ALWAYS
	_montar()
	_raiz.visible = false


func _unhandled_input(evento: InputEvent) -> void:
	if not evento.is_action_pressed("pausar"):
		return
	if aberto():
		get_viewport().set_input_as_handled()
		continuar()
	elif not get_tree().paused and not Telas.trocando():
		get_viewport().set_input_as_handled()
		abrir()


func aberto() -> bool:
	return _raiz.visible


func abrir() -> void:
	_musica.set_value_no_signal(Sons.opcoes.musica)
	_efeitos.set_value_no_signal(Sons.opcoes.efeitos)
	_menos_claroes.set_pressed_no_signal(Sons.opcoes.menos_claroes)
	_menos_tremor.set_pressed_no_signal(Sons.opcoes.menos_tremor)
	_raiz.visible = true
	get_tree().paused = true
	_continuar.grab_focus()
	Partida.pausou.emit()


func continuar() -> void:
	_raiz.visible = false
	get_tree().paused = false


func refazer_tutorial() -> void:
	Partida.refazer_tutorial()
	continuar()


func voltar_ao_menu_inicial() -> void:
	continuar()
	Partida.encerrar()
	Telas.trocar_para(Telas.TELA_INICIAL)


func _montar() -> void:
	_raiz = Control.new()
	_raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_raiz)
	var sombra := ColorRect.new()
	sombra.color = Color(Paleta.FIGURA_NEGRA, 0.72)
	sombra.set_anchors_preset(Control.PRESET_FULL_RECT)
	_raiz.add_child(sombra)
	var centro := CenterContainer.new()
	centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	_raiz.add_child(centro)
	var painel := PainelDeCeramica.new()
	centro.add_child(painel)
	var linhas := VBoxContainer.new()
	linhas.add_theme_constant_override("separation", 18)
	painel.add_child(linhas)
	var titulo := _rotulo(Textos.PAUSA, TemaDoJogo.SUBTITULO)
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	linhas.add_child(titulo)
	_continuar = _botao(linhas, Textos.PAUSA_CONTINUAR, continuar)
	_musica = _volume(linhas, Textos.PAUSA_MUSICA, Sons.BARRAMENTO_DA_MUSICA)
	_efeitos = _volume(linhas, Textos.PAUSA_EFEITOS, Sons.BARRAMENTO_DOS_EFEITOS)
	_menos_claroes = _caixa_de_marcar(linhas, Textos.PAUSA_MENOS_CLAROES)
	_menos_tremor = _caixa_de_marcar(linhas, Textos.PAUSA_MENOS_TREMOR)
	_botao(linhas, Textos.PAUSA_REFAZER_TUTORIAL, refazer_tutorial)
	_botao(linhas, Textos.PAUSA_MENU_INICIAL, voltar_ao_menu_inicial)
	var dica := _rotulo(Textos.PAUSA_DICA, TemaDoJogo.LEGENDA)
	dica.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	linhas.add_child(dica)


func _rotulo(texto: String, tamanho: int) -> Label:
	var rotulo := Label.new()
	rotulo.text = texto
	rotulo.theme_type_variation = &"TintaDeTitulo" if tamanho >= TemaDoJogo.SUBTITULO else &"Tinta"
	rotulo.add_theme_font_size_override("font_size", tamanho)
	return rotulo


func _botao(onde: Container, texto: String, acao: Callable) -> Button:
	var botao := Button.new()
	botao.set_script(BOTAO_VIVO)
	botao.text = texto
	botao.custom_minimum_size = Vector2(560, 84)
	botao.add_theme_font_size_override("font_size", TemaDoJogo.DESTAQUE)
	botao.pressed.connect(acao)
	onde.add_child(botao)
	return botao


## Uma opção de ligar e desligar (acessibilidade, G-031): guarda na hora.
func _caixa_de_marcar(onde: Container, texto: String) -> CheckButton:
	var caixa := CheckButton.new()
	caixa.text = texto
	caixa.theme_type_variation = &"BotaoPequeno"
	caixa.add_theme_font_size_override("font_size", TemaDoJogo.TEXTO)
	caixa.toggled.connect(func(_ligado: bool) -> void:
		Sons.definir_acessibilidade(_menos_claroes.button_pressed, _menos_tremor.button_pressed))
	onde.add_child(caixa)
	return caixa


## Uma linha com o nome e a barra de volume (0 a 1); mexer na barra muda e guarda o volume.
func _volume(onde: Container, texto: String, barramento: String) -> HSlider:
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 20)
	onde.add_child(linha)
	var rotulo := _rotulo(texto, TemaDoJogo.TEXTO)
	rotulo.custom_minimum_size = Vector2(160, 0)
	linha.add_child(rotulo)
	var barra := HSlider.new()
	barra.min_value = 0.0
	barra.max_value = 1.0
	barra.step = 0.05
	barra.custom_minimum_size = Vector2(380, 48)
	barra.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	# Trilho preto e parte cheia creme: a barra fina do tema sumia na terracota.
	var trilho := StyleBoxFlat.new()
	trilho.bg_color = PainelDeCeramica.PRETO
	trilho.content_margin_top = 7
	trilho.content_margin_bottom = 7
	trilho.set_corner_radius_all(4)
	var cheio := trilho.duplicate()
	cheio.bg_color = PainelDeCeramica.CREME
	barra.add_theme_stylebox_override("slider", trilho)
	barra.add_theme_stylebox_override("grabber_area", cheio)
	barra.add_theme_stylebox_override("grabber_area_highlight", cheio)
	barra.value_changed.connect(func(valor: float) -> void: Sons.definir_volume(barramento, valor))
	linha.add_child(barra)
	return barra
