class_name FogoQueSobe
extends MeshInstance3D
## O fogo que sobe por baixo no ato da subida da batalha do chefe (docs/REWORK.md). Um quadrado
## largo com o shader fogo_que_sobe; `topo` é a altura da linha de fogo. Quem encosta leva um
## golpe e é lançado para cima (o fogo não mata sozinho: tira pena, como os outros golpes).

const SHADER := preload("res://assets/shaders/fogo_que_sobe.gdshader")
const LARGURA := 34.0
const ALTURA := 26.0
const LINGUAS := 1.2      ## as línguas de fogo passam isto acima do topo

var topo := -8.0          ## y da linha de fogo, no mundo
var subindo := false
var teto := 0.0           ## o fogo não passa daqui


func _ready() -> void:
	var malha := QuadMesh.new()
	malha.size = Vector2(LARGURA, ALTURA)
	mesh = malha
	var material := ShaderMaterial.new()
	material.shader = SHADER
	material.set_shader_parameter("claro", Paleta.DOURADO_CLARO)
	material.set_shader_parameter("chama", Paleta.BRASA)
	material.set_shader_parameter("brasa", Paleta.VERMELHAO)
	material.set_shader_parameter("largura", LARGURA)
	material.set_shader_parameter("altura", ALTURA)
	material_override = material
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	visible = false


## Sobe até o teto; `piso_da_tela` segura o fogo à vista no pé da tela (cair para fora da tela
## é cair no fogo).
func avancar(delta: float, piso_da_tela: float) -> void:
	if not subindo:
		return
	visible = true
	topo = minf(teto, maxf(topo + Ajustes.VELOCIDADE_DO_FOGO * delta, piso_da_tela))
	position = Vector3(0.0, topo + LINGUAS + 1.2 - ALTURA / 2.0, 0.4)


## Este ponto está dentro do fogo?
func queima(ponto: Vector3) -> bool:
	return subindo and ponto.y <= topo
