class_name AvisoDeAtaque
extends Node3D
## O desenho do aviso de ataque (G-032), um só para guardas, voadores e o chefe: a linha do
## inimigo até onde o golpe vai e a marca no alvo. A geometria e a aparência vêm de LinhaDeAviso
## (regra pura, com teste); aqui só há a malha e o material. Fica solto do dono (top_level): as
## pontas são dadas no mundo.

const SHADER := preload("res://assets/shaders/aviso_de_ataque.gdshader")
const TAMANHO_DA_MARCA := 0.45
const MARGEM_DO_HALO := 5.0   ## a malha da linha fina tem 5 × a largura do fio (o halo; igual a MARGEM no shader)

var _linha: MeshInstance3D
var _marca: MeshInstance3D
var _de := Vector3.ZERO
var _ate := Vector3.ZERO
var _travada := false
var _faixa := 0.0


func _ready() -> void:
	top_level = true
	global_transform = Transform3D.IDENTITY
	_linha = _malha(0)
	_marca = _malha(1)
	visible = false


## Mostra o aviso de `de` até `ate`. `progresso` de 0 a 1 até o ataque; `travada`: a mira parou
## de seguir o alvo. Com `faixa` > 0 desenha uma faixa dessa largura (a investida do grifo), sem
## marca de alvo.
func mostrar(de: Vector3, ate: Vector3, progresso: float, travada := false, faixa := 0.0) -> void:
	_de = de
	_ate = ate
	_travada = travada
	_faixa = faixa
	var aparencia := LinhaDeAviso.aparencia(progresso, travada)
	var largura := faixa if faixa > 0.0 else aparencia.largura
	# A linha fina ganha margem para o halo (o shader desenha o fio no meio: MARGEM no shader).
	_linha.global_transform = LinhaDeAviso.transformacao(de, ate, largura if faixa > 0.0 else largura * MARGEM_DO_HALO)
	for malha: MeshInstance3D in [_linha, _marca]:
		var material := malha.material_override as ShaderMaterial
		material.set_shader_parameter("cor", aparencia.cor)
		material.set_shader_parameter("cor_da_borda", aparencia.cor_da_borda)
		material.set_shader_parameter("travada", 1.0 if travada else 0.0)
		material.set_shader_parameter("progresso", progresso)
	var material_da_linha := _linha.material_override as ShaderMaterial
	material_da_linha.set_shader_parameter("comprimento", de.distance_to(ate))
	material_da_linha.set_shader_parameter("largura", largura)
	_marca.visible = faixa <= 0.0
	_marca.global_transform = Transform3D(Basis.from_scale(Vector3.ONE * TAMANHO_DA_MARCA * (1.2 if travada else 1.0)), ate)
	visible = true


## A linha está desenhada travada (a fumaça confere a trava dos voadores).
func esta_travada() -> bool:
	return visible and _travada


func esconder() -> void:
	visible = false


## As duas pontas desenhadas, no mundo (os testes e as sondas medem a linha por aqui).
func pontas() -> Array[Vector3]:
	var linha := _linha.global_transform
	return [linha * Vector3(-0.5, 0.0, 0.0), linha * Vector3(0.5, 0.0, 0.0)]


## A largura desenhada (do fio ou da faixa), em metros.
func largura() -> float:
	var linha := _linha.global_transform
	var malha := (linha * Vector3(0.0, 0.5, 0.0)).distance_to(linha * Vector3(0.0, -0.5, 0.0))
	return malha if _faixa > 0.0 else malha / MARGEM_DO_HALO


func _malha(forma: int) -> MeshInstance3D:
	var no := MeshInstance3D.new()
	var quadrado := QuadMesh.new()
	quadrado.size = Vector2.ONE
	no.mesh = quadrado
	var material := ShaderMaterial.new()
	material.shader = SHADER
	material.set_shader_parameter("forma", forma)
	material.render_priority = 2
	no.material_override = material
	no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(no)
	return no
