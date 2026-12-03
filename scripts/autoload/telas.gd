extends CanvasLayer
## Autoload "Telas": troca de tela com uma tela preta no meio (G-020). Desde G-027 o ESC não
## fecha mais o jogo: na partida, ele pausa (scripts/hud/menu_de_pausa.gd).

const TELA_INICIAL := "res://scenes/telas/tela_inicial.tscn"
const JOGO := "res://scenes/jogo/jogo.tscn"
const CUTSCENE_FINAL := "res://scenes/cutscene/cutscene_final.tscn"
const CHEFE := "res://scenes/chefe/batalha_do_sol.tscn"
const FIM_DE_PARTIDA := "res://scenes/telas/fim_de_partida.tscn"
const OFICINA := "res://scenes/telas/oficina.tscn"
const CONQUISTAS := "res://scenes/telas/conquistas.tscn"
const ABERTURA := "res://scenes/cutscene/abertura.tscn"

var _cortina := ColorRect.new()   ## preta nas trocas, branca no clarão
var _texto := Label.new()
var _trocando := false
## O aviso de conquista no topo (G-053): fica aqui para atravessar as trocas de cena.
var aviso_de_conquista: AvisoDeConquista


func _ready() -> void:
	TemaDoJogo.aplicar()
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_cortina.color = Color.BLACK
	_cortina.modulate.a = 0.0
	_cortina.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cortina.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_cortina)
	_texto.set_anchors_preset(Control.PRESET_FULL_RECT)
	_texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_texto.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_texto.add_theme_font_size_override("font_size", TemaDoJogo.TITULO)
	_texto.modulate.a = 0.0
	_texto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_texto)
	aviso_de_conquista = AvisoDeConquista.new()
	add_child(aviso_de_conquista)
	Partida.conquista_ganha.connect(aviso_de_conquista.mostrar)


func trocar_para(caminho_da_cena: String) -> void:
	if _trocando:
		return
	_trocando = true
	var escurecer := create_tween()
	escurecer.tween_property(_cortina, "modulate:a", 1.0, Ajustes.TEMPO_DA_TELA_PRETA)
	await escurecer.finished
	get_tree().change_scene_to_file(caminho_da_cena)
	await get_tree().process_frame
	var clarear := create_tween()
	clarear.tween_property(_cortina, "modulate:a", 0.0, Ajustes.TEMPO_DA_TELA_PRETA)
	await clarear.finished
	_trocando = false


## O clarão da supernova sem as relíquias (decisão 4 de 2026-11-27): a tela clareia até o branco total
## (TEMPO_DO_CLARAO), segura (CLARAO_SEGURA) e a cena nova entra num fade do branco (CLARAO_SAINDO).
func trocar_com_clarao(caminho_da_cena: String) -> void:
	if _trocando:
		return
	_trocando = true
	_cortina.color = Color.WHITE
	var clarear := create_tween()
	clarear.tween_property(_cortina, "modulate:a", 1.0, Ajustes.TEMPO_DO_CLARAO).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	clarear.tween_interval(Ajustes.CLARAO_SEGURA)
	await clarear.finished
	get_tree().change_scene_to_file(caminho_da_cena)
	await get_tree().process_frame
	var sumir := create_tween()
	sumir.tween_property(_cortina, "modulate:a", 0.0, Ajustes.CLARAO_SAINDO)
	await sumir.finished
	_cortina.color = Color.BLACK
	_trocando = false


## Ícaro caiu durante a subida: tela preta e a partida recomeça (G-020), rápido e sem menu.
## `texto` aparece sobre a tela preta (PROVISÓRIO: Ajustes.TEXTO_NA_TELA_PRETA).
func reiniciar_partida(texto := "") -> void:
	if _trocando:
		return
	_trocando = true
	var escurecer := create_tween()
	escurecer.tween_property(_cortina, "modulate:a", 1.0, Ajustes.TEMPO_DA_TELA_PRETA_AO_CAIR)
	await escurecer.finished
	if texto != "" and Ajustes.TEXTO_NA_TELA_PRETA:
		_texto.text = texto
		var mostrar := create_tween()
		mostrar.tween_property(_texto, "modulate:a", 1.0, Ajustes.TEMPO_DO_FADE_DO_TEXTO)
		mostrar.tween_interval(Ajustes.TEMPO_DO_TEXTO_NA_TELA_PRETA)
		mostrar.tween_property(_texto, "modulate:a", 0.0, Ajustes.TEMPO_DO_FADE_DO_TEXTO)
		await mostrar.finished
	get_tree().change_scene_to_file(JOGO)
	await get_tree().process_frame
	var clarear := create_tween()
	clarear.tween_property(_cortina, "modulate:a", 0.0, Ajustes.TEMPO_DA_TELA_PRETA_AO_CAIR)
	await clarear.finished
	_trocando = false


func trocando() -> bool:
	return _trocando


## O clarão da supernova está na tela (a cortina branca, de qualquer opacidade).
func no_clarao() -> bool:
	return _cortina.color == Color.WHITE and _cortina.modulate.a > 0.0


## A cor da cortina que cobre a tela agora (preta nas trocas, branca no clarão), com a opacidade.
func cortina() -> Color:
	return Color(_cortina.color, _cortina.modulate.a)
