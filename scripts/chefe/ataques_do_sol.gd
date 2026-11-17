class_name AtaquesDoSol
extends Node3D
## Os ataques do Senhor do Sol (decisão E de 2026-11-16). Cada um é pedido pela batalha (ChefeSol
## diz qual e de que parte). Desde 2026-11-17 (Gabriel: "as linhas brancas de carregamento devem
## sair") o aviso fica NA PRÓPRIA FONTE e no tempo, nunca numa linha ou faixa no caminho: a parte
## que vai atacar acende em branco e pulsa (ParteDoSol.avisar) e um som curto sobe de tom
## (Sons.tocar_subindo) durante o aviso. O golpe de luz é desenhado por RaioDeLuz e o fogo por Cometa.
##   abrir/leque     a palma acende e pulsa; aberta, solta as bolas de fogo;
##   lancas          chuva de raios (RaioDoCeu): o céu acende no alto, no x de cada raio, e o raio cai;
##   raio_da_morte   o olho da máscara acende, depois o raio VARRE a arena de um lado ao outro; o
##                   que faz sombra (as colunas, as plataformas) protege; as sombras aparecem
##                   desenhadas no chão durante o aviso (mostram o abrigo, não o caminho do raio);
##   olhos_do_sol    Olhos do Sol orbitam o coração; cada um acende e pulsa e atira uma bola;
##   orbes           orbes de fogo que perseguem (o aviso é o orbe nascendo);
##   feixes          feixes que giram em volta do coração (ascensão e alto), em janelas
##                   (FeixesDoSol, item 10 de 2026-11-17): o coração acende e solta pontas curtas de
##                   luz nas direções dos feixes, os feixes acendem e varrem uma fatia, apagam e
##                   voltam com outro ângulo, que sempre deixa um lugar seguro a um pulo de Ícaro.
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
var _leques := {}                 ## mão -> [direções] do tiro, miradas quando a mão acende (quem se mexe escapa)
var _olhos: Array[ParteDoSol] = []
var _angulo_dos_olhos := 0.0
var _relogio_dos_olhos: Array[float] = []
var _feixes: Array[RaioDeLuz] = []
var _pontas_dos_feixes: Array[RaioDeLuz] = []   ## o aviso na fonte: pontas curtas saindo do coração
var _feixes_ativos := false
var _tempo_dos_feixes := 0.0
var _janela_dos_feixes := -1
var _angulo_da_janela := 0.0
var _centro_da_janela := Vector3.ZERO
var _angulo_dos_feixes := 0.0
var _feixes_acesos := false
var _sorteio_dos_feixes := RandomNumberGenerator.new()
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
	_olhos.clear()
	_relogio_dos_olhos.clear()
	_feixes.clear()
	_pontas_dos_feixes.clear()
	_feixes_ativos = false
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


## O que está avisado na fonte agora, como segmentos [de, até]: a mão acesa e para onde o leque vai
## sair, o Olho do Sol aceso e para onde vai atirar. É o que o jogador lê vendo a fonte acender
## (mira onde ele estava); a sonda do chefe usa para o robô atento desviar.
func miras_avisadas() -> Array:
	var lista := []
	for parte: String in _leques:
		var origem: ParteDoSol = senhor.partes[parte]
		for direcao: Vector3 in _leques[parte]:
			lista.append([origem.centro(), origem.centro() + direcao * 9.0])
	for olho in _olhos:
		if is_instance_valid(olho) and olho.has_meta("mirando"):
			lista.append([olho.centro(), icaro.centro()])
	return lista


func feixes_acesos() -> bool:
	return _feixes_acesos


## Os feixes como segmentos [de, até], para a sonda e a captura medirem.
func segmentos_dos_feixes() -> Array:
	var lista := []
	if senhor == null or not _feixes_ativos:
		return lista
	for i in Ajustes.FEIXES_GIRANDO:
		var angulo := _angulo_dos_feixes + TAU * i / Ajustes.FEIXES_GIRANDO
		lista.append([_centro_da_janela, _centro_da_janela + Vector3(cos(angulo), sin(angulo), 0.0) * Ajustes.ALCANCE_DOS_FEIXES])
	return lista


## Durante o aviso e a janela acesa o coração não muda de altura (o lugar seguro foi escolhido com
## ele ali); a batalha só o sobe no descanso.
func coracao_pode_subir() -> bool:
	return not _feixes_ativos or _tempo_dos_feixes < 0.0 or FeixesDoSol.estado(_tempo_dos_feixes) == FeixesDoSol.Estado.APAGADO


## Um feixe vai passar por `ponto` daqui a `segundos`? Na janela já escolhida, com os ângulos dela;
## numa janela futura (ângulo ainda não sorteado), qualquer instante aceso conta como perigo. Para
## a sonda do chefe e o robô atento.
func feixe_daqui_a(ponto: Vector3, segundos: float, folga := Ajustes.RAIO_DO_ICARO) -> bool:
	if not _feixes_ativos:
		return false
	var t := _tempo_dos_feixes + segundos
	if t < 0.0 or FeixesDoSol.estado(t) != FeixesDoSol.Estado.ACESO:
		return false
	if floori(t / FeixesDoSol.ciclo()) != _janela_dos_feixes:
		return true
	var aceso_ha := fposmod(t, FeixesDoSol.ciclo()) - Ajustes.AVISO_DOS_FEIXES
	return FeixesDoSol.acerta(_centro_da_janela, FeixesDoSol.angulos(_angulo_da_janela, aceso_ha), ponto, folga)


func _vale(geracao: int) -> bool:
	return geracao == _geracao and is_inside_tree() and Partida.em_andamento and icaro != null and not icaro.caido


func _terminou(geracao: int) -> void:
	if geracao == _geracao:
		_vivos = maxi(0, _vivos - 1)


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
	_leques[parte] = _direcoes_do_leque(origem.centro())
	Sons.tocar_subindo("chefe_orbe", Ajustes.TEMPOS_DO_SENHOR_DO_SOL["mao_abrindo"])


## O leque sai para onde Ícaro estava quando a mão acendeu (sem linha: a mão acesa é o aviso).
func _leque(parte: String, origem: ParteDoSol) -> void:
	var direcoes: Array = _leques.get(parte, _direcoes_do_leque(origem.centro()))
	_leques.erase(parte)
	for direcao: Vector3 in direcoes:
		_atirar_bola(origem.centro(), direcao, Ajustes.VELOCIDADE_DA_BOLA_DO_LEQUE)
	Sons.tocar("chefe_fogo")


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
	# Decisão G: sem faixa no chão nem fio; o céu acende no alto (a fonte), depois o raio vindo do céu.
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
	var sombras := SombrasDoRaio.new()
	add_child(sombras)
	Sons.tocar_subindo("chefe_feixe_aviso", Ajustes.AVISO_DO_RAIO_DA_MORTE)
	var passado := 0.0
	while _vale(geracao) and passado < Ajustes.AVISO_DO_RAIO_DA_MORTE:
		await get_tree().physics_frame
		if geracao != _geracao or not is_inside_tree():
			return
		passado += get_physics_process_delta_time()
		var olho := senhor.olho_da_mascara()
		sombras.desenhar(olho, chao_y, Cobertura.caixas(get_tree()), passado / Ajustes.AVISO_DO_RAIO_DA_MORTE)
		origem.avisar()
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


## O olho acende e pulsa (o aviso na fonte; trava a mira no fim) e atira uma bola de fogo.
func _mirar_e_atirar(olho: ParteDoSol) -> void:
	var geracao := _geracao
	var passado := 0.0
	var travado := Vector3.ZERO
	Sons.tocar_subindo("chefe_orbe", Ajustes.AVISO_DO_TIRO_DOS_OLHOS)
	while _vale(geracao) and is_instance_valid(olho) and passado < Ajustes.AVISO_DO_TIRO_DOS_OLHOS:
		olho.avisar()
		await get_tree().physics_frame
		if geracao != _geracao or not is_instance_valid(olho):
			return
		passado += get_physics_process_delta_time()
		if passado >= Ajustes.AVISO_DO_TIRO_DOS_OLHOS - Ajustes.TRAVA_DA_MIRA and travado == Vector3.ZERO:
			travado = icaro.centro()
	if _vale(geracao) and is_instance_valid(olho):
		var alvo := travado if travado != Vector3.ZERO else icaro.centro()
		_atirar_bola(olho.centro(), (alvo - olho.centro()).normalized(), Ajustes.VELOCIDADE_DA_BOLA_DOS_OLHOS)
		olho.remove_meta("mirando")


# --- ascensão e alto: os feixes que giram ---------------------------------------------------

func _comecar_os_feixes() -> void:
	_feixes_ativos = true
	_tempo_dos_feixes = -Ajustes.ESPERA_DOS_FEIXES   # o coração sobe antes da primeira janela
	_janela_dos_feixes = -1
	_feixes_acesos = false
	_sorteio_dos_feixes.seed = randi()


## As plataformas onde Ícaro pode estar nas janelas: as da ascensão e as lajes do alto.
func _plataformas_dos_feixes() -> Array:
	var lista := ChefeSol.plataformas_da_ascensao()
	for x: float in Ajustes.CHAO_DA_ARENA:
		lista.append({"tipo": "fixa", "x": x, "y": ChefeSol.ALTURA_DA_ASCENSAO + ChefeSol.DEGRAU_DA_ASCENSAO})
	return lista


func _girar_os_feixes(delta: float) -> void:
	if not _feixes_ativos:
		return
	_tempo_dos_feixes += delta
	if _tempo_dos_feixes < 0.0:
		return
	var ciclo := FeixesDoSol.ciclo()
	var janela := floori(_tempo_dos_feixes / ciclo)
	if janela != _janela_dos_feixes:
		# uma janela nova: o ângulo sai do sorteio, deixando um lugar seguro a um pulo de Ícaro
		_janela_dos_feixes = janela
		# a origem é o lugar para onde o coração está indo (a batalha não o muda durante a janela):
		# no aviso ele chega lá, e o lugar seguro foi escolhido com ele lá
		_centro_da_janela = Vector3(senhor.lugar.x, senhor.lugar.y, 0.0)
		var piso: float = camera.piso if "piso" in camera else icaro.global_position.y
		var lugares := FeixesDoSol.lugares_perto(piso, _plataformas_dos_feixes(), Plataforma.LARGURA_DA_CENA)
		lugares.append(icaro.centro())
		_angulo_da_janela = FeixesDoSol.escolher_angulo(_sorteio_dos_feixes, _centro_da_janela, lugares)
		_angulo_dos_feixes = _angulo_da_janela
		Sons.tocar_subindo("chefe_feixe_aviso", Ajustes.AVISO_DOS_FEIXES)
	var no_ciclo := fposmod(_tempo_dos_feixes, ciclo)
	match FeixesDoSol.estado(_tempo_dos_feixes):
		FeixesDoSol.Estado.AVISO:
			# o aviso na fonte: o coração acende e pulsa e as pontas curtas mostram as direções
			var coracao: ParteDoSol = senhor.partes.get("coracao")
			if coracao != null:
				coracao.avisar()
			if _pontas_dos_feixes.is_empty():
				for i in Ajustes.FEIXES_GIRANDO:
					var ponta := _raio_aceso(Paleta.LUZ_DO_AVISO, Paleta.DOURADO_CLARO, Paleta.DOURADO)
					ponta.definir_vida(0.16)   # nascendo: fino
					_pontas_dos_feixes.append(ponta)
			var cresce := smoothstep(0.0, Ajustes.AVISO_DOS_FEIXES, no_ciclo)
			for i in _pontas_dos_feixes.size():
				var angulo := _angulo_da_janela + TAU * i / Ajustes.FEIXES_GIRANDO
				var rumo := Vector3(cos(angulo), sin(angulo), 0.0)
				_pontas_dos_feixes[i].esticar(_centro_da_janela + rumo * 0.9, _centro_da_janela + rumo * (0.9 + Ajustes.PONTA_DO_AVISO_DOS_FEIXES * cresce),
					Ajustes.LARGURA_DO_FEIXE * 0.5)
		FeixesDoSol.Estado.ACESO:
			for ponta in _pontas_dos_feixes:
				if is_instance_valid(ponta):
					ponta.queue_free()
			_pontas_dos_feixes.clear()
			if _feixes.is_empty():
				for i in Ajustes.FEIXES_GIRANDO:
					_feixes.append(_raio_aceso(Paleta.LUZ_DO_AVISO, Paleta.DOURADO, Paleta.DOURADO_CLARO))
				Sons.tocar("chefe_feixe")
			_angulo_dos_feixes = FeixesDoSol.angulos(_angulo_da_janela, no_ciclo - Ajustes.AVISO_DOS_FEIXES)[0]
			_feixes_acesos = true
			var segmentos := segmentos_dos_feixes()
			for i in _feixes.size():
				_feixes[i].esticar(segmentos[i][0], segmentos[i][1], Ajustes.LARGURA_DO_FEIXE)
			if icaro != null and not icaro.caido and _algum_feixe_em(icaro.centro()):
				icaro.luz_acertou()
		FeixesDoSol.Estado.APAGADO:
			_feixes_acesos = false
			for feixe in _feixes:
				if is_instance_valid(feixe):
					feixe.apagar(0.3)
			_feixes.clear()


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
	for parte: String in _leques:   # a mão que vai atirar fica acesa, pulsando
		(senhor.partes[parte] as ParteDoSol).avisar()
