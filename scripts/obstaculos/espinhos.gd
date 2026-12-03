class_name Espinhos
extends Area3D
## Espinhos de bronze (Cidade, G-028): encostar é um golpe, como um inimigo (empurra para baixo e
## deixa Ícaro invulnerável por um instante). Um golpe por encontro.

var largura := 1.6
var _encostado := false


func _ready() -> void:
	EstiloToon.aplicar($Visual)
	$Visual.scale.x = largura / 1.6
	var forma := ($Colisao.shape as BoxShape3D).duplicate() as BoxShape3D
	forma.size.x = largura - 0.2
	$Colisao.shape = forma


func _physics_process(_delta: float) -> void:
	var icaro: Icaro = null
	for corpo in get_overlapping_bodies():
		if corpo is Icaro:
			icaro = corpo
	if icaro != null and not _encostado:
		Sons.tocar("espinhos")
		icaro.inimigo_encostou()
	_encostado = icaro != null
