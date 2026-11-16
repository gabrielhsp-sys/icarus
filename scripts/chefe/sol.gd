class_name Sol
extends Area3D
## O núcleo do Sun Lord (PROPOSTA G-052; antes o corpo inteiro do chefe Sol): o disco com a coroa (shader
## coroa_do_sol), que as flechas de Ícaro acertam. Não decide nada: avisa a batalha (flechado) e
## mostra o estado que ela manda (raiva por ato, exausto, o olho aberto no olhar, o crescer da
## supernova). Entra no grupo dos inimigos para as flechas o acharem.

signal flechado

const SHADER := preload("res://assets/shaders/coroa_do_sol.gdshader")
const RAIO := 2.1            ## metros: o disco que leva flechada
const LADO_DO_QUADRO := 11.0 ## o quadrado do shader (o disco ocupa 40% dele)

var _material: ShaderMaterial
var _quadro: MeshInstance3D
var _ferido := 0.0
var _olho := 0.0
var _olho_desejado := 0.0
var _fechado := 1.0
var _fechado_desejado := 1.0


func _ready() -> void:
	add_to_group(Inimigo.GRUPO)
	collision_layer = 4      # inimigos: as flechas de Ícaro acham
	collision_mask = 0
	monitoring = false
	var colisao := CollisionShape3D.new()
	var forma := SphereShape3D.new()
	forma.radius = RAIO
	colisao.shape = forma
	add_child(colisao)
	_quadro = MeshInstance3D.new()
	var malha := QuadMesh.new()
	malha.size = Vector2(LADO_DO_QUADRO, LADO_DO_QUADRO)
	_quadro.mesh = malha
	_quadro.position.z = -1.6    # atrás do plano do jogo: Ícaro e as plataformas passam na frente
	_quadro.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_material = ShaderMaterial.new()
	_material.shader = SHADER
	_material.set_shader_parameter("miolo", Paleta.DOURADO_CLARO)
	_material.set_shader_parameter("disco", Paleta.DOURADO)
	_material.set_shader_parameter("chama", Paleta.BRASA)
	_material.set_shader_parameter("brasa", Paleta.VERMELHAO)
	_material.set_shader_parameter("pupila", Paleta.FIGURA_NEGRA)
	_material.set_shader_parameter("casca", Paleta.BRONZE)
	_material.set_shader_parameter("tex_coroa", preload("res://assets/textures/sol/star_09.png"))
	_quadro.material_override = _material
	add_child(_quadro)


## Uma flecha de Ícaro acertou (a mesma chamada dos inimigos).
func atingido(_direcao := Vector3.ZERO) -> void:
	flechado.emit()


## Sun Lord (G-052): o núcleo com a casca de bronze fechada não leva dano; a flecha só faísca.
## Fechado, o núcleo não é alvo: a flecha passa por ele até o olho (ParteDoSol faz o mesmo).
func definir_vulneravel(sim: bool) -> void:
	_fechado_desejado = 0.0 if sim else 1.0
	collision_layer = 4 if sim else 0
	if sim:
		add_to_group(Inimigo.GRUPO)
	else:
		remove_from_group(Inimigo.GRUPO)


func bloquear() -> void:
	_ferido = 0.3
	Efeitos.estouro(centro(), Paleta.BRONZE, 8, 3.0)


## A flechada feriu: pisca.
func piscar() -> void:
	_ferido = 1.0


## Quão bravo (0 a 1): esquenta a cor e alonga as chamas.
func definir_raiva(raiva: float) -> void:
	_material.set_shader_parameter("raiva", clampf(raiva, 0.0, 1.0))


func definir_exausto(exausto: bool) -> void:
	create_tween().tween_method(func(v: float) -> void: _material.set_shader_parameter("exausto", v),
		0.0 if exausto else 1.0, 1.0 if exausto else 0.0, 0.8)


## O Sol abre (ou fecha) o olho: é o olhar do Sol.
func olhar(aberto: bool) -> void:
	_olho_desejado = 1.0 if aberto else 0.0


## A supernova: o disco cresce e passa do branco.
func crescer(escala: float, brilho: float, tempo: float) -> void:
	var cresce := create_tween().set_parallel()
	cresce.tween_property(_quadro, "scale", Vector3.ONE * escala, tempo).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	cresce.tween_method(func(v: float) -> void: _material.set_shader_parameter("brilho", v), 1.0, brilho, tempo)


func voltar_ao_tamanho(tempo: float) -> void:
	var volta := create_tween().set_parallel()
	volta.tween_property(_quadro, "scale", Vector3.ONE * 0.8, tempo)
	volta.tween_method(func(v: float) -> void: _material.set_shader_parameter("brilho", v), 1.6, 1.0, tempo)


## De onde saem as lanças e os feixes: o centro do disco, no plano do jogo.
func centro() -> Vector3:
	return Vector3(global_position.x, global_position.y, 0.0)


func _process(delta: float) -> void:
	_ferido = maxf(0.0, _ferido - delta * 4.0)
	_olho = move_toward(_olho, _olho_desejado, delta * 3.0)
	_material.set_shader_parameter("ferido", _ferido)
	_material.set_shader_parameter("olho", _olho)
	_fechado = move_toward(_fechado, _fechado_desejado, delta * 1.5)
	_material.set_shader_parameter("fechado", _fechado)
