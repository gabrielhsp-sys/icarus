class_name FlechaInimiga
extends Area3D
## Flecha de um guarda de Minos: reta; em Ícaro é um golpe (o poder escudo absorve); numa
## plataforma, para e some.

var _direcao := Vector3.RIGHT
var _vida := 0.0


func lancar(saida: Vector3, direcao: Vector3) -> void:
	global_position = saida
	_direcao = direcao
	rotation.z = atan2(direcao.y, direcao.x)


func _ready() -> void:
	body_entered.connect(_ao_tocar)
	EstiloToon.aplicar($Visual)


func _physics_process(delta: float) -> void:
	position += _direcao * Ajustes.VELOCIDADE_DA_FLECHA_INIMIGA * delta
	_vida += delta
	if _vida > Ajustes.DURACAO_DA_FLECHA_INIMIGA:
		queue_free()


func _ao_tocar(corpo: Node3D) -> void:
	if corpo is Icaro:
		corpo.inimigo_encostou()
	elif not corpo is Plataforma:
		return
	set_deferred("monitoring", false)
	queue_free()
