class_name GaleriaDeSons
extends CanvasLayer
## Galeria de sons (G-027), aberta pelo menu de teste (F1, só em build de debug): para cada ação,
## os candidatos, com um botão para ouvir e outro para escolher. A escolha fica salva num arquivo
## do projeto (Sons.ARQUIVO_DAS_ESCOLHAS) e o jogo passa a tocar o escolhido; até haver escolha,
## o primeiro. Ao lado de cada candidato, o autor e a licença (assets/audio/sons/fontes.cfg).

signal fechada

const BOTAO_VIVO := preload("res://scripts/interface/botao_vivo.gd")
const FONTES := "res://assets/audio/sons/fontes.cfg"

var _linhas: VBoxContainer
var _fontes := ConfigFile.new()


func _ready() -> void:
	layer = 9
	process_mode = Node.PROCESS_MODE_ALWAYS
	_fontes.load(FONTES)
	_montar()


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed("pausar"):
		get_viewport().set_input_as_handled()
		fechar()


func fechar() -> void:
	fechada.emit()
	queue_free()


func _montar() -> void:
	var raiz := Control.new()
	raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(raiz)
	var sombra := ColorRect.new()
	sombra.color = Color(Paleta.FIGURA_NEGRA, 0.72)
	sombra.set_anchors_preset(Control.PRESET_FULL_RECT)
	raiz.add_child(sombra)
	var painel := PainelDeCeramica.new()
	painel.set_anchors_preset(Control.PRESET_FULL_RECT)
	painel.offset_left = 120
	painel.offset_right = -120
	painel.offset_top = 60
	painel.offset_bottom = -60
	raiz.add_child(painel)
	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override("separation", 12)
	painel.add_child(coluna)
	var topo := HBoxContainer.new()
	coluna.add_child(topo)
	var titulo := _rotulo(Textos.GALERIA, TemaDoJogo.SUBTITULO)
	titulo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	topo.add_child(titulo)
	var fechar_ := _botao(topo, Textos.GALERIA_FECHAR, fechar)
	fechar_.custom_minimum_size = Vector2(260, 64)
	var dica := _rotulo(Textos.GALERIA_DICA, TemaDoJogo.LEGENDA)
	dica.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	coluna.add_child(dica)
	var rolagem := ScrollContainer.new()
	rolagem.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	coluna.add_child(rolagem)
	_linhas = VBoxContainer.new()
	_linhas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_linhas.add_theme_constant_override("separation", 14)
	rolagem.add_child(_linhas)
	_preencher()
	fechar_.grab_focus()


func _preencher() -> void:
	for filho in _linhas.get_children():
		filho.queue_free()
	for acao in Sons.NOMES:
		var linha := HBoxContainer.new()
		linha.add_theme_constant_override("separation", 16)
		_linhas.add_child(linha)
		var nome := VBoxContainer.new()
		nome.custom_minimum_size = Vector2(430, 0)
		linha.add_child(nome)
		nome.add_child(_rotulo(acao, TemaDoJogo.TEXTO))
		var quando := _rotulo(Textos.QUANDO_TOCA.get(acao, ""), TemaDoJogo.LEGENDA)
		quando.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		quando.custom_minimum_size = Vector2(430, 0)
		nome.add_child(quando)
		if not Sons.catalogo.escolhida(acao) and not Sons.catalogo.candidatos(acao).is_empty():
			var padrao := _rotulo(Textos.GALERIA_PADRAO, TemaDoJogo.LEGENDA)
			padrao.modulate.a = 0.7
			nome.add_child(padrao)
		var candidatos := Sons.catalogo.candidatos(acao)
		if candidatos.is_empty():
			linha.add_child(_rotulo(Textos.GALERIA_SEM_CANDIDATOS, TemaDoJogo.LEGENDA))
		for i in candidatos.size():
			linha.add_child(_candidato(acao, candidatos[i], i + 1))


## Um candidato: ouvir, escolher (ou "Escolhido") e a fonte.
func _candidato(acao: String, arquivo: String, numero: int) -> Control:
	var caixa := VBoxContainer.new()
	caixa.custom_minimum_size = Vector2(300, 0)
	var botoes := HBoxContainer.new()
	caixa.add_child(botoes)
	var ouvir := _botao(botoes, Textos.GALERIA_OUVIR % numero, func() -> void: Sons.ouvir(acao, arquivo))
	ouvir.custom_minimum_size = Vector2(140, 56)
	var escolhido: bool = Sons.catalogo.arquivo_de(acao) == arquivo and Sons.catalogo.escolhida(acao)
	var escolher := _botao(botoes, Textos.GALERIA_ESCOLHIDO if escolhido else Textos.GALERIA_ESCOLHER, func() -> void:
		Sons.escolher(acao, arquivo)
		_preencher())
	escolher.custom_minimum_size = Vector2(150, 56)
	escolher.disabled = escolhido
	var fonte := _rotulo(Textos.GALERIA_FONTE % [_fontes.get_value(arquivo, "autor", Textos.GALERIA_SEM_FONTE), _fontes.get_value(arquivo, "licenca", Textos.GALERIA_SEM_FONTE)], TemaDoJogo.LEGENDA)
	fonte.clip_text = true
	fonte.custom_minimum_size = Vector2(300, 0)
	caixa.add_child(fonte)
	return caixa


func _rotulo(texto: String, tamanho: int) -> Label:
	var rotulo := Label.new()
	rotulo.text = texto
	rotulo.add_theme_font_size_override("font_size", tamanho)
	rotulo.add_theme_color_override("font_color", PainelDeCeramica.PRETO)
	rotulo.add_theme_constant_override("outline_size", 0)
	return rotulo


func _botao(onde: Container, texto: String, acao: Callable) -> Button:
	var botao := Button.new()
	botao.set_script(BOTAO_VIVO)
	botao.text = texto
	botao.theme_type_variation = &"BotaoPequeno"
	botao.pressed.connect(acao)
	onde.add_child(botao)
	return botao
