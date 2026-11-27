extends Control
## Tela inicial com "Jogar" e "Sair". Apresentação provisória: título animado, Ícaro
## subindo em loop, o recorde e uma frase (textos em scripts/textos.gd). O ESC (ou "Sair")
## pergunta "Sair do jogo?" num painel de cerâmica; ESC de novo ou "Ficar" fecha a pergunta.

const BOTAO_VIVO := preload("res://scripts/interface/botao_vivo.gd")

var _tempo := 0.0

var _pergunta: Control
var _ficar: Button
var _janela: JanelaDeCeramica
var _frase_da_dificuldade: Label

@onready var _jogar: Button = $Centro/Linhas/Jogar
@onready var _sair: Button = $Centro/Linhas/Sair
@onready var _titulo: Label = $Centro/Linhas/Titulo
@onready var _frase: Label = $Centro/Linhas/Frase
@onready var _recorde: Label = $Centro/Linhas/Recorde
@onready var _modelo: ModeloDoIcaro = $Vista/Mundo/Icaro


func _ready() -> void:
	_jogar.text = Textos.JOGAR
	_jogar.pressed.connect(jogar)
	# Fora da partida (docs/REWORK.md): a Oficina de Dédalo e as Conquistas, entre Jogar e Sair.
	var fora := HBoxContainer.new()
	fora.name = "Fora"
	fora.alignment = BoxContainer.ALIGNMENT_CENTER
	fora.add_theme_constant_override("separation", 16)
	$Centro/Linhas.add_child(fora)
	$Centro/Linhas.move_child(fora, _sair.get_index())
	for par: Array in [[Textos.TELA_INICIAL_OFICINA, Telas.OFICINA], [Textos.TELA_INICIAL_CONQUISTAS, Telas.CONQUISTAS]]:
		var botao := Button.new()
		botao.set_script(BOTAO_VIVO)
		botao.name = "Oficina" if par[1] == Telas.OFICINA else "Conquistas"
		botao.text = par[0]
		botao.custom_minimum_size = Vector2(250, 72)
		botao.add_theme_font_size_override("font_size", TemaDoJogo.TEXTO)
		botao.pressed.connect(Telas.trocar_para.bind(par[1]))
		fora.add_child(botao)
	_montar_dificuldade_e_ajuda()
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
	rotulo.add_theme_font_size_override("font_size", TemaDoJogo.TEXTO)
	rotulo.add_theme_color_override("font_color", Paleta.DOURADO_CLARO)
	linha.add_child(rotulo)
	linha.add_child(ReliquiasNoHud.new())
	linha.visible = Partida.reliquias.quantas() > 0   # antes de achar a primeira, o jogador nem sabe o que é
	_sair.pressed.connect(perguntar_se_sai)
	_montar_pergunta()
	_montar_versao()
	_frase.text = Textos.sortear(Textos.TELA_INICIAL)
	_frase.visible = _frase.text != ""
	var recorde := Partida.recorde
	_recorde.visible = Ajustes.RECORDE and recorde.melhor_score > 0
	_recorde.text = Textos.RECORDE_NA_TELA_INICIAL % roundi(recorde.melhor_altura)
	EstiloToon.personagem(_modelo)
	if Ajustes.TELA_INICIAL_ANIMADA:
		# Parado, de braços baixos: nos clipes de voo (Subindo, Caindo, Planar) os braços são as asas
		# e ficam na horizontal (−46° a −72°; −64° é o repouso), o que na tela inicial lia como
		# pose de T (achado da auditoria de interface).
		_modelo.tocar(AnimacaoDoIcaro.PARADO)
	Sons.tocar_musica()


## Decisões I e J (2026-11-16): a dificuldade escolhida antes de jogar, logo abaixo de "Jogar", e
## "Como jogar" e "Opções" ao lado.
func _montar_dificuldade_e_ajuda() -> void:
	var modos := HBoxContainer.new()
	modos.name = "Dificuldade"
	modos.alignment = BoxContainer.ALIGNMENT_CENTER
	modos.add_theme_constant_override("separation", 10)
	$Centro/Linhas.add_child(modos)
	$Centro/Linhas.move_child(modos, _jogar.get_index() + 1)
	var grupo := ButtonGroup.new()
	for modo: String in Opcoes.DIFICULDADES:
		var botao := Button.new()
		botao.name = modo.capitalize()
		botao.text = Textos.DIFICULDADES[modo]
		botao.toggle_mode = true
		botao.button_group = grupo
		botao.tooltip_text = Textos.DIFICULDADES_FRASE[modo]
		botao.custom_minimum_size = Vector2(164, 56)
		botao.add_theme_font_size_override("font_size", TemaDoJogo.TEXTO)
		botao.set_pressed_no_signal(Sons.opcoes.dificuldade == modo)
		botao.toggled.connect(func(ligado: bool) -> void:
			if ligado:
				Sons.definir_jogo(modo, Sons.opcoes.pulo_automatico)
				_frase_da_dificuldade.text = Textos.DIFICULDADES_FRASE[modo])
		modos.add_child(botao)
	_frase_da_dificuldade = Label.new()
	_frase_da_dificuldade.name = "FraseDaDificuldade"
	_frase_da_dificuldade.text = Textos.DIFICULDADES_FRASE[Sons.opcoes.dificuldade]
	_frase_da_dificuldade.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_frase_da_dificuldade.add_theme_font_size_override("font_size", TemaDoJogo.LEGENDA)
	_frase_da_dificuldade.add_theme_color_override("font_color", Paleta.CREME)
	$Centro/Linhas.add_child(_frase_da_dificuldade)
	$Centro/Linhas.move_child(_frase_da_dificuldade, modos.get_index() + 1)
	var ajuda := HBoxContainer.new()
	ajuda.name = "Ajuda"
	ajuda.alignment = BoxContainer.ALIGNMENT_CENTER
	ajuda.add_theme_constant_override("separation", 16)
	$Centro/Linhas.add_child(ajuda)
	$Centro/Linhas.move_child(ajuda, _frase_da_dificuldade.get_index() + 1)
	for par: Array in [["ComoJogar", Textos.TELA_INICIAL_COMO_JOGAR, abrir_como_jogar], ["Opcoes", Textos.TELA_INICIAL_OPCOES, abrir_opcoes]]:
		var botao := Button.new()
		botao.set_script(BOTAO_VIVO)
		botao.name = par[0]
		botao.text = par[1]
		botao.custom_minimum_size = Vector2(250, 72)
		botao.add_theme_font_size_override("font_size", TemaDoJogo.TEXTO)
		botao.pressed.connect(par[2])
		ajuda.add_child(botao)


func abrir_como_jogar() -> JanelaDeCeramica:
	_janela = ComoJogar.abrir(self)
	_janela.fechou.connect(func() -> void: _jogar.grab_focus.call_deferred())
	return _janela


func abrir_opcoes() -> JanelaDeCeramica:
	_janela = JanelaDeOpcoes.abrir(self)
	_janela.fechou.connect(func() -> void:
		for botao: Button in $Centro/Linhas/Dificuldade.get_children():
			botao.set_pressed_no_signal(botao.name.to_lower() == Sons.opcoes.dificuldade)
		_frase_da_dificuldade.text = Textos.DIFICULDADES_FRASE[Sons.opcoes.dificuldade]
		_jogar.grab_focus.call_deferred())
	return _janela


func _unhandled_input(evento: InputEvent) -> void:
	if not evento.is_action_pressed("pausar") or is_instance_valid(_janela):
		return
	get_viewport().set_input_as_handled()
	if pergunta_aberta():
		ficar()
	else:
		perguntar_se_sai()


## "Jogar": na primeira vez (e depois de refazer o tutorial), a abertura; depois, direto ao jogo.
func jogar() -> void:
	Telas.trocar_para(Telas.ABERTURA if Partida.tutorial.precisa_ensinar("abertura") else Telas.JOGO)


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
	versao.add_theme_font_size_override("font_size", TemaDoJogo.LEGENDA)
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
	sombra.color = Color(Paleta.FIGURA_NEGRA, 0.72)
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
	titulo.theme_type_variation = &"TintaDeTitulo"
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
	botao.add_theme_font_size_override("font_size", TemaDoJogo.DESTAQUE)
	botao.pressed.connect(acao)
	onde.add_child(botao)
	return botao


func _process(delta: float) -> void:
	if not Ajustes.TELA_INICIAL_ANIMADA:
		return
	_tempo += delta
	_modelo.position.y = sin(_tempo * 2.0) * 0.25
	_modelo.rotation.y = sin(_tempo * 0.8) * 0.6
	_modelo.rotation.z = sin(_tempo * 2.0 + 0.6) * 0.08
