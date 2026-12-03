class_name TelaDeCeramica
extends Control
## Base das telas fora da partida (fim de partida, Oficina, Conquistas): o céu do jogo parado ao
## fundo, um véu escuro e um painel de cerâmica no meio, com título. Quem estende monta o miolo
## em `_montar(linhas)`. ESC volta (`_voltar`).

const BOTAO_VIVO := preload("res://scripts/interface/botao_vivo.gd")
const CENA_DO_FUNDO := preload("res://scenes/fundo/fundo.tscn")

var _linhas: VBoxContainer


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var fundo: CanvasLayer = CENA_DO_FUNDO.instantiate()
	fundo.altura_fixa = _altura_do_fundo()
	add_child(fundo)
	var veu := ColorRect.new()
	veu.color = Color(Paleta.FIGURA_NEGRA, 0.55)
	veu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	veu.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(veu)
	var centro := CenterContainer.new()
	centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(centro)
	var painel := PainelDeCeramica.new()
	centro.add_child(painel)
	_linhas = VBoxContainer.new()
	_linhas.add_theme_constant_override("separation", 16)
	painel.add_child(_linhas)
	var titulo := rotulo(_titulo(), TemaDoJogo.SUBTITULO)
	titulo.theme_type_variation = &"TintaDeTitulo"
	_linhas.add_child(titulo)
	_montar(_linhas)
	Sons.tocar_musica()


func _altura_do_fundo() -> float:
	return 120.0


func _titulo() -> String:
	return ""


func _montar(_onde: VBoxContainer) -> void:
	pass


func _voltar() -> void:
	Telas.trocar_para(Telas.TELA_INICIAL)


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed("pausar"):
		get_viewport().set_input_as_handled()
		_voltar()


## Texto preto sobre a terracota.
func rotulo(texto: String, tamanho := TemaDoJogo.TEXTO) -> Label:
	var novo := Label.new()
	novo.text = texto
	novo.theme_type_variation = &"Tinta"
	novo.add_theme_font_size_override("font_size", tamanho)
	novo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return novo


func botao(onde: Container, texto: String, acao: Callable, largura := 460.0) -> Button:
	var novo := Button.new()
	novo.set_script(BOTAO_VIVO)
	novo.text = texto
	novo.custom_minimum_size = Vector2(largura, 76)
	novo.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	novo.pressed.connect(acao)
	onde.add_child(novo)
	return novo
