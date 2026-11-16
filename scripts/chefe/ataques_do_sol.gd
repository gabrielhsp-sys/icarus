class_name AtaquesDoSol
extends Node3D
## Os ataques do Sun Lord (docs/REWORK.md: "sempre anunciados antes de acertar"; G-052). Cada um é
## pedido pela batalha (ChefeSol diz qual e de que parte: sai da mão, do olho ou do núcleo) e tem
## aviso próprio, com o mesmo desenho dos inimigos da subida (AvisoDeAtaque); o golpe de luz da
## chuva e dos feixes é desenhado por RaioDeLuz (luz com volume, 2026-11-16):
##   lancas   lanças de luz em leque, miradas em Ícaro; nos últimos TRAVA_DA_MIRA segundos a
##            mira trava (a linha engrossa e clareia) e as lanças vão aonde ela apontou;
##   chuva    lanças de luz que caem em colunas marcadas; quem tem cobertura em cima não é atingido;
##   feixes   feixes radiais a partir do Sol, em leque fixo (não miram): marcados finos, depois
##            largos e ardendo por um instante; a cobertura entre o Sol e Ícaro protege;
##   orbes    orbes de fogo que perseguem (o aviso é o orbe nascendo).
## O olhar do Sol é de LuzESombra. Tudo o que é de luz dá o golpe de luz (Icaro.luz_acertou).

const ALCANCE := 40.0

var icaro: Icaro
var sol: Sol
var camera: Camera3D
var _vivos := 0   ## ataques em andamento (a batalha espera acabarem antes da supernova)
## Sobe a cada parar(): o ataque que começou numa geração anterior sai do laço na hora, em vez de
## continuar desenhando avisos que parar() já liberou.
var _geracao := 0


func em_andamento() -> bool:
	return _vivos > 0


## `origem`: a parte do Sun Lord que ataca (G-052; a mão, o olho ou o núcleo); sem ela, o núcleo.
func comecar(ataque: String, origem: Node3D = null) -> void:
	if origem == null:
		origem = sol
	match ataque:
		"lancas":
			_lancas(origem)
		"chuva":
			_chuva()
		"feixes":
			_feixes(origem)
		"orbes":
			_orbes(origem)


## Para tudo (supernova, fim da batalha): some com avisos, lanças e orbes.
func parar() -> void:
	_geracao += 1
	_vivos = 0
	for filho in get_children():
		filho.queue_free()


## O ataque desta geração ainda vale (não foi parado, a partida segue, Ícaro de pé).
func _vale(geracao: int) -> bool:
	return geracao == _geracao and is_inside_tree() and Partida.em_andamento and icaro != null and not icaro.caido


## Fim de um ataque: só conta se ele não foi parado (parar() já zerou a conta).
func _terminou(geracao: int) -> void:
	if geracao == _geracao:
		_vivos -= 1


# --- lanças em leque, com a trava da mira ---------------------------------------------------

func _lancas(origem: Node3D) -> void:
	_vivos += 1
	var geracao := _geracao
	var mira := MiraDoGuarda.new(Ajustes.TEMPO_DO_AVISO_DAS_LANCAS, 0.0, 1.0, 0.0, Ajustes.TRAVA_DA_MIRA)
	var avisos: Array[AvisoDeAtaque] = []
	for i in Ajustes.LANCAS_NO_LEQUE:
		var aviso := AvisoDeAtaque.new()
		add_child(aviso)
		avisos.append(aviso)
	Sons.tocar("chefe_lanca_aviso")
	var alvo := icaro.peito()
	var disparou := false
	while _vale(geracao) and not disparou:
		await get_tree().physics_frame
		if geracao != _geracao or not is_inside_tree():   # parado durante a espera do quadro
			return
		disparou = mira.passo(get_physics_process_delta_time(), true)
		if not mira.travada():
			alvo = icaro.peito()   # segue Ícaro; travada, fica onde apontou: é a hora de sair da frente
		var direcoes := _leque(origem.centro(), alvo)
		for i in avisos.size():
			avisos[i].mostrar(origem.centro(), _ate_o_solido(origem.centro(), direcoes[i]), mira.progresso(), mira.travada())
	if _vale(geracao):
		Sons.tocar("chefe_lanca")
		for direcao: Vector3 in _leque(origem.centro(), alvo):
			var lanca := LancaDeLuz.criar()
			add_child(lanca)
			lanca.lancar(origem.centro() + direcao * (Sol.RAIO * 0.6), direcao)
	for aviso in avisos:
		if is_instance_valid(aviso):
			aviso.queue_free()
	_terminou(geracao)


## As direções do leque: a do meio aponta para `alvo`.
func _leque(origem: Vector3, alvo: Vector3) -> Array[Vector3]:
	var meio := (alvo - origem).normalized()
	var direcoes: Array[Vector3] = []
	var quantas := Ajustes.LANCAS_NO_LEQUE
	for i in quantas:
		var graus := (i - (quantas - 1) / 2.0) * Ajustes.ABERTURA_DO_LEQUE
		direcoes.append(meio.rotated(Vector3.BACK, deg_to_rad(graus)))
	return direcoes


## Até onde vai uma coisa que sai de `origem` na direção dada: o primeiro sólido, ou o alcance.
func _ate_o_solido(origem: Vector3, direcao: Vector3) -> Vector3:
	var longe := origem + direcao * ALCANCE
	var batida: Variant = Solido.no_caminho(get_world_3d(), origem, longe)
	return batida if batida != null else longe


# --- chuva de lanças em colunas marcadas ----------------------------------------------------

## Onde um raio que cai em `x` bate: o topo da primeira plataforma embaixo do céu (RaioDoCeu.SEM_CHAO
## se não houver nenhuma até bem abaixo da tela).
func _chao_embaixo(x: float, topo: float) -> float:
	var consulta := PhysicsRayQueryParameters3D.create(Vector3(x, topo, 0.0), Vector3(x, camera.position.y - 40.0, 0.0))
	consulta.collision_mask = 1 << (Icaro.CAMADA_DAS_PLATAFORMAS - 1)
	var achou := get_world_3d().direct_space_state.intersect_ray(consulta)
	return (achou["position"] as Vector3).y if not achou.is_empty() else RaioDoCeu.SEM_CHAO


func _chuva() -> void:
	_vivos += 1
	var geracao := _geracao
	var topo := camera.position.y + 9.0
	var fundo := camera.position.y - 9.0
	var colunas: Array[float] = [icaro.global_position.x]
	var tentativas := 0
	while colunas.size() < Ajustes.COLUNAS_DA_CHUVA and tentativas < 40:
		tentativas += 1
		var x := randf_range(-Ajustes.LIMITE_LATERAL + 1.0, Ajustes.LIMITE_LATERAL - 1.0)
		if colunas.all(func(outra: float) -> bool: return absf(outra - x) > Ajustes.LARGURA_DA_COLUNA_DE_LUZ * 1.6):
			colunas.append(x)
	# Decisão G: sem faixa no chão; um brilho no alto e um fio branco, depois o raio vindo do céu.
	var raios: Array[RaioDoCeu] = []
	for x in colunas:
		var raio := RaioDoCeu.avisar(x, _chao_embaixo(x, topo), Ajustes.LARGURA_DA_COLUNA_DE_LUZ,
			Ajustes.TEMPO_DO_AVISO_DA_CHUVA, Ajustes.DURACAO_DO_RAIO_DA_CHUVA, self)
		if raio != null:
			raios.append(raio)
	Sons.tocar("chefe_chuva_aviso")
	var passado := 0.0
	while _vale(geracao) and passado < Ajustes.TEMPO_DO_AVISO_DA_CHUVA:
		await get_tree().physics_frame
		if geracao != _geracao or not is_inside_tree():   # parado durante a espera do quadro
			for raio in raios:
				if is_instance_valid(raio):
					raio.queue_free()
			return
		passado += get_physics_process_delta_time()
	if _vale(geracao):
		Sons.tocar("chefe_chuva")
		Efeitos.tremer(Ajustes.TRAUMA_NA_EXPLOSAO * 0.6)
		for x in colunas:
			if absf(icaro.global_position.x - x) <= Ajustes.LARGURA_DA_COLUNA_DE_LUZ / 2.0 + 0.3 \
					and not Cobertura.no_caminho(Vector3(x, topo, 0.0), icaro.centro(), Cobertura.caixas(get_tree())):
				icaro.luz_acertou()
	else:
		for raio in raios:
			if is_instance_valid(raio):
				raio.queue_free()
	_terminou(geracao)


# --- feixes radiais --------------------------------------------------------------------------

func _feixes(origem: Node3D) -> void:
	_vivos += 1
	var geracao := _geracao
	var quantos := Ajustes.FEIXES_RADIAIS
	var giro := randf_range(-0.2, 0.2)
	var direcoes: Array[Vector3] = []
	for i in quantos:
		# Um leque para baixo, largo: sobram vãos entre os feixes para Ícaro ficar.
		var angulo := -PI / 2.0 + (i - (quantos - 1) / 2.0) * deg_to_rad(Ajustes.ABERTURA_DOS_FEIXES) + giro
		direcoes.append(Vector3(cos(angulo), sin(angulo), 0.0))
	var avisos: Array[AvisoDeAtaque] = []
	for i in quantos:
		var aviso := AvisoDeAtaque.new()
		add_child(aviso)
		avisos.append(aviso)
	Sons.tocar("chefe_feixe_aviso")
	var passado := 0.0
	var total := Ajustes.TEMPO_DO_AVISO_DOS_FEIXES + Ajustes.DURACAO_DOS_FEIXES
	var acertou := false
	var ardendo := false
	while _vale(geracao) and passado < total:
		await get_tree().physics_frame
		if geracao != _geracao or not is_inside_tree():   # parado durante a espera do quadro
			return
		passado += get_physics_process_delta_time()
		var ativo := passado >= Ajustes.TEMPO_DO_AVISO_DOS_FEIXES
		if ativo and not ardendo:
			ardendo = true
			Sons.tocar("chefe_feixe")
			Efeitos.tremer(Ajustes.TRAUMA_NA_EXPLOSAO * 0.4)
			for direcao: Vector3 in direcoes:   # o feixe de verdade: luz com volume (RaioDeLuz)
				RaioDeLuz.disparar(origem.centro(), origem.centro() + direcao * ALCANCE, Ajustes.LARGURA_DO_FEIXE, Ajustes.DURACAO_DOS_FEIXES + 0.25)
		for i in quantos:
			var de: Vector3 = origem.centro()
			var ate := de + direcoes[i] * ALCANCE
			if ativo:
				avisos[i].esconder()
				if not acertou and _distancia_ao_segmento(icaro.centro(), de, ate) <= Ajustes.LARGURA_DO_FEIXE / 2.0 + 0.35 \
						and not Cobertura.no_caminho(de, icaro.centro(), Cobertura.caixas(get_tree())):
					acertou = true
					icaro.luz_acertou()
			else:
				avisos[i].mostrar(de, ate, passado / Ajustes.TEMPO_DO_AVISO_DOS_FEIXES, false)
	for aviso in avisos:
		if is_instance_valid(aviso):
			aviso.queue_free()
	_terminou(geracao)


func _distancia_ao_segmento(ponto: Vector3, de: Vector3, ate: Vector3) -> float:
	return ponto.distance_to(Geometry3D.get_closest_point_to_segment(ponto, de, ate))


# --- orbes que perseguem ---------------------------------------------------------------------

func _orbes(origem: Node3D) -> void:
	Sons.tocar("chefe_orbe")
	for i in Ajustes.ORBES_POR_ATAQUE:
		var orbe := OrbeDeFogo.criar()
		add_child(orbe)
		var lado := -1.0 if i % 2 == 0 else 1.0
		orbe.global_position = origem.centro() + Vector3(lado * (1.4 + 0.9 * floorf(i / 2.0)), -1.2, 0.0)
