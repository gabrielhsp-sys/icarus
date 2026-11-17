extends Node
## Autoload "Efeitos": um lugar só para os efeitos de resposta (o "juice"). Qualquer cena
## chama daqui. tremer, abrir_fov, flash_de_dano, hit_stop, pena_arrancada, numero_flutuante,
## rastro_do_dash, bater_de_asas, fio_de_ariadne e raio conferem o
## próprio liga/desliga; estouro, poeira, estilhacos e anel são peças usadas por outras
## camadas, e quem chama confere o liga/desliga dela. Nenhum efeito muda regra do jogo.

signal trauma_somado(quantidade: float)  ## a câmera escuta e treme
signal fov_extra_somado(graus: float)    ## a câmera escuta e abre o campo de visão
signal flash_de_dano_pedido              ## a vinheta escuta e pisca vermelho

const FONTE := TemaDoJogo.FONTE_DE_TEXTO

var _malha_do_estouro: QuadMesh
var _malha_do_estilhaco: BoxMesh


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_malha_do_estouro = QuadMesh.new()
	_malha_do_estouro.size = Vector2(0.3, 0.3)
	_malha_do_estouro.material = _material_de_particula(true)
	_malha_do_estilhaco = BoxMesh.new()
	_malha_do_estilhaco.size = Vector3(0.35, 0.18, 0.3)
	_malha_do_estilhaco.material = _material_de_particula(false)


## Tremor de tela por "trauma" (0 a 1). Com "menos tremor" (menu de pausa) ou
## REDUZIR_TREMOR_DE_TELA, bem mais fraco.
func tremer(trauma: float) -> void:
	if not Ajustes.TREMOR_DE_TELA:
		return
	if Ajustes.REDUZIR_TREMOR_DE_TELA or Sons.opcoes.menos_tremor:
		trauma *= Ajustes.FATOR_DO_TREMOR_REDUZIDO
	trauma_somado.emit(trauma)


func abrir_fov(graus: float) -> void:
	if Ajustes.FOV_NO_IMPULSO:
		fov_extra_somado.emit(graus)


func flash_de_dano() -> void:
	if Ajustes.FLASH_DE_DANO:
		flash_de_dano_pedido.emit()


## Congela o jogo por poucos quadros (quando a flecha acerta).
func hit_stop() -> void:
	if not Ajustes.HIT_STOP or Engine.time_scale < 1.0:
		return
	Engine.time_scale = Ajustes.ESCALA_DO_TEMPO_NO_HIT_STOP
	await get_tree().create_timer(Ajustes.DURACAO_DO_HIT_STOP, true, false, true).timeout
	Engine.time_scale = 1.0


## Intensidade de um clarão, já reduzida com "menos clarões" (menu de pausa) ou REDUZIR_FLASHES.
func forca_do_flash(forca: float) -> float:
	return forca * Ajustes.FATOR_DOS_FLASHES_REDUZIDOS if Ajustes.REDUZIR_FLASHES or Sons.opcoes.menos_claroes else forca


## Brilho (bloom) somado ao ambiente num clarão (supernova, olhar do Sol), com "menos clarões".
func brilho_do_ambiente(forca: float) -> float:
	return forca_do_flash(forca)


## Energia (emissão) da linha do raio de Zeus, com "menos clarões".
func energia_do_raio_de_zeus() -> float:
	return forca_do_flash(3.0)


## Estouro de partículas coloridas (inimigo atingido, item coletado, marca superada).
func estouro(posicao: Vector3, cor: Color, quantidade := 24, forca := 5.0) -> void:
	var particulas := _particulas(posicao, quantidade, 0.6)
	particulas.mesh = _malha_do_estouro
	particulas.color_ramp = _desbotar(cor)
	particulas.spread = 180.0
	particulas.initial_velocity_min = forca * 0.5
	particulas.initial_velocity_max = forca
	particulas.gravity = Vector3(0.0, -6.0, 0.0)
	particulas.scale_amount_min = 0.6
	particulas.scale_amount_max = 1.4
	_disparar(particulas)


## Poeira baixa e larga no pouso.
func poeira(posicao: Vector3, cor: Color) -> void:
	var particulas := _particulas(posicao, 10, 0.45)
	particulas.mesh = _malha_do_estouro
	particulas.color_ramp = _desbotar(cor)
	particulas.direction = Vector3(0.0, 1.0, 0.0)
	particulas.spread = 80.0
	particulas.initial_velocity_min = 1.0
	particulas.initial_velocity_max = 2.5
	particulas.gravity = Vector3(0.0, -2.0, 0.0)
	particulas.scale_amount_min = 0.5
	particulas.scale_amount_max = 1.0
	_disparar(particulas)


## Pedaços caindo (plataforma instável quebrando).
func estilhacos(posicao: Vector3, cor: Color) -> void:
	var particulas := _particulas(posicao, 9, 1.1)
	particulas.mesh = _malha_do_estilhaco
	particulas.color_ramp = _desbotar(cor)
	particulas.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	particulas.emission_box_extents = Vector3(1.3, 0.1, 0.4)
	particulas.direction = Vector3(0.0, 1.0, 0.0)
	particulas.spread = 50.0
	particulas.initial_velocity_min = 1.5
	particulas.initial_velocity_max = 4.0
	particulas.gravity = Vector3(0.0, -18.0, 0.0)
	particulas.angular_velocity_min = -360.0
	particulas.angular_velocity_max = 360.0
	_disparar(particulas)


## Anel que cresce e some (pouso, coleta, marca superada).
func anel(posicao: Vector3, cor: Color, tamanho := 1.6) -> void:
	var cena := get_tree().current_scene
	if cena == null:
		return
	var malha := MeshInstance3D.new()
	var toro := TorusMesh.new()
	toro.inner_radius = 0.42
	toro.outer_radius = 0.5
	toro.rings = 16
	toro.ring_segments = 4
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = cor
	toro.material = material
	malha.mesh = toro
	cena.add_child(malha)
	malha.global_position = posicao
	malha.rotation.x = deg_to_rad(70.0)  # quase de frente para a câmera: aparece como elipse
	malha.scale = Vector3(0.3, 0.3, 0.3)
	var animacao := malha.create_tween().set_parallel()
	animacao.tween_property(malha, "scale", Vector3(tamanho, 1.0, tamanho), 0.35).set_ease(Tween.EASE_OUT)
	animacao.tween_property(material, "albedo_color:a", 0.0, 0.35)
	animacao.chain().tween_callback(malha.queue_free)


## Fio de Ariadne: uma linha dourada de `de` até o nó que ele puxa, que some no fim.
func fio_de_ariadne(de: Vector3, puxado: Node3D, duracao: float, cor := Paleta.DOURADO) -> void:
	var cena := get_tree().current_scene
	if not Ajustes.LINHA_DO_FIO or cena == null:
		return
	var linha := MeshInstance3D.new()
	var malha := CylinderMesh.new()
	malha.top_radius = 0.035
	malha.bottom_radius = 0.035
	malha.height = 1.0
	malha.radial_segments = 6
	malha.rings = 1
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = cor
	malha.material = material
	linha.mesh = malha
	linha.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cena.add_child(linha)
	var esticar := func(_t: float) -> void:
		if not is_instance_valid(puxado):
			return
		var ate := puxado.global_position + Vector3(0.0, 0.9, 0.0)
		var meio := (de + ate) / 2.0
		var comprimento := maxf(0.01, de.distance_to(ate))
		linha.global_position = meio
		linha.global_basis = Basis(Quaternion(Vector3.UP, (ate - de).normalized())) if comprimento > 0.05 else Basis()
		linha.scale = Vector3(1.0, comprimento, 1.0)
	var animacao := linha.create_tween()
	animacao.tween_method(esticar, 0.0, 1.0, duracao)
	animacao.tween_property(material, "albedo_color:a", 0.0, 0.3)
	animacao.tween_callback(linha.queue_free)
	anel(de, Color(cor, 0.9), 2.0)


## Raio de Zeus: uma linha em zigue-zague de `de` até `ate`, que pisca e some.
func raio(de: Vector3, ate: Vector3) -> void:
	var cena := get_tree().current_scene
	if not Ajustes.RAIO_DE_ZEUS_VISIVEL or cena == null:
		return
	var malha := ImmediateMesh.new()
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Paleta.EGEU_CLARO
	material.emission_enabled = true
	material.emission = Paleta.EGEU_CLARO * energia_do_raio_de_zeus()
	malha.surface_begin(Mesh.PRIMITIVE_LINE_STRIP, material)
	var passos := 8
	for i in passos + 1:
		var t := float(i) / passos
		var ponto := de.lerp(ate, t)
		if i > 0 and i < passos:
			ponto += Vector3(randf_range(-0.35, 0.35), randf_range(-0.35, 0.35), 0.0)
		malha.surface_add_vertex(ponto)
	malha.surface_end()
	var linha := MeshInstance3D.new()
	linha.mesh = malha
	linha.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cena.add_child(linha)
	var some := linha.create_tween()
	some.tween_property(material, "albedo_color:a", 0.0, 0.25).set_delay(0.08)
	some.tween_callback(linha.queue_free)
	estouro(ate, Paleta.EGEU_CLARO, 12, 4.0)


## Dash: um rastro de partículas para trás.
func rastro_do_dash(posicao: Vector3, direcao: float) -> void:
	if not Ajustes.RASTRO_DO_DASH:
		return
	var particulas := _particulas(posicao, 16, 0.35)
	particulas.mesh = _malha_do_estouro
	particulas.color_ramp = _desbotar(Color(1.0, 1.0, 1.0, 0.8))
	particulas.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	particulas.emission_box_extents = Vector3(0.2, 0.6, 0.1)
	particulas.direction = Vector3(-direcao, 0.0, 0.0)
	particulas.spread = 15.0
	particulas.initial_velocity_min = 4.0
	particulas.initial_velocity_max = 8.0
	particulas.gravity = Vector3.ZERO
	_disparar(particulas)


## Bater as asas: penugem que cai e um anel embaixo.
func bater_de_asas(posicao: Vector3) -> void:
	if not Ajustes.PENUGEM_DAS_ASAS:
		return
	var particulas := _particulas(posicao, 10, 0.7)
	particulas.mesh = _malha_do_estouro
	particulas.color_ramp = _desbotar(Color(Paleta.NUVEM, 0.9))
	particulas.direction = Vector3(0.0, -1.0, 0.0)
	particulas.spread = 60.0
	particulas.initial_velocity_min = 1.5
	particulas.initial_velocity_max = 3.5
	particulas.gravity = Vector3(0.0, -3.0, 0.0)
	particulas.scale_amount_min = 0.4
	particulas.scale_amount_max = 0.9
	_disparar(particulas)
	anel(posicao, Color(1.0, 1.0, 1.0, 0.7), 1.8)


## A pena arrancada por um golpe sai voando, girando, e some.
func pena_arrancada(posicao: Vector3) -> void:
	var cena := get_tree().current_scene
	if not Ajustes.PENA_ARRANCADA_VOANDO or cena == null:
		return
	var pena := MeshInstance3D.new()
	pena.mesh = FormaDePena.malha()
	pena.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	cena.add_child(pena)
	pena.global_position = posicao
	pena.scale = Vector3.ONE * 0.9
	var lado := -1.0 if randf() < 0.5 else 1.0
	var voo := pena.create_tween().set_parallel()
	voo.tween_property(pena, "position", Vector3(lado * 2.2, 1.6, 0.6), 0.5).as_relative() \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	voo.tween_property(pena, "rotation", Vector3(1.5, 3.0, lado * 6.0), 1.4).as_relative()
	voo.chain().tween_property(pena, "position:y", -3.0, 0.9).as_relative().set_trans(Tween.TRANS_SINE)
	voo.tween_property(pena, "scale", Vector3.ONE * 0.2, 0.9)
	voo.chain().tween_callback(pena.queue_free)
	estouro(posicao, Color(Paleta.NUVEM, 0.9), 8, 2.5)


## Texto que sobe e some ("+1" ao repor uma pena).
func numero_flutuante(posicao: Vector3, texto: String, cor: Color) -> void:
	var cena := get_tree().current_scene
	if not Ajustes.NUMERO_FLUTUANTE or cena == null:
		return
	var rotulo := Label3D.new()
	rotulo.text = texto
	rotulo.font = FONTE
	rotulo.font_size = TemaDoJogo.TITULO
	rotulo.pixel_size = 0.006
	rotulo.modulate = cor
	rotulo.outline_modulate = Paleta.CONTORNO
	rotulo.outline_size = 18
	rotulo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	rotulo.no_depth_test = true
	cena.add_child(rotulo)
	rotulo.global_position = posicao
	var animacao := rotulo.create_tween().set_parallel()
	animacao.tween_property(rotulo, "position:y", 1.4, 0.8).as_relative().set_ease(Tween.EASE_OUT)
	animacao.tween_property(rotulo, "modulate:a", 0.0, 0.8).set_delay(0.3)
	animacao.chain().tween_callback(rotulo.queue_free)


func _particulas(posicao: Vector3, quantidade: int, vida: float) -> CPUParticles3D:
	var particulas := CPUParticles3D.new()
	particulas.one_shot = true
	particulas.explosiveness = 1.0
	particulas.amount = quantidade
	particulas.lifetime = vida
	particulas.local_coords = false
	particulas.position = posicao
	return particulas


func _disparar(particulas: CPUParticles3D) -> void:
	var cena := get_tree().current_scene
	if cena == null:
		particulas.free()
		return
	cena.add_child(particulas)
	particulas.emitting = true
	particulas.finished.connect(particulas.queue_free)


func _desbotar(cor: Color) -> Gradient:
	var degrade := Gradient.new()
	degrade.set_color(0, cor)
	degrade.set_color(1, Color(cor, 0.0))
	return degrade


func _material_de_particula(de_frente: bool) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.vertex_color_use_as_albedo = true
	if de_frente:
		material.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		# um ponto macio, não um quadrado chapado (2026-11-17: nada de borda reta de quad)
		material.albedo_texture = ponto_macio()
	return material


## Um ponto de luz redondo e macio (centro cheio, borda em zero), para partículas e brilhos.
static func ponto_macio() -> GradientTexture2D:
	var gradiente := Gradient.new()
	gradiente.set_color(0, Color(1, 1, 1, 1))
	gradiente.add_point(0.45, Color(1, 1, 1, 0.75))
	gradiente.set_color(gradiente.get_point_count() - 1, Color(1, 1, 1, 0))
	var textura := GradientTexture2D.new()
	textura.gradient = gradiente
	textura.fill = GradientTexture2D.FILL_RADIAL
	textura.fill_from = Vector2(0.5, 0.5)
	textura.fill_to = Vector2(0.5, 0.0)
	textura.width = 32
	textura.height = 32
	return textura
