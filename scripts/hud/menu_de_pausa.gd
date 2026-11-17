class_name MenuDePausa
extends CanvasLayer
## Menu de pausa (G-027): o ESC pausa a partida e abre este painel de cerâmica: à esquerda
## continuar, "Como jogar" (decisão I), refazer o tutorial e voltar ao menu inicial; à direita as
## opções (PainelDeOpcoes: dificuldade, pulo automático, volumes, menos clarões e tremor), guardadas
## entre partidas. ESC de novo continua. Não abre por cima da escolha de bênção nem do menu de
## teste, que já pausam o jogo.

const BOTAO_VIVO := preload("res://scripts/interface/botao_vivo.gd")

var _raiz: Control
var _continuar: Button
var _efeitos: HSlider            ## a barra dos efeitos (a fumaça mexe nela)
var opcoes: PainelDeOpcoes
var _como_jogar: ComoJogar


func _ready() -> void:
	layer = 7
	process_mode = Node.PROCESS_MODE_ALWAYS
	_montar()
	_raiz.visible = false


func _unhandled_input(evento: InputEvent) -> void:
	if not evento.is_action_pressed("pausar") or is_instance_valid(_como_jogar):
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
	opcoes.atualizar()
	_raiz.visible = true
	get_tree().paused = true
	_continuar.grab_focus()
	Partida.pausou.emit()


func continuar() -> void:
	_raiz.visible = false
	get_tree().paused = false


## "Como jogar" por cima da pausa (decisão I); fechar volta à pausa.
func abrir_como_jogar() -> void:
	_como_jogar = ComoJogar.abrir(self)
	_como_jogar.fechou.connect(func() -> void: _continuar.grab_focus.call_deferred())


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
	var colunas := HBoxContainer.new()
	colunas.add_theme_constant_override("separation", 40)
	linhas.add_child(colunas)
	var botoes := VBoxContainer.new()
	botoes.add_theme_constant_override("separation", 16)
	colunas.add_child(botoes)
	_continuar = _botao(botoes, Textos.PAUSA_CONTINUAR, continuar)
	_botao(botoes, Textos.PAUSA_COMO_JOGAR, abrir_como_jogar)
	_botao(botoes, Textos.PAUSA_REFAZER_TUTORIAL, refazer_tutorial)
	_botao(botoes, Textos.PAUSA_MENU_INICIAL, voltar_ao_menu_inicial)
	opcoes = PainelDeOpcoes.new()
	colunas.add_child(opcoes)
	_efeitos = opcoes.efeitos   # o painel já montou (entrou na árvore)
	var aviso := _rotulo(Textos.PAUSA_OPCOES_NA_PROXIMA, TemaDoJogo.LEGENDA)
	aviso.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	linhas.add_child(aviso)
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
	botao.custom_minimum_size = Vector2(440, 80)
	botao.add_theme_font_size_override("font_size", TemaDoJogo.DESTAQUE)
	botao.pressed.connect(acao)
	onde.add_child(botao)
	return botao
