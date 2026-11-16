class_name Cometa
extends MeshInstance3D
## O desenho da bola de fogo (decisão H de 2026-11-16): um cometa de cabeça branca → laranja →
## borda transparente, rastro e brasas, em shader (cometa.gdshader). A cabeça fica na origem do nó
## e o rastro sai para −x local: quem voa para `direcao` chama apontar(direcao). Sem partículas
## na CPU: nada aqui mexe no sorteio do jogo (a subida não muda).

const SHADER := preload("res://assets/shaders/cometa.gdshader")

var _material: ShaderMaterial
var _raio: float


static func criar(raio: float, comprimento: float) -> Cometa:
	var cometa := Cometa.new()
	cometa._raio = raio
	var quadrado := QuadMesh.new()
	var tamanho := Vector2(comprimento, raio * 2.6)
	quadrado.size = tamanho
	# a cabeça na origem: a malha vai para trás dela
	quadrado.center_offset = Vector3(-(tamanho.x * 0.5 - raio * 1.25), 0.0, 0.0)
	cometa.mesh = quadrado
	cometa.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cometa._material = ShaderMaterial.new()
	cometa._material.shader = SHADER
	cometa._material.render_priority = 1
	cometa._material.set_shader_parameter("nucleo", Color(Paleta.LUZ_DO_AVISO, 1.0))
	cometa._material.set_shader_parameter("fogo", Color(Paleta.BRASA, 1.0))
	cometa._material.set_shader_parameter("borda", Color(Paleta.VERMELHAO, 1.0))
	cometa._material.set_shader_parameter("tamanho", tamanho)
	cometa._material.set_shader_parameter("raio", raio)
	cometa._material.set_shader_parameter("semente", float(cometa.get_instance_id() % 97) / 97.0)
	cometa.material_override = cometa._material
	return cometa


## Vira o rastro para trás de `direcao` (no plano do jogo).
func apontar(direcao: Vector3) -> void:
	if direcao.length_squared() > 0.0001:
		rotation = Vector3(0.0, 0.0, atan2(direcao.y, direcao.x))


## 0 a 1: o orbe nascendo vai aparecendo.
func definir_forca(valor: float) -> void:
	_material.set_shader_parameter("forca", clampf(valor, 0.0, 1.0))
