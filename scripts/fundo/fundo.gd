extends CanvasLayer
## Fundo 2D atrás do mundo 3D (G-004): um shader só para a subida inteira
## (assets/shaders/ceu_por_altura.gdshader). O céu é um degradê que muda com a altura, sem corte
## de fase, e a paisagem tem camadas com parallax presas ao mundo: mar Egeu embaixo, o Olimpo de
## lado, nuvens e, no alto, o dourado perto do Sol (G-031; os detalhes são a proposta G-043). As
## cores vêm de Paleta. Até G-029 havia um shader por fase com fade na troca, e cinco nomes de
## PNG que nunca chegaram a existir.
## Liga/desliga: PARALLAX_DO_FUNDO (sem ele, as camadas ficam paradas e só o céu muda).

const SHADER := preload("res://assets/shaders/ceu_por_altura.gdshader")

## Altura fixa, em metros (a tela inicial e a batalha do chefe usam o mesmo fundo parado).
@export var altura_fixa := -1.0

var _material: ShaderMaterial


func _ready() -> void:
	var ceu := ColorRect.new()
	ceu.name = "Ceu"
	ceu.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ceu.set_anchors_preset(Control.PRESET_FULL_RECT)
	_material = ShaderMaterial.new()
	_material.shader = SHADER
	_material.set_shader_parameter("lado_do_sol", Ajustes.LADO_DO_SOL)
	_material.set_shader_parameter("parallax", 1.0 if Ajustes.PARALLAX_DO_FUNDO else 0.0)
	_material.set_shader_parameter("altura_total", Ajustes.ALTURA_DO_CEU)
	_material.set_shader_parameter("ceu_no_alto", _vetores(Paleta.CEU_NO_ALTO))
	_material.set_shader_parameter("ceu_no_meio", _vetores(Paleta.CEU_NO_MEIO))
	_material.set_shader_parameter("ceu_no_horizonte", _vetores(Paleta.CEU_NO_HORIZONTE))
	for nome in ["terracota", "terracota_escura", "marmore", "marmore_na_sombra", "egeu", "egeu_claro", "oliva",
			"oliva_escura", "pedra", "nuvem", "nuvem_na_sombra", "dourado_claro", "dourado"]:
		_material.set_shader_parameter(nome, Paleta.MATERIAIS[nome])
	ceu.material = _material
	add_child(ceu)
	acompanhar(maxf(altura_fixa, 0.0))


## A câmera subiu `metros` desde o chão de Creta: o céu muda de cor e as camadas descem.
func acompanhar(metros: float) -> void:
	if altura_fixa >= 0.0:
		metros = altura_fixa
	_material.set_shader_parameter("subida", maxf(0.0, metros))


## A batalha do chefe faz o Sol crescer além do que a altura dá (0 = normal).
func crescer_o_sol(quanto: float) -> void:
	_material.set_shader_parameter("sol_extra", quanto)


## O eclipse da batalha do chefe (decisão E): 0 = dia, 1 = noite.
func definir_eclipse(quanto: float) -> void:
	_material.set_shader_parameter("eclipse", clampf(quanto, 0.0, 1.0))


func _vetores(cores: Array) -> PackedVector3Array:
	var lista := PackedVector3Array()
	for cor: Color in cores:
		# O fundo é um canvas (sRGB): os canais vão como estão.
		lista.append(Vector3(cor.r, cor.g, cor.b))
	return lista
