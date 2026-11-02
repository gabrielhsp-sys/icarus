class_name MolaPortatil
extends PlataformaPulaPula
## Mola portátil (engenhoca, G-028): uma plataforma pula-pula que Ícaro põe embaixo dos pés e que
## dura DURACAO_DA_MOLA segundos. Não é segura (o fio não volta para ela).


func _ready() -> void:
	largura = Ajustes.LARGURA_DA_MOLA
	super._ready()
	get_tree().create_timer(Ajustes.DURACAO_DA_MOLA).timeout.connect(_sumir)


func segura() -> bool:
	return false


func _sumir() -> void:
	$Colisao.set_deferred("disabled", true)
	$FazSombra.desligar()
	Efeitos.poeira(global_position, Color(0.75, 0.5, 0.2, 0.8))
	var some := create_tween()
	some.tween_property($Visual, "scale", Vector3(0.1, 0.1, 0.1), 0.25)
	await some.finished
	queue_free()
