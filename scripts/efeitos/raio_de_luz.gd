class_name RaioDeLuz
extends MeshInstance3D
## Um raio de luz do Sun Lord (2026-11-16; antes era a linha de 1 pixel de Efeitos.raio): nasce
## na origem, corre até o fim, engrossa, arde e some, todo em shader (raio_de_luz.gdshader). Só o
## desenho: quem decide se acertou Ícaro é o ataque. A malha é o dobro da largura do golpe (o halo
## passa da borda). Liga/desliga junto com os efeitos de raio: Ajustes.RAIO_DE_ZEUS_VISIVEL.

const SHADER := preload("res://assets/shaders/raio_de_luz.gdshader")
const INTENSIDADE := 1.4   ## >1 passa do branco no bloom; "menos clarões" reduz (Efeitos.forca_do_flash)

const ARDENDO := 0.45   ## a vida em que o raio fica cheio, ardendo (veja o shader)

var _material: ShaderMaterial


## Cria o raio de `de` até `ate`, com `largura` metros de golpe, por `duracao` segundos, e o põe
## na cena atual. Devolve o nó (ou null com os efeitos desligados).
static func disparar(de: Vector3, ate: Vector3, largura: float, duracao: float) -> RaioDeLuz:
	var cena := (Engine.get_main_loop() as SceneTree).current_scene
	if cena == null or not Ajustes.RAIO_DE_ZEUS_VISIVEL:
		return null
	var raio := RaioDeLuz.new()
	cena.add_child(raio)
	raio.mostrar(de, ate, largura)
	raio.viver(duracao)
	return raio


func _init() -> void:
	var quadrado := QuadMesh.new()
	quadrado.size = Vector2.ONE
	mesh = quadrado
	top_level = true
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_material = ShaderMaterial.new()
	_material.shader = SHADER
	_material.render_priority = 3
	_material.set_shader_parameter("miolo", Color(Paleta.CREME, 1.0))
	_material.set_shader_parameter("corpo", Color(Paleta.DOURADO, 1.0))
	_material.set_shader_parameter("halo", Color(Paleta.BRASA, 1.0))
	_material.set_shader_parameter("intensidade", Efeitos.forca_do_flash(INTENSIDADE))
	material_override = _material


func mostrar(de: Vector3, ate: Vector3, largura: float) -> void:
	esticar(de, ate, largura)
	definir_vida(0.0)


## Muda as pontas sem recomeçar a vida (o raio do céu acompanha o topo da câmera).
func esticar(de: Vector3, ate: Vector3, largura: float) -> void:
	global_transform = LinhaDeAviso.transformacao(de, ate, largura * 2.0)
	_material.set_shader_parameter("comprimento", de.distance_to(ate))
	_material.set_shader_parameter("largura", largura)


## Núcleo, corpo e halo (a chuva da decisão G: núcleo branco e borda dourada).
func definir_cores(miolo: Color, corpo: Color, halo: Color) -> void:
	_material.set_shader_parameter("miolo", Color(miolo, 1.0))
	_material.set_shader_parameter("corpo", Color(corpo, 1.0))
	_material.set_shader_parameter("halo", Color(halo, 1.0))


## 0 = nascendo, 1 = apagado (veja o shader).
func definir_vida(v: float) -> void:
	_material.set_shader_parameter("vida", clampf(v, 0.0, 1.0))


## Apaga de onde está (sem nascer de novo) em `duracao` segundos e sai.
func apagar(duracao: float) -> void:
	var tempo := create_tween()
	tempo.tween_method(definir_vida, maxf(float(_material.get_shader_parameter("vida")), ARDENDO), 1.0, duracao)
	tempo.tween_callback(queue_free)


func viver(duracao: float) -> void:
	var tempo := create_tween()
	tempo.tween_method(definir_vida, 0.0, 1.0, duracao)
	tempo.tween_callback(queue_free)
