class_name NuvemDeSombra
extends Node3D
## Nuvem de Poseidon (bênção): aparece acima de Ícaro quando ele leva um golpe e fica por
## DURACAO_DA_NUVEM_DE_POSEIDON segundos. Não colide. É cobertura: abriga do raio de Zeus e tapa a
## visão de quem está acima; na batalha do chefe, faz sombra contra a luz do Sol (G-030, G-038).

var _restante := Ajustes.DURACAO_DA_NUVEM_DE_POSEIDON


func _ready() -> void:
	EstiloToon.aplicar($Visual)
	Cobertura.anexar(self, Vector2.ZERO, Vector2(Ajustes.LARGURA_DA_NUVEM_DE_POSEIDON, 0.8))
	$Visual.scale = Vector3(0.1, 0.1, 0.1)
	create_tween().tween_property($Visual, "scale", Vector3.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _process(delta: float) -> void:
	_restante -= delta
	$Visual.position.y = sin(_restante * 2.0) * 0.08
	if _restante < 0.6:
		$Visual.scale = Vector3.ONE * maxf(0.05, _restante / 0.6)
	if _restante <= 0.0:
		queue_free()
