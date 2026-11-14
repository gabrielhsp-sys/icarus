class_name LancaDeLuz
extends Area3D
## Lança de luz do chefe Sol: voa reto, para no que é sólido (plataformas e colunas são
## cobertura) e, se acerta Ícaro, é um golpe de luz (o poder escudo não segura; não empurra).
## Montada por código; sempre anunciada antes por um AvisoDeAtaque (quem lança é AtaquesDoSol).

const COMPRIMENTO := 1.3
const PONTA := 0.5

var _direcao := Vector3.DOWN
var _vida := 0.0


static func criar() -> LancaDeLuz:
	var lanca := LancaDeLuz.new()
	lanca.collision_layer = 0
	lanca.collision_mask = 1     # Ícaro
	lanca.monitorable = false
	var colisao := CollisionShape3D.new()
	var forma := BoxShape3D.new()
	forma.size = Vector3(COMPRIMENTO * 0.7, 0.22, 0.6)
	colisao.shape = forma
	lanca.add_child(colisao)
	var visual := MeshInstance3D.new()
	var malha := PrismMesh.new()
	malha.size = Vector3(0.26, COMPRIMENTO, 0.08)
	visual.mesh = malha
	visual.rotation.z = -PI / 2.0   # a ponta do prisma olha para +x, que é para onde a lança voa
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Paleta.DOURADO_CLARO
	visual.material_override = material
	visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	lanca.add_child(visual)
	return lanca


func lancar(saida: Vector3, direcao: Vector3) -> void:
	global_position = saida
	_direcao = direcao
	rotation.z = atan2(direcao.y, direcao.x)


func _ready() -> void:
	body_entered.connect(_ao_tocar)


func _physics_process(delta: float) -> void:
	var passo := _direcao * Ajustes.VELOCIDADE_DA_LANCA_DE_LUZ * delta
	var batida: Variant = Solido.no_caminho(get_world_3d(), global_position, global_position + passo + _direcao * PONTA)
	if batida != null:
		Efeitos.poeira(batida, Paleta.DOURADO_CLARO)
		queue_free()
		return
	position += passo
	_vida += delta
	if _vida > Ajustes.DURACAO_DA_LANCA_DE_LUZ:
		queue_free()


func _ao_tocar(corpo: Node3D) -> void:
	if corpo is Icaro:
		corpo.luz_acertou()
		set_deferred("monitoring", false)
		queue_free()
