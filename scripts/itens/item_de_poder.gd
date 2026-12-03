class_name ItemDePoder
extends Area3D
## Item de poder (G-017). O item é 2D: um medalhão plano, de frente para a câmera, no estilo de
## cerâmica (G-031): aro na cor do poder e uma figura negra que diz qual é (asa = velocidade,
## setas para cima = pulo alto, escudo = escudo). Desenhado por shader, sem textura.

const SHADER := preload("res://assets/shaders/medalhao.gdshader")
const CORES := {
	Poderes.Tipo.VELOCIDADE: Paleta.EGEU_CLARO,
	Poderes.Tipo.PULO_ALTO: Paleta.OLIVA,
	Poderes.Tipo.ESCUDO: Paleta.DOURADO,
}
const SIMBOLOS := {Poderes.Tipo.VELOCIDADE: 0, Poderes.Tipo.PULO_ALTO: 1, Poderes.Tipo.ESCUDO: 2}

@export var tipo := Poderes.Tipo.VELOCIDADE

var _altura_inicial := 0.0
var _tempo := 0.0

@onready var _visual: Node3D = $Visual


func _ready() -> void:
	_altura_inicial = _visual.position.y
	body_entered.connect(_ao_encostar)
	var forma := _visual as MeshInstance3D
	if forma != null:
		var material := ShaderMaterial.new()
		material.shader = SHADER
		material.set_shader_parameter("simbolo", SIMBOLOS.get(tipo, 0))
		material.set_shader_parameter("fundo", Paleta.TERRACOTA_CLARA)
		material.set_shader_parameter("aro", CORES.get(tipo, Paleta.DOURADO))
		material.set_shader_parameter("tinta", Paleta.FIGURA_NEGRA)
		forma.material_override = material


func _process(delta: float) -> void:
	_tempo += delta
	_visual.position.y = _altura_inicial + sin(_tempo * 3.0) * 0.15


func _ao_encostar(corpo: Node3D) -> void:
	if corpo is Icaro:
		corpo.pegar_poder(tipo)
		if Ajustes.POP_NA_COLETA:
			Efeitos.estouro(global_position, CORES.get(tipo, Color.WHITE), 18, 3.5)
			Efeitos.anel(global_position, Color(CORES.get(tipo, Color.WHITE), 0.9), 2.2)
		queue_free()
