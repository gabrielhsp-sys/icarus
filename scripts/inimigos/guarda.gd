class_name Guarda
extends Area3D
## Guarda de Minos (Creta, docs/REWORK.md): arqueiro parado numa plataforma. Atira quando tem
## linha de visão até Ícaro e Ícaro está na luz; na sombra não o enxerga (o mesmo teste de
## sombra do olhar do Sol, LuzESombra.na_sombra). Antes de cada disparo a mira aparece como uma
## linha vermelha por TEMPO_DE_MIRA. Atingido por uma flecha de Ícaro, morre. Encostar nele
## não dá golpe: o perigo é a flecha.

enum Estado { VIGIANDO, MIRANDO, RECARREGANDO }

const CENA_DA_FLECHA := preload("res://scenes/inimigos/flecha_inimiga.tscn")
const COR_DO_ESTOURO := Color(0.75, 0.15, 0.12)
const OLHO := Vector3(0.0, 1.35, 0.0)

var estado := Estado.VIGIANDO
var _tempo := 0.0
var _icaro: Icaro
var _luz: LuzESombra

@onready var _visual: Node3D = $Visual
@onready var _animacao: AnimationPlayer = $Visual/Modelo/AnimationPlayer
@onready var _mira: MeshInstance3D = $Mira
@onready var _material_da_mira: StandardMaterial3D = _mira.material_override


func _ready() -> void:
	add_to_group(Inimigo.GRUPO)
	EstiloToon.aplicar(_visual)
	_material_da_mira = _material_da_mira.duplicate()
	_mira.material_override = _material_da_mira
	_mira.visible = false
	_animacao.get_animation("idle").loop_mode = Animation.LOOP_LINEAR
	_animacao.play("idle")


func _physics_process(delta: float) -> void:
	if _icaro == null:
		_icaro = get_tree().get_first_node_in_group("icaro") as Icaro
		_luz = LuzESombra.da_cena(self)
	if _icaro == null or _luz == null or not Partida.em_andamento:
		return
	_tempo = maxf(0.0, _tempo - delta)
	var ve := enxerga()
	_visual.rotation.y = lerpf(_visual.rotation.y, (PI / 2.0) * signf(_icaro.global_position.x - global_position.x), 1.0 - exp(-8.0 * delta))
	match estado:
		Estado.VIGIANDO:
			if ve:
				estado = Estado.MIRANDO
				_animacao.play("holding-right", 0.15)
				_tempo = Ajustes.TEMPO_DE_MIRA
				Sons.tocar("guarda_mira")
		Estado.MIRANDO:
			if not ve:
				estado = Estado.VIGIANDO
				_animacao.play("idle", 0.2)
			elif _tempo <= 0.0:
				_atirar()
				estado = Estado.RECARREGANDO
				_tempo = Ajustes.RECARGA_DO_GUARDA
		Estado.RECARREGANDO:
			if _tempo <= 0.0:
				estado = Estado.VIGIANDO
				_animacao.play("idle", 0.2)
	_mostrar_mira()


## Ícaro perto, na luz e sem nada que faça sombra entre os dois.
func enxerga() -> bool:
	if _icaro == null or _luz == null or _icaro.caido:
		return false
	var olho := global_position + OLHO
	var alvo := _icaro.centro()
	if olho.distance_to(alvo) > Ajustes.ALCANCE_DO_GUARDA:
		return false
	if _luz.na_sombra(alvo):
		return false
	return not Sombra.visao_bloqueada(olho, alvo, FazSombra.caixas(get_tree()))


## Atingido por uma flecha de Ícaro: morre (como os outros inimigos, G-008).
func atingido() -> void:
	Sons.tocar("guarda")
	if Ajustes.ESTOURO_DO_INIMIGO:
		Efeitos.estouro(global_position + OLHO, COR_DO_ESTOURO, 30, 6.0)
		Efeitos.anel(global_position + OLHO, Color(1.0, 1.0, 1.0, 0.9), 2.0)
	Efeitos.hit_stop()
	queue_free()


func _atirar() -> void:
	var saida := global_position + OLHO
	var flecha: FlechaInimiga = CENA_DA_FLECHA.instantiate()
	get_parent().add_child(flecha)
	flecha.lancar(saida, (_icaro.centro() - saida).normalized())
	Sons.tocar("flecha_inimiga")
	_animacao.play("holding-right-shoot", 0.05)


## A linha vermelha da mira, do arco até Ícaro, cada vez mais forte até o disparo.
func _mostrar_mira() -> void:
	_mira.visible = estado == Estado.MIRANDO and Ajustes.MIRA_ANUNCIADA
	if not _mira.visible:
		return
	var de := global_position + OLHO
	var ate := _icaro.centro()
	var comprimento := de.distance_to(ate)
	_mira.global_position = (de + ate) / 2.0
	_mira.global_basis = Basis(Quaternion(Vector3.UP, (ate - de).normalized())).scaled(Vector3(1.0, comprimento, 1.0))
	var falta := _tempo / Ajustes.TEMPO_DE_MIRA
	var piscar := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.03)
	_material_da_mira.albedo_color = Color(1.0, 0.15, 0.1, lerpf(0.9, 0.25, falta) * (0.7 + 0.3 * piscar))
