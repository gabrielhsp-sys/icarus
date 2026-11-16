class_name ParteDoSol
extends Area3D
## Uma parte do Sun Lord que não é o núcleo (PROPOSTA G-052): as duas mãos e o olho. Leva
## flechada como os inimigos (grupo Inimigo.GRUPO) e avisa a batalha (flechado); não decide
## nada: mostra o estado que a batalha manda (vulnerável ou com a casca, ferida, caída, avisando
## o ataque) e olha para Ícaro. O desenho é o shader parte_do_sol (texturas da Kenney, CC0).

signal flechado(parte: String)

const SHADER := preload("res://assets/shaders/parte_do_sol.gdshader")
const TEXTURAS := {
	"tex_halo": preload("res://assets/textures/sol/light_02.png"),
	"tex_chama": preload("res://assets/textures/sol/flame_03.png"),
	"tex_sigilo": preload("res://assets/textures/sol/magic_03.png"),
	"tex_redemoinho": preload("res://assets/textures/sol/twirl_02.png"),
}

var parte := "olho"
var raio := 1.2                 ## metros: o círculo que leva flechada
var alvo: Node3D                ## para onde o olho olha (Ícaro)
var _material: ShaderMaterial
var _quadro: MeshInstance3D
var _ferido := 0.0
var _vulneravel := 0.0
var _vulneravel_desejado := 0.0
var _aviso := 0.0
var _caida := false
var _balanco := 0.0
var lugar := Vector3.ZERO       ## onde a parte fica (ela balança em volta)


static func criar(qual: String, tamanho: float, giro: float) -> ParteDoSol:
	var nova := ParteDoSol.new()
	nova.name = qual.capitalize().replace(" ", "")
	nova.parte = qual
	nova.raio = tamanho * 0.28
	nova._montar(tamanho, giro)
	return nova


func _montar(tamanho: float, giro: float) -> void:
	add_to_group(Inimigo.GRUPO)
	collision_layer = 4      # inimigos: as flechas de Ícaro acham
	collision_mask = 0
	monitoring = false
	var colisao := CollisionShape3D.new()
	var forma := SphereShape3D.new()
	forma.radius = raio
	colisao.shape = forma
	add_child(colisao)
	_quadro = MeshInstance3D.new()
	var malha := QuadMesh.new()
	malha.size = Vector2(tamanho, tamanho)
	_quadro.mesh = malha
	_quadro.position.z = -1.2   # atrás do plano do jogo: Ícaro passa na frente
	_quadro.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_material = ShaderMaterial.new()
	_material.shader = SHADER
	for nome: String in TEXTURAS:
		_material.set_shader_parameter(nome, TEXTURAS[nome])
	_material.set_shader_parameter("quente", Paleta.DOURADO)
	_material.set_shader_parameter("claro", Paleta.DOURADO_CLARO)
	_material.set_shader_parameter("brasa", Paleta.BRASA)
	_material.set_shader_parameter("branco", Paleta.CREME)
	_material.set_shader_parameter("iris", Paleta.VERMELHAO)
	_material.set_shader_parameter("pupila", Paleta.FIGURA_NEGRA)
	_material.set_shader_parameter("casca", Paleta.BRONZE)
	_material.set_shader_parameter("giro", giro)
	_material.set_shader_parameter("tamanho_do_olho", 0.2 if qual_e_olho() else 0.14)
	_quadro.material_override = _material
	add_child(_quadro)


func qual_e_olho() -> bool:
	return parte == "olho"


## Uma flecha de Ícaro acertou (a mesma chamada dos inimigos).
func atingido(_direcao := Vector3.ZERO) -> void:
	if not _caida:
		flechado.emit(parte)


func piscar() -> void:
	_ferido = 1.0


## A flecha bateu na casca: só faísca.
func bloquear() -> void:
	_ferido = 0.35
	Efeitos.estouro(centro(), Paleta.BRONZE, 8, 3.0)


## Com a casca, a parte não é alvo: a flecha passa (o olho fica atrás do núcleo para quem atira de
## baixo, e a casca não pode roubar a flecha que ia para ele).
func definir_vulneravel(sim: bool) -> void:
	_vulneravel_desejado = 1.0 if sim else 0.0
	var alvo_de_flecha := sim and not _caida
	collision_layer = 4 if alvo_de_flecha else 0
	if alvo_de_flecha:
		add_to_group(Inimigo.GRUPO)
	else:
		remove_from_group(Inimigo.GRUPO)


## O sigilo acende: esta parte vai atacar.
func avisar() -> void:
	_aviso = 1.0


## A parte caiu: apaga, para de levar flecha e desce um pouco.
func cair() -> void:
	if _caida:
		return
	_caida = true
	remove_from_group(Inimigo.GRUPO)
	collision_layer = 0
	_material.set_shader_parameter("caida", 1.0)
	Efeitos.estouro(centro(), Paleta.DOURADO_CLARO, 40, 8.0)
	Efeitos.anel(centro(), Paleta.DOURADO, 4.0)
	create_tween().tween_property(self, "lugar:y", lugar.y - 2.5, 1.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)


func caida() -> bool:
	return _caida


func centro() -> Vector3:
	return Vector3(global_position.x, global_position.y, 0.0)


func _process(delta: float) -> void:
	_balanco += delta
	if not _caida:
		position = lugar + Vector3(sin(_balanco * 0.9 + lugar.x) * 0.35, sin(_balanco * 1.4 + lugar.x * 0.5) * 0.45, 0.0)
	else:
		position = lugar
	_ferido = maxf(0.0, _ferido - delta * 4.0)
	_aviso = maxf(0.0, _aviso - delta * 0.9)
	_vulneravel = move_toward(_vulneravel, _vulneravel_desejado, delta * 2.0)
	_material.set_shader_parameter("ferido", _ferido)
	_material.set_shader_parameter("aviso", _aviso)
	_material.set_shader_parameter("vulneravel", _vulneravel)
	if alvo != null and is_instance_valid(alvo) and not _caida:
		var rumo := (alvo.global_position + Vector3(0.0, 1.0, 0.0) - global_position)
		var olhar := Vector2(rumo.x, rumo.y).normalized() * minf(1.0, rumo.length() / 6.0)
		_material.set_shader_parameter("olhar", Vector2(olhar.x, -olhar.y))
