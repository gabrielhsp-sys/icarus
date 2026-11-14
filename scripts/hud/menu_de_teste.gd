class_name MenuDeTeste
extends CanvasLayer
## Menu de teste (começo do modo demo, docs/REWORK.md): F1 abre e fecha, só em build de debug
## (rodando pelo editor ou por --path; num jogo exportado em release ele não existe). Pausa o
## jogo. Dá uma bênção à escolha, dá uma engenhoca, repõe as penas e, só na batalha do chefe
## (G-030), força um olhar do Sol e
## liga o fundo de luz e sombra em preto e branco (o que o teste de sombra vê). Desde G-027:
## ir direto a qualquer fase, pular para o fim da fase, ficar invencível, mostrar altura e FPS
## e abrir a galeria de sons. Desde G-028: dar ou zerar as relíquias, abrir a loja de Hermes,
## chamar cada evento perto de Ícaro e criar um inimigo de elite de cada tipo.

const CENAS_DOS_EVENTOS := {
	"altar": preload("res://scenes/itens/altar.tscn"),
	"bau": preload("res://scenes/itens/bau.tscn"),
	"ventania": preload("res://scenes/eventos/ventania.tscn"),
	"tempestade": preload("res://scenes/eventos/tempestade.tscn"),
}
const TIPOS_DE_INIMIGO := ["guarda", "guarda_com_escudo", "guarda_em_torre", "harpia", "grifo", "espirito_de_fogo", "fenix"]

@export var jogo: Node

var _painel: PanelContainer
var _depurando := false
var _botao_da_sombra: Button
var _botao_invencivel: Button
var _botao_medidas: Button
var _medidas: Label
var _galeria: GaleriaDeSons

const LARGURA_DO_PAINEL := 860.0
const MARGEM := 24.0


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
	_medidas.add_theme_font_size_override("font_size", TemaDoJogo.TEXTO)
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


## Só na batalha do chefe (G-030): na subida não há olhar e o botão nem aparece.
func forcar_olhar() -> void:
	var luz := LuzESombra.da_cena(self)
	if luz != null:
		luz.olhar_agora()
	alternar()


## Recomeça a partida na entrada da fase (0 = Creta … 4 = Céu).
func ir_para_a_fase(fase: int) -> void:
	alternar()
	Partida.fase_inicial = fase
	Partida.encerrar()
	Telas.trocar_para(Telas.JOGO)


## Recomeça direto na batalha do chefe Sol (docs/REWORK.md, "Modo demo"), contando estas
## relíquias na supernova (-1 = as guardadas de verdade): 0 leva ao final verdadeiro, 3 ao secreto.
## Não mexe no arquivo das relíquias de quem joga.
func ir_ao_chefe(reliquias := -1) -> void:
	alternar()
	Partida.encerrar()
	Partida.nova_partida()
	Partida.reliquias_para_teste = reliquias
	Telas.trocar_para(Telas.CHEFE)


## Na batalha: o Sol a um golpe da supernova.
func sol_a_um_golpe() -> void:
	alternar()
	if jogo.has_method("pular_para_o_fim"):
		jogo.pular_para_o_fim()


## Leva Ícaro à última plataforma da fase em que ele está.
func ir_para_o_fim_da_fase() -> void:
	var icaro: Icaro = jogo.get_node("Icaro")
	var fase := Cenarios.indice(icaro.global_position.y, Ajustes.ALTURA_DO_CEU)
	var plataformas := jogo.get_node("Plataformas")
	if not plataformas.has_method("fim_da_fase"):
		return
	var fim: Dictionary = plataformas.fim_da_fase(fase)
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


func definir_reliquias(todas: bool) -> void:
	Partida.definir_reliquias(todas)


func abrir_loja() -> void:
	alternar()
	var tela := get_tree().get_first_node_in_group(LojaNaTela.GRUPO) as LojaNaTela
	var sorteio := RandomNumberGenerator.new()
	sorteio.randomize()
	tela.abrir(LojaDeHermes.new(sorteio, Partida.bencaos, Partida.engenhocas))


## Põe o evento perto de Ícaro: altar e baú embaixo dele, ventania e tempestade começando já.
func chamar_evento(tipo: String) -> void:
	alternar()
	var icaro: Icaro = jogo.get_node("Icaro")
	var no: Node3D = CENAS_DOS_EVENTOS[tipo].instantiate()
	jogo.get_node("Plataformas").add_child(no)
	no.global_position = Vector3(icaro.global_position.x, icaro.global_position.y - (2.0 if tipo == "tempestade" else 0.0), 0.0)
	if tipo == "ventania":
		no.lado = 1.0 if icaro.global_position.x < 0.0 else -1.0
		no.comecar()


## Um inimigo de elite do tipo, à frente de Ícaro (os voadores um pouco acima).
func criar_elite(tipo: String) -> Node3D:
	alternar()
	var icaro: Icaro = jogo.get_node("Icaro")
	var no: Node3D = load(GeradorDePlataformas.CENAS_DOS_INIMIGOS[tipo].resource_path).instantiate()
	no.tipo = tipo
	no.elite = true
	jogo.get_node("Plataformas").add_child(no)
	var lado := -1.0 if icaro.global_position.x > 0.0 else 1.0
	var acima := 0.0 if tipo.begins_with("guarda") else 2.5
	no.global_position = icaro.global_position + Vector3(lado * 6.0, acima, 0.0)
	return no


func mostrar_sombra() -> void:
	var luz := LuzESombra.da_cena(self)
	if luz == null:
		return
	_depurando = not _depurando
	luz.depurar(_depurando)
	_botao_da_sombra.text = Textos.MENU_DE_TESTE_SOMBRA[1 if _depurando else 0]


## Painel ancorado à direita, na altura da tela menos as margens: o título fica fixo e as
## seções, em duas colunas, rolam quando não cabem (nada sai da tela, em 1920×1080 ou menor).
func _montar() -> void:
	_painel = PanelContainer.new()
	_painel.anchor_left = 1.0
	_painel.anchor_right = 1.0
	_painel.anchor_top = 0.0
	_painel.anchor_bottom = 1.0
	_painel.offset_left = -LARGURA_DO_PAINEL - MARGEM
	_painel.offset_right = -MARGEM
	_painel.offset_top = MARGEM
	_painel.offset_bottom = -MARGEM
	var fundo := StyleBoxFlat.new()
	fundo.bg_color = Color(Paleta.FIGURA_NEGRA, 0.94)
	fundo.border_color = PainelDeCeramica.TERRACOTA
	fundo.set_border_width_all(4)
	fundo.set_content_margin_all(20)
	_painel.add_theme_stylebox_override("panel", fundo)
	var raiz := Control.new()
	raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(raiz)
	raiz.add_child(_painel)
	var linhas := VBoxContainer.new()
	linhas.add_theme_constant_override("separation", 10)
	_painel.add_child(linhas)
	var titulo := Label.new()
	titulo.text = Textos.MENU_DE_TESTE
	titulo.add_theme_font_size_override("font_size", TemaDoJogo.TEXTO)
	titulo.add_theme_color_override("font_color", PainelDeCeramica.CREME)
	linhas.add_child(titulo)
	var rolagem := ScrollContainer.new()
	rolagem.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rolagem.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	linhas.add_child(rolagem)
	var colunas := HBoxContainer.new()
	colunas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	colunas.add_theme_constant_override("separation", 16)
	rolagem.add_child(colunas)
	var esquerda := _coluna(colunas)
	var direita := _coluna(colunas)
	_montar_colunas(esquerda, direita)


## O que vai em cada coluna: à esquerda, o que Ícaro ganha; à direita, onde ele está e o mundo.
func _montar_colunas(esquerda: VBoxContainer, direita: VBoxContainer) -> void:
	_secao(esquerda, Textos.MENU_DE_TESTE_SECOES[0])
	for deus in Bencaos.Deus.values():
		_botao(esquerda, Textos.MENU_DE_TESTE_BENCAO % Textos.DEUSES[deus], dar_bencao.bind(deus))
	_secao(esquerda, Textos.MENU_DE_TESTE_SECOES[1])
	for tipo in [Engenhocas.Tipo.GANCHO, Engenhocas.Tipo.ESCUDO_DE_BRONZE, Engenhocas.Tipo.MOLA, Engenhocas.Tipo.BONECO_DE_CERA]:
		_botao(esquerda, Textos.MENU_DE_TESTE_ENGENHOCA % Textos.NOMES_DAS_ENGENHOCAS[tipo], dar_engenhoca.bind(tipo))
	_botao(esquerda, Textos.MENU_DE_TESTE_PENAS, repor_penas)
	_secao(esquerda, Textos.MENU_DE_TESTE_SECOES[4])
	_botao(esquerda, Textos.MENU_DE_TESTE_RELIQUIAS[0], definir_reliquias.bind(true))
	_botao(esquerda, Textos.MENU_DE_TESTE_RELIQUIAS[1], definir_reliquias.bind(false))
	_secao(direita, Textos.MENU_DE_TESTE_SECOES[2])
	var fases := HFlowContainer.new()
	direita.add_child(fases)
	for fase in Cenarios.NOMES.size():
		_botao(fases, str(fase + 1), ir_para_a_fase.bind(fase)).tooltip_text = Cenarios.NOMES[fase]
	_botao(direita, Textos.MENU_DE_TESTE_FIM_DA_FASE, ir_para_o_fim_da_fase)
	_secao(direita, Textos.MENU_DE_TESTE_CHEFE)
	_botao(direita, Textos.MENU_DE_TESTE_IR_AO_CHEFE[0], ir_ao_chefe.bind(0))
	_botao(direita, Textos.MENU_DE_TESTE_IR_AO_CHEFE[1], ir_ao_chefe.bind(3))
	if jogo.has_method("pular_para_o_fim"):
		_botao(direita, Textos.MENU_DE_TESTE_SOL_A_UM_GOLPE, sol_a_um_golpe)
	_botao_invencivel = _botao(direita, Textos.MENU_DE_TESTE_INVENCIVEL[0], alternar_invencivel)
	_botao_medidas = _botao(direita, Textos.MENU_DE_TESTE_MOSTRAR_MEDIDAS[0], alternar_medidas)
	_secao(direita, Textos.MENU_DE_TESTE_SECOES[5])
	_botao(direita, Textos.MENU_DE_TESTE_LOJA, abrir_loja)
	for evento in CENAS_DOS_EVENTOS:
		_botao(direita, Textos.MENU_DE_TESTE_EVENTO % Textos.MENU_DE_TESTE_EVENTOS[evento], chamar_evento.bind(evento))
	_secao(direita, Textos.MENU_DE_TESTE_SECOES[6])
	var elites := HFlowContainer.new()
	direita.add_child(elites)
	for tipo in TIPOS_DE_INIMIGO:
		_botao(elites, Textos.MENU_DE_TESTE_INIMIGOS[tipo], criar_elite.bind(tipo))
	_secao(direita, Textos.MENU_DE_TESTE_SECOES[3])
	if LuzESombra.da_cena(self) != null:   # só na batalha do chefe
		_botao(direita, Textos.MENU_DE_TESTE_OLHAR, forcar_olhar)
		_botao_da_sombra = _botao(direita, Textos.MENU_DE_TESTE_SOMBRA[0], mostrar_sombra)
	_botao(direita, Textos.MENU_DE_TESTE_GALERIA, abrir_galeria)


func _coluna(onde: Container) -> VBoxContainer:
	var coluna := VBoxContainer.new()
	coluna.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	coluna.add_theme_constant_override("separation", 4)
	onde.add_child(coluna)
	return coluna


func _secao(onde: Container, texto: String) -> void:
	var rotulo := Label.new()
	rotulo.text = texto
	rotulo.add_theme_font_size_override("font_size", TemaDoJogo.LEGENDA)
	rotulo.add_theme_color_override("font_color", Paleta.TERRACOTA_CLARA)
	onde.add_child(rotulo)


func _botao(onde: Container, texto: String, acao: Callable) -> Button:
	var botao := Button.new()
	botao.text = texto
	botao.theme_type_variation = &"BotaoPequeno"
	botao.alignment = HORIZONTAL_ALIGNMENT_LEFT
	# Nas colunas, texto longo vira "…"; nas linhas de botões curtos (fases, elite), não corta.
	if onde is VBoxContainer:
		botao.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	botao.tooltip_text = texto
	botao.pressed.connect(func() -> void:
		Sons.tocar("clique")
		acao.call())
	onde.add_child(botao)
	return botao
