class_name BatalhaDoSol
extends Node3D
## A batalha do chefe Sol (docs/REWORK.md, "Chefe Sol"; G-030: é o único lugar com Luz e
## Sombra). Vem depois do Céu, na mesma partida (penas, bênçãos, engenhocas e dracmas vão
## junto). As regras ficam em ChefeSol; aqui ficam a arena, a subida com o fogo, o alto, o Sol,
## os ataques (AtaquesDoSol), o olhar do Sol (LuzESombra), a barra de vida e a passagem para um
## dos finais (Finais). Cair para fora da tela: o fio de Ariadne salva; sem carretel, Ícaro morre.
## Atalho de teste (F1, só debug): "Sol a um golpe".

const CENA_DA_PLATAFORMA := preload("res://scenes/plataformas/plataforma_fixa.tscn")
const CENA_DA_COLUNA := preload("res://scenes/cenario/coluna.tscn")
const CHAO_DA_ARENA := [-6.5, 0.0, 6.5]      ## x das três lajes do chão da arena
const LARGURA_DO_CHAO := 3.6
const COLUNAS_DA_ARENA := [-6.5, 6.5]       ## colunas nas lajes das pontas: sombra no olhar do Sol
const ALTURA_DO_ALTO := ChefeSol.ALTURA_DA_SUBIDA + ChefeSol.DEGRAU_DA_SUBIDA

var chefe: ChefeSol
var reiniciar_ao_cair := true   ## a fumaça desliga para conferir as regras sem depender de pulo
var _sorteio := RandomNumberGenerator.new()
var _acabou := false
var _lajes_do_alto: Array[Plataforma] = []
var _partes := {}   ## "mao_esq", "mao_dir", "olho" -> ParteDoSol; "nucleo" -> o Sol (G-052)

@onready var _icaro: Icaro = $Icaro
@onready var _camera: Camera3D = $Camera
@onready var _plataformas: Node3D = $Plataformas
@onready var _sol: Sol = $Sol
@onready var _ataques: AtaquesDoSol = $Ataques
@onready var _fogo: FogoQueSobe = $Fogo
@onready var _luz: LuzESombra = $LuzESombra
@onready var _ambiente: WorldEnvironment = $Ambiente
@onready var _hud: CanvasLayer = $Hud
@onready var _fundo: CanvasLayer = $Fundo
@onready var _barra: ProgressBar = $BarraDoSol/Centro/Linhas/Vida
@onready var _nome_do_ato: Label = $BarraDoSol/Centro/Linhas/Nome


func _ready() -> void:
	_sorteio.randomize()
	if not Partida.em_andamento:   # atalho de teste: veio direto, sem a subida
		Partida.nova_partida()
	Sons.tocar_musica()
	Partida.entrar_no_chefe()
	chefe = ChefeSol.new(Ajustes.VIDAS_DO_SUN_LORD, Ajustes.INTERVALO_DOS_ATAQUES_DO_SOL, Partida.reliquias_no_chefe())
	$Hud/Tutorial.margem_do_rodape = 170.0
	_ataques.icaro = _icaro
	_ataques.sol = _sol
	_ataques.camera = _camera
	_sol.flechado.connect(func() -> void: _flechado("nucleo"))
	_montar_as_partes()
	_luz.olhar_terminou.connect(func(_acertou: bool) -> void: _sol.olhar(false))
	_montar_arena()
	_fogo.teto = ChefeSol.ALTURA_DA_SUBIDA - 3.0
	_ambiente.atualizar(Ajustes.ALTURA_DO_CEU)
	_fundo.acompanhar(Ajustes.ALTURA_DO_CEU)
	_fundo.crescer_o_sol(0.25)
	_sol.position = Vector3(0.0, Ajustes.ALTURA_DO_SOL_NA_ARENA, 0.0)
	_sol.definir_raiva(0.0)
	_icaro.position = Vector3(0.0, 0.3, 0.0)
	_atualizar_barra()
	await get_tree().create_timer(0.4).timeout
	_hud.mostrar_cenario(Textos.NOME_DO_CHEFE, Textos.FRASE_DO_CHEFE)


## Ícaro ganha a bênção (menu de teste): a regra é de Partida; aqui só o aviso.
func aplicar_bencao(deus: Bencaos.Deus) -> void:
	if Partida.aplicar_bencao(deus):
		_hud.avisar(Textos.BENCAO_GANHA % Textos.DEUSES[deus])


## Menu de teste (F1): o Sol a um golpe da supernova, no alto.
func pular_para_o_fim() -> void:
	if chefe.ato in [ChefeSol.Ato.ARENA, ChefeSol.Ato.SUBIDA]:
		_montar_subida()
		_montar_alto()
		_icaro.velocity = Vector3.ZERO
		_icaro.global_position = Vector3(0.0, ALTURA_DO_ALTO + 0.3, 0.0)
		_camera.position.y = ALTURA_DO_ALTO + Ajustes.CAMERA_ACIMA_DE_ICARO
		_fogo.subindo = false
		_fogo.visible = false
	chefe.pular_para_o_fim()
	for parte: String in ["mao_esq", "mao_dir", "olho"]:
		_partes[parte].cair()
	_sol.position = Vector3(0.0, ALTURA_DO_ALTO + Ajustes.ALTURA_DO_SOL_NA_ARENA, 0.0)
	_sol.definir_raiva(0.8)
	_atualizar_barra()


func _physics_process(delta: float) -> void:
	if _acabou:
		return
	var borda_de_baixo: float = _camera.borda_de_baixo()
	_fundo.acompanhar(Ajustes.ALTURA_DO_CEU + maxf(0.0, _camera.position.y - Ajustes.CAMERA_ACIMA_DE_ICARO) * 0.3)
	match chefe.ato:
		ChefeSol.Ato.SUBIDA:
			_fogo.avancar(delta, borda_de_baixo - 1.0)
			_sol.position = _sol.position.lerp(Vector3(0.0, _camera.position.y + 6.5, 0.0), 1.0 - exp(-1.5 * delta))
			if _fogo.queima(_icaro.global_position + Vector3(0.0, 0.3, 0.0)):
				_icaro.luz_acertou()
				_icaro.velocity.y = Ajustes.IMPULSO_DO_FOGO
			if _icaro.is_on_floor() and _icaro.global_position.y >= ALTURA_DO_ALTO - 0.5 and chefe.chegou_ao_alto():
				_comecar_o_alto()
		ChefeSol.Ato.ALTO:
			_sol.position = _sol.position.lerp(Vector3(0.0, ALTURA_DO_ALTO + Ajustes.ALTURA_DO_SOL_NA_ARENA, 0.0), 1.0 - exp(-1.5 * delta))
	# No olhar do Sol as outras partes esperam: só a sombra importa nessa hora (G-052, justiça).
	var pedidos: Array = [] if _luz.olhando() else chefe.avancar(delta, _sorteio)
	for pedido: Dictionary in pedidos:
		var origem: Node3D = _partes[pedido["parte"]]
		if origem is ParteDoSol:
			origem.avisar()
		match pedido["ataque"]:
			"olhar":
				_sol.olhar(true)
				_luz.olhar_agora()
			"plataformas":
				_sumir_uma_laje()
			_:
				_ataques.comecar(pedido["ataque"], origem)
	if Partida.penas.acabaram() and not _acabou:
		_morrer()
	elif reiniciar_ao_cair and not _icaro.sendo_puxado and _icaro.global_position.y < borda_de_baixo - Ajustes.MARGEM_DA_QUEDA:
		_caiu_da_tela(borda_de_baixo)


func _flechado(parte: String) -> void:
	var no: Node = _partes[parte]
	match chefe.flechada(parte):
		ChefeSol.Flechada.IGNORADA:
			no.bloquear()
			Sons.tocar("escudo_bloqueou")
		ChefeSol.Flechada.FERIU:
			no.piscar()
			Sons.tocar("sol_ferido")
		ChefeSol.Flechada.PARTE_CAIU:
			_parte_caiu(parte)
		ChefeSol.Flechada.MUDOU_DE_ATO:
			_parte_caiu(parte)
			_comecar_a_subida()
		ChefeSol.Flechada.SUPERNOVA:
			_supernova()
		ChefeSol.Flechada.VENCEU:
			_vencer()
	_atualizar_barra()


func _atualizar_barra() -> void:
	_barra.max_value = chefe.vida_cheia
	_barra.value = chefe.vida
	_nome_do_ato.text = Textos.ATOS_DO_CHEFE.get(chefe.ato, "")
	if chefe.em_furia() and chefe.ato == ChefeSol.Ato.ALTO:
		_nome_do_ato.text = Textos.NOME_DA_FURIA_DO_CHEFE
	for parte: String in _partes:
		_partes[parte].definir_vulneravel(chefe.vulneravel(parte))


## As partes do Sun Lord em volta do núcleo (o Sol): o olho em cima, as mãos dos lados. Elas são
## filhas do Sol e o acompanham pela subida.
func _montar_as_partes() -> void:
	_partes["nucleo"] = _sol
	var lugares := {"mao_esq": Vector3(-Ajustes.LUGAR_DAS_MAOS.x, Ajustes.LUGAR_DAS_MAOS.y, 0.0),
		"mao_dir": Ajustes.LUGAR_DAS_MAOS, "olho": Ajustes.LUGAR_DO_OLHO}
	for parte: String in lugares:
		var olho := parte == "olho"
		var nova := ParteDoSol.criar(parte, Ajustes.TAMANHO_DO_OLHO if olho else Ajustes.TAMANHO_DA_MAO,
			0.6 if olho else (1.0 if parte == "mao_dir" else -1.0))
		nova.lugar = lugares[parte]
		nova.position = nova.lugar
		nova.alvo = _icaro
		nova.flechado.connect(_flechado)
		_sol.add_child(nova)
		_partes[parte] = nova


func _parte_caiu(parte: String) -> void:
	_partes[parte].cair()
	Sons.tocar("sol_ferido")
	Efeitos.hit_stop()
	Efeitos.tremer(Ajustes.TRAUMA_NA_EXPLOSAO * 0.6)
	if parte == "olho":
		_sol.definir_raiva(1.0)
		_hud.avisar(Textos.AVISO_DA_FURIA_DO_CHEFE)


# --- os atos ----------------------------------------------------------------------------------

func _montar_arena() -> void:
	for x in CHAO_DA_ARENA:
		_por_plataforma(x, 0.0, LARGURA_DO_CHAO)
	for x in COLUNAS_DA_ARENA:
		var coluna: Node3D = CENA_DA_COLUNA.instantiate()
		coluna.position = Vector3(x + Ajustes.LADO_DO_SOL * 0.6, 0.0, -0.6)
		_plataformas.add_child(coluna)


func _montar_subida() -> void:
	if _plataformas.has_meta("subida"):
		return
	_plataformas.set_meta("subida", true)
	for p: Dictionary in ChefeSol.plataformas_da_subida():
		_por_plataforma(p["x"], p["y"], Plataforma.LARGURA_DA_CENA)


func _montar_alto() -> void:
	if _plataformas.has_meta("alto"):
		return
	_plataformas.set_meta("alto", true)
	for x in CHAO_DA_ARENA:
		_lajes_do_alto.append(_por_plataforma(x, ALTURA_DO_ALTO, LARGURA_DO_CHAO))
	for x in COLUNAS_DA_ARENA:
		var coluna: Node3D = CENA_DA_COLUNA.instantiate()
		coluna.position = Vector3(x + Ajustes.LADO_DO_SOL * 0.6, ALTURA_DO_ALTO, -0.6)
		_plataformas.add_child(coluna)


func _por_plataforma(x: float, y: float, largura: float) -> Plataforma:
	var plataforma: Plataforma = CENA_DA_PLATAFORMA.instantiate()
	plataforma.largura = largura
	plataforma.position = Vector3(x, y, 0.0)
	_plataformas.add_child(plataforma)
	return plataforma


## Ataque "plataformas" (docs/REWORK.md, "plataformas que somem"): a laje do alto mais perto de
## Ícaro pisca durante o aviso e some (sem colisão) por um tempo; depois volta.
func _sumir_uma_laje() -> void:
	var xs: Array[float] = []
	for laje in _lajes_do_alto:
		xs.append(laje.position.x)
	var indice := ChefeSol.laje_que_some(_icaro.global_position.x, xs)
	if indice < 0:
		return
	var laje: Plataforma = _lajes_do_alto[indice]
	var visual: Node3D = laje.get_node("Visual")
	Sons.tocar("plataforma_quebrando")
	var pisca := create_tween().set_loops(6)
	pisca.tween_callback(visual.hide)
	pisca.tween_interval(Ajustes.TEMPO_DO_AVISO_DAS_PLATAFORMAS / 12.0)
	pisca.tween_callback(visual.show)
	pisca.tween_interval(Ajustes.TEMPO_DO_AVISO_DAS_PLATAFORMAS / 12.0)
	await pisca.finished
	if not is_instance_valid(laje) or _acabou:
		return
	laje.get_node("Colisao").set_deferred("disabled", true)
	visual.visible = false
	Efeitos.poeira(laje.global_position, Color(Paleta.MARMORE, 0.8))
	await get_tree().create_timer(Ajustes.TEMPO_SEM_A_PLATAFORMA).timeout
	if not is_instance_valid(laje):
		return
	laje.get_node("Colisao").set_deferred("disabled", false)
	visual.visible = true


func _comecar_a_subida() -> void:
	_ataques.parar()
	_montar_subida()
	_montar_alto()
	_fogo.topo = _camera.borda_de_baixo() - 2.0
	_fogo.subindo = true
	_sol.definir_raiva(0.5)
	Sons.tocar("chefe_fogo")
	Efeitos.tremer(0.5)
	_hud.avisar(Textos.AVISO_DA_SUBIDA_DO_CHEFE)


func _comecar_o_alto() -> void:
	_ataques.parar()
	_fogo.subindo = false
	var some := create_tween()
	some.tween_property(_fogo, "position:y", _fogo.position.y - 12.0, 2.0)
	_sol.definir_raiva(0.85)
	_hud.avisar(Textos.AVISO_DO_ALTO_DO_CHEFE)
	_atualizar_barra()   # o olho passa a levar dano


func _supernova() -> void:
	_ataques.parar()
	_atualizar_barra()
	_sol.olhar(true)
	Sons.tocar("supernova")
	_hud.avisar(Textos.AVISO_DA_SUPERNOVA)
	_sol.crescer(1.9, 3.0, Ajustes.TEMPO_DA_SUPERNOVA)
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
			_terminar(Finais.Final.VERDADEIRO)
		ChefeSol.Desfecho.ICARO_AGUENTA:
			Sons.tocar("reliquia")
			for i in 3:
				Efeitos.anel(_icaro.centro(), Color(Paleta.DOURADO_CLARO, 0.9), 2.0 + i)
			_sol.voltar_ao_tamanho(1.0)
			_sol.olhar(false)
			_sol.definir_exausto(true)
			create_tween().tween_method(func(v: float) -> void: _ambiente.brilho_extra = v, Efeitos.brilho_do_ambiente(Ajustes.BLOOM_DA_EXPLOSAO * 1.5), 0.0, 1.0)
			_hud.avisar(Textos.AVISO_RELIQUIAS_PROTEGEM)
	_atualizar_barra()


func _vencer() -> void:
	Sons.tocar("sol_vencido")
	Efeitos.estouro(_sol.centro(), Paleta.DOURADO_CLARO, 60, 9.0)
	Efeitos.anel(_sol.centro(), Paleta.DOURADO, 6.0)
	Efeitos.hit_stop()
	_terminar(Finais.Final.SECRETO)


func _terminar(final: Finais.Final) -> void:
	_acabou = true
	_ataques.parar()
	Partida.encerrar(final)
	await get_tree().create_timer(Ajustes.TEMPO_DO_RESPIRO_ANTES_DO_FINAL).timeout
	if is_inside_tree():
		Telas.trocar_para(Finais.cena(final))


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
		if plataforma != null and plataforma.global_position.y >= borda_de_baixo + 0.5 \
				and (destino == null or plataforma.global_position.y < destino.global_position.y):
			destino = plataforma
	if destino != null and (Partida.invencivel or Partida.fio.salvar_da_queda()):
		_icaro.puxar_pelo_fio(destino)
		if not Partida.invencivel:
			Partida.fio_usado.emit()
		return
	_morrer()
