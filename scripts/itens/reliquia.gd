class_name Reliquia
extends Area3D
## Relíquia de Dédalo (G-028, docs/REWORK.md): gira e brilha no fim de um caminho lateral ou no
## alto de um desafio. Pegar guarda a relíquia entre partidas (Partida.achar_reliquia).
## Com desafio ([y do começo, y do fim]): a relíquia fica selada (translúcida) e só abre se Ícaro
## subir do começo ao fim sem levar golpe; um golpe no caminho quebra o selo de vez nesta partida.

const MODELOS := {
	"cidade": preload("res://assets/models/subida/reliquia_compasso.glb"),
	"subida": preload("res://assets/models/subida/reliquia_esquadro.glb"),
	"nuvens": preload("res://assets/models/subida/reliquia_pena_de_bronze.glb"),
}
const COR := Color(1.0, 0.82, 0.3)

var id := "cidade"
var desafio: Array = []   ## [y do começo, y do fim] ou []
var regra: DesafioSemGolpe   ## a regra do desafio (null sem desafio)
var _pega := false
var _tempo := 0.0
var _visual: Node3D


func _ready() -> void:
	_visual = MODELOS[id].instantiate()
	_visual.name = "Visual"
	_visual.scale = Vector3.ONE * 1.6
	add_child(_visual)
	EstiloToon.aplicar(_visual, Color(0.45, 0.28, 0.05), Ajustes.ESPESSURA_DO_CONTORNO * 1.5)
	body_entered.connect(_ao_encostar)
	if not desafio.is_empty():
		regra = DesafioSemGolpe.new(desafio[0], desafio[1])
		Partida.pena_perdida.connect(_ao_levar_golpe)
	_selar(not desafio.is_empty())


func _process(delta: float) -> void:
	_tempo += delta
	_visual.rotation.y += delta * 1.8
	_visual.position.y = 0.2 + sin(_tempo * 2.5) * 0.15
	var icaro := get_tree().get_first_node_in_group("icaro") as Node3D
	if regra != null and icaro != null and regra.subiu(icaro.global_position.y):
		match regra.estado:
			DesafioSemGolpe.Estado.EM_CURSO:
				Partida.desafio_comecou.emit()
			DesafioSemGolpe.Estado.VENCIDO:
				Sons.tocar("desafio_vencido")
				Efeitos.anel(global_position + Vector3(0.0, 0.5, 0.0), COR, 2.5)
				_selar(false)


func _ao_levar_golpe() -> void:
	if not regra.golpe():
		return
	Sons.tocar("desafio_perdido")
	Partida.desafio_perdido.emit()
	Efeitos.estilhacos(global_position + Vector3(0.0, 0.5, 0.0), COR)
	queue_free()


func _selar(selada: bool) -> void:
	set_deferred("monitoring", not selada)
	for malha in _visual.find_children("*", "MeshInstance3D", true, false):
		(malha as MeshInstance3D).transparency = 0.7 if selada else 0.0


func _ao_encostar(corpo: Node3D) -> void:
	if _pega or not corpo is Icaro:
		return
	_pega = true
	Partida.achar_reliquia(id)
	Sons.tocar("reliquia")
	Efeitos.estouro(global_position + Vector3(0.0, 0.5, 0.0), COR, 40, 6.0)
	Efeitos.anel(global_position + Vector3(0.0, 0.5, 0.0), COR, 3.5)
	queue_free()
