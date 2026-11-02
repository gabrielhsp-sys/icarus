class_name CorrenteDeVento
extends Area3D
## Corrente de vento (Subida, G-028): uma coluna de ar que empurra Ícaro para cima enquanto ele
## está dentro dela. Ajuda, nunca é exigida (a regra de alcance não conta com ela). A base fica
## na posição do nó; sobe `altura` metros.

var altura := 7.0
var _dentro := false


func _ready() -> void:
	var forma := ($Colisao.shape as BoxShape3D).duplicate() as BoxShape3D
	forma.size = Vector3(Ajustes.LARGURA_DA_CORRENTE, altura, 1.5)
	$Colisao.shape = forma
	$Colisao.position.y = altura / 2.0
	var coluna := $Coluna as MeshInstance3D
	(coluna.mesh as QuadMesh).size = Vector2(Ajustes.LARGURA_DA_CORRENTE, altura)
	coluna.position.y = altura / 2.0
	var particulas := $Particulas as CPUParticles3D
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
