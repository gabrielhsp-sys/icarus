class_name FinalEmQuadros
extends QuadrosNarrados
## Os dois finais (2026-11-17, item 11: "o Ícaro 3D fica todo torto, sem nexo"): cutscenes 2D em
## quadros narrados, na técnica e no estilo da abertura (QuadrosNarrados, FiguraDeVaso), sem o
## modelo 3D de Ícaro. No último quadro a câmera segue deslizando devagar e os créditos sobem numa
## coluna à direita, sobre um degradê escuro (tudo de CreditosDoJogo), com o score em cima; no fim
## dos créditos, ou segurando para pular, aparece "Voltar ao início". Segurar durante os quadros
## pula para os créditos. Texto e número de quadros: PROPOSTA (docs/DECISIONS.md).
##   "mito"          final verdadeiro (sem as 3 relíquias): Ícaro sobe perto demais do Sol, a cera
##                   amolece, ele cai no mar; a frase final de sempre;
##   "asas_de_ouro"  final secreto (com as 3 relíquias): a luz se apaga, a cera aguenta, as asas de
##                   ouro, Ícaro voa livre.
## Desde 2026-11-27 (decisão 5) cada quadro mostra uma ilustração ("imagem": mito_01 a mito_04;
## coracao_01 e ouro_01 a ouro_03) e o último quadro dos dois é creditos_01, sem frase, onde os
## créditos sobem. As silhuetas ficam como reserva (QuadrosNarrados.ilustracao).

const QUADROS_DO_MITO := [
	{"imagem": "mito_01", "ceu": [Paleta.DOURADO_CLARO, Paleta.TERRACOTA_CLARA, 0.0], "luz": [0.66, 0.24, 1.0], "cenario": "ceu", "sol": 150.0,
		"figuras": [["icaro_voando", Vector2(820, 470), 380.0, false]], "particulas": ""},
	{"ceu": [Paleta.DOURADO, Paleta.BRASA, 0.0], "luz": [0.6, 0.2, 1.0], "cenario": "ceu", "sol": 220.0,
		"figuras": [["icaro_voando", Vector2(900, 520), 380.0, false]], "particulas": "penas", "imagem": "mito_02"},
	{"imagem": "mito_03", "ceu": [Paleta.TERRACOTA, Paleta.EGEU, 0.0], "luz": [0.5, 0.06, 0.6], "cenario": "mar", "sol": 0.0,
		"figuras": [["icaro_caindo", Vector2(960, 470), 420.0, false]], "particulas": "penas"},
	{"ceu": [Paleta.TERRACOTA_ESCURA, Paleta.EGEU_FUNDO, 0.2], "luz": [0.3, 0.32, 0.45], "cenario": "mar_alto", "sol": 0.0,
		"figuras": [["dedalo_voando", Vector2(600, 330), 300.0, false]], "particulas": "", "imagem": "mito_04"},
	QUADRO_DOS_CREDITOS,
]
## O quadro onde os créditos sobem (o mar, sem ninguém), nos dois finais.
const QUADRO_DOS_CREDITOS := {"imagem": "creditos_01", "ceu": [Paleta.TERRACOTA_ESCURA, Paleta.EGEU_FUNDO, 0.2],
	"luz": [0.5, 0.3, 0.4], "cenario": "mar", "sol": 0.0, "figuras": [], "particulas": "poeira"}
const QUADROS_DAS_ASAS := [
	{"imagem": "coracao_01", "ceu": [Paleta.EGEU_FUNDO, Paleta.TERRACOTA_ESCURA, 0.3], "luz": [0.64, 0.3, 0.8], "cenario": "ceu", "sol": 170.0,
		"figuras": [["icaro_com_asas", Vector2(720, 560), 400.0, false, true]], "particulas": "brasas"},
	{"imagem": "ouro_01", "ceu": [Paleta.EGEU_FUNDO, Paleta.TERRACOTA_ESCURA, 0.3], "luz": [0.64, 0.3, 0.8], "cenario": "ceu", "sol": 170.0,
		"figuras": [["icaro_com_asas", Vector2(720, 560), 400.0, false, true]], "particulas": "brasas"},
	{"ceu": [Paleta.TERRACOTA_CLARA, Paleta.TERRACOTA, 0.0], "luz": [0.62, 0.3, 0.45], "cenario": "ceu", "sol": 110.0,
		"figuras": [["icaro_saltando", Vector2(820, 480), 380.0, false, true]], "particulas": "penas_de_ouro", "imagem": "ouro_02"},
	{"ceu": [Paleta.EGEU_CLARO, Paleta.MARMORE, 0.0], "luz": [0.2, 0.2, 0.5], "cenario": "mar", "sol": 60.0,
		"figuras": [["icaro_voando", Vector2(560, 420), 300.0, false, true]], "particulas": "penas_de_ouro", "imagem": "ouro_03"},
	QUADRO_DOS_CREDITOS,
]

@export var tipo := "mito"

## Depois dos quadros (decisão 8 de 2026-11-27): a ilustração some no escuro, entra o cartão da
## pontuação e depois os créditos do grupo, parados no meio da tela, sem nada por cima da ilustração.
var etapa := "quadros"   ## "quadros", "pontuacao" ou "creditos"
var _tela: Control
var _cartao: Control
var _creditos: Control
var _voltar: Button
var _score: Label


func _ready() -> void:
	manter_o_ultimo = true
	var lista: Array = QUADROS_DAS_ASAS if tipo == "asas_de_ouro" else QUADROS_DO_MITO
	tempos = Ajustes.TEMPOS_DO_FINAL_DAS_ASAS if tipo == "asas_de_ouro" else Ajustes.TEMPOS_DO_FINAL_DO_MITO
	var textos: Array = Textos.FINAL_DAS_ASAS if tipo == "asas_de_ouro" else Textos.FINAL_DO_MITO
	for i in lista.size():
		var q: Dictionary = lista[i].duplicate()
		q["texto"] = textos[i] if i < textos.size() else ""   # o quadro dos créditos não tem frase
		q["imagem"] = Textos.ILUSTRACAO % q["imagem"]
		quadros.append(q)
	pulou.connect(_mostrar_voltar)
	montar()
	Sons.tocar_trilha("trilha_finais")   # decisão 6 de 2026-11-27: a tema sai dos finais
	tocar()


func _montar_extras() -> void:
	_tela = Control.new()
	_tela.name = "Tela"
	_tela.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tela.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_tela)
	# o cartão da pontuação, sozinho no meio da tela
	_cartao = _no_meio("Cartao")
	var linhas := _cartao.get_child(0)
	_score = Label.new()
	_score.name = "Score"
	_score.text = Textos.SEU_SCORE % Partida.placar.score()
	_score.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_score.add_theme_font_override("font", TemaDoJogo.FONTE_DE_TITULO)
	_score.add_theme_font_size_override("font_size", TemaDoJogo.TITULO)
	_score.add_theme_color_override("font_color", Paleta.DOURADO_CLARO)
	linhas.add_child(_score)
	if Ajustes.RECORDE:
		var recorde := Label.new()
		recorde.name = "Recorde"
		recorde.text = Textos.NOVO_RECORDE if Partida.ultima_foi_recorde else Textos.RECORDE_NOS_CREDITOS % Partida.recorde.melhor_score
		recorde.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		recorde.add_theme_font_size_override("font_size", TemaDoJogo.DESTAQUE)
		recorde.add_theme_color_override("font_color", Paleta.CREME)
		linhas.add_child(recorde)
	# os créditos do grupo, no meio da tela, sobre o fundo escuro
	_creditos = _no_meio("Creditos")
	_creditos.offset_bottom = -140.0   # o "Voltar ao início" fica embaixo, longe da última linha
	_creditos.offset_top = 60.0        # e o título longe do topo
	var colunas := _creditos.get_child(0) as VBoxContainer
	colunas.custom_minimum_size.x = 1100.0   # sem largura, "Efeitos sonoros e música tema" quebrava
	CreditosDoJogo.montar(colunas)
	var final := Label.new()
	final.name = "LinhaFinal"
	final.text = CreditosDoJogo.LINHA_FINAL
	final.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	final.add_theme_font_size_override("font_size", TemaDoJogo.LEGENDA)
	final.add_theme_color_override("font_color", Color(Paleta.CREME, 0.75))
	colunas.add_child(final)
	_voltar = Button.new()
	_voltar.name = "Voltar"
	_voltar.text = Textos.VOLTAR_AO_INICIO
	_voltar.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_voltar.offset_top = -110.0
	_voltar.offset_bottom = -50.0
	_voltar.offset_left = -200.0
	_voltar.offset_right = 200.0
	_voltar.visible = false
	_voltar.pressed.connect(func() -> void: Telas.trocar_para(Telas.TELA_INICIAL))
	_tela.add_child(_voltar)


## Um bloco centrado na tela, invisível até a sua vez.
func _no_meio(nome: String) -> Control:
	var centro := CenterContainer.new()
	centro.name = nome
	centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	centro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	centro.modulate.a = 0.0
	var linhas := VBoxContainer.new()
	linhas.name = "Linhas"
	linhas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	centro.add_child(linhas)
	_tela.add_child(centro)
	return centro


## Os quadros acabaram: a ilustração some no escuro e entra o cartão da pontuação.
func _quadros_acabaram() -> void:
	if etapa != "quadros":
		return
	etapa = "pontuacao"
	var troca := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	troca.tween_property(get_node("Palco"), "modulate:a", 0.0, Ajustes.TROCA_NOS_CREDITOS)
	for no: String in ["Faixa", "Texto"]:   # a animação dos quadros mexe no modulate destes dois
		troca.tween_property(get_node(no), "self_modulate:a", 0.0, Ajustes.TROCA_NOS_CREDITOS)
	troca.tween_property(_cartao, "modulate:a", 1.0, Ajustes.TROCA_NOS_CREDITOS).set_delay(Ajustes.TROCA_NOS_CREDITOS * 0.6)
	get_tree().create_timer(Ajustes.TEMPO_DO_CARTAO_DA_PONTUACAO).timeout.connect(_mostrar_creditos)


## O cartão da pontuação sai e entram os créditos do grupo; o "Voltar ao início" vem logo depois.
func _mostrar_creditos() -> void:
	if etapa != "pontuacao":
		return
	etapa = "creditos"
	for no: String in ["Pular", "FundoDoPular"]:   # nos créditos o "Voltar ao início" vem sozinho; a dica encostava no título
		get_node(no).visible = false
	var troca := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	troca.tween_property(_cartao, "modulate:a", 0.0, Ajustes.TROCA_NOS_CREDITOS * 0.6)
	troca.tween_property(_creditos, "modulate:a", 1.0, Ajustes.TROCA_NOS_CREDITOS).set_delay(Ajustes.TROCA_NOS_CREDITOS * 0.5)
	get_tree().create_timer(Ajustes.TEMPO_ANTES_DO_VOLTAR).timeout.connect(func() -> void:
		if is_inside_tree() and not _voltar.visible:
			_mostrar_voltar())


## Segurou para pular: dos quadros vai à pontuação, da pontuação aos créditos, e nos créditos mostra
## o "Voltar ao início".
func _mostrar_voltar() -> void:
	match etapa:
		"quadros":
			_deixar_pular_de_novo()
			ir_para(duracao_dos_quadros() - 0.3)
			_quadros_acabaram()
		"pontuacao":
			_deixar_pular_de_novo()
			_mostrar_creditos()
		_:
			_voltar.visible = true
			_voltar.grab_focus()


func duracao_dos_quadros() -> float:
	var total := 0.0
	for t: float in tempos:
		total += t
	return total

