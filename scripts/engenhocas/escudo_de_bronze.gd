class_name EscudoDeBronze
extends Node3D
## Escudo de bronze (engenhoca, docs/REWORK.md): Ícaro ergue um escudo acima da cabeça por
## DURACAO_DO_ESCUDO_DE_BRONZE segundos. É cobertura portátil: abriga do raio de Zeus e tapa a
## visão de quem está acima; na batalha do chefe, faz sombra contra a luz do Sol (G-030, G-038).
## Fica preso a Ícaro.

var _restante := Ajustes.DURACAO_DO_ESCUDO_DE_BRONZE


func _ready() -> void:
	EstiloToon.aplicar($Visual)
	Cobertura.anexar(self, Vector2.ZERO, Vector2(Ajustes.LARGURA_DO_ESCUDO_DE_BRONZE, 0.2))
	scale = Vector3(0.2, 0.2, 0.2)
	create_tween().tween_property(self, "scale", Vector3.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Posição sobre Ícaro: acima da cabeça; no chefe, deslocado para o lado do Sol, para a sombra
## cair no corpo (na subida o rumo é reto para cima).
func posicionar(rumo_ao_sol: Vector3) -> void:
	var subida := Ajustes.ALTURA_DO_ESCUDO_DE_BRONZE - 0.8
	position = Vector3(rumo_ao_sol.x / rumo_ao_sol.y * subida, Ajustes.ALTURA_DO_ESCUDO_DE_BRONZE, 0.0)
	# Só o desenho inclina para o Sol: a caixa da cobertura fica reta, igual à do teste.
	$Visual.rotation.z = -atan2(rumo_ao_sol.x, rumo_ao_sol.y)


func _process(delta: float) -> void:
	_restante -= delta
	$Visual.visible = _restante > 1.0 or fmod(_restante * 8.0, 2.0) < 1.0
	if _restante <= 0.0:
		queue_free()
