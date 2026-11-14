extends Node3D
## A abertura (docs/REWORK.md, "História e inimigos"): Dédalo e Ícaro fogem da torre do rei
## Minos, curta, no estilo de cerâmica grega de figuras negras. Os modelos do jogo viram silhuetas
## pretas sobre o fundo terracota, com faixas de grega em cima e embaixo e uma legenda por quadro.
## Três quadros (a torre, as asas, a fuga); Espaço, clique, Enter ou ESC pulam. Aparece no primeiro
## "Jogar" (e de novo depois de refazer o tutorial); depois o jogo vai direto. Proposta (G-049).

const CENA_DA_TORRE := preload("res://assets/models/grecia/torre.glb")
const CENA_DO_ICARO := preload("res://scenes/icaro/modelo_do_icaro.tscn")
const ALTURA_DA_TORRE := 5.6          ## metros na tela (a câmera mostra uns 10,5 de altura)
const CHAO := -3.6                    ## y da base da torre, logo acima da faixa de baixo
const TOPO_DA_TORRE := CHAO + ALTURA_DA_TORRE

var _pulou := false
var _icaro: ModeloDoIcaro
var _dedalo: ModeloDoIcaro
var _legenda: Label
var _veu: ColorRect

@onready var _camera: Camera3D = $Camera
@onready var _tela: CanvasLayer = $Tela


func _ready() -> void:
	var torre: Node3D = CENA_DA_TORRE.instantiate()
	add_child(torre)
	_assentar(torre, ALTURA_DA_TORRE, Vector3(-4.2, CHAO, 0.0))
	_dedalo = CENA_DO_ICARO.instantiate()
	_icaro = CENA_DO_ICARO.instantiate()
	add_child(_dedalo)
	add_child(_icaro)
	_dedalo.scale = Vector3.ONE * 1.12
	_dedalo.position = Vector3(-4.8, TOPO_DA_TORRE, 0.3)
	_icaro.position = Vector3(-3.6, TOPO_DA_TORRE, 0.3)
	_dedalo.rotation.y = PI / 2.0
	_icaro.rotation.y = -PI / 2.0
	for figura in [torre, _dedalo, _icaro]:
		_pintar_de_preto(figura)
	_montar_a_tela()
	Sons.tocar_musica()
	await get_tree().process_frame   # o AnimationPlayer do modelo fica pronto
	_dedalo.tocar(AnimacaoDoIcaro.PARADO)
	_icaro.tocar(AnimacaoDoIcaro.PARADO)
	_contar()


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed("ui_accept") or evento.is_action_pressed("ui_cancel") \
			or evento.is_action_pressed("asas") or evento.is_action_pressed("atirar"):
		get_viewport().set_input_as_handled()
		pular()


## Pula a abertura e vai ao jogo (também é o que acontece no fim dela).
func pular() -> void:
	if _pulou:
		return
	_pulou = true
	Partida.aprender("abertura")
	Telas.trocar_para(Telas.JOGO)


func _contar() -> void:
	# 1. a torre
	await _quadro(Textos.ABERTURA[0])
	if _pulou:
		return
	# 2. as asas: os dois se viram para fora e abrem os braços
	_dedalo.rotation.y = -PI / 2.0
	_dedalo.tocar(AnimacaoDoIcaro.PLANAR)
	_icaro.tocar(AnimacaoDoIcaro.PLANAR)
	await _quadro(Textos.ABERTURA[1])
	if _pulou:
		return
	# 3. a fuga: os dois saem voando, a câmera sobe junto
	_dedalo.tocar(AnimacaoDoIcaro.SUBINDO)
	_icaro.tocar(AnimacaoDoIcaro.SUBINDO)
	var voo := create_tween().set_parallel()
	voo.tween_property(_dedalo, "position", _dedalo.position + Vector3(7.0, 4.5, 0.0), Ajustes.TEMPO_DE_CADA_QUADRO_DA_ABERTURA * 1.4)
	voo.tween_property(_icaro, "position", _icaro.position + Vector3(8.5, 6.0, 0.0), Ajustes.TEMPO_DE_CADA_QUADRO_DA_ABERTURA * 1.4)
	voo.tween_property(_camera, "position:y", _camera.position.y + 2.5, Ajustes.TEMPO_DE_CADA_QUADRO_DA_ABERTURA * 1.4)
	await _quadro(Textos.ABERTURA[2])
	if _pulou:
		return
	var fim := create_tween()
	fim.tween_property(_veu, "modulate:a", 1.0, 0.6)
	await fim.finished
	pular()


## Mostra a legenda, espera o quadro e apaga.
func _quadro(texto: String) -> void:
	_legenda.text = texto
	var tween := create_tween()
	tween.tween_property(_legenda, "modulate:a", 1.0, 0.4)
	tween.tween_interval(Ajustes.TEMPO_DE_CADA_QUADRO_DA_ABERTURA)
	tween.tween_property(_legenda, "modulate:a", 0.0, 0.3)
	await tween.finished


func _montar_a_tela() -> void:
	for de_cima in [true, false]:
		var faixa := FaixaDeGrega.new()
		faixa.set_anchors_preset(Control.PRESET_TOP_WIDE if de_cima else Control.PRESET_BOTTOM_WIDE)
		faixa.custom_minimum_size.y = 64.0
		faixa.offset_top = 0.0 if de_cima else -64.0
		faixa.offset_bottom = 64.0 if de_cima else 0.0
		_tela.add_child(faixa)
	_legenda = Label.new()
	# a legenda fica à direita, longe da torre (texto preto sobre a silhueta preta não se lê)
	_legenda.anchor_left = 0.42
	_legenda.anchor_right = 0.96
	_legenda.anchor_top = 0.56
	_legenda.anchor_bottom = 0.86
	_legenda.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_legenda.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_legenda.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_legenda.theme_type_variation = &"Titulo"
	_legenda.add_theme_font_size_override("font_size", TemaDoJogo.SUBTITULO)
	_legenda.add_theme_color_override("font_color", Paleta.FIGURA_NEGRA)
	_legenda.modulate.a = 0.0
	_tela.add_child(_legenda)
	var dica := Label.new()
	dica.text = Textos.ABERTURA_PULAR
	dica.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	dica.offset_left = -420.0
	dica.offset_top = 80.0
	dica.offset_right = -40.0
	dica.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	dica.add_theme_font_size_override("font_size", TemaDoJogo.LEGENDA)
	dica.add_theme_color_override("font_color", Color(Paleta.FIGURA_NEGRA, 0.7))
	_tela.add_child(dica)
	_veu = ColorRect.new()
	_veu.color = Paleta.FIGURA_NEGRA
	_veu.modulate.a = 0.0
	_veu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_veu.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tela.add_child(_veu)


## Figura negra: toda malha vira preto sem luz (a silhueta é o desenho, como no vaso).
static func _pintar_de_preto(raiz: Node) -> void:
	var preto := StandardMaterial3D.new()
	preto.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	preto.albedo_color = Paleta.FIGURA_NEGRA
	for malha in raiz.find_children("*", "MeshInstance3D", true, false):
		(malha as MeshInstance3D).material_override = preto
		(malha as MeshInstance3D).material_overlay = null


## Escala `raiz` (já na árvore) para ter `altura` e põe o centro da base dela em `base`. A caixa é
## medida no espaço da raiz, com os transforms de todos os nós de dentro do .glb.
static func _assentar(raiz: Node3D, altura: float, base: Vector3) -> void:
	var caixa := AABB()
	var primeira := true
	var para_a_raiz := raiz.global_transform.affine_inverse()
	for malha: MeshInstance3D in raiz.find_children("*", "MeshInstance3D", true, false):
		var dela := (para_a_raiz * malha.global_transform) * malha.get_aabb()
		caixa = dela if primeira else caixa.merge(dela)
		primeira = false
	if primeira or caixa.size.y <= 0.0:
		raiz.position = base
		return
	var escala := altura / caixa.size.y
	raiz.scale = Vector3.ONE * escala
	var fundo_do_centro := Vector3(caixa.get_center().x, caixa.position.y, caixa.get_center().z) * escala
	raiz.position = base - fundo_do_centro


## A faixa de grega (meandro) em cima e embaixo, como a borda de um vaso.
class FaixaDeGrega:
	extends Control

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		resized.connect(queue_redraw)

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Paleta.FIGURA_NEGRA)
		var passo := size.y * 0.8
		var m := size.y * 0.18
		var linha := size.y * 0.09
		var x := m
		while x < size.x:
			# um "gancho" da grega: sobe, vira, desce em espiral quadrada
			var p := [Vector2(x, size.y - m), Vector2(x, m), Vector2(x + passo * 0.7, m),
				Vector2(x + passo * 0.7, size.y - m * 2.2), Vector2(x + passo * 0.3, size.y - m * 2.2),
				Vector2(x + passo * 0.3, m * 2.2)]
			draw_polyline(PackedVector2Array(p), Paleta.TERRACOTA_CLARA, linha)
			draw_line(Vector2(x, size.y - m), Vector2(x + passo, size.y - m), Paleta.TERRACOTA_CLARA, linha)
			x += passo
