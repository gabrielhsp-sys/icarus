class_name Guarda
extends Area3D
## Guarda de Minos (Creta, docs/REWORK.md): arqueiro parado numa plataforma. Atira quando tem
## linha de visão até Ícaro e Ícaro está na luz; na sombra não o enxerga (o mesmo teste de
## sombra do olhar do Sol, LuzESombra.na_sombra). Antes de cada disparo a mira aparece como uma
## linha vermelha (regras da mira em MiraDoGuarda). Encostar nele não dá golpe: o perigo é a
## flecha. Vida em VidaDoInimigo (G-027): o guarda cai com 1 flecha; o guarda com escudo, com 2,
## e o escudo bloqueia a que vem de frente; pisca a cada flechada e mostra a barrinha de vida.

const CENA_DA_FLECHA := preload("res://scenes/inimigos/flecha_inimiga.tscn")
const COR_DO_ESTOURO := Color(0.75, 0.15, 0.12)
const COR_DO_BRONZE := Color(1.0, 0.75, 0.35, 0.95)
const OLHO := Vector3(0.0, 1.35, 0.0)
const Estado := MiraDoGuarda.Estado

@export var com_escudo := false

var mira := MiraDoGuarda.new(Ajustes.TEMPO_DE_MIRA, Ajustes.RECARGA_DO_GUARDA, Ajustes.MEMORIA_DA_MIRA)
var vida: VidaDoInimigo
var _icaro: Icaro
var _luz: LuzESombra
var _virado := 1.0
var _piscando := 0.0

@onready var _visual: Node3D = $Visual
@onready var _animacao: AnimationPlayer = $Visual/Modelo/AnimationPlayer
@onready var _mira: MeshInstance3D = $Mira
@onready var _material_da_mira: StandardMaterial3D = _mira.material_override
@onready var _escudo: Node3D = $Visual/Escudo
@onready var _barra: Node3D = $Barra
@onready var _cheio: Node3D = $Barra/Cheio


func _ready() -> void:
	add_to_group(Inimigo.GRUPO)
	vida = VidaDoInimigo.new(Ajustes.FLECHAS_DO_GUARDA_COM_ESCUDO if com_escudo else Ajustes.FLECHAS_DO_GUARDA, com_escudo)
	_escudo.visible = com_escudo
	_barra.visible = vida.mostra_barra()
	EstiloToon.aplicar(_visual)
	_material_da_mira = _material_da_mira.duplicate()
	_mira.material_override = _material_da_mira
	_mira.visible = false
	_animacao.get_animation("idle").loop_mode = Animation.LOOP_LINEAR
	_animacao.play("idle")


## Estado da mira (o teste de fumaça e a sonda olham isto).
var estado: Estado:
	get: return mira.estado


func _physics_process(delta: float) -> void:
	_piscar(delta)
	if _icaro == null:
		_icaro = get_tree().get_first_node_in_group("icaro") as Icaro
		_luz = LuzESombra.da_cena(self)
	if _icaro == null or _luz == null or not Partida.em_andamento:
		return
	_girar(delta)
	var antes := mira.estado
	if mira.passo(delta, enxerga()):
		_atirar()
	elif mira.estado != antes:
		if mira.estado == MiraDoGuarda.Estado.MIRANDO:
			_animacao.play("holding-right", 0.15)
			Sons.tocar("guarda_mira")
		elif mira.estado == MiraDoGuarda.Estado.VIGIANDO:
			_animacao.play("idle", 0.2)
	_mostrar_mira()


## Vira para Ícaro. O guarda com escudo gira devagar (GIRO_DO_GUARDA_COM_ESCUDO): quem passa por
## ele e atira logo acerta as costas. O lado do escudo é para onde o modelo está virado agora.
func _girar(delta: float) -> void:
	var dx := _icaro.global_position.x - global_position.x
	var alvo := (PI / 2.0) * signf(dx) if absf(dx) > 0.05 else _visual.rotation.y
	if com_escudo:
		_visual.rotation.y = move_toward(_visual.rotation.y, alvo, Ajustes.GIRO_DO_GUARDA_COM_ESCUDO * delta)
	else:
		_visual.rotation.y = lerpf(_visual.rotation.y, alvo, 1.0 - exp(-8.0 * delta))
	_virado = signf(sin(_visual.rotation.y))


## Ícaro perto, na luz e sem nada que faça sombra no caminho da flecha até o peito dele.
func enxerga() -> bool:
	if _icaro == null or _luz == null or _icaro.caido:
		return false
	var olho := global_position + OLHO
	var alvo := _icaro.peito()
	if olho.distance_to(alvo) > Ajustes.ALCANCE_DO_GUARDA:
		return false
	if _luz.na_sombra(_icaro.centro()):
		return false
	return not Sombra.visao_bloqueada(olho, alvo, FazSombra.caixas(get_tree()), Ajustes.FOLGA_DA_FLECHA_INIMIGA)


## Atingido por uma flecha de Ícaro andando em `direcao`: perde vida, pisca, ou o escudo bloqueia.
func atingido(direcao := Vector3.ZERO) -> void:
	match vida.acertar(direcao, _virado):
		VidaDoInimigo.Resultado.BLOQUEADA:
			Sons.tocar("escudo_bloqueou")
			Efeitos.anel(_escudo.global_position, COR_DO_BRONZE, 1.0)
		VidaDoInimigo.Resultado.FERIDO:
			Sons.tocar("acerto")
			_piscando = Ajustes.TEMPO_DO_PISCAR_DO_INIMIGO
			_cheio.scale.x = vida.fracao()
			_cheio.position.x = -0.4 * (1.0 - vida.fracao())
		VidaDoInimigo.Resultado.DERRUBADO:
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
	flecha.lancar(saida, (_icaro.peito() - saida).normalized())
	Sons.tocar("flecha_inimiga")
	_animacao.play("holding-right-shoot", 0.05)


## Pisca a cada flechada: some e volta algumas vezes por TEMPO_DO_PISCAR_DO_INIMIGO.
func _piscar(delta: float) -> void:
	if _piscando <= 0.0:
		return
	_piscando -= delta
	_visual.visible = _piscando <= 0.0 or fmod(_piscando, 0.1) < 0.05


## A linha vermelha da mira, do arco até o peito de Ícaro, cada vez mais forte até o disparo.
func _mostrar_mira() -> void:
	_mira.visible = mira.estado == MiraDoGuarda.Estado.MIRANDO and Ajustes.MIRA_ANUNCIADA
	if not _mira.visible:
		return
	var de := global_position + OLHO
	var ate := _icaro.peito()
	var comprimento := de.distance_to(ate)
	_mira.global_position = (de + ate) / 2.0
	_mira.global_basis = Basis(Quaternion(Vector3.UP, (ate - de).normalized())).scaled(Vector3(1.0, comprimento, 1.0))
	var piscar := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.03)
	_material_da_mira.albedo_color = Color(1.0, 0.15, 0.1, lerpf(0.25, 0.9, mira.progresso()) * (0.7 + 0.3 * piscar))
