class_name PlataformaNuvem
extends Plataforma
## Nuvem que some depois de pisada (Nuvens e Céu, G-028): desbota por TEMPO_DA_NUVEM, some (sem
## colisão e sem sombra) e volta depois de TEMPO_PARA_A_NUVEM_VOLTAR.

var _sumindo := false


func segura() -> bool:
	return false


func _quando_pisada() -> void:
	if _sumindo:
		return
	_sumindo = true
	Sons.tocar("nuvem_sumindo")
	var some := create_tween()
	some.tween_property($Visual, "scale", Vector3($Visual.scale.x * 0.85, 0.6, 0.85), Ajustes.TEMPO_DA_NUVEM)
	await some.finished
	$Colisao.set_deferred("disabled", true)
	$FazSombra.desligar()
	$Visual.visible = false
	Efeitos.poeira(global_position, Color(1.0, 1.0, 1.0, 0.8))
	await get_tree().create_timer(Ajustes.TEMPO_PARA_A_NUVEM_VOLTAR).timeout
	if not is_inside_tree():
		return
	$Colisao.set_deferred("disabled", false)
	$FazSombra.ligada = true
	$FazSombra.visible = true
	$Visual.visible = true
	$Visual.scale = Vector3($Visual.scale.x / 0.85, 1.0, 1.0)
	_sumindo = false
