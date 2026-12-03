class_name CorrenteDeVento
extends Area3D
## Corrente de vento (Subida, G-028): uma coluna de ar que empurra Ícaro para cima enquanto ele
## está dentro dela. Ajuda, nunca é exigida (a regra de alcance não conta com ela). A base fica
## na posição do nó; sobe `altura` metros. Desenho (2026-11-17): a linguagem da ventania, riscos
## brancos longos e finos correndo no sentido do vento (para cima), sem a coluna translúcida.
## A quantidade, a vida e a velocidade mínima dos riscos são as de antes: as partículas usam o
## sorteio global, e mudá-las mudaria a subida.

var altura := 7.0
var _dentro := false


func _ready() -> void:
	var forma := ($Colisao.shape as BoxShape3D).duplicate() as BoxShape3D
	forma.size = Vector3(Ajustes.LARGURA_DA_CORRENTE, altura, 1.5)
	$Colisao.shape = forma
	$Colisao.position.y = altura / 2.0
	_riscos_em_shader()
	var particulas := $Particulas as CPUParticles3D
	particulas.color = Color(Paleta.LUZ_DO_AVISO, 0.8)   # a cor não mexe no sorteio
	particulas.emission_box_extents = Vector3(Ajustes.LARGURA_DA_CORRENTE / 2.0, 0.1, 0.3)
	particulas.lifetime = altura / particulas.initial_velocity_min


func _physics_process(_delta: float) -> void:
	var icaro: Icaro = null
	for corpo in get_overlapping_bodies():
		if corpo is Icaro:
			icaro = corpo
	if icaro != null:
		icaro.subir_no_vento(Ajustes.FORCA_DA_CORRENTE)
		if not _dentro:
			Sons.tocar("corrente_de_vento")
	_dentro = icaro != null


## Os riscos a mais, em shader (sem sorteio na CPU), para a corrente ler cheia como a ventania.
func _riscos_em_shader() -> void:
	var riscos := MeshInstance3D.new()
	riscos.name = "Riscos"
	var malha := QuadMesh.new()
	malha.size = Vector2(Ajustes.LARGURA_DA_CORRENTE, altura)
	riscos.mesh = malha
	riscos.position = Vector3(0.0, altura / 2.0, 0.5)
	riscos.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var material := ShaderMaterial.new()
	material.shader = preload("res://assets/shaders/riscos_de_vento.gdshader")
	material.set_shader_parameter("tamanho", malha.size)
	material.set_shader_parameter("cor", Color(Paleta.LUZ_DO_AVISO, 1.0))
	riscos.material_override = material
	add_child(riscos)
