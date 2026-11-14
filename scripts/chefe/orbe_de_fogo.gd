class_name OrbeDeFogo
extends Area3D
## Orbe de fogo do chefe Sol: nasce perto do Sol (um instante parado, crescendo: é o aviso),
## depois persegue Ícaro devagar por alguns segundos e some. Encostar é um golpe; uma flecha o
## apaga. Montado por código (quem cria é AtaquesDoSol).

var _idade := 0.0
var _icaro: Icaro
var _visual: MeshInstance3D
var _encostou := false


static func criar() -> OrbeDeFogo:
	var orbe := OrbeDeFogo.new()
	orbe.collision_layer = 4     # inimigos: as flechas de Ícaro acham
	orbe.collision_mask = 1      # Ícaro
	var colisao := CollisionShape3D.new()
	var forma := SphereShape3D.new()
	forma.radius = 0.42
	colisao.shape = forma
	orbe.add_child(colisao)
	orbe._visual = MeshInstance3D.new()
	var malha := SphereMesh.new()
	malha.radius = 0.42
	malha.height = 0.84
	malha.radial_segments = 10
	malha.rings = 5
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Paleta.BRASA
	malha.material = material
	orbe._visual.mesh = malha
	orbe._visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var miolo := MeshInstance3D.new()
	var malha_do_miolo := SphereMesh.new()
	malha_do_miolo.radius = 0.24
	malha_do_miolo.height = 0.48
	malha_do_miolo.radial_segments = 8
	malha_do_miolo.rings = 4
	var claro := StandardMaterial3D.new()
	claro.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	claro.albedo_color = Paleta.DOURADO_CLARO
	malha_do_miolo.material = claro
	miolo.mesh = malha_do_miolo
	miolo.position.z = 0.25
	miolo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	orbe._visual.add_child(miolo)
	orbe.add_child(orbe._visual)
	return orbe


func _ready() -> void:
	add_to_group(Inimigo.GRUPO)
	_visual.scale = Vector3.ONE * 0.2


## Ainda nascendo (o aviso): não persegue nem fere.
func nascendo() -> bool:
	return _idade < Ajustes.TEMPO_DO_AVISO_DO_ORBE


func _physics_process(delta: float) -> void:
	_idade += delta
	if _icaro == null:
		_icaro = get_tree().get_first_node_in_group("icaro") as Icaro
	if nascendo():
		_visual.scale = Vector3.ONE * lerpf(0.2, 1.0, _idade / Ajustes.TEMPO_DO_AVISO_DO_ORBE)
		return
	_visual.scale = Vector3.ONE * (1.0 + 0.08 * sin(_idade * 9.0))
	if _idade > Ajustes.TEMPO_DO_AVISO_DO_ORBE + Ajustes.DURACAO_DO_ORBE or not Partida.em_andamento:
		_apagar()
		return
	if _icaro == null or _icaro.caido:
		return
	global_position = global_position.move_toward(_icaro.centro(), Ajustes.VELOCIDADE_DO_ORBE * delta)
	for corpo in get_overlapping_bodies():
		if corpo is Icaro and not _encostou:
			_encostou = true
			corpo.inimigo_encostou()
			_apagar()


## Uma flecha de Ícaro o apaga.
func atingido(_direcao := Vector3.ZERO) -> void:
	if nascendo():
		return
	Sons.tocar("acerto")
	_apagar()


func _apagar() -> void:
	if is_queued_for_deletion():
		return
	Efeitos.estouro(global_position, Paleta.BRASA, 16, 3.5)
	queue_free()
