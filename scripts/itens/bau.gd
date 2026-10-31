class_name Bau
extends Area3D
## Baú de Dédalo (docs/REWORK.md): em cima de uma plataforma de Creta. Ao encostar, abre e dá uma
## engenhoca que Ícaro ainda não tem, no primeiro espaço livre (Q, depois E). Com as duas,
## PROPOSTA (falta decisão de Gabriel): repõe uma pena.

var _aberto := false

@onready var _visual: Node3D = $Visual
@onready var _tampa: Node3D = $Visual/Tampa


func _ready() -> void:
	EstiloToon.aplicar(_visual)
	body_entered.connect(_ao_encostar)


func _ao_encostar(corpo: Node3D) -> void:
	if _aberto or not corpo is Icaro:
		return
	_aberto = true
	set_deferred("monitoring", false)
	Sons.tocar("bau")
	var abrir := create_tween()
	abrir.tween_property(_tampa, "rotation:x", -1.9, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	Efeitos.estouro(global_position + Vector3(0.0, 0.7, 0.0), Color(1.0, 0.8, 0.3), 24, 4.0)
	var faltando := Partida.engenhocas.faltando()
	if faltando.is_empty():
		Partida.repor_pena()
		return
	var tipo: Engenhocas.Tipo = faltando[randi_range(0, faltando.size() - 1)]
	var espaco := Partida.engenhocas.receber(tipo)
	Partida.engenhoca_recebida.emit(tipo, espaco)
	Efeitos.numero_flutuante(global_position + Vector3(0.0, 1.6, 0.5), Textos.NOMES_DAS_ENGENHOCAS[tipo], Color(1.0, 0.85, 0.4))
