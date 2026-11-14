class_name LojaNaTela
extends CanvasLayer
## A tela da loja de Hermes (G-028): painel de cerâmica com as dracmas de Ícaro e um botão por
## item (nome, efeito, preço). Pausa o jogo. Comprar desconta as dracmas e entrega o item; "Sair"
## ou Esc fecha. Itens vendidos ou caros demais ficam apagados, com o motivo no botão.

const GRUPO := "loja_na_tela"
const BOTAO_VIVO := preload("res://scripts/interface/botao_vivo.gd")

var loja: LojaDeHermes
var _raiz: Control
var _dracmas: Label
var _itens: VBoxContainer
var _sair: Button


func _ready() -> void:
	add_to_group(GRUPO)
	layer = 7
	process_mode = Node.PROCESS_MODE_ALWAYS
	_montar()
	_raiz.visible = false


func aberta() -> bool:
	return _raiz.visible


func abrir(loja_: LojaDeHermes) -> void:
	loja = loja_
	_raiz.visible = true
	get_tree().paused = true
	_atualizar()
	_sair.grab_focus()


func fechar() -> void:
	_raiz.visible = false
	get_tree().paused = false


func _unhandled_input(evento: InputEvent) -> void:
	if aberta() and evento.is_action_pressed("pausar"):
		get_viewport().set_input_as_handled()
		fechar()


## Compra o item `indice` (o teste de fumaça chama direto). Devolve o resultado.
func comprar(indice: int) -> LojaDeHermes.Resultado:
	var resultado := loja.comprar(indice, Partida.dracmas)
	if resultado != LojaDeHermes.Resultado.COMPRADO:
		Sons.tocar("engenhoca_sem_alvo")
		return resultado
	var item: Dictionary = loja.oferta[indice]
	Partida.gastar_dracmas(item["preco"])
	Partida.comprou_na_loja()
	Sons.tocar("compra")
	match item["tipo"]:
		"bencao":
			var jogo := get_tree().current_scene
			if jogo.has_method("aplicar_bencao"):
				jogo.aplicar_bencao(item["deus"])
		"engenhoca":
			var espaco := Partida.engenhocas.receber(item["engenhoca"])
			if espaco >= 0:
				Partida.engenhoca_recebida.emit(item["engenhoca"], espaco)
		"penas":
			for i in item["quantas"]:
				Partida.repor_pena()
	_atualizar()
	_focar_o_proximo()
	return resultado


func _atualizar() -> void:
	_dracmas.text = Textos.LOJA_DRACMAS % Partida.dracmas
	# queue_free: quem comprou está no meio do sinal do próprio botão, e apagar um botão que ainda
	# emite aborta a função ("Attempted to free a locked object"), com a lista pela metade.
	for filho in _itens.get_children():
		filho.queue_free()
	for i in loja.oferta.size():
		var item: Dictionary = loja.oferta[i]
		var botao := _botao(_itens, "", comprar.bind(i))
		botao.custom_minimum_size = Vector2(760, 96)
		botao.text = Textos.item_da_loja(item)
		if item["vendido"]:
			botao.text += Textos.LOJA_VENDIDO
			botao.disabled = true
		elif Partida.dracmas < item["preco"]:
			botao.text += Textos.LOJA_SEM_DRACMAS
			botao.disabled = true


## O botão que tinha o foco foi refeito: vai para o próximo item à venda, para comprar de novo com o
## teclado; sem nenhum, para "Sair".
func _focar_o_proximo() -> void:
	for filho in _itens.get_children():
		if not filho.is_queued_for_deletion() and not filho.disabled:
			filho.grab_focus()
			return
	_sair.grab_focus()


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
	linhas.add_theme_constant_override("separation", 16)
	painel.add_child(linhas)
	var titulo := _rotulo(Textos.LOJA_TITULO, TemaDoJogo.SUBTITULO)
	linhas.add_child(titulo)
	_dracmas = _rotulo("", TemaDoJogo.TEXTO)
	linhas.add_child(_dracmas)
	_itens = VBoxContainer.new()
	_itens.add_theme_constant_override("separation", 10)
	linhas.add_child(_itens)
	_sair = _botao(linhas, Textos.LOJA_SAIR, fechar)
	_sair.custom_minimum_size = Vector2(320, 76)
	_sair.size_flags_horizontal = Control.SIZE_SHRINK_CENTER


func _rotulo(texto: String, tamanho: int) -> Label:
	var rotulo := Label.new()
	rotulo.text = texto
	rotulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rotulo.theme_type_variation = &"TintaDeTitulo" if tamanho >= TemaDoJogo.SUBTITULO else &"Tinta"
	rotulo.add_theme_font_size_override("font_size", tamanho)
	return rotulo


func _botao(onde: Container, texto: String, acao: Callable) -> Button:
	var botao := Button.new()
	botao.set_script(BOTAO_VIVO)
	botao.text = texto
	botao.add_theme_font_size_override("font_size", TemaDoJogo.TEXTO)
	botao.add_theme_font_override("font", TemaDoJogo.FONTE_DE_TEXTO)   # frases: a fonte de texto lê melhor que as capitais
	botao.custom_minimum_size = Vector2(760, 0)
	botao.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	botao.pressed.connect(func() -> void: acao.call())
	onde.add_child(botao)
	return botao
