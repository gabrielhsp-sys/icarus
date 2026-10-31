class_name MenuDeTeste
extends CanvasLayer
## Menu de teste (começo do modo demo, docs/REWORK.md): F1 abre e fecha, só em build de debug
## (rodando pelo editor ou por --path; num jogo exportado em release ele não existe). Pausa o
## jogo. Dá uma bênção à escolha, dá uma engenhoca, repõe as penas, força um olhar do Sol e
## liga o fundo de luz e sombra em preto e branco (o que o teste de sombra vê).

@export var jogo: Node
@export var luz_e_sombra: LuzESombra

var _painel: PanelContainer
var _depurando := false
var _botao_da_sombra: Button


func _ready() -> void:
	layer = 6
	process_mode = Node.PROCESS_MODE_ALWAYS
	if not OS.is_debug_build():
		queue_free()
		return
	_montar()
	_painel.visible = false


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed("menu_de_teste"):
		get_viewport().set_input_as_handled()
		alternar()


func aberto() -> bool:
	return _painel != null and _painel.visible


func alternar() -> void:
	_painel.visible = not _painel.visible
	get_tree().paused = _painel.visible


func dar_bencao(deus: Bencaos.Deus) -> void:
	jogo.aplicar_bencao(deus)


func dar_engenhoca(tipo: Engenhocas.Tipo) -> void:
	var espaco := Partida.engenhocas.receber(tipo)
	if espaco >= 0:
		Partida.engenhoca_recebida.emit(tipo, espaco)


func repor_penas() -> void:
	while Partida.repor_pena():
		pass


func forcar_olhar() -> void:
	luz_e_sombra.olhar.forcar()
	alternar()


func mostrar_sombra() -> void:
	_depurando = not _depurando
	luz_e_sombra.depurar(_depurando)
	_botao_da_sombra.text = Textos.MENU_DE_TESTE_SOMBRA[1 if _depurando else 0]


func _montar() -> void:
	_painel = PanelContainer.new()
	_painel.position = Vector2(1380, 120)
	var fundo := StyleBoxFlat.new()
	fundo.bg_color = Color(0.09, 0.05, 0.04, 0.92)
	fundo.border_color = PainelDeCeramica.TERRACOTA
	fundo.set_border_width_all(4)
	fundo.set_content_margin_all(20)
	_painel.add_theme_stylebox_override("panel", fundo)
	add_child(_painel)
	var linhas := VBoxContainer.new()
	linhas.add_theme_constant_override("separation", 8)
	_painel.add_child(linhas)
	var titulo := Label.new()
	titulo.text = Textos.MENU_DE_TESTE
	titulo.add_theme_font_size_override("font_size", 40)
	titulo.add_theme_color_override("font_color", PainelDeCeramica.CREME)
	linhas.add_child(titulo)
	for deus in Bencaos.Deus.values():
		_botao(linhas, Textos.MENU_DE_TESTE_BENCAO % Textos.DEUSES[deus], dar_bencao.bind(deus))
	for tipo in [Engenhocas.Tipo.GANCHO, Engenhocas.Tipo.ESCUDO_DE_BRONZE]:
		_botao(linhas, Textos.MENU_DE_TESTE_ENGENHOCA % Textos.NOMES_DAS_ENGENHOCAS[tipo], dar_engenhoca.bind(tipo))
	_botao(linhas, Textos.MENU_DE_TESTE_PENAS, repor_penas)
	_botao(linhas, Textos.MENU_DE_TESTE_OLHAR, forcar_olhar)
	_botao_da_sombra = _botao(linhas, Textos.MENU_DE_TESTE_SOMBRA[0], mostrar_sombra)


func _botao(onde: Container, texto: String, acao: Callable) -> Button:
	var botao := Button.new()
	botao.text = texto
	botao.add_theme_font_size_override("font_size", 28)
	botao.alignment = HORIZONTAL_ALIGNMENT_LEFT
	botao.pressed.connect(func() -> void:
		Sons.tocar("clique")
		acao.call())
	onde.add_child(botao)
	return botao
