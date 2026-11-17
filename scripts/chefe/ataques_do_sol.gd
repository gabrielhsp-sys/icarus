class_name AtaquesDoSol
extends Node3D
## Os ataques do Senhor do Sol (decisão E de 2026-11-16). Cada um é pedido pela batalha (ChefeSol
## diz qual e de que parte) e todo golpe é telegrafado no estilo Radiance: brilho e linha BRANCA
## fina antes, nunca faixa vermelha. O golpe de luz é desenhado por RaioDeLuz e o fogo por Cometa.
##   abrir/leque     a palma brilha e mostra as linhas do leque; aberta, solta as bolas de fogo;
##   lancas          chuva de lanças de luz (RaioDoCeu): brilho no alto, fio branco, o raio cai;
##   raio_da_morte   o olho da máscara mira um lado (fio branco), depois o raio VARRE a arena até
##                   o outro; o que faz sombra (as colunas, as plataformas) protege; as sombras
##                   aparecem desenhadas no chão durante o aviso;
##   olhos_do_sol    Olhos do Sol orbitam o coração; cada um avisa (fio branco) e atira uma bola;
##   orbes           orbes de fogo que perseguem (o aviso é o orbe nascendo);
##   feixes          feixes que giram em volta do coração (ascensão e alto); avisados por fios
##                   brancos antes de acender.
## Tudo o que é de luz dá o golpe de luz (Icaro.luz_acertou); o fogo é golpe de inimigo.

signal raio_da_morte_comecou
signal raio_da_morte_terminou(acertou: bool)

const CENA_DA_BOLA := preload("res://scenes/inimigos/bola_de_fogo.tscn")

var icaro: Icaro
var senhor: SenhorDoSol
var camera: Camera3D
var chao_y := 0.0                 ## a altura do chão onde o raio da morte bate (a batalha atualiza)
var _vivos := 0                   ## ataques em andamento (a batalha espera acabarem antes da supernova)
## Sobe a cada parar(): o ataque que começou numa geração anterior sai do laço na hora.
var _geracao := 0
var _leques := {}                 ## mão -> [direções] mostradas no aviso e usadas no tiro
var _avisos_do_leque := {}        ## mão -> [AvisoDeAtaque]
var _olhos: Array[ParteDoSol] = []
var _angulo_dos_olhos := 0.0
var _relogio_dos_olhos: Array[float] = []
var _feixes: Array[RaioDeLuz] = []
var _avisos_dos_feixes: Array[AvisoDeAtaque] = []
var _angulo_dos_feixes := 0.0
var _feixes_acesos := false
var _aviso_dos_feixes := 0.0
var varrendo := false             ## o raio da morte está varrendo (a sonda e a captura leem)
var _raio_da_morte_no_ar := false   ## do aviso ao fim da varredura
var raio_da_morte_ponta := Vector3.ZERO


func _ready() -> void:
	add_to_group("ataques_do_sol")


func em_andamento() -> bool:
	return _vivos > 0


## `parte`: o nome da parte que ataca (ChefeSol).
func comecar(ataque: String, parte: String) -> void:
	var origem: ParteDoSol = senhor.partes.get(parte)
	match ataque:
		"abrir":
			_abrir(parte, origem)
		"leque":
			_leque(parte, origem)
		"lancas":
			_chuva()
		"raio_da_morte":
			_raio_da_morte(origem)
		"olhos_do_sol":
			_soltar_os_olhos()
		"orbes":
			_orbes(origem)
		"feixes":
			_comecar_os_feixes()
		"pulsar":
			origem.avisar()


## Para tudo (supernova, fim da batalha, troca de fase): some com avisos, bolas, olhos e feixes.
func parar() -> void:
	_geracao += 1
	_vivos = 0
	varrendo = false
	_raio_da_morte_no_ar = false
	_leques.clear()
	_avisos_do_leque.clear()
	_olhos.clear()
	_relogio_dos_olhos.clear()
	_feixes.clear()
	_avisos_dos_feixes.clear()
	_feixes_acesos = false
	for filho in get_children():
		filho.queue_free()


## Só os Olhos do Sol saem (o coração foi para a ascensão).
func recolher_os_olhos() -> void:
	for olho in _olhos:
		if is_instance_valid(olho):
			olho.cair()
			olho.create_tween().tween_callback(olho.queue_free).set_delay(1.8)
	_olhos.clear()
	_relogio_dos_olhos.clear()


func feixes_acesos() -> bool:
	return _feixes_acesos


## Os feixes como segmentos [de, até], para a sonda e a captura medirem.
func segmentos_dos_feixes() -> Array:
	var lista := []
	if senhor == null:
		return lista
	for i in Ajustes.FEIXES_GIRANDO:
		var angulo := _angulo_dos_feixes + TAU * i / Ajustes.FEIXES_GIRANDO
		lista.append([senhor.centro(), senhor.centro() + Vector3(cos(angulo), sin(angulo), 0.0) * Ajustes.ALCANCE_DOS_FEIXES])
	return lista


func _vale(geracao: int) -> bool:
	return geracao == _geracao and is_inside_tree() and Partida.em_andamento and icaro != null and not icaro.caido


func _terminou(geracao: int) -> void:
	if geracao == _geracao:
		_vivos = maxi(0, _vivos - 1)


func _aviso_branco() -> AvisoDeAtaque:
	var aviso := AvisoDeAtaque.new()
	add_child(aviso)
	return aviso


# --- as mãos: o leque de bolas de fogo ------------------------------------------------------

func _direcoes_do_leque(de: Vector3) -> Array:
	var centro := (icaro.centro() - de).normalized()
	var lista := []
	var meio := (Ajustes.BOLAS_NO_LEQUE - 1) / 2.0
	for i in Ajustes.BOLAS_NO_LEQUE:
		lista.append(centro.rotated(Vector3.BACK, deg_to_rad((i - meio) * Ajustes.ABERTURA_DO_LEQUE)))
	return lista


func _abrir(parte: String, origem: ParteDoSol) -> void:
	origem.avisar()
	var direcoes := _direcoes_do_leque(origem.centro())
	_leques[parte] = direcoes
	var avisos: Array[AvisoDeAtaque] = []
	for direcao: Vector3 in direcoes:
		avisos.append(_aviso_branco())
	_avisos_do_leque[parte] = avisos
	Sons.tocar("chefe_orbe")


func _leque(parte: String, origem: ParteDoSol) -> void:
	var direcoes: Array = _leques.get(parte, _direcoes_do_leque(origem.centro()))
	for aviso: AvisoDeAtaque in _avisos_do_leque.get(parte, []):
		if is_instance_valid(aviso):
			aviso.queue_free()
	_leques.erase(parte)
	_avisos_do_leque.erase(parte)
	for direcao: Vector3 in direcoes:
		_atirar_bola(origem.centro(), direcao, Ajustes.VELOCIDADE_DA_BOLA_DO_LEQUE)
	Sons.tocar("chefe_lancas")


func _atirar_bola(de: Vector3, direcao: Vector3, velocidade: float) -> void:
	var bola: FlechaInimiga = CENA_DA_BOLA.instantiate()
	bola.get_node("Visual").add_child(Cometa.criar(0.34, 1.8))
	add_child(bola)
	bola.velocidade = velocidade
	bola.lancar(de, direcao)


# --- a máscara: o raio da morte e a chuva de lanças -----------------------------------------

## Onde um raio que cai em `x` bate: o topo da primeira plataforma embaixo (RaioDoCeu.SEM_CHAO
## se não houver nenhuma até bem abaixo da tela).
func _chao_embaixo(x: float, topo: float) -> float:
	var consulta := PhysicsRayQueryParameters3D.create(Vector3(x, topo, 0.0), Vector3(x, camera.position.y - 40.0, 0.0))
	consulta.collision_mask = (1 << (Icaro.CAMADA_DAS_PLATAFORMAS - 1)) | (1 << (Icaro.CAMADA_DO_CHAO_FIRME - 1))
	var achou := get_world_3d().direct_space_state.intersect_ray(consulta)
	return (achou["position"] as Vector3).y if not achou.is_empty() else RaioDoCeu.SEM_CHAO


func _chuva() -> void:
	_vivos += 1
	var geracao := _geracao
	var topo := camera.position.y + Ajustes.CHUVA_ACIMA_DA_CAMERA
	# Durante o raio da morte as lanças continuam (decisão E), mas não caem nos abrigos atrás das
	# colunas nem miram Ícaro: o único lugar seguro não vira armadilha (revisão do bloco 8, G-059).
	var com_o_raio := _raio_da_morte_no_ar
	var colunas: Array[float] = []
	if not com_o_raio:
		colunas.append(icaro.global_position.x)
	var tentativas := 0
	while colunas.size() < Ajustes.COLUNAS_DA_CHUVA and tentativas < 40:
		tentativas += 1
		var x := randf_range(-Ajustes.LIMITE_LATERAL + 1.0, Ajustes.LIMITE_LATERAL - 1.0)
		if com_o_raio and _perto_de_um_abrigo(x):
			continue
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
		if geracao != _geracao or not is_inside_tree():
			return
		passado += get_physics_process_delta_time()
	if _vale(geracao):
		Sons.tocar("chefe_chuva")
		Efeitos.tremer(Ajustes.TRAUMA_NA_EXPLOSAO * 0.5)
		for x in colunas:
			if absf(icaro.global_position.x - x) <= Ajustes.LARGURA_DA_COLUNA_DE_LUZ / 2.0 + Ajustes.FOLGA_DA_CHUVA \
					and not Cobertura.no_caminho(Vector3(x, topo, 0.0), icaro.centro(), Cobertura.caixas(get_tree())):
				icaro.luz_acertou()
	else:
		for raio in raios:
			if is_instance_valid(raio):
				raio.queue_free()
	_terminou(geracao)


## `x` fica no abrigo atrás de uma coluna da arena (do lado de fora dela)?
func _perto_de_um_abrigo(x: float) -> bool:
	for coluna_x: float in Ajustes.COLUNAS_DA_ARENA:
		var coluna := coluna_x + Ajustes.LADO_DO_SOL * 0.6
		var abrigo := coluna + signf(coluna) * 1.0
		if absf(x - abrigo) < Ajustes.LARGURA_DA_COLUNA_DE_LUZ + 0.8:
			return true
	return false


## Onde o raio da morte, do olho até `alvo`, para: no primeiro que faz sombra no caminho.
func _ponta_do_raio(olho: Vector3, alvo: Vector3) -> Vector3:
	var ponta := alvo
	var menor := 1.0
	for caixa: AABB in Cobertura.caixas(get_tree()):
		var chata := AABB(Vector3(caixa.position.x, caixa.position.y, -1.0), Vector3(caixa.size.x, caixa.size.y, 2.0))
		var corte: Variant = chata.intersects_segment(olho, alvo)
		if corte != null:
			var t: float = olho.distance_to(corte) / olho.distance_to(alvo)
			if t < menor:
				menor = t
				ponta = corte
	return Vector3(ponta.x, ponta.y, 0.3)


func _raio_da_morte(origem: ParteDoSol) -> void:
	_vivos += 1
	var geracao := _geracao
	raio_da_morte_comecou.emit()
	_raio_da_morte_no_ar = true
	origem.avisar()
	var lado := -signf(icaro.global_position.x) if absf(icaro.global_position.x) > 0.5 else (1.0 if randf() < 0.5 else -1.0)
	var comeco := Vector3(lado * (Ajustes.LIMITE_LATERAL + 1.0), chao_y - 1.0, 0.0)
	var fim := Vector3(-lado * (Ajustes.LIMITE_LATERAL + 1.0), chao_y - 1.0, 0.0)
	var fio := _aviso_branco()
	var sombras := SombrasDoRaio.new()
	add_child(sombras)
	Sons.tocar("chefe_feixe_aviso")
	var passado := 0.0
	while _vale(geracao) and passado < Ajustes.AVISO_DO_RAIO_DA_MORTE:
		await get_tree().physics_frame
		if geracao != _geracao or not is_inside_tree():
			return
		passado += get_physics_process_delta_time()
		var olho := senhor.olho_da_mascara()
		fio.mostrar(olho, _ponta_do_raio(olho, comeco), passado / Ajustes.AVISO_DO_RAIO_DA_MORTE, true)
		sombras.desenhar(olho, chao_y, Cobertura.caixas(get_tree()), passado / Ajustes.AVISO_DO_RAIO_DA_MORTE)
		origem.avisar()
	if is_instance_valid(fio):
		fio.queue_free()
	var acertou := false
	var raio: RaioDeLuz = null
	if _vale(geracao):
		Sons.tocar("chefe_feixe")
		Efeitos.tremer(Ajustes.TRAUMA_NA_EXPLOSAO * 0.4)
		raio = _raio_aceso(Paleta.LUZ_DO_AVISO, Paleta.DOURADO, Paleta.DOURADO_CLARO)
		varrendo = true
	passado = 0.0
	while _vale(geracao) and passado < Ajustes.VARREDURA_DO_RAIO_DA_MORTE:
		await get_tree().physics_frame
		if geracao != _geracao or not is_inside_tree():
			return
		passado += get_physics_process_delta_time()
		# varre com curva (começa e termina devagar), não em linha reta
		var f := smoothstep(0.0, 1.0, passado / Ajustes.VARREDURA_DO_RAIO_DA_MORTE)
		var olho := senhor.olho_da_mascara()
		var mira := comeco.lerp(fim, f)
		raio_da_morte_ponta = _ponta_do_raio(olho, mira)
		raio.esticar(olho, raio_da_morte_ponta, Ajustes.LARGURA_DO_RAIO_DA_MORTE)
		sombras.desenhar(olho, chao_y, Cobertura.caixas(get_tree()), 1.0)
		if not acertou and ChefeSol.raio_da_morte_acerta(olho, mira, icaro.centro(), Ajustes.LARGURA_DO_RAIO_DA_MORTE, Cobertura.caixas(get_tree())):
			acertou = true
			icaro.luz_acertou()
	varrendo = false
	_raio_da_morte_no_ar = false
	if is_instance_valid(raio):
		raio.viver(0.25)
	if is_instance_valid(sombras):
		sombras.apagar()
	if geracao == _geracao:
		raio_da_morte_terminou.emit(acertou)
	_terminou(geracao)


func _raio_aceso(miolo: Color, corpo: Color, halo: Color) -> RaioDeLuz:
	var raio := RaioDeLuz.new()
	add_child(raio)
	raio.definir_cores(miolo, corpo, halo)
	raio.esticar(Vector3.ZERO, Vector3.UP, 0.1)
	raio.definir_vida(0.45)   # ardendo (veja o shader)
	return raio


# --- o coração: Olhos do Sol e orbes ---------------------------------------------------------

func _soltar_os_olhos() -> void:
	Sons.tocar("chefe_orbe")
	for i in Ajustes.OLHOS_DO_SOL:
		var olho := ParteDoSol.criar("olho_do_sol", 1.6)
		olho.alvo = icaro
		olho.definir_abertura(1.0)
		add_child(olho)
		olho.global_position = senhor.centro()
		_olhos.append(olho)
		# defasados: cada olho atira numa hora diferente
		_relogio_dos_olhos.append(Ajustes.TIRO_DOS_OLHOS * (0.5 + float(i) / Ajustes.OLHOS_DO_SOL))


func _orbes(origem: ParteDoSol) -> void:
	Sons.tocar("chefe_orbe")
	for i in Ajustes.ORBES_POR_ATAQUE:
		var orbe := OrbeDeFogo.criar()
		add_child(orbe)
		var lado := -1.0 if i % 2 == 0 else 1.0
		orbe.global_position = origem.centro() + Vector3(lado * Ajustes.ORBES_AO_LADO_DO_CORACAO, -1.0 - i * 0.4, 0.0)


func _olhos_do_sol(delta: float) -> void:
	if _olhos.is_empty():
		return
	_angulo_dos_olhos += Ajustes.VOLTA_DOS_OLHOS * delta
	for i in _olhos.size():
		var olho := _olhos[i]
		if not is_instance_valid(olho):
			continue
		var angulo := _angulo_dos_olhos + TAU * i / _olhos.size()
		olho.lugar = senhor.centro() + Vector3(cos(angulo), sin(angulo) * 0.8, 0.0) * Ajustes.RAIO_DA_ORBITA
		_relogio_dos_olhos[i] -= delta
		if _relogio_dos_olhos[i] <= Ajustes.AVISO_DO_TIRO_DOS_OLHOS and not olho.has_meta("mirando"):
			olho.set_meta("mirando", true)
			_mirar_e_atirar(olho)
		if _relogio_dos_olhos[i] <= 0.0:
			_relogio_dos_olhos[i] += Ajustes.TIRO_DOS_OLHOS


## O olho avisa (fio branco que segue Ícaro e trava no fim) e atira uma bola de fogo.
func _mirar_e_atirar(olho: ParteDoSol) -> void:
	var geracao := _geracao
	var fio := _aviso_branco()
	var ponta := PontaDaLinha.new()
	var passado := 0.0
	olho.avisar()
	var travado := Vector3.ZERO
	while _vale(geracao) and is_instance_valid(olho) and passado < Ajustes.AVISO_DO_TIRO_DOS_OLHOS:
		await get_tree().physics_frame
		if geracao != _geracao or not is_instance_valid(olho):
			if is_instance_valid(fio):
				fio.queue_free()
			return
		passado += get_physics_process_delta_time()
		var trava := passado >= Ajustes.AVISO_DO_TIRO_DOS_OLHOS - Ajustes.TRAVA_DA_MIRA
		if trava and travado == Vector3.ZERO:
			travado = icaro.centro()
		var fim := ponta.atualizar(icaro.centro(), travado if trava else icaro.centro(), trava, get_physics_process_delta_time())
		fio.mostrar(olho.centro(), fim, passado / Ajustes.AVISO_DO_TIRO_DOS_OLHOS, true)   # fio branco o tempo todo (decisão E)
	if is_instance_valid(fio):
		fio.queue_free()
	if _vale(geracao) and is_instance_valid(olho):
		var alvo := travado if travado != Vector3.ZERO else icaro.centro()
		_atirar_bola(olho.centro(), (alvo - olho.centro()).normalized(), Ajustes.VELOCIDADE_DA_BOLA_DOS_OLHOS)
		olho.remove_meta("mirando")


# --- ascensão e alto: os feixes que giram ---------------------------------------------------

func _comecar_os_feixes() -> void:
	_aviso_dos_feixes = Ajustes.AVISO_DOS_FEIXES
	_feixes_acesos = false
	for i in Ajustes.FEIXES_GIRANDO:
		_avisos_dos_feixes.append(_aviso_branco())
	Sons.tocar("chefe_feixe_aviso")


func _girar_os_feixes(delta: float) -> void:
	if _avisos_dos_feixes.is_empty() and _feixes.is_empty():
		return
	_angulo_dos_feixes += Ajustes.GIRO_DOS_FEIXES * delta
	var segmentos := segmentos_dos_feixes()
	if not _feixes_acesos:
		_aviso_dos_feixes -= delta
		var progresso := 1.0 - _aviso_dos_feixes / Ajustes.AVISO_DOS_FEIXES
		for i in _avisos_dos_feixes.size():
			_avisos_dos_feixes[i].mostrar(segmentos[i][0], segmentos[i][1], progresso, true)
		if _aviso_dos_feixes <= 0.0:
			for aviso in _avisos_dos_feixes:
				aviso.queue_free()
			_avisos_dos_feixes.clear()
			for i in Ajustes.FEIXES_GIRANDO:
				_feixes.append(_raio_aceso(Paleta.LUZ_DO_AVISO, Paleta.DOURADO, Paleta.DOURADO_CLARO))
			_feixes_acesos = true
			Sons.tocar("chefe_feixe")
		return
	for i in _feixes.size():
		_feixes[i].esticar(segmentos[i][0], segmentos[i][1], Ajustes.LARGURA_DO_FEIXE)
	if icaro != null and not icaro.caido and _algum_feixe_em(icaro.centro()):
		icaro.luz_acertou()


## Algum feixe aceso passa por `ponto`?
func _algum_feixe_em(ponto: Vector3) -> bool:
	for segmento: Array in segmentos_dos_feixes():
		var de: Vector3 = segmento[0]
		var ate: Vector3 = segmento[1]
		var t := clampf((ponto - de).dot(ate - de) / (ate - de).length_squared(), 0.0, 1.0)
		if ponto.distance_to(de + (ate - de) * t) <= Ajustes.LARGURA_DO_FEIXE / 2.0 + Ajustes.RAIO_DO_ICARO:
			return true
	return false


func feixe_em(ponto: Vector3) -> bool:
	return _feixes_acesos and _algum_feixe_em(ponto)


func _physics_process(delta: float) -> void:
	if senhor == null or icaro == null:
		return
	_olhos_do_sol(delta)
	_girar_os_feixes(delta)
	for parte: String in _avisos_do_leque:
		var origem: ParteDoSol = senhor.partes[parte]
		var direcoes: Array = _leques[parte]
		var avisos: Array = _avisos_do_leque[parte]
		for i in avisos.size():
			if is_instance_valid(avisos[i]):
				avisos[i].mostrar(origem.centro(), origem.centro() + (direcoes[i] as Vector3) * 9.0, 0.6, true)
