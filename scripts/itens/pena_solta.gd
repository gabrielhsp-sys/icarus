class_name PenaSolta
extends Area3D
## Pena solta no caminho (docs/REWORK.md): ao encostar, repõe uma pena de Ícaro. Com as penas
## cheias, fica onde está.

var _tempo := 0.0

@onready var _visual: MeshInstance3D = $Visual


func _ready() -> void:
	_tempo = randf() * TAU
	_visual.mesh = FormaDePena.malha(FormaDePena.COR_DA_PENA, 0.6)
	if Ajustes.HALO_NA_PENA:
		_por_o_halo()
	body_entered.connect(_ao_encostar)


## Um halo escuro e macio atrás da pena (2026-11-27, auditoria de interface): a pena creme sumia no
## céu claro; com ele, ela se separa de qualquer fundo (e continua creme, longe do dourado da dracma).
func _por_o_halo() -> void:
	var degrade := Gradient.new()
	degrade.set_color(0, Color(Paleta.TERRACOTA_ESCURA, 0.55))
	degrade.set_color(1, Color(Paleta.TERRACOTA_ESCURA, 0.0))
	var textura := GradientTexture2D.new()
	textura.gradient = degrade
	textura.fill = GradientTexture2D.FILL_RADIAL
	textura.fill_from = Vector2(0.5, 0.5)
	textura.fill_to = Vector2(0.5, 0.0)
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_texture = textura
	material.disable_fog = true
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * Ajustes.HALO_DA_PENA
	var halo := MeshInstance3D.new()
	halo.name = "Halo"
	halo.mesh = quad
	halo.material_override = material
	halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	halo.position = Vector3(0.0, 0.0, -0.15)
	add_child(halo)


func _process(delta: float) -> void:
	_tempo += delta
	_visual.position.y = sin(_tempo * 2.0) * 0.18
	_visual.rotation.z = -0.5 + sin(_tempo * 1.3) * 0.25
	_visual.rotation.y = sin(_tempo * 1.7) * 0.6
	# Penas cheias: a pena espera; quando Ícaro perder uma, ainda dá para pegar.
	if monitoring:
		for corpo in get_overlapping_bodies():
			_ao_encostar(corpo)


func _ao_encostar(corpo: Node3D) -> void:
	if not corpo is Icaro or not Partida.repor_pena():
		return
	_coletada()


## A pena voltou para Ícaro: som, "+1", estouro, e some.
func _coletada() -> void:
	Sons.tocar("pena_reposta")
	Efeitos.numero_flutuante(global_position + Vector3(0.0, 0.8, 0.5), "+1", Paleta.DOURADO_CLARO)
	if Ajustes.POP_NA_COLETA:
		Efeitos.estouro(global_position, FormaDePena.COR_DA_PENA, 14, 3.0)
		Efeitos.anel(global_position, Color(Paleta.CREME, 0.9), 2.0)
	set_deferred("monitoring", false)
	queue_free()
