class_name PainelDeOpcoes
extends VBoxContainer
## As opções (decisões I, J e K de 2026-11-16), as mesmas na tela inicial e na pausa: dificuldade
## (Fácil, Normal, Difícil, com uma frase), pulo automático, volume da música e dos efeitos, menos
## clarões e menos tremor. Tudo guarda na hora em user://opcoes.cfg (Sons).

var musica: HSlider
var efeitos: HSlider
var menos_claroes: CheckButton
var menos_tremor: CheckButton
var pulo_automatico: CheckButton
var dificuldade := {}   ## "facil" | "normal" | "dificil" -> Button
var _frase_da_dificuldade: Label
var _grupo := ButtonGroup.new()


func _ready() -> void:
	add_theme_constant_override("separation", 14)
	var titulo := _rotulo(Textos.OPCOES_DIFICULDADE, TemaDoJogo.TEXTO)
	add_child(titulo)
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 10)
	add_child(linha)
	for modo: String in Opcoes.DIFICULDADES:
		var botao := Button.new()
		botao.name = modo.capitalize()
		botao.text = Textos.DIFICULDADES[modo]
		botao.toggle_mode = true
		botao.button_group = _grupo
		botao.theme_type_variation = &"BotaoPequeno"
		botao.custom_minimum_size = Vector2(180, 60)
		botao.add_theme_font_size_override("font_size", TemaDoJogo.TEXTO)
		botao.toggled.connect(func(ligado: bool) -> void:
			if ligado:
				_escolher(modo))
		linha.add_child(botao)
		dificuldade[modo] = botao
	_frase_da_dificuldade = _rotulo("", TemaDoJogo.LEGENDA)
	add_child(_frase_da_dificuldade)
	pulo_automatico = _caixa(Textos.OPCOES_PULO_AUTOMATICO, func(ligado: bool) -> void:
		Sons.definir_jogo(Sons.opcoes.dificuldade, ligado))
	musica = _volume(Textos.PAUSA_MUSICA, Sons.BARRAMENTO_DA_MUSICA)
	efeitos = _volume(Textos.PAUSA_EFEITOS, Sons.BARRAMENTO_DOS_EFEITOS)
	menos_claroes = _caixa(Textos.PAUSA_MENOS_CLAROES, func(_ligado: bool) -> void: _acessibilidade())
	menos_tremor = _caixa(Textos.PAUSA_MENOS_TREMOR, func(_ligado: bool) -> void: _acessibilidade())
	atualizar()


## Mostra o que está guardado (sem disparar os sinais).
func atualizar() -> void:
	var opcoes: Opcoes = Sons.opcoes
	for modo: String in dificuldade:
		(dificuldade[modo] as Button).set_pressed_no_signal(modo == opcoes.dificuldade)
	_frase_da_dificuldade.text = Textos.DIFICULDADES_FRASE[opcoes.dificuldade]
	pulo_automatico.set_pressed_no_signal(opcoes.pulo_automatico)
	musica.set_value_no_signal(opcoes.musica)
	efeitos.set_value_no_signal(opcoes.efeitos)
	menos_claroes.set_pressed_no_signal(opcoes.menos_claroes)
	menos_tremor.set_pressed_no_signal(opcoes.menos_tremor)


func _escolher(modo: String) -> void:
	Sons.definir_jogo(modo, Sons.opcoes.pulo_automatico)
	_frase_da_dificuldade.text = Textos.DIFICULDADES_FRASE[modo]


func _acessibilidade() -> void:
	Sons.definir_acessibilidade(menos_claroes.button_pressed, menos_tremor.button_pressed)


func _rotulo(texto: String, tamanho: int) -> Label:
	var rotulo := Label.new()
	rotulo.text = texto
	rotulo.theme_type_variation = &"Tinta"
	rotulo.add_theme_font_size_override("font_size", tamanho)
	return rotulo


func _caixa(texto: String, ao_mudar: Callable) -> CheckButton:
	var caixa := CheckButton.new()
	caixa.text = texto
	caixa.theme_type_variation = &"BotaoPequeno"
	caixa.add_theme_font_size_override("font_size", TemaDoJogo.TEXTO)
	caixa.toggled.connect(ao_mudar)
	add_child(caixa)
	return caixa


func _volume(texto: String, barramento: String) -> HSlider:
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 20)
	add_child(linha)
	var rotulo := _rotulo(texto, TemaDoJogo.TEXTO)
	rotulo.custom_minimum_size = Vector2(160, 0)
	linha.add_child(rotulo)
	var barra := HSlider.new()
	barra.min_value = 0.0
	barra.max_value = 1.0
	barra.step = 0.05
	barra.custom_minimum_size = Vector2(360, 44)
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
