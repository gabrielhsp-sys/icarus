class_name RaioDoCeu
extends Node3D
## Um raio da chuva de raios (decisão G de 2026-11-16; desenho de volta ao de 34a3e5c em
## 2026-11-17, que Gabriel achou "muito top"): a coluna de luz RaioDeLuz nas cores de lá (creme,
## dourado, brasa) que atravessa a tela inteira, de cima a baixo. Sem faixa no chão nem fio: o
## aviso é o céu acendendo no alto da tela, no x do raio (a fonte). O raio nasce acima do topo da
## tela e termina abaixo do pé dela, e a cada quadro acompanha a câmera: nunca aparece cortado, nem
## quando Ícaro pula e a câmera sobe. No chão onde ele passa, clarão e faíscas. Só o desenho: quem
## decide se acertou é o ataque. A geometria (extensao, meia_altura_visivel) é regra pura, com teste.

const SEM_CHAO := -INF          ## não há chão embaixo (só muda o clarão: o raio passa do pé da tela sempre)
const ACIMA_DA_TELA := 2.5      ## metros acima do topo da tela onde o raio começa
const ABAIXO_DA_TELA := 2.5     ## metros abaixo do pé da tela onde ele termina
const TAMANHO_DO_BRILHO := 2.6  ## metros do brilho do aviso no alto

var x := 0.0
var chao := SEM_CHAO
var _largura := 1.0
var _camera: Camera3D
var _brilho: MeshInstance3D
var _raio: RaioDeLuz


## [topo, fundo] do raio: o topo acima do topo da tela e o fundo abaixo do pé dela (a coluna
## atravessa a tela inteira, como em 34a3e5c). `meia_altura` é metade da altura visível no plano do
## jogo.
static func extensao(camera_y: float, meia_altura: float) -> Array[float]:
	return [camera_y + meia_altura + ACIMA_DA_TELA, camera_y - meia_altura - ABAIXO_DA_TELA]


## Metade da altura que a câmera em perspectiva mostra a `distancia` metros, com `fov` graus de
## campo vertical.
static func meia_altura_visivel(fov: float, distancia: float) -> float:
	return distancia * tan(deg_to_rad(fov) / 2.0)


## Cria o aviso na cena atual (o céu acendendo no alto, no x do raio). `aviso` em segundos; depois cai
## o raio. Devolve o nó (ou null com os efeitos de raio desligados).
static func avisar(x_: float, chao_y: float, largura_: float, aviso: float, duracao: float, pai: Node = null) -> RaioDoCeu:
	var cena := pai if pai != null else (Engine.get_main_loop() as SceneTree).current_scene
	if cena == null or not Ajustes.RAIO_DE_ZEUS_VISIVEL:
		return null
	var raio := RaioDoCeu.new()
	raio.x = x_
	raio.chao = chao_y
	raio._largura = largura_
	cena.add_child(raio)
	raio._comecar(aviso, duracao)
	return raio


func _comecar(aviso: float, duracao: float) -> void:
	top_level = true
	_camera = get_viewport().get_camera_3d()
	_brilho = MeshInstance3D.new()
	var quadrado := QuadMesh.new()
	quadrado.size = Vector2.ONE * TAMANHO_DO_BRILHO
	_brilho.mesh = quadrado
	var material := ShaderMaterial.new()
	material.shader = AvisoDeAtaque.SHADER
	material.set_shader_parameter("forma", 1)
	material.set_shader_parameter("cor", Color(Paleta.LUZ_DO_AVISO, 1.0))
	material.render_priority = 2
	_brilho.material_override = material
	_brilho.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_brilho)
	var tempo := create_tween()
	tempo.tween_method(_avisando, 0.0, 1.0, aviso)
	tempo.tween_callback(_cair.bind(duracao))


func _pontas() -> Array[float]:
	var camera_y := _camera.global_position.y if _camera != null else 0.0
	var meia := meia_altura_visivel(_camera.fov, absf(_camera.global_position.z)) if _camera != null else 8.0
	return extensao(camera_y, meia)


func _avisando(progresso: float) -> void:
	var pontas := _pontas()
	var topo_da_tela := pontas[0] - ACIMA_DA_TELA
	_brilho.global_position = Vector3(x, topo_da_tela - TAMANHO_DO_BRILHO * 0.55, 0.4)
	(_brilho.material_override as ShaderMaterial).set_shader_parameter("progresso", progresso)
	_brilho.scale = Vector3.ONE * lerpf(0.5, 1.0, progresso) * (1.0 + 0.08 * sin(progresso * 40.0))


func _cair(duracao: float) -> void:
	_brilho.hide()
	var pontas := _pontas()
	_raio = RaioDeLuz.disparar(Vector3(x, pontas[0], 0.3), Vector3(x, pontas[1], 0.3), _largura, duracao)
	if chao != SEM_CHAO:
		var impacto := Vector3(x, chao, 0.4)
		Efeitos.anel(impacto, Color(Paleta.LUZ_DO_AVISO, Efeitos.forca_do_flash(0.9)), _largura * 1.6)
		Efeitos.estouro(impacto, Paleta.DOURADO_CLARO, 18, 6.0)
	var fim := create_tween()
	fim.tween_interval(duracao)
	fim.tween_callback(queue_free)


## A coluna que o raio vai ocupar (as sondas e a fumaça medem por aqui, como em AvisoDeAtaque).
func pontas() -> Array[Vector3]:
	var p := _pontas()
	return [Vector3(x, p[0], 0.0), Vector3(x, p[1], 0.0)]


func largura() -> float:
	return _largura


func _process(_delta: float) -> void:
	if is_instance_valid(_raio):
		var pontas := _pontas()
		_raio.esticar(Vector3(x, pontas[0], 0.3), Vector3(x, pontas[1], 0.3), _largura)
