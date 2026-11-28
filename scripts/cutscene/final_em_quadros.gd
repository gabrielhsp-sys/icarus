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
const LARGURA_DOS_CREDITOS := 760.0

@export var tipo := "mito"

var _tela: Control
var _janela: Control
var _rolo: VBoxContainer
var _voltar: Button
var _score: Label
var _rolando := false
var _fundo_dos_creditos: TextureRect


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
	# a coluna dos créditos à direita, sobre um degradê escuro (só aparece com os créditos)
	_fundo_dos_creditos = TextureRect.new()
	_fundo_dos_creditos.name = "DegradeDosCreditos"
	var degrade := Gradient.new()
	degrade.set_color(0, Color(Paleta.FIGURA_NEGRA, 0.0))
	degrade.set_color(1, Color(Paleta.FIGURA_NEGRA, 0.82))
	var textura := GradientTexture2D.new()
	textura.gradient = degrade
	textura.fill_from = Vector2(0.0, 0.5)
	textura.fill_to = Vector2(0.45, 0.5)
	_fundo_dos_creditos.texture = textura
	_fundo_dos_creditos.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_fundo_dos_creditos.set_anchors_preset(Control.PRESET_RIGHT_WIDE)
	_fundo_dos_creditos.offset_left = -LARGURA_DOS_CREDITOS - 260.0
	_fundo_dos_creditos.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fundo_dos_creditos.modulate.a = 0.0
	add_child(_fundo_dos_creditos)
	_tela = Control.new()
	_tela.name = "Tela"
	_tela.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tela.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_tela)
	var topo := VBoxContainer.new()
	topo.name = "Topo"
	topo.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	topo.offset_left = -LARGURA_DOS_CREDITOS - 60.0
	topo.offset_right = -60.0
	topo.offset_top = 110.0
	topo.modulate.a = 0.0
	topo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tela.add_child(topo)
	_score = Label.new()
	_score.name = "Score"
	_score.text = Textos.SEU_SCORE % Partida.placar.score()
	_score.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_score.add_theme_font_override("font", TemaDoJogo.FONTE_DE_TITULO)
	_score.add_theme_font_size_override("font_size", TemaDoJogo.DESTAQUE)
	_score.add_theme_color_override("font_color", Paleta.DOURADO_CLARO)
	_score.add_theme_color_override("font_outline_color", Paleta.FIGURA_NEGRA)
	_score.add_theme_constant_override("outline_size", 10)
	topo.add_child(_score)
	if Ajustes.RECORDE:   # como na tela de créditos de antes
		var recorde := Label.new()
		recorde.name = "Recorde"
		recorde.text = Textos.NOVO_RECORDE if Partida.ultima_foi_recorde else Textos.RECORDE_NOS_CREDITOS % Partida.recorde.melhor_score
		recorde.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		recorde.add_theme_color_override("font_color", Paleta.CREME)
		recorde.add_theme_color_override("font_outline_color", Paleta.FIGURA_NEGRA)
		recorde.add_theme_constant_override("outline_size", 6)
		topo.add_child(recorde)
	_janela = Control.new()
	_janela.name = "Janela"
	_janela.clip_contents = true
	_janela.set_anchors_preset(Control.PRESET_RIGHT_WIDE)
	_janela.offset_left = -LARGURA_DOS_CREDITOS - 60.0
	_janela.offset_right = -60.0
	_janela.offset_top = 200.0
	_janela.offset_bottom = -140.0
	_janela.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_janela.modulate.a = 0.0   # só entra com os créditos, depois dos quadros
	_tela.add_child(_janela)
	_rolo = VBoxContainer.new()
	_rolo.name = "Rolo"
	_rolo.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_rolo.add_theme_constant_override("separation", 18)
	_rolo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_janela.add_child(_rolo)
	CreditosDoJogo.montar(_rolo)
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


## Os quadros acabaram (o último fica, a câmera desliza): os créditos sobem.
func _quadros_acabaram() -> void:
	if _rolando:
		return
	_rolando = true
	_rolo.position.y = _janela.size.y
	var entra := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	entra.tween_property(_fundo_dos_creditos, "modulate:a", 1.0, 1.2)
	entra.tween_property(_tela.get_node("Topo"), "modulate:a", 1.0, 1.2)
	entra.tween_property(_janela, "modulate:a", 1.0, 1.2)


func _process(delta: float) -> void:
	super._process(delta)
	if not _rolando:
		return
	_rolo.position.y -= Ajustes.VELOCIDADE_DOS_CREDITOS * delta
	if _rolo.position.y < -_rolo.size.y and not _voltar.visible:
		_mostrar_voltar()


## Segurou para pular: durante os quadros, vai aos créditos; nos créditos, mostra "Voltar ao início".
func _mostrar_voltar() -> void:
	if not _rolando:
		_deixar_pular_de_novo()
		ir_para(duracao_dos_quadros() - 0.3)
		_quadros_acabaram()
		return
	_voltar.visible = true
	_voltar.grab_focus()


func duracao_dos_quadros() -> float:
	var total := 0.0
	for t: float in tempos:
		total += t
	return total

