class_name Guarda
extends Area3D
## Guarda de Minos (Creta, docs/REWORK.md): arqueiro parado numa plataforma. Atira quando tem
## linha de visão até Ícaro e Ícaro está na luz; na sombra não o enxerga (o mesmo teste de
## sombra, com o limite de G-029, LuzESombra.esconde_dos_inimigos). Antes de cada disparo a mira aparece como uma
## linha vermelha (regras da mira em MiraDoGuarda). Encostar nele não dá golpe: o perigo é a
## flecha. Vida em VidaDoInimigo (números em Ajustes): o guarda com escudo bloqueia a flecha que vem
## de frente; pisca a cada flechada e mostra a barrinha de vida.
## Desde G-028: o guarda em torre (Cidade) fica no alto de uma torre na borda e atira de mais
## longe; qualquer guarda pode sair de elite (borda dourada, maior, aguenta mais); derrubado, dá
## dracmas; o boneco de cera (Alvo) atrai a mira.

const CENA_DA_FLECHA := preload("res://scenes/inimigos/flecha_inimiga.tscn")
const COR_DO_ESTOURO := Color(0.75, 0.15, 0.12)
const COR_DO_BRONZE := Color(1.0, 0.75, 0.35, 0.95)
const OLHO := Vector3(0.0, 1.35, 0.0)
const Estado := MiraDoGuarda.Estado
const CENA_DA_TORRE := preload("res://assets/models/subida/torre.glb")

@export var com_escudo := false
## "guarda", "guarda_com_escudo" ou "guarda_em_torre" (G-028); vazio = pelo com_escudo.
var tipo := ""
var elite := false

var mira := MiraDoGuarda.new(Ajustes.TEMPO_DE_MIRA, Ajustes.RECARGA_DO_GUARDA, Ajustes.MEMORIA_DA_MIRA, Ajustes.TEMPO_PARA_VER, Ajustes.TRAVA_DA_MIRA)
var vida: VidaDoInimigo
var _icaro: Icaro
var _luz: LuzESombra
var _virado := 1.0
var _piscando := 0.0
var _ponto_travado: Variant = null   ## para onde a flecha vai, depois que a mira trava (G-029)

@onready var _visual: Node3D = $Visual
@onready var _animacao: AnimationPlayer = $Visual/Modelo/AnimationPlayer
@onready var _mira: MeshInstance3D = $Mira
@onready var _material_da_mira: StandardMaterial3D = _mira.material_override
@onready var _escudo: Node3D = $Visual/Escudo
@onready var _barra: Node3D = $Barra
@onready var _cheio: Node3D = $Barra/Cheio


func _ready() -> void:
	add_to_group(Inimigo.GRUPO)
	if tipo == "":
		tipo = "guarda_com_escudo" if com_escudo else "guarda"
	com_escudo = tipo == "guarda_com_escudo"
	vida = TiposDeInimigo.vida(tipo, elite)
	_escudo.visible = com_escudo
	_barra.visible = vida.mostra_barra()
	if tipo == "guarda_em_torre":
		var torre: Node3D = CENA_DA_TORRE.instantiate()
		torre.name = "Torre"
		add_child(torre)
		EstiloToon.aplicar(torre)
		Solido.anexar(self, Vector2(0.0, -Ajustes.ALTURA_DA_TORRE / 2.0), Vector2(Ajustes.LARGURA_DA_TORRE, Ajustes.ALTURA_DA_TORRE))
	if elite:
		_visual.scale *= Ajustes.ESCALA_DA_ELITE
		EstiloToon.aplicar(_visual, InimigoVoador.COR_DO_OURO, Ajustes.ESPESSURA_DO_CONTORNO * 2.5)
		(_cheio as MeshInstance3D).material_override = _material_dourado()
	else:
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
	_travar_a_mira()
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
	var dx := _alvo().x - global_position.x
	var alvo := (PI / 2.0) * signf(dx) if absf(dx) > 0.05 else _visual.rotation.y
	if com_escudo:
		_visual.rotation.y = move_toward(_visual.rotation.y, alvo, Ajustes.GIRO_DO_GUARDA_COM_ESCUDO * delta)
	else:
		_visual.rotation.y = lerpf(_visual.rotation.y, alvo, 1.0 - exp(-8.0 * delta))
	_virado = signf(sin(_visual.rotation.y))


## Ícaro perto, na luz e sem nada que faça sombra no caminho da flecha até o peito dele (ou o
## boneco de cera perto, na luz ou na sombra).
func enxerga() -> bool:
	if _icaro == null or _luz == null:
		return false
	var olho := global_position + OLHO
	var alvo := _alvo()
	if olho.distance_to(alvo) > _alcance():
		return false
	if _isca() == null and (_icaro.caido or _luz.esconde_dos_inimigos(_icaro.centro())):
		return false
	if Solido.no_caminho(get_world_3d(), olho, alvo) != null:   # a torre não faz sombra, mas para a flecha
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
			var dracmas := TiposDeInimigo.dracmas(tipo, elite)
			Partida.ganhar_dracmas(dracmas)
			Sons.tocar("dracmas")
			Efeitos.numero_flutuante(global_position + OLHO + Vector3(0.0, 0.6, 0.0), "+%d" % dracmas, InimigoVoador.COR_DO_OURO)
			if Ajustes.ESTOURO_DO_INIMIGO:
				Efeitos.estouro(global_position + OLHO, COR_DO_ESTOURO, 30, 6.0)
				Efeitos.anel(global_position + OLHO, Color(1.0, 1.0, 1.0, 0.9), 2.0)
			Efeitos.hit_stop()
			queue_free()


func _alcance() -> float:
	return Ajustes.ALCANCE_DO_GUARDA_EM_TORRE if tipo == "guarda_em_torre" else Ajustes.ALCANCE_DO_GUARDA


func _isca() -> Node3D:
	return Alvo.isca_perto(get_tree(), global_position, _alcance())


## Para onde a mira vai: o boneco de cera perto ou o peito de Ícaro.
func _alvo() -> Vector3:
	var isca := _isca()
	return isca.global_position + Vector3(0.0, 0.9, 0.0) if isca != null else _icaro.peito()


## Guarda o ponto quando a mira trava e esquece quando ela volta a seguir.
func _travar_a_mira() -> void:
	if not mira.travada():
		_ponto_travado = null
	elif _ponto_travado == null:
		_ponto_travado = _ponto_previsto(global_position + OLHO)


## Depois de travada, a flecha vai ao ponto guardado.
func _para_onde_atirar(saida: Vector3) -> Vector3:
	return _ponto_travado if _ponto_travado != null else _ponto_previsto(saida)


## O boneco de cera fica parado; Ícaro, a flecha mira onde ele vai estar (G-029), contando também o
## que falta da trava.
func _ponto_previsto(saida: Vector3) -> Vector3:
	if _isca() != null:
		return _alvo()
	var adiante := _alvo() + _icaro.velocity * Ajustes.TRAVA_DA_MIRA * Ajustes.ANTECIPACAO_DA_MIRA
	return MiraDoGuarda.ponto_previsto(saida, adiante, _icaro.velocity, Ajustes.VELOCIDADE_DA_FLECHA_INIMIGA, Ajustes.ANTECIPACAO_DA_MIRA)


func _material_dourado() -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = InimigoVoador.COR_DO_OURO
	return material


func _atirar() -> void:
	var saida := global_position + OLHO
	var flecha: FlechaInimiga = CENA_DA_FLECHA.instantiate()
	get_parent().add_child(flecha)
	flecha.lancar(saida, (_para_onde_atirar(saida) - saida).normalized())
	Sons.tocar("flecha_inimiga")
	_animacao.play("holding-right-shoot", 0.05)


## Pisca a cada flechada: some e volta algumas vezes por TEMPO_DO_PISCAR_DO_INIMIGO.
func _piscar(delta: float) -> void:
	if _piscando <= 0.0:
		return
	_piscando -= delta
	_visual.visible = _piscando <= 0.0 or fmod(_piscando, 0.1) < 0.05


## A linha vermelha da mira, do arco até onde a flecha vai, cada vez mais forte até o disparo.
func _mostrar_mira() -> void:
	_mira.visible = mira.estado == MiraDoGuarda.Estado.MIRANDO and Ajustes.MIRA_ANUNCIADA
	if not _mira.visible:
		return
	var de := global_position + OLHO
	var ate := _para_onde_atirar(de)   # o aviso mostra o caminho de verdade da flecha
	var comprimento := de.distance_to(ate)
	_mira.global_position = (de + ate) / 2.0
	_mira.global_basis = Basis(Quaternion(Vector3.UP, (ate - de).normalized())).scaled(Vector3(1.0, comprimento, 1.0))
	var piscar := 0.5 + 0.5 * sin(Time.get_ticks_msec() * 0.03)
	_material_da_mira.albedo_color = Color(1.0, 0.15, 0.1, lerpf(0.25, 0.9, mira.progresso()) * (0.7 + 0.3 * piscar))
