class_name ParteDoSol
extends Area3D
## Uma parte do Senhor do Sol (decisão E de 2026-11-16): as duas mãos, a máscara e o coração.
## Leva flechada como os inimigos (grupo Inimigo.GRUPO) e avisa a batalha (flechado); não decide
## nada: mostra o estado que a batalha manda (o olho abrindo e aberto, o aviso branco, a casca,
## ferida, caída). Desenho: senhor_do_sol.gdshader (só formas, sem textura de terceiros).
## Movimento suave (decisão E): a parte corre atrás do lugar com atraso (curva exponencial) e
## respira devagar; nada anda em linha reta nem para de repente.

signal flechado(parte: String)

const SHADER := preload("res://assets/shaders/senhor_do_sol.gdshader")
const FORMAS := {"mascara": 0, "mao_esq": 1, "mao_dir": 1, "coracao": 2, "corpo": 3, "olho_do_sol": 4}
const SEGUE := 2.2              ## 1/s: quanto a parte corre atrás do lugar (o atraso)
const RESPIRA := 0.55           ## Hz da respiração

var parte := "mascara"
var raio := 1.2                 ## metros: o círculo que leva flechada
var alvo: Node3D                ## para onde o olho olha (Ícaro)
var lugar := Vector3.ZERO       ## onde a parte quer ficar (em relação ao Senhor do Sol)
var parada := false             ## a abertura usa a máscara parada (personagem sem animação, decisão L)
var _material: ShaderMaterial
var _quadro: MeshInstance3D
var _ferido := 0.0
var _aviso := 0.0
var _abertura := 0.0
var _abertura_desejada := 0.0
var _placas := 6.0
var _placas_desejadas := 6.0
var _caida := 0.0
var _caiu := false
var _tempo := 0.0
var _fase := 0.0


static func criar(qual: String, tamanho: float) -> ParteDoSol:
	var nova := ParteDoSol.new()
	nova.name = qual.capitalize().replace(" ", "")
	nova.parte = qual
	nova.raio = tamanho * (0.36 if qual == "coracao" else 0.3)
	nova._fase = float(qual.hash() % 100) / 100.0 * TAU
	nova._montar(tamanho)
	return nova


func _montar(tamanho: float) -> void:
	collision_layer = 0
	collision_mask = 0
	monitoring = false
	if parte != "corpo":
		var colisao := CollisionShape3D.new()
		var forma := SphereShape3D.new()
		forma.radius = raio
		colisao.shape = forma
		add_child(colisao)
	_quadro = MeshInstance3D.new()
	var malha := QuadMesh.new()
	malha.size = Vector2(tamanho, tamanho) if parte != "corpo" else Ajustes.TAMANHO_DO_CORPO_DE_LUZ
	_quadro.mesh = malha
	_quadro.position.z = -6.0 if parte == "corpo" else -0.8   # atrás do plano do jogo
	_quadro.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_material = ShaderMaterial.new()
	_material.shader = SHADER
	_material.render_priority = -1 if parte == "corpo" else 0
	_material.set_shader_parameter("forma", FORMAS[parte])
	_material.set_shader_parameter("lado", -1.0 if parte == "mao_esq" else 1.0)
	for par: Array in [["ouro", Paleta.DOURADO], ["ouro_claro", Paleta.DOURADO_CLARO], ["luz", Paleta.LUZ_DO_AVISO],
			["brasa", Paleta.BRASA], ["bronze", Paleta.BRONZE], ["bronze_escuro", Paleta.BRONZE_ESCURO],
			["negra", Paleta.FIGURA_NEGRA], ["vermelhao", Paleta.VERMELHAO]]:
		_material.set_shader_parameter(par[0], Color(par[1], 1.0))
	_quadro.material_override = _material
	add_child(_quadro)


## Viva, toda parte segura a flecha: com o olho aberto ela fere; fechada ou com a casca, a flecha
## bate e solta faísca (bloquear). Caída, a flecha passa.
func definir_alvo(sim: bool) -> void:
	collision_layer = 4 if sim and not _caiu else 0
	if sim and not _caiu:
		add_to_group(Inimigo.GRUPO)
	else:
		remove_from_group(Inimigo.GRUPO)


## O olho (mãos, máscara) ou o coração: 0 fechado, 1 aberto. Abre e fecha com curva, não de uma vez.
func definir_abertura(valor: float) -> void:
	_abertura_desejada = valor


## As placas que restam na casca (só o coração).
func definir_placas(quantas: int) -> void:
	_placas_desejadas = float(quantas)


## Uma flecha de Ícaro acertou (a mesma chamada dos inimigos).
func atingido(_direcao := Vector3.ZERO) -> void:
	if not _caiu:
		flechado.emit(parte)


func piscar() -> void:
	_ferido = 1.0


## A flecha bateu na casca ou no olho fechado: ricocheteia com faísca.
func bloquear() -> void:
	_ferido = 0.25
	Efeitos.estouro(centro(), Paleta.DOURADO_CLARO, 10, 4.0)


## O brilho branco antes do golpe (estilo Radiance).
func avisar() -> void:
	_aviso = 1.0


## A parte caiu: apaga, para de levar flecha e afunda devagar.
func cair() -> void:
	if _caiu:
		return
	_caiu = true
	definir_alvo(false)
	Efeitos.estouro(centro(), Paleta.DOURADO_CLARO, 40, 8.0)
	Efeitos.anel(centro(), Color(Paleta.LUZ_DO_AVISO, Efeitos.forca_do_flash(0.9)), 4.0)
	create_tween().tween_property(self, "lugar:y", lugar.y - 2.2, 1.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func caida() -> bool:
	return _caiu


func centro() -> Vector3:
	return Vector3(global_position.x, global_position.y, 0.0)


func _process(delta: float) -> void:
	_tempo += delta
	var respira := sin(_tempo * TAU * RESPIRA + _fase)
	var deriva := Vector3(sin(_tempo * 0.7 + _fase) * 0.25, respira * 0.3, 0.0) if not (_caiu or parada) else Vector3.ZERO
	position = position.lerp(lugar + deriva, 1.0 - exp(-SEGUE * delta))
	_ferido = maxf(0.0, _ferido - delta * 4.0)
	_aviso = maxf(0.0, _aviso - delta * 0.8)
	_abertura = lerpf(_abertura, _abertura_desejada, 1.0 - exp(-7.0 * delta))
	_placas = lerpf(_placas, _placas_desejadas, 1.0 - exp(-3.0 * delta))
	_caida = lerpf(_caida, 1.0 if _caiu else 0.0, 1.0 - exp(-2.0 * delta))
	_material.set_shader_parameter("ferido", _ferido)
	_material.set_shader_parameter("aviso", _aviso)
	_material.set_shader_parameter("abertura", _abertura)
	_material.set_shader_parameter("placas", roundf(_placas))
	_material.set_shader_parameter("caida", _caida)
	_material.set_shader_parameter("respira", 0.5 + 0.5 * respira)
	if alvo != null and is_instance_valid(alvo) and not _caiu:
		var rumo := alvo.global_position + Vector3(0.0, 1.0, 0.0) - global_position
		var olhar := Vector2(rumo.x, rumo.y).normalized() * minf(1.0, rumo.length() / 6.0)
		_material.set_shader_parameter("olhar", Vector2(olhar.x * (-1.0 if parte == "mao_esq" else 1.0), olhar.y))
