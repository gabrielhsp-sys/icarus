extends Control
## Tela inicial com "Jogar" e "Sair". Apresentação provisória: título animado, Ícaro
## subindo em loop, o recorde e uma frase (textos em scripts/textos.gd). O ESC (ou "Sair")
## pergunta "Sair do jogo?" num painel de cerâmica; ESC de novo ou "Ficar" fecha a pergunta.

const BOTAO_VIVO := preload("res://scripts/interface/botao_vivo.gd")

var _tempo := 0.0

var _pergunta: Control
var _ficar: Button

@onready var _jogar: Button = $Centro/Linhas/Jogar
@onready var _sair: Button = $Centro/Linhas/Sair
@onready var _titulo: Label = $Centro/Linhas/Titulo
@onready var _frase: Label = $Centro/Linhas/Frase
@onready var _recorde: Label = $Centro/Linhas/Recorde
@onready var _modelo: ModeloDoIcaro = $Vista/Mundo/Icaro


func _ready() -> void:
	_jogar.text = Textos.JOGAR
	_jogar.pressed.connect(func() -> void: Telas.trocar_para(Telas.JOGO))
	_jogar.grab_focus()
	_sair.text = Textos.SAIR
	# G-028: as relíquias de Dédalo guardadas, embaixo do recorde.
	var linha := HBoxContainer.new()
	linha.name = "Reliquias"
	linha.alignment = BoxContainer.ALIGNMENT_CENTER
	linha.add_theme_constant_override("separation", 14)
	$Centro/Linhas.add_child(linha)
	var rotulo := Label.new()
	rotulo.text = Textos.RELIQUIAS_NA_TELA_INICIAL % Partida.reliquias.quantas()
	rotulo.add_theme_font_size_override("font_size", 34)
	rotulo.add_theme_color_override("font_color", Color(1.0, 0.9, 0.4))
	linha.add_child(rotulo)
	linha.add_child(ReliquiasNoHud.new())
	_sair.pressed.connect(perguntar_se_sai)
	_montar_pergunta()
	_montar_versao()
	_frase.text = Textos.sortear(Textos.TELA_INICIAL)
	_frase.visible = _frase.text != ""
	var recorde := Partida.recorde
	_recorde.visible = Ajustes.RECORDE and recorde.melhor_score > 0
	_recorde.text = Textos.RECORDE_NA_TELA_INICIAL % [recorde.melhor_score, roundi(recorde.melhor_altura)]
	EstiloToon.aplicar(_modelo)
	if Ajustes.TELA_INICIAL_ANIMADA:
		_modelo.tocar(AnimacaoDoIcaro.SUBINDO)
	Sons.tocar_musica()


func _unhandled_input(evento: InputEvent) -> void:
	if not evento.is_action_pressed("pausar"):
		return
	get_viewport().set_input_as_handled()
	if pergunta_aberta():
		ficar()
	else:
		perguntar_se_sai()


func pergunta_aberta() -> bool:
	return _pergunta.visible


func perguntar_se_sai() -> void:
	_pergunta.visible = true
	_ficar.grab_focus()


func ficar() -> void:
	_pergunta.visible = false
	_jogar.grab_focus()


func sair() -> void:
	get_tree().quit()


## A versão no canto (G-029), para quem testa dizer de qual versão é o feedback.
func _montar_versao() -> void:
	var versao := Label.new()
	versao.name = "Versao"
	versao.text = Textos.VERSAO
	versao.add_theme_font_size_override("font_size", 28)
	versao.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	versao.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE, 24)
	versao.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	versao.grow_vertical = Control.GROW_DIRECTION_BEGIN
	add_child(versao)


## "Sair do jogo?" no mesmo painel de cerâmica da pausa, por cima de tudo.
func _montar_pergunta() -> void:
	_pergunta = Control.new()
	_pergunta.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pergunta.visible = false
	add_child(_pergunta)
	var sombra := ColorRect.new()
	sombra.color = Color(0.05, 0.02, 0.01, 0.55)
	sombra.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pergunta.add_child(sombra)
	var centro := CenterContainer.new()
	centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pergunta.add_child(centro)
	var painel := PainelDeCeramica.new()
	centro.add_child(painel)
	var linhas := VBoxContainer.new()
	linhas.add_theme_constant_override("separation", 24)
	painel.add_child(linhas)
	var titulo := Label.new()
	titulo.text = Textos.SAIR_DO_JOGO
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 56)
	titulo.add_theme_color_override("font_color", PainelDeCeramica.PRETO)
	titulo.add_theme_constant_override("outline_size", 0)
	linhas.add_child(titulo)
	var botoes := HBoxContainer.new()
	botoes.alignment = BoxContainer.ALIGNMENT_CENTER
	botoes.add_theme_constant_override("separation", 24)
	linhas.add_child(botoes)
	_ficar = _botao(botoes, Textos.FICAR, ficar)
	_botao(botoes, Textos.SAIR, sair)


func _botao(onde: Container, texto: String, acao: Callable) -> Button:
	var botao := Button.new()
	botao.set_script(BOTAO_VIVO)
	botao.text = texto
	botao.custom_minimum_size = Vector2(260, 84)
	botao.add_theme_font_size_override("font_size", 40)
	botao.pressed.connect(acao)
	onde.add_child(botao)
	return botao


func _process(delta: float) -> void:
	if not Ajustes.TELA_INICIAL_ANIMADA:
		return
	_tempo += delta
	_titulo.pivot_offset = _titulo.size / 2.0
	_titulo.rotation = sin(_tempo * 1.3) * 0.04
	_titulo.scale = Vector2.ONE * (1.0 + sin(_tempo * 2.6) * 0.03)
	_modelo.position.y = sin(_tempo * 2.0) * 0.25
	_modelo.rotation.y = sin(_tempo * 0.8) * 0.6
	_modelo.rotation.z = sin(_tempo * 2.0 + 0.6) * 0.08
