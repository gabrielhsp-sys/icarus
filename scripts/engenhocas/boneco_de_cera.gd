class_name BonecoDeCera
extends Node3D
## Boneco de cera (engenhoca, G-028): uma isca com a cara de Ícaro, deixada onde ele está. Por
## DURACAO_DO_BONECO segundos os inimigos perto (Alvo, grupo "isca") miram e atacam o boneco;
## depois ele derrete.


func _ready() -> void:
	add_to_group(Alvo.GRUPO_DA_ISCA)
	EstiloToon.aplicar($Visual)
	get_tree().create_timer(Ajustes.DURACAO_DO_BONECO).timeout.connect(_derreter)


func _derreter() -> void:
	remove_from_group(Alvo.GRUPO_DA_ISCA)
	Efeitos.poeira(global_position, Color(Paleta.DOURADO_CLARO, 0.9))
	var derrete := create_tween()
	derrete.tween_property($Visual, "scale", Vector3(1.3, 0.05, 1.3), 0.6)
	await derrete.finished
	queue_free()
