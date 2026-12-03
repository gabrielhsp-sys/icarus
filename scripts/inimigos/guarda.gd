class_name Guarda
extends Area3D
## Guarda de Minos (Creta, docs/REWORK.md): arqueiro parado numa plataforma. Atira quando tem
## linha de visão até Ícaro: o que tapa a visão é a cobertura (plataformas, colunas) e o que é
## sólido (torres). Desde G-030 não há sombra na subida. Antes de cada disparo a mira aparece como
## uma linha vermelha (regras da mira em MiraDoGuarda; o desenho em AvisoDeAtaque). Encostar nele não dá golpe: o perigo é a
## flecha. Vida em VidaDoInimigo (números em Ajustes): o guarda com escudo bloqueia a flecha que vem
## de frente; pisca a cada flechada e mostra a barrinha de vida.
## Desde G-028: o guarda em torre (Cidade) fica no alto de uma torre na borda e atira de mais
## longe; qualquer guarda pode sair de elite (borda dourada, maior, aguenta mais); derrubado, dá
## dracmas; o boneco de cera (Alvo) atrai a mira.
## Desde 2026-11-26 (decisão 3) o escudo se lê: um aspis grande de bronze com aro brilhando, do lado
## para onde o guarda olha (o lado que bloqueia, a mesma regra de G-027) e virado um pouco para a
## câmera; um ícone de escudo sobre a cabeça; a flecha que bate nele quica com faíscas (Flecha).

const CENA_DA_FLECHA := preload("res://scenes/inimigos/flecha_inimiga.tscn")
const COR_DO_ESTOURO := Paleta.VERMELHAO
const COR_DO_BRONZE := Color(Paleta.DOURADO, 0.95)
const OLHO := Vector3(0.0, 1.35, 0.0)
const Estado := MiraDoGuarda.Estado
const CENA_DA_TORRE := preload("res://assets/models/grecia/torre.glb")
const CENA_DO_ELMO := preload("res://assets/models/grecia/elmo.glb")
## O elmo no espaço do modelo do guarda (Kenney, cabeçudo): a frente do modelo é +Z e a do elmo, +X.
const ELMO_NO_MODELO := Vector3(0.0, 1.28, 0.02)
const ESCALA_DO_ELMO := 1.9
const ICONE_DO_ESCUDO := preload("res://assets/shaders/icone_do_escudo.gdshader")

@export var com_escudo := false
## "guarda", "guarda_com_escudo" ou "guarda_em_torre" (G-028); vazio = pelo com_escudo.
var tipo := ""
var elite := false

var mira := MiraDoGuarda.new(Partida.modo.tempo_de_aviso(Ajustes.TEMPO_DE_MIRA), Ajustes.RECARGA_DO_GUARDA, Ajustes.MEMORIA_DA_MIRA, Ajustes.TEMPO_PARA_VER, Ajustes.TRAVA_DA_MIRA)
var vida: VidaDoInimigo
var _icaro: Icaro
var _virado := 1.0
var _piscando := 0.0
var _ponta_da_mira := PontaDaLinha.new()   ## onde a linha termina, suave (decisão F)
var _brilho_do_aro := 0.0
var _escudo: Node3D
var _aro: StandardMaterial3D
var _icone: MeshInstance3D
var _ponto_travado: Variant = null   ## para onde a flecha vai, depois que a mira trava (G-029)

@onready var _visual: Node3D = $Visual
@onready var _animacao: AnimationPlayer = $Visual/Modelo/AnimationPlayer
@onready var _mira: AvisoDeAtaque = $Mira
@onready var _barra: Node3D = $Barra
@onready var _cheio: Node3D = $Barra/Cheio


func _ready() -> void:
	add_to_group(Inimigo.GRUPO)
	if tipo == "":
		tipo = "guarda_com_escudo" if com_escudo else "guarda"
	com_escudo = tipo == "guarda_com_escudo"
	vida = TiposDeInimigo.vida(tipo, elite)
	_montar_escudo()
	_barra.visible = vida.mostra_barra()
	if tipo == "guarda_em_torre":
		var torre: Node3D = CENA_DA_TORRE.instantiate()
		torre.name = "Torre"
		add_child(torre)
		EstiloToon.aplicar(torre)
		Solido.anexar(self, Vector2(0.0, -Ajustes.ALTURA_DA_TORRE / 2.0), Vector2(Ajustes.LARGURA_DA_TORRE, Ajustes.ALTURA_DA_TORRE))
	_vestir()
	EstiloToon.aplicar(_barra)
	if elite:
		_visual.scale *= Ajustes.ESCALA_DA_ELITE
		_escudo.scale *= Ajustes.ESCALA_DA_ELITE
		EstiloToon.aplicar(_visual, InimigoVoador.COR_DO_OURO, Ajustes.ESPESSURA_DO_CONTORNO_DOS_PERSONAGENS * 1.8)
		(_cheio as MeshInstance3D).material_override = _material_dourado()
	else:
		EstiloToon.personagem(_visual)
	_animacao.get_animation("idle").loop_mode = Animation.LOOP_LINEAR
	_animacao.play("idle")


## O aspis (decisão 3): disco de bronze, umbo no meio e aro claro que pulsa; e o ícone sobre a
## cabeça. Feitos aqui, com as cores da Paleta, e só visíveis no guarda com escudo.
func _montar_escudo() -> void:
	_escudo = Node3D.new()
	_escudo.name = "Escudo"
	add_child(_escudo)
	var disco := MeshInstance3D.new()
	var cilindro := CylinderMesh.new()
	cilindro.top_radius = Ajustes.RAIO_DO_ESCUDO_DO_GUARDA
	cilindro.bottom_radius = Ajustes.RAIO_DO_ESCUDO_DO_GUARDA
	cilindro.height = 0.08
	cilindro.radial_segments = 28
	cilindro.rings = 1
	var bronze := StandardMaterial3D.new()
	bronze.resource_name = "bronze"
	cilindro.material = bronze
	disco.mesh = cilindro
	disco.rotation.x = PI / 2.0   # a face do disco olha para +Z do Escudo
	_escudo.add_child(disco)
	var umbo := MeshInstance3D.new()
	var esfera := SphereMesh.new()
	esfera.radius = Ajustes.RAIO_DO_ESCUDO_DO_GUARDA * 0.25
	esfera.height = esfera.radius
	var dourado := StandardMaterial3D.new()
	dourado.resource_name = "dourado_escuro"
	esfera.material = dourado
	umbo.mesh = esfera
	umbo.position.z = 0.05
	_escudo.add_child(umbo)
	var aro := MeshInstance3D.new()
	var toro := TorusMesh.new()
	toro.inner_radius = Ajustes.RAIO_DO_ESCUDO_DO_GUARDA - 0.05
	toro.outer_radius = Ajustes.RAIO_DO_ESCUDO_DO_GUARDA + 0.03
	toro.rings = 28
	toro.ring_segments = 6
	aro.mesh = toro
	aro.rotation.x = PI / 2.0
	aro.position.z = 0.03
	_aro = StandardMaterial3D.new()
	_aro.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_aro.albedo_color = Paleta.DOURADO_CLARO
	aro.material_override = _aro
	aro.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_escudo.add_child(aro)
	EstiloToon.personagem(_escudo)
	_icone = MeshInstance3D.new()
	_icone.name = "IconeDoEscudo"
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * Ajustes.TAMANHO_DO_ICONE_DO_ESCUDO
	_icone.mesh = quad
	var material := ShaderMaterial.new()
	material.shader = ICONE_DO_ESCUDO
	material.render_priority = 10
	material.set_shader_parameter("bronze", Paleta.BRONZE)
	material.set_shader_parameter("aro", Paleta.DOURADO_CLARO)
	material.set_shader_parameter("tinta", Paleta.FIGURA_NEGRA)
	_icone.material_override = material
	_icone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_icone.position = Vector3(0.0, Ajustes.ALTURA_DO_ICONE_DO_ESCUDO, 0.3)
	add_child(_icone)
	_escudo.visible = com_escudo
	_icone.visible = com_escudo and Ajustes.ICONE_DO_ESCUDO
	_posicionar_escudo(0.0)


## O escudo fica do lado para onde o modelo olha agora (o lado que bloqueia), na frente do corpo, e
## vira um pouco para a câmera: de perfil o disco era uma fatia de 7 cm e ninguém o via.
func _posicionar_escudo(delta: float) -> void:
	if not com_escudo:
		return
	var frente := Vector3(sin(_visual.rotation.y), 0.0, cos(_visual.rotation.y))
	var normal := (frente + Vector3(0.0, 0.0, Ajustes.ESCUDO_VIRADO_PARA_A_CAMERA)).normalized()
	var escala := Ajustes.ESCALA_DA_ELITE if elite else 1.0
	_escudo.position = Vector3(_visual.position.x, 0.0, 0.0) + frente * Ajustes.ESCUDO_A_FRENTE * escala \
		+ Vector3(0.0, Ajustes.ALTURA_DO_ESCUDO_DO_GUARDA * escala, Ajustes.ESCUDO_PERTO_DA_CAMERA)
	_escudo.basis = Basis.looking_at(-normal).scaled(Vector3.ONE * escala)
	_brilho_do_aro += delta
	_aro.albedo_color = Paleta.DOURADO_CLARO.lerp(Color.WHITE, 0.35 + 0.35 * sin(_brilho_do_aro * 5.0)) if Ajustes.BRILHO_DO_ESCUDO else Paleta.DOURADO_CLARO


## O guarda é o boneco do Mini Dungeon (Kenney, CC0) vestido de hoplita (G-031): um elmo
## coríntio com crista, preso ao osso da cabeça para acompanhar as animações.
func _vestir() -> void:
	var modelo := _visual.get_node("Modelo") as Node3D
	var esqueletos := modelo.find_children("*", "Skeleton3D", true, false)
	if esqueletos.is_empty():
		return
	var esqueleto := esqueletos[0] as Skeleton3D
	var preso := BoneAttachment3D.new()
	preso.name = "Elmo"
	esqueleto.add_child(preso)
	preso.bone_name = "head"
	var elmo: Node3D = CENA_DO_ELMO.instantiate()
	preso.add_child(elmo)
	elmo.global_transform = modelo.global_transform * Transform3D(Basis(Vector3.UP, -PI / 2.0) * Basis.from_scale(Vector3.ONE * ESCALA_DO_ELMO), ELMO_NO_MODELO)


## Estado da mira (o teste de fumaça e a sonda olham isto).
var estado: Estado:
	get: return mira.estado


func _physics_process(delta: float) -> void:
	_piscar(delta)
	if _icaro == null:
		_icaro = get_tree().get_first_node_in_group("icaro") as Icaro
	if _icaro == null or not Partida.em_andamento:
		return
	_girar(delta)
	_posicionar_escudo(delta)
	_travar_a_mira()
	var antes := mira.estado
	if mira.passo(delta, enxerga()):
		_atirar()
	elif mira.estado != antes:
		if mira.estado == MiraDoGuarda.Estado.MIRANDO:
			_animacao.play("holding-right", 0.15)
			Sons.tocar("guarda_mira")
		elif mira.estado == MiraDoGuarda.Estado.VIGIANDO:
			_animacao.play("idle", 0.2)
	_mostrar_mira()


## Vira para Ícaro. O guarda com escudo gira devagar (GIRO_DO_GUARDA_COM_ESCUDO): quem passa por
## ele e atira logo acerta as costas. O lado do escudo é para onde o modelo está virado agora.
func _girar(delta: float) -> void:
	var dx := _alvo().x - global_position.x
	var alvo := (PI / 2.0) * signf(dx) if absf(dx) > 0.05 else _visual.rotation.y
	if com_escudo:
		_visual.rotation.y = move_toward(_visual.rotation.y, alvo, Ajustes.GIRO_DO_GUARDA_COM_ESCUDO * delta)
	else:
		_visual.rotation.y = lerpf(_visual.rotation.y, alvo, 1.0 - exp(-8.0 * delta))
	_virado = signf(sin(_visual.rotation.y))


## Ícaro perto e sem cobertura nem nada sólido no caminho da flecha até o peito dele (ou o
## boneco de cera perto).
func enxerga() -> bool:
	if _icaro == null:
		return false
	var olho := global_position + OLHO
	var alvo := _alvo()
	if olho.distance_to(alvo) > _alcance():
		return false
	if _isca() == null and _icaro.caido:
		return false
	if Solido.no_caminho(get_world_3d(), olho, alvo) != null:   # a torre não é cobertura, mas para a flecha
		return false
	return not Cobertura.no_caminho(olho, alvo, Cobertura.caixas(get_tree()), Ajustes.FOLGA_DA_FLECHA_INIMIGA)


## A flecha andando em `direcao` bate no escudo? (pergunta antes de atingir: a que bate quica)
func bloqueia(direcao: Vector3) -> bool:
	return vida.bloqueia(direcao, _virado)


## Atingido por uma flecha de Ícaro andando em `direcao`: perde vida, pisca, ou o escudo bloqueia.
func atingido(direcao := Vector3.ZERO) -> void:
	match vida.acertar(direcao, _virado):
		VidaDoInimigo.Resultado.BLOQUEADA:
			Sons.tocar("escudo_bloqueou")
			Efeitos.anel(_escudo.global_position, COR_DO_BRONZE, 1.0)
			if Ajustes.FAISCAS_NO_ESCUDO:
				Efeitos.estouro(_escudo.global_position, Paleta.DOURADO_CLARO, Ajustes.FAISCAS_DO_ESCUDO, 6.0)
		VidaDoInimigo.Resultado.FERIDO:
			Sons.tocar("acerto")
			_piscando = Ajustes.TEMPO_DO_PISCAR_DO_INIMIGO
			_cheio.scale.x = vida.fracao()
			_cheio.position.x = -0.4 * (1.0 - vida.fracao())
		VidaDoInimigo.Resultado.DERRUBADO:
			Sons.tocar("guarda")
			var dracmas := TiposDeInimigo.dracmas(tipo, elite)
			Partida.ganhar_dracmas(dracmas)
			Partida.inimigo_derrubado()
			Sons.tocar("dracmas")
			Efeitos.numero_flutuante(global_position + OLHO + Vector3(0.0, 0.6, 0.0), "+%d" % dracmas, InimigoVoador.COR_DO_OURO)
			if Ajustes.ESTOURO_DO_INIMIGO:
				Efeitos.estouro(global_position + OLHO, COR_DO_ESTOURO, 30, 6.0)
				Efeitos.anel(global_position + OLHO, Color(1.0, 1.0, 1.0, 0.9), 2.0)
			Efeitos.hit_stop()
			queue_free()


func _alcance() -> float:
	return Ajustes.ALCANCE_DO_GUARDA_EM_TORRE if tipo == "guarda_em_torre" else Ajustes.ALCANCE_DO_GUARDA


func _isca() -> Node3D:
	return Alvo.isca_perto(get_tree(), global_position, _alcance())


## Para onde a mira vai: o boneco de cera perto ou o peito de Ícaro.
func _alvo() -> Vector3:
	var isca := _isca()
	return isca.global_position + Vector3(0.0, 0.9, 0.0) if isca != null else _icaro.peito()


## Guarda o ponto quando a mira trava e esquece quando ela volta a seguir.
func _travar_a_mira() -> void:
	if not mira.travada():
		_ponto_travado = null
	elif _ponto_travado == null:
		_ponto_travado = _ponto_previsto(global_position + OLHO)


## Depois de travada, a flecha vai ao ponto guardado.
func _para_onde_atirar(saida: Vector3) -> Vector3:
	return _ponto_travado if _ponto_travado != null else _ponto_previsto(saida)


## O boneco de cera fica parado; Ícaro, a flecha mira onde ele vai estar (G-029), contando também o
## que falta da trava.
func _ponto_previsto(saida: Vector3) -> Vector3:
	if _isca() != null:
		return _alvo()
	var adiante := _alvo() + _icaro.velocity * Ajustes.TRAVA_DA_MIRA * Ajustes.ANTECIPACAO_DA_MIRA
	return MiraDoGuarda.ponto_previsto(saida, adiante, _icaro.velocity, Ajustes.VELOCIDADE_DA_FLECHA_INIMIGA * Partida.modo.velocidade, Ajustes.ANTECIPACAO_DA_MIRA)


func _material_dourado() -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = InimigoVoador.COR_DO_OURO
	return material


func _atirar() -> void:
	var saida := global_position + OLHO
	var flecha: FlechaInimiga = CENA_DA_FLECHA.instantiate()
	get_parent().add_child(flecha)
	flecha.lancar(saida, (_para_onde_atirar(saida) - saida).normalized())
	Sons.tocar("flecha_inimiga")
	_animacao.play("holding-right-shoot", 0.05)


## Pisca a cada flechada: some e volta algumas vezes por TEMPO_DO_PISCAR_DO_INIMIGO.
func _piscar(delta: float) -> void:
	if _piscando <= 0.0:
		return
	_piscando -= delta
	_visual.visible = _piscando <= 0.0 or fmod(_piscando, 0.1) < 0.05


## A linha do aviso (AvisoDeAtaque, G-032): seguindo, do arco até Ícaro, cada vez mais forte; quando
## a mira trava, grossa e clara até onde a flecha vai de verdade (é a hora de sair da frente).
func _mostrar_mira() -> void:
	if mira.estado != MiraDoGuarda.Estado.MIRANDO or not Ajustes.MIRA_ANUNCIADA:
		_mira.esconder()
		_ponta_da_mira.reiniciar()
		return
	var de := global_position + OLHO
	var ponta := _ponta_da_mira.atualizar(_alvo(), _para_onde_atirar(de), mira.travada(), get_physics_process_delta_time())
	_mira.mostrar(de, ponta, mira.progresso(), mira.travada())
