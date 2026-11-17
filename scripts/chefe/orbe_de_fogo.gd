class_name OrbeDeFogo
extends Area3D
## Orbe de fogo do chefe Sol: nasce perto do Sol (um instante parado, crescendo: é o aviso),
## depois persegue Ícaro devagar por alguns segundos e some. Encostar é um golpe; uma flecha o
## apaga. Montado por código (quem cria é AtaquesDoSol).

var _idade := 0.0
var _icaro: Icaro
var _visual: Cometa
var _fio: AvisoDeAtaque   ## o aviso: um fio branco curto apontando para Ícaro enquanto o orbe nasce
var _encostou := false


static func criar() -> OrbeDeFogo:
	var orbe := OrbeDeFogo.new()
	orbe.collision_layer = 4     # inimigos: as flechas de Ícaro acham
	orbe.collision_mask = 1      # Ícaro
	var colisao := CollisionShape3D.new()
	var forma := SphereShape3D.new()
	forma.radius = 0.42
	colisao.shape = forma
	orbe.add_child(colisao)
	# decisão H: cometa (núcleo branco → laranja → borda transparente, rastro e brasas)
	orbe._visual = Cometa.criar(0.42, 2.0)
	orbe._fio = AvisoDeAtaque.new()
	orbe.add_child(orbe._fio)
	orbe.add_child(orbe._visual)
	return orbe


func _ready() -> void:
	add_to_group(Inimigo.GRUPO)
	_visual.scale = Vector3.ONE * 0.2


## Ainda nascendo (o aviso): não persegue nem fere.
func nascendo() -> bool:
	return _idade < Ajustes.TEMPO_DO_AVISO_DO_ORBE


func _physics_process(delta: float) -> void:
	_idade += delta
	if _icaro == null:
		_icaro = get_tree().get_first_node_in_group("icaro") as Icaro
	if _icaro != null:
		_visual.apontar(_icaro.centro() - global_position)   # o rastro fica para trás de onde vai
	if nascendo():
		var nasce := _idade / Ajustes.TEMPO_DO_AVISO_DO_ORBE
		_visual.scale = Vector3.ONE * lerpf(0.2, 1.0, nasce)
		_visual.definir_forca(lerpf(0.35, 1.0, nasce))
		if _icaro != null:
			var rumo := (_icaro.centro() - global_position).normalized()
			_fio.mostrar(global_position + rumo * 0.5, global_position + rumo * 3.0, nasce, true)
		return
	_fio.esconder()
	_visual.definir_forca(1.0)
	_visual.scale = Vector3.ONE * (1.0 + 0.08 * sin(_idade * 9.0))
	if _idade > Ajustes.TEMPO_DO_AVISO_DO_ORBE + Ajustes.DURACAO_DO_ORBE or not Partida.em_andamento:
		_apagar()
		return
	if _icaro == null or _icaro.caido:
		return
	global_position = global_position.move_toward(_icaro.centro(), Ajustes.VELOCIDADE_DO_ORBE * delta)
	for corpo in get_overlapping_bodies():
		if corpo is Icaro and not _encostou:
			_encostou = true
			corpo.inimigo_encostou()
			_apagar()


## Uma flecha de Ícaro o apaga.
func atingido(_direcao := Vector3.ZERO) -> void:
	if nascendo():
		return
	Sons.tocar("acerto")
	_apagar()


func _apagar() -> void:
	if is_queued_for_deletion():
		return
	Efeitos.estouro(global_position, Paleta.BRASA, 16, 3.5)
	queue_free()
