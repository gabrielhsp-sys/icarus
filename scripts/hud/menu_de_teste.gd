class_name MenuDeTeste
extends CanvasLayer
## Menu de teste (começo do modo demo, docs/REWORK.md): F1 abre e fecha, só em build de debug
## (rodando pelo editor ou por --path; num jogo exportado em release ele não existe). Pausa o
## jogo. Dá uma bênção à escolha, dá uma engenhoca, repõe as penas, força um olhar do Sol e
## liga o fundo de luz e sombra em preto e branco (o que o teste de sombra vê). Desde G-027:
## ir direto a qualquer fase, pular para o fim da fase, ficar invencível, mostrar altura e FPS
## e abrir a galeria de sons.

@export var jogo: Node
@export var luz_e_sombra: LuzESombra

var _painel: PanelContainer
var _depurando := false
var _botao_da_sombra: Button
var _botao_invencivel: Button
var _botao_medidas: Button
var _medidas: Label
var _galeria: GaleriaDeSons


func _ready() -> void:
	layer = 6
	process_mode = Node.PROCESS_MODE_ALWAYS
	if not OS.is_debug_build():
		queue_free()
		return
	_montar()
	_painel.visible = false
	_medidas = Label.new()
	_medidas.position = Vector2(860, 12)
	_medidas.add_theme_font_size_override("font_size", 32)
	_medidas.visible = false
	add_child(_medidas)


func _process(_delta: float) -> void:
	if _medidas != null and _medidas.visible:
		_medidas.text = Textos.MENU_DE_TESTE_MEDIDAS % [jogo.get_node("Icaro").global_position.y, Engine.get_frames_per_second()]


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed("menu_de_teste") and _galeria == null:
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


## Recomeça a partida na entrada da fase (0 = Creta … 4 = Céu).
func ir_para_a_fase(fase: int) -> void:
	alternar()
	Partida.fase_inicial = fase
	Partida.encerrar()
	Telas.trocar_para(Telas.JOGO)


## Leva Ícaro à última plataforma da fase em que ele está.
func ir_para_o_fim_da_fase() -> void:
	var icaro: Icaro = jogo.get_node("Icaro")
	var fase := Cenarios.indice(icaro.global_position.y, Ajustes.ALTURA_DO_CEU)
	var fim: Dictionary = jogo.get_node("Plataformas").fim_da_fase(fase)
	if fim.is_empty():
		return
	alternar()
	icaro.velocity = Vector3.ZERO
	icaro.global_position = Vector3(fim["x"], fim["y"] + 0.3, 0.0)


func alternar_invencivel() -> void:
	Partida.invencivel = not Partida.invencivel
	_botao_invencivel.text = Textos.MENU_DE_TESTE_INVENCIVEL[1 if Partida.invencivel else 0]


func alternar_medidas() -> void:
	_medidas.visible = not _medidas.visible
	_botao_medidas.text = Textos.MENU_DE_TESTE_MOSTRAR_MEDIDAS[1 if _medidas.visible else 0]


func abrir_galeria() -> void:
	_painel.visible = false
	_galeria = GaleriaDeSons.new()
	add_child(_galeria)
	_galeria.fechada.connect(func() -> void:
		_galeria = null
		_painel.visible = true)


func mostrar_sombra() -> void:
	_depurando = not _depurando
	luz_e_sombra.depurar(_depurando)
	_botao_da_sombra.text = Textos.MENU_DE_TESTE_SOMBRA[1 if _depurando else 0]


func _montar() -> void:
	_painel = PanelContainer.new()
	_painel.position = Vector2(1360, 24)
	var fundo := StyleBoxFlat.new()
	fundo.bg_color = Color(0.09, 0.05, 0.04, 0.92)
	fundo.border_color = PainelDeCeramica.TERRACOTA
	fundo.set_border_width_all(4)
	fundo.set_content_margin_all(20)
	_painel.add_theme_stylebox_override("panel", fundo)
	add_child(_painel)
	var linhas := VBoxContainer.new()
	linhas.add_theme_constant_override("separation", 4)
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
	var fases := HBoxContainer.new()
	linhas.add_child(fases)
	var rotulo := Label.new()
	rotulo.text = Textos.MENU_DE_TESTE_FASES
	rotulo.add_theme_font_size_override("font_size", 26)
	rotulo.add_theme_color_override("font_color", PainelDeCeramica.CREME)
	fases.add_child(rotulo)
	for fase in Cenarios.NOMES.size():
		_botao(fases, str(fase + 1), ir_para_a_fase.bind(fase)).tooltip_text = Cenarios.NOMES[fase]
	_botao(linhas, Textos.MENU_DE_TESTE_FIM_DA_FASE, ir_para_o_fim_da_fase)
	_botao_invencivel = _botao(linhas, Textos.MENU_DE_TESTE_INVENCIVEL[0], alternar_invencivel)
	_botao_medidas = _botao(linhas, Textos.MENU_DE_TESTE_MOSTRAR_MEDIDAS[0], alternar_medidas)
	_botao(linhas, Textos.MENU_DE_TESTE_GALERIA, abrir_galeria)
	# Encostado na borda direita, inteiro na tela (a linha das fases alarga o painel).
	_painel.reset_size()
	_painel.position = Vector2(1920.0 - _painel.get_combined_minimum_size().x - 24.0, 24.0)


func _botao(onde: Container, texto: String, acao: Callable) -> Button:
	var botao := Button.new()
	botao.text = texto
	botao.add_theme_font_size_override("font_size", 25)
	botao.alignment = HORIZONTAL_ALIGNMENT_LEFT
	botao.pressed.connect(func() -> void:
		Sons.tocar("clique")
		acao.call())
	onde.add_child(botao)
	return botao
