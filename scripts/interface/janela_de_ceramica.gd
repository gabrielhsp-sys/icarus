class_name JanelaDeCeramica
extends CanvasLayer
## Uma janela por cima de tudo (decisão I de 2026-11-16): fundo escurecido, painel de cerâmica com
## título, o conteúdo e "Voltar". Esc ou "Voltar" fecham. Funciona com o jogo pausado (a pausa abre
## "Como jogar" por cima). ComoJogar e JanelaDeOpcoes montam o conteúdo.

signal fechou

const BOTAO_VIVO := preload("res://scripts/interface/botao_vivo.gd")

var conteudo: VBoxContainer
var _voltar: Button


func _init() -> void:
	layer = 9
	process_mode = Node.PROCESS_MODE_ALWAYS


func montar(titulo: String) -> void:
	var raiz := Control.new()
	raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(raiz)
	var sombra := ColorRect.new()
	sombra.color = Color(Paleta.FIGURA_NEGRA, 0.8)
	sombra.set_anchors_preset(Control.PRESET_FULL_RECT)
	raiz.add_child(sombra)
	var centro := CenterContainer.new()
	centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	raiz.add_child(centro)
	var painel := PainelDeCeramica.new()
	centro.add_child(painel)
	var linhas := VBoxContainer.new()
	linhas.add_theme_constant_override("separation", 16)
	painel.add_child(linhas)
	var rotulo := Label.new()
	rotulo.text = titulo
	rotulo.theme_type_variation = &"TintaDeTitulo"
	rotulo.add_theme_font_size_override("font_size", TemaDoJogo.SUBTITULO)
	rotulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	linhas.add_child(rotulo)
	conteudo = VBoxContainer.new()
	conteudo.add_theme_constant_override("separation", 12)
	linhas.add_child(conteudo)
	_voltar = Button.new()
	_voltar.set_script(BOTAO_VIVO)
	_voltar.name = "Voltar"
	_voltar.text = Textos.VOLTAR
	_voltar.custom_minimum_size = Vector2(360, 72)
	_voltar.add_theme_font_size_override("font_size", TemaDoJogo.DESTAQUE)
	_voltar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_voltar.pressed.connect(fechar)
	linhas.add_child(_voltar)


func _ready() -> void:
	if _voltar != null:
		_voltar.grab_focus.call_deferred()


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed("pausar"):
		get_viewport().set_input_as_handled()
		fechar()


func fechar() -> void:
	fechou.emit()
	queue_free()


## Uma linha: os ícones (teclas ou desenhos) e uma frase curta.
static func linha_com_icones(icones: Array, frase: String, tamanho_do_icone := 64.0, segurar := false, dobrar := false) -> HBoxContainer:
	var linha := HBoxContainer.new()
	linha.add_theme_constant_override("separation", 10)
	var caixa := HBoxContainer.new()
	caixa.custom_minimum_size = Vector2(tamanho_do_icone * 2.6, tamanho_do_icone)
	caixa.alignment = BoxContainer.ALIGNMENT_CENTER
	caixa.add_theme_constant_override("separation", 4)
	linha.add_child(caixa)
	for nome: String in icones:
		var icone := IconeDeTecla.criar(nome, false, segurar, tamanho_do_icone)
		icone.dobrar = dobrar
		caixa.add_child(icone)
	var rotulo := Label.new()
	rotulo.text = frase
	rotulo.theme_type_variation = &"Tinta"
	rotulo.add_theme_font_size_override("font_size", TemaDoJogo.TEXTO)
	rotulo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	linha.add_child(rotulo)
	return linha
