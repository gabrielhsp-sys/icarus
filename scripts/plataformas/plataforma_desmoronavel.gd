class_name PlataformaDesmoronavel
extends Plataforma
## Coluna grega que desmorona (Cidade, G-028): pisada, treme por TEMPO_PARA_DESMORONAR (dá
## tempo de correr e pular da borda, diferente da instável) e cai em pedaços. Não volta.

const COR_DOS_PEDACOS := Color(0.93, 0.89, 0.8)

var _pisada := false
var _tremendo := 0.0


func segura() -> bool:
	return false


func _quando_pisada() -> void:
	if _pisada:
		return
	_pisada = true
	_tremendo = Ajustes.TEMPO_PARA_DESMORONAR
	Sons.tocar("coluna_rachando")


func _process(delta: float) -> void:
	if _tremendo <= 0.0:
		return
	_tremendo -= delta
	var forca := 1.0 - _tremendo / Ajustes.TEMPO_PARA_DESMORONAR
	$Visual.position.x = randf_range(-1.0, 1.0) * Ajustes.TREMIDA_DA_INSTAVEL * (0.5 + forca)
	if _tremendo <= 0.0:
		_desmoronar()


func _desmoronar() -> void:
	Sons.tocar("coluna_desmoronando")
	$Colisao.set_deferred("disabled", true)
	$Cobertura.desligar()
	Efeitos.estilhacos(global_position + Vector3(0.0, -0.4, 0.0), COR_DOS_PEDACOS)
	Efeitos.tremer(Ajustes.TRAUMA_NA_QUEBRA)
	var queda := create_tween().set_parallel()
	queda.tween_property($Visual, "position:y", -6.0, 0.9).as_relative().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	queda.tween_property($Visual, "rotation:z", randf_range(-0.6, 0.6), 0.9)
	await queda.finished
	queue_free()
