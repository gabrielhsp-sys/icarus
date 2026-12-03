class_name BatalhaDoSol
extends Node3D
## A batalha do Senhor do Sol (decisão E de 2026-11-16). Vem depois do Céu, na mesma partida
## (penas, bênçãos, engenhocas e dracmas vão junto). As regras ficam em ChefeSol; aqui ficam a
## arena (três lajes de chão firme e duas colunas que fazem sombra contra o raio da morte), o
## eclipse, o Senhor do Sol (SenhorDoSol), os ataques (AtaquesDoSol), a ascensão, o alto, a barra
## de vida e a passagem para um dos finais (Finais). Cair para fora da tela: o fio de Ariadne
## salva; sem carretel, Ícaro morre. Atalho de teste (F1, só debug): "Sol a um golpe".
## Voo de Ouro (decisão 4 de 2026-11-26): com as 3 relíquias, depois da supernova elas saem de
## Ícaro, giram em volta dele e viram asas de ouro; ele voa livre (WASD ou setas), as ondas da
## supernova empurram e não ferem, e o golpe final é encostar no coração, que sobe dentro dela.

const CENA_DA_PLATAFORMA := preload("res://scenes/plataformas/plataforma_fixa.tscn")
const CENA_DA_COLUNA := preload("res://scenes/cenario/coluna.tscn")
const CHAO_DA_ARENA := Ajustes.CHAO_DA_ARENA          ## x das três lajes do chão da arena
const LARGURA_DO_CHAO := Ajustes.LARGURA_DO_CHAO_DA_ARENA
const COLUNAS_DA_ARENA := Ajustes.COLUNAS_DA_ARENA    ## colunas nas lajes das pontas: sombra contra o raio da morte
const ALTURA_DO_ALTO := ChefeSol.ALTURA_DA_ASCENSAO + ChefeSol.DEGRAU_DA_ASCENSAO

var chefe: ChefeSol
var reiniciar_ao_cair := true   ## a fumaça desliga para conferir as regras sem depender de pulo
var eclipse := 0.0              ## 0 = céu do dia, 1 = noite (a captura confere)
var _acabou := false
var _chao_da_arena: Array[Plataforma] = []
var _voo_comecou := false
## O voo de ouro na vertical (decisões 2 e 3 de 2026-11-27): a regra em VooDeOuro; aqui a cena.
var voo: VooDeOuro
var empurroes_no_voo := 0       ## quantas ondas bateram em Ícaro (a fumaça e o robô conferem)
var _origem_do_voo := Vector3.ZERO
var _faixas := {}               ## a onda do VooDeOuro -> a faixa desenhada
var _material_da_faixa: StandardMaterial3D

@onready var _icaro: Icaro = $Icaro
@onready var _camera: CameraDaSubida = $Camera
@onready var _plataformas: Node3D = $Plataformas
@onready var _senhor: SenhorDoSol = $SenhorDoSol
@onready var _ataques: AtaquesDoSol = $Ataques
@onready var _ambiente: WorldEnvironment = $Ambiente
@onready var _hud: CanvasLayer = $Hud
@onready var _fundo: CanvasLayer = $Fundo
@onready var _barra: ProgressBar = $BarraDoSol/Centro/Linhas/Vida
@onready var _nome_da_fase: Label = $BarraDoSol/Centro/Linhas/Nome


func _ready() -> void:
	if not Partida.em_andamento:   # atalho de teste: veio direto, sem a subida
		Partida.nova_partida()
	Sons.tocar_musica()
	chefe = ChefeSol.new(Partida.modo.vidas_do_chefe(Ajustes.VIDAS_DO_SENHOR_DO_SOL),
		Partida.modo.tempos_do_chefe(Ajustes.TEMPOS_DO_SENHOR_DO_SOL), Partida.reliquias_no_chefe())
	$Hud/Tutorial.margem_do_rodape = 170.0
	_ataques.icaro = _icaro
	_ataques.senhor = _senhor
	_ataques.camera = _camera
	_ataques.chao_y = 0.0
	_senhor.lugar = Vector3(0.0, Ajustes.ALTURA_DO_CORACAO, 0.0)
	_senhor.montar(_icaro)
	_senhor.flechado.connect(_flechado)
	_montar_arena()
	_ambiente.atualizar(Ajustes.ALTURA_DO_CEU)
	_fundo.acompanhar(Ajustes.ALTURA_DO_CEU)
	_fundo.crescer_o_sol(0.25)
	_icaro.position = Vector3(0.0, 0.3, 0.0)
	# item 5 de 2026-11-17: a câmera da arena enquadra pelo chão, por mais que Ícaro pule
	_camera.na_arena = true
	_camera.piso = 0.0
	_camera.position = Vector3(0.0, CameraDaSubida.passo_na_arena(0.0, 0.0, CameraDaSubida.meia_altura_na_arena(), 0.0),
		Ajustes.DISTANCIA_DA_CAMERA_NA_ARENA)
	_atualizar_partes()
	_atualizar_barra()
	create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT) \
		.tween_method(_escurecer, 0.0, Ajustes.ESCURIDAO_DO_ECLIPSE, Ajustes.TEMPO_DO_ECLIPSE)
	# o nome do chefe primeiro: a conquista "Cara a cara" espera a faixa sair (não a cobre)
	_hud.mostrar_cenario(Textos.NOME_DO_CHEFE, Textos.FRASE_DO_CHEFE)
	Partida.entrar_no_chefe()


## O eclipse (decisão E): o céu escurece para a luz dos ataques ler bem.
func _escurecer(quanto: float) -> void:
	eclipse = quanto
	_fundo.definir_eclipse(quanto)
	_ambiente.definir_eclipse(quanto)
	($LuzESombra as LuzESombra).definir_eclipse(quanto)
	_senhor.definir_eclipse(quanto)


## Ícaro ganha a bênção (menu de teste): a regra é de Partida; aqui só o aviso.
func aplicar_bencao(deus: Bencaos.Deus) -> void:
	if Partida.aplicar_bencao(deus):
		_hud.avisar(Textos.BENCAO_GANHA % Textos.DEUSES[deus])


## Menu de teste (F1): o Sol a um golpe da supernova, no alto.
func pular_para_o_fim() -> void:
	if chefe.fase in [ChefeSol.Fase.SUPERNOVA, ChefeSol.Fase.VOO_DE_OURO, ChefeSol.Fase.VENCIDO, ChefeSol.Fase.ICARO_CAIU]:
		return
	_ataques.parar()
	_montar_ascensao()
	_sumir_o_chao(false)
	_icaro.velocity = Vector3.ZERO
	_icaro.global_position = Vector3(0.0, ALTURA_DO_ALTO + 0.3, 0.0)
	_camera.piso = ALTURA_DO_ALTO
	_camera.position.y = CameraDaSubida.passo_na_arena(0.0, ALTURA_DO_ALTO, CameraDaSubida.meia_altura_na_arena(), 0.0)
	chefe.pular_para_o_fim()
	for parte: String in ["mao_esq", "mao_dir", "mascara"]:
		_senhor.partes[parte].cair()
	_senhor.lugar = Vector3(0.0, ALTURA_DO_ALTO + Ajustes.CORACAO_ACIMA_DO_ALTO, 0.0)
	_senhor.position = _senhor.lugar
	_ataques.chao_y = ALTURA_DO_ALTO
	_ataques.comecar("feixes", "coracao")
	_atualizar_partes()
	_atualizar_barra()


func _physics_process(delta: float) -> void:
	if _acabou:
		return
	var borda_de_baixo: float = _camera.borda_de_baixo()
	_fundo.acompanhar(Ajustes.ALTURA_DO_CEU + maxf(0.0, _camera.position.y - Ajustes.CAMERA_ACIMA_DE_ICARO) * 0.3)
	if not chefe.icaro_pode_morrer():   # no voo de ouro não se morre: nem penas nem queda contam
		_passo_do_voo(delta)
		return
	if chefe.fase >= ChefeSol.Fase.ASCENSAO and _icaro.is_physics_processing() and _icaro.is_on_floor() and not _icaro.sendo_puxado:
		_camera.piso = _icaro.global_position.y   # a plataforma de onde ele sai nunca some da tela
	if chefe.fase == ChefeSol.Fase.ASCENSAO and _ataques.coracao_pode_subir():
		# o coração sobe junto, um pouco acima da tela vista (a origem dos feixes não some), até o alto
		_senhor.lugar.y = minf(ALTURA_DO_ALTO + Ajustes.CORACAO_ACIMA_DO_ALTO, _camera.position.y + Ajustes.CORACAO_ACIMA_DA_CAMERA)
	if chefe.fase == ChefeSol.Fase.ASCENSAO and _icaro.is_on_floor() \
			and _icaro.global_position.y >= ALTURA_DO_ALTO - 0.5 and chefe.chegou_ao_alto():
		_comecar_o_alto()
	for pedido: Dictionary in chefe.avancar(delta):
		_ataques.comecar(pedido["ataque"], pedido["parte"])
	_atualizar_partes()
	if Partida.penas.acabaram() and not _acabou:
		_morrer()
	elif reiniciar_ao_cair and not _icaro.sendo_puxado and _icaro.global_position.y < borda_de_baixo - Ajustes.MARGEM_DA_QUEDA:
		_caiu_da_tela(borda_de_baixo)


func _flechado(parte: String) -> void:
	var no: ParteDoSol = _senhor.partes[parte]
	match chefe.flechada(parte):
		ChefeSol.Flechada.RICOCHETEOU, ChefeSol.Flechada.IGNORADA:
			no.bloquear()
			Sons.tocar("escudo_bloqueou")
		ChefeSol.Flechada.FERIU:
			no.piscar()
			Sons.tocar("sol_ferido")
		ChefeSol.Flechada.PARTE_CAIU:
			_parte_caiu(parte)
		ChefeSol.Flechada.MUDOU_DE_FASE:
			if parte != "coracao":
				_parte_caiu(parte)
			_mudou_de_fase()
		ChefeSol.Flechada.SUPERNOVA:
			_supernova()
	_atualizar_partes()
	_atualizar_barra()


func _atualizar_barra() -> void:
	_barra.max_value = chefe.vida_cheia
	_barra.value = chefe.vida
	_nome_da_fase.text = Textos.FASES_DO_CHEFE.get(chefe.fase, "")


## O que cada parte mostra: viva, segura a flecha; o olho abrindo e aberto; as placas da casca.
func _atualizar_partes() -> void:
	for nome: String in _senhor.partes:
		var parte: ParteDoSol = _senhor.partes[nome]
		parte.definir_alvo(chefe.viva(nome))
		var aberto: float = {ChefeSol.Olho.FECHADO: 0.0, ChefeSol.Olho.ABRINDO: 0.4, ChefeSol.Olho.ABERTO: 1.0}[chefe.olho(nome)]
		if nome == "mascara" and chefe.fase == ChefeSol.Fase.MAOS:
			aberto = 0.2   # a máscara espera, de olho entreaberto
		parte.definir_abertura(aberto)
	(_senhor.partes["coracao"] as ParteDoSol).definir_placas(chefe.placas())


func _parte_caiu(parte: String) -> void:
	_senhor.partes[parte].cair()
	Sons.tocar("sol_ferido")
	Efeitos.hit_stop()
	Efeitos.tremer(Ajustes.TRAUMA_NA_EXPLOSAO * 0.6)
	Efeitos.estouro(_senhor.centro(), Paleta.BRONZE, 24, 6.0)   # placas da casca quebrando


func _mudou_de_fase() -> void:
	_ataques.parar()
	match chefe.fase:
		ChefeSol.Fase.MASCARA:
			_hud.avisar(Textos.AVISO_DA_MASCARA)
		ChefeSol.Fase.CORACAO:
			Efeitos.estouro(_senhor.centro(), Paleta.BRONZE, 50, 9.0)
			Efeitos.anel(_senhor.centro(), Color(Paleta.LUZ_DO_AVISO, Efeitos.forca_do_flash(0.9)), 5.0)
			Sons.tocar("plataforma_quebrando")
			_hud.avisar(Textos.AVISO_DO_CORACAO)
		ChefeSol.Fase.ASCENSAO:
			_comecar_a_ascensao()


# --- a arena, a ascensão e o alto -------------------------------------------------------------

func _montar_arena() -> void:
	for x in CHAO_DA_ARENA:
		_chao_da_arena.append(_por_plataforma(x, 0.0, LARGURA_DO_CHAO, true))
	for x in COLUNAS_DA_ARENA:
		var coluna: Node3D = CENA_DA_COLUNA.instantiate()
		coluna.position = Vector3(x + Ajustes.LADO_DO_SOL * 0.6, 0.0, -0.6)
		_plataformas.add_child(coluna)


func _montar_ascensao() -> void:
	if _plataformas.has_meta("ascensao"):
		return
	_plataformas.set_meta("ascensao", true)
	for p: Dictionary in ChefeSol.plataformas_da_ascensao():
		_por_plataforma(p["x"], p["y"], Plataforma.LARGURA_DA_CENA, false)
	for x in CHAO_DA_ARENA:
		_por_plataforma(x, ALTURA_DO_ALTO, LARGURA_DO_CHAO, true)


func _por_plataforma(x: float, y: float, largura: float, firme: bool) -> Plataforma:
	var plataforma: Plataforma = CENA_DA_PLATAFORMA.instantiate()
	plataforma.largura = largura
	plataforma.position = Vector3(x, y, 0.0)
	if firme:   # segura Ícaro mesmo logo depois do dano (Icaro.CAMADA_DO_CHAO_FIRME)
		plataforma.collision_layer = 1 << (Icaro.CAMADA_DO_CHAO_FIRME - 1)
	_plataformas.add_child(plataforma)
	return plataforma


func _comecar_a_ascensao() -> void:
	_montar_ascensao()
	_hud.avisar(Textos.AVISO_DA_ASCENSAO)
	Sons.tocar("chefe_fogo")
	Efeitos.tremer(0.5)
	_sumir_o_chao(true)


## O chão da arena some (a ascensão): pisca durante o aviso e sai.
func _sumir_o_chao(com_aviso: bool) -> void:
	if com_aviso:
		var pisca := create_tween().set_loops(8)
		for laje in _chao_da_arena:
			pisca.parallel().tween_property(laje.get_node("Visual"), "visible", false, 0.0)
		pisca.tween_interval(Ajustes.AVISO_DO_CHAO_SUMINDO / 16.0)
		for laje in _chao_da_arena:
			pisca.parallel().tween_property(laje.get_node("Visual"), "visible", true, 0.0)
		pisca.tween_interval(Ajustes.AVISO_DO_CHAO_SUMINDO / 16.0)
		await pisca.finished
	for laje in _chao_da_arena:
		if is_instance_valid(laje):
			Efeitos.poeira(laje.global_position, Color(Paleta.MARMORE, 0.8))
			laje.queue_free()
	_chao_da_arena.clear()
	for filho in _plataformas.get_children():
		if filho.position.y < 1.0 and not filho is Plataforma:
			filho.queue_free()   # as colunas da arena caem junto


func _comecar_o_alto() -> void:
	_ataques.chao_y = ALTURA_DO_ALTO
	_hud.avisar(Textos.AVISO_DO_ALTO_DO_CHEFE)


func _supernova() -> void:
	_ataques.parar()
	_atualizar_barra()
	Sons.tocar("supernova")
	_hud.avisar(Textos.AVISO_DA_SUPERNOVA)
	_senhor.crescer(1.6, Ajustes.TEMPO_DA_SUPERNOVA)
	var clarao := create_tween()
	clarao.tween_method(func(v: float) -> void: _ambiente.brilho_extra = v, 0.0, Efeitos.brilho_do_ambiente(Ajustes.BLOOM_DA_EXPLOSAO * 1.5), Ajustes.TEMPO_DA_SUPERNOVA)
	await get_tree().create_timer(Ajustes.TEMPO_DA_SUPERNOVA).timeout
	if not is_inside_tree():
		return
	Efeitos.tremer(Ajustes.TRAUMA_NA_EXPLOSAO * 2.0)
	Efeitos.flash_de_dano()
	match chefe.supernova_acabou():
		ChefeSol.Desfecho.ICARO_CAI:
			_hud.avisar(Textos.AVISO_ICARO_CAI)
			_terminar_com_clarao(Finais.Final.VERDADEIRO)
		ChefeSol.Desfecho.ICARO_AGUENTA:
			create_tween().tween_method(func(v: float) -> void: _ambiente.brilho_extra = v,
				Efeitos.brilho_do_ambiente(Ajustes.BLOOM_DA_EXPLOSAO * 1.5), Efeitos.brilho_do_ambiente(Ajustes.BLOOM_DA_EXPLOSAO * 0.4), 1.5)
			_comecar_o_voo_de_ouro()
	_atualizar_partes()
	_atualizar_barra()


# --- o voo de ouro (decisão 4) ----------------------------------------------------------------

## As relíquias saem de Ícaro, giram em volta dele e viram as asas de ouro; aí começa o voo.
func _comecar_o_voo_de_ouro() -> void:
	Sons.tocar("reliquia")
	_icaro.voar_livre(true)
	_icaro.set_physics_process(false)   # parado no ar enquanto as relíquias giram
	var reliquias: Array[Node3D] = []
	for id: String in Reliquias.TODAS:
		var reliquia: Node3D = Reliquia.MODELOS[id].instantiate()
		add_child(reliquia)
		EstiloToon.aplicar(reliquia, Paleta.BRONZE_ESCURO, Ajustes.ESPESSURA_DO_CONTORNO * 1.5)
		if Ajustes.LUZ_DAS_RELIQUIAS:
			var luz := OmniLight3D.new()
			luz.light_color = Paleta.DOURADO_CLARO
			luz.light_energy = 1.5
			luz.omni_range = 2.5
			reliquia.add_child(luz)
		reliquias.append(reliquia)
	_girar_reliquias(0.0, reliquias)
	var giro := create_tween()
	giro.tween_method(_girar_reliquias.bind(reliquias), 0.0, 1.0, Ajustes.TEMPO_DAS_RELIQUIAS) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await giro.finished
	if not is_inside_tree():
		return
	for reliquia in reliquias:
		Efeitos.estouro(reliquia.global_position, Paleta.DOURADO_CLARO, 16, 5.0)
		reliquia.queue_free()
	Efeitos.anel(_icaro.centro(), Color(Paleta.DOURADO_CLARO, Efeitos.forca_do_flash(0.9)), 3.0)
	_icaro.ganhar_asas_de_ouro()
	Sons.tocar("bencao")
	_hud.avisar(Textos.AVISO_DO_VOO_DE_OURO)
	$Hud/Tutorial.mostrar_na_hora("voar")
	_icaro.set_physics_process(true)
	# decisões 2 e 3 de 2026-11-27: a subida na vertical, a câmera de lado; o corredor é o meio da arena
	_origem_do_voo = Vector3(_camera.global_position.x, _icaro.centro().y, _icaro.global_position.z)
	voo = VooDeOuro.new(Ajustes.ALTURA_DO_VOO, randi())
	voo.posicao.x = clampf(_icaro.global_position.x - _origem_do_voo.x, -Ajustes.LARGURA_DO_CORREDOR, Ajustes.LARGURA_DO_CORREDOR)
	_camera.no_voo = _icaro
	_plataformas.visible = false   # Ícaro voa através delas; ficariam passando pela frente
	_voo_comecou = true


## t de 0 a 1: as três relíquias saem do peito de Ícaro, abrem até RAIO_DAS_RELIQUIAS girando e
## fecham nas costas dele, onde ficam as asas. Só movimento de objetos.
func _girar_reliquias(t: float, reliquias: Array[Node3D]) -> void:
	var raio := Ajustes.RAIO_DAS_RELIQUIAS * sin(PI * t)
	var centro := _icaro.centro() + Vector3(0.0, 0.3 * t, -0.3 * t)
	for i in reliquias.size():
		var angulo := TAU * (float(i) / reliquias.size() + Ajustes.VOLTAS_DAS_RELIQUIAS * t)
		reliquias[i].global_position = centro + Vector3(cos(angulo) * raio, sin(angulo) * raio * 0.45, sin(angulo) * raio * 0.6)
		reliquias[i].rotation.y = angulo * 2.0
		reliquias[i].scale = Vector3.ONE * (0.4 + 1.0 * sin(PI * t))


func _coracao() -> Vector3:
	return (_senhor.partes["coracao"] as ParteDoSol).global_position


## Um quadro do voo de ouro: Ícaro sobe rumo ao coração (VooDeOuro), a câmera de lado o segue, as
## faixas descem do alto; a que bate fora do vão empurra para baixo (tranco, brilho e som); chegar vence.
func _passo_do_voo(delta: float) -> void:
	if not _voo_comecou:
		# a câmera centra Ícaro já no giro das relíquias (pelo piso, Ícaro ficava no pé da tela)
		_camera.piso = _icaro.global_position.y - CameraDaSubida.meia_altura_na_arena() + Ajustes.MARGEM_DO_CHAO_NA_ARENA
		return
	var eventos := voo.avancar(delta, _icaro.lado_do_voo())
	_icaro.global_position = _origem_do_voo + Vector3(voo.posicao.x, voo.posicao.y, 0.0) \
		- Vector3(0.0, _icaro.centro().y - _icaro.global_position.y, 0.0)
	# o coração espera no alto da tela e, quando Ícaro chega perto, fica onde está (o fim do voo)
	var alto_da_tela := _camera.global_position.y + CameraDaSubida.meia_altura_na_arena() * Ajustes.CORACAO_NO_ALTO_DA_TELA
	var coracao := Vector3(_origem_do_voo.x, minf(_origem_do_voo.y + voo.altura, alto_da_tela), _origem_do_voo.z)
	_senhor.lugar = coracao - (_coracao() - _senhor.global_position)
	for evento in eventos:
		match evento:
			"onda":
				_soltar_faixa(voo.ondas.back())
				Sons.tocar("chefe_fogo")
			"empurrou":
				empurroes_no_voo += 1
				Sons.tocar("onda_bateu")
				Efeitos.tremer(0.45)
				Efeitos.estouro(_icaro.centro(), Paleta.BRASA, 14, 5.0)
				Efeitos.anel(_icaro.centro(), Color(Paleta.DOURADO_CLARO, Efeitos.forca_do_flash(0.8)), 2.2)
	for onda: VooDeOuro.Onda in _faixas.keys():
		var faixa: Node3D = _faixas[onda]
		if not onda in voo.ondas:
			faixa.queue_free()
			_faixas.erase(onda)
			continue
		faixa.global_position = _origem_do_voo + Vector3(0.0, onda.y, 0.0)
	if "chegou" in eventos and chefe.tocou_o_coracao():
		_vencer()


## A faixa de uma onda: brasa de um lado a outro da tela, aberta no vão (x da onda, LARGURA_DO_VAO).
func _soltar_faixa(onda: VooDeOuro.Onda) -> void:
	if _material_da_faixa == null:
		_material_da_faixa = StandardMaterial3D.new()
		_material_da_faixa.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_material_da_faixa.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_material_da_faixa.vertex_color_use_as_albedo = true
		_material_da_faixa.cull_mode = BaseMaterial3D.CULL_DISABLED
		_material_da_faixa.disable_fog = true   # a névoa da supernova lavava a brasa
	var faixa := MeshInstance3D.new()
	faixa.mesh = _malha_da_faixa(onda.vao)
	faixa.material_override = _material_da_faixa
	faixa.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(faixa)
	faixa.global_position = _origem_do_voo + Vector3(0.0, onda.y, 0.0)
	_faixas[onda] = faixa


## Dois retângulos de fogo escuro, um de cada lado do vão (do vão até além da borda da tela), vermelhão
## no meio da espessura e vinho nas bordas (claro, o fogo sumia no dourado da supernova), e uma beira
## clara em cada lado do vão, para o vão ler de longe.
func _malha_da_faixa(vao: float) -> ArrayMesh:
	var forte := Color(Paleta.VERMELHAO, 0.95)
	var fraco := Color(Paleta.VINHO, 0.85)
	var beira := Color(Paleta.DOURADO_CLARO, 0.95)
	var meia := Ajustes.ESPESSURA_DA_FAIXA / 2.0
	var longe := Ajustes.LARGURA_DO_CORREDOR + 8.0
	var meio_vao := Ajustes.LARGURA_DO_VAO / 2.0
	var malha := SurfaceTool.new()
	malha.begin(Mesh.PRIMITIVE_TRIANGLES)
	for trecho in [[-longe, vao - meio_vao], [vao + meio_vao, longe]]:
		var a: float = trecho[0]
		var b: float = trecho[1]
		for metade in [[meia, 0.0], [0.0, -meia]]:   # de cima para o meio e do meio para baixo
			var y1: float = metade[0]
			var y2: float = metade[1]
			var c1 := forte if y1 == 0.0 else fraco
			var c2 := forte if y2 == 0.0 else fraco
			for v in [[a, y1, c1], [b, y1, c1], [b, y2, c2], [a, y1, c1], [b, y2, c2], [a, y2, c2]]:
				malha.set_color(v[2])
				malha.add_vertex(Vector3(v[0], v[1], 0.0))
	for x in [vao - meio_vao, vao + meio_vao]:   # as beiras do vão
		for v in [[x - 0.08, meia], [x + 0.08, meia], [x + 0.08, -meia], [x - 0.08, meia], [x + 0.08, -meia], [x - 0.08, -meia]]:
			malha.set_color(beira)
			malha.add_vertex(Vector3(v[0], v[1] * 1.3, 0.01))
	return malha.commit()


func _vencer() -> void:
	Sons.tocar("sol_vencido")
	Efeitos.estouro(_coracao(), Paleta.DOURADO_CLARO, 60, 9.0)
	Efeitos.anel(_coracao(), Paleta.DOURADO, 6.0)
	Efeitos.hit_stop()
	_terminar(Finais.Final.SECRETO)


func _terminar(final: Finais.Final) -> void:
	_acabou = true
	_ataques.parar()
	Partida.encerrar(final)
	await get_tree().create_timer(Ajustes.TEMPO_DO_RESPIRO_ANTES_DO_FINAL).timeout
	if is_inside_tree():
		Telas.trocar_para(Finais.cena(final))


## Sem as relíquias (decisão 4 de 2026-11-27): o golpe final vira um clarão até o branco total, e a
## cutscene do mito entra num fade do branco.
func _terminar_com_clarao(final: Finais.Final) -> void:
	_acabou = true
	_ataques.parar()
	Partida.encerrar(final)
	Telas.trocar_com_clarao(Finais.cena(final))


func _morrer() -> void:
	_acabou = true
	_ataques.parar()
	Partida.encerrar(Finais.Final.NENHUM)
	await get_tree().create_timer(1.2).timeout
	if is_inside_tree():
		Telas.trocar_para(Telas.FIM_DE_PARTIDA)


## Fora da tela: o fio de Ariadne puxa de volta para a plataforma segura mais baixa à vista;
## sem carretel (ou sem plataforma), Ícaro morre.
func _caiu_da_tela(borda_de_baixo: float) -> void:
	var destino: Plataforma = null
	for filho in _plataformas.get_children():
		var plataforma := filho as Plataforma
		if plataforma != null and not plataforma.is_queued_for_deletion() and plataforma.global_position.y >= borda_de_baixo + 0.5 \
				and (destino == null or plataforma.global_position.y < destino.global_position.y):
			destino = plataforma
	if destino != null and (Partida.invencivel or Partida.fio.salvar_da_queda()):
		_icaro.puxar_pelo_fio(destino)
		if not Partida.invencivel:
			Partida.fio_usado.emit()
		return
	_morrer()
