class_name Icaro
extends CharacterBody3D
## Ícaro: anda para os lados com A e D, pula com o Espaço (segurar = mais alto, G-027) e atira
## flechas na direção do cursor com o clique do mouse (G-008). Dash no Shift; no ar, um novo
## toque no Espaço bate as asas e segurar plana (regras em ControleDoPulo). O pula-pula lança
## sozinho.
## A origem da cena fica nos pés de Ícaro.

const CENA_DA_FLECHA := preload("res://scenes/flecha/flecha.tscn")
const CENA_DO_ESCUDO_DE_BRONZE := preload("res://scenes/engenhocas/escudo_de_bronze.tscn")
const CENA_DA_NUVEM := preload("res://scenes/cenario/nuvem_de_sombra.tscn")
const CENA_DA_PENA_RECUPERAVEL := preload("res://scenes/itens/pena_recuperavel.tscn")
const CENA_DA_MOLA := preload("res://scenes/engenhocas/mola_portatil.tscn")
const CENA_DO_BONECO := preload("res://scenes/engenhocas/boneco_de_cera.tscn")
const CAMADA_DAS_PLATAFORMAS := 2
## O chão da arena do chefe (e as lajes do alto): segura Ícaro mesmo logo depois do dano, quando
## as plataformas deixam ele passar (bloco 2 de 2026-11-16: sem isso, todo golpe na arena virava queda).
const CAMADA_DO_CHAO_FIRME := 7
const ALCANCE_DA_PREVISAO := 4.0   ## metros do raio para baixo que prevê o pouso (G-028)

signal acao_de_asa(nome: String)   ## "dash", "asas" ou "planar" (o tutorial escuta)
signal pulou
signal andou   ## começou a andar (o tutorial escuta)
signal atirou

## Sem penas, Ícaro cai: não quica mais nem obedece às teclas, e a partida acaba quando ele
## sai da tela (o fio de Ariadne não salva essa queda).
var caido := false
var contato := Contato.new(Ajustes.TEMPO_INVULNERAVEL, Ajustes.TEMPO_SEM_QUIQUE_DEPOIS_DO_DANO)
var cargas := CargasDeAsa.new()
var controle := ControleDoPulo.new(cargas, Ajustes.TOLERANCIA_DA_BORDA, Ajustes.TOLERANCIA_DO_POUSO, Ajustes.LIMIAR_DO_TOQUE)
var _espaco_da_tela_anterior := false
var planando := false
var _dash_restante := 0.0
var _direcao_do_dash := 1.0
var _virado := 1.0           ## último lado em que andou (o dash parado vai para lá)
var _no_chao := false
var _ultima_segura: Plataforma   ## a última plataforma pisada que não quebra (o fio volta para ela)
var sendo_puxado := false   ## puxado pelo fio de Ariadne ou pelo gancho (a queda não conta)
var _espera_do_tiro := 0.0
var _andando := false
var _desde_o_passo := 0.0
var _tempo := 0.0
var _mola: Tween
var _vento_para_cima := 0.0   ## aceleração das correntes de vento neste quadro (G-028)
var _vento_lateral := 0.0     ## velocidade para o lado que as rajadas pedem neste quadro
var _deriva := 0.0            ## arrasto lateral do vento, que cresce e some aos poucos
## Voo de ouro (decisão 4 de 2026-11-26; câmera atrás, decisão 3 de 2026-11-27): com as asas de
## ouro, sem gravidade nem plataformas; quem move Ícaro é a batalha (VooDeOuro); aqui só o visual:
## de costas para a câmera, as asas batendo (o clipe Subindo, mais rápido) e a inclinação das teclas.
var voando := false

@onready var _visual: ModeloDoIcaro = $Visual
@onready var _saida_da_flecha: Marker3D = $SaidaDaFlecha
@onready var _rastro: CPUParticles3D = $Rastro
@onready var _aura: MeshInstance3D = $Aura
@onready var _exposto: MeshInstance3D = $Exposto


func _ready() -> void:
	_espaco_da_tela_anterior = Input.is_action_pressed("asas")
	EstiloToon.personagem(_visual)
	_aura.material_override = _aura.material_override.duplicate()


func _physics_process(delta: float) -> void:
	_tempo += delta
	if sendo_puxado:
		return
	if voando:
		_voar(delta)
		return
	contato.avancar(delta)
	_espera_do_tiro = maxf(0.0, _espera_do_tiro - delta)

	var direcao := 0.0 if caido else Input.get_axis("mover_esquerda", "mover_direita")
	if direcao != 0.0:
		_virado = signf(direcao)
	if not caido:
		_usar_dash(direcao)
		if Input.is_action_just_pressed("engenhoca_q"):
			_usar_engenhoca(Engenhocas.Q)
		if Input.is_action_just_pressed("engenhoca_e"):
			_usar_engenhoca(Engenhocas.E)
	if _dash_restante > 0.0:
		# Dash: reto para o lado, sem cair, e sai na velocidade normal.
		_dash_restante -= delta
		velocity.x = _direcao_do_dash * _velocidade_do_dash()
		velocity.y = 0.0
		if _dash_restante <= 0.0:
			velocity.x = _direcao_do_dash * _velocidade_lateral()
	else:
		# Acelera ao apertar e freia ao soltar ou virar: mais controle no ar que a troca seca.
		var acelerando := direcao != 0.0 and velocity.x * direcao >= 0.0
		var taxa := Ajustes.ACELERACAO_LATERAL if acelerando else Ajustes.FRENAGEM_LATERAL
		velocity.x = move_toward(velocity.x, direcao * _velocidade_lateral(), taxa * delta)
		_pular_e_bater_asas(delta)
		velocity.y -= Ajustes.GRAVIDADE * delta
		if planando:
			var eolo := Ajustes.PLANAR_DE_EOLO if Partida.bencaos.tem(Bencaos.Deus.EOLO) else 1.0
			velocity.y = maxf(velocity.y, -Ajustes.VELOCIDADE_DE_PLANAR * eolo)
		if _vento_para_cima > 0.0 and not caido:
			velocity.y = minf(velocity.y + _vento_para_cima * delta, maxf(velocity.y, Ajustes.VELOCIDADE_MAXIMA_NA_CORRENTE))
	_vento_para_cima = 0.0
	_deriva = move_toward(_deriva, _vento_lateral, Ajustes.ACELERACAO_DA_RAJADA * delta)
	_vento_lateral = 0.0
	velocity.z = 0.0
	# Logo depois do dano, as plataformas não seguram Ícaro: o empurrão leva ele para baixo.
	set_collision_mask_value(CAMADA_DAS_PLATAFORMAS, contato.pode_quicar() and not caido)
	set_collision_mask_value(CAMADA_DO_CHAO_FIRME, not caido)
	move_and_slide()

	var no_chao := is_on_floor() and contato.pode_quicar()
	if no_chao and not _no_chao:
		_pousar()
	_no_chao = no_chao
	_animar()
	position.x += _deriva * delta
	position.x = clampf(position.x, -Ajustes.LIMITE_LATERAL, Ajustes.LIMITE_LATERAL)
	position.z = 0.0

	Partida.registrar_altura(position.y)
	_tocar_passos(direcao != 0.0, delta)
	_piscar()
	_inclinar(direcao, delta)
	_mostrar_poder()

	# is_zero_approx: descontando 1/60 de 0,25 sobra um resto de ponto flutuante e o "== 0.0" só
	# zerava no 16º tick (0,267 s, 3,75 flechas/s); assim são 15 ticks, 4,00/s (2026-11-28)
	if not caido and Input.is_action_pressed("atirar") and is_zero_approx(_espera_do_tiro):
		_atirar()


## Começa (ou termina) o voo de ouro: as asas de ouro no modelo e o voo livre.
func voar_livre(sim: bool) -> void:
	voando = sim
	planando = false
	_dash_restante = 0.0
	Sons.parar_loop("planar")
	velocity = Vector3.ZERO
	set_collision_mask_value(CAMADA_DAS_PLATAFORMAS, not sim)
	set_collision_mask_value(CAMADA_DO_CHAO_FIRME, not sim)
	_visual.visible = true


## As relíquias viraram asas de ouro (só o visual: material, luz e partículas nas asas do modelo).
func ganhar_asas_de_ouro() -> void:
	_visual.asas_de_ouro()


func tem_asas_de_ouro() -> bool:
	return _visual.tem_asas_de_ouro()


## O lado do voo (A/D ou setas; −1 esquerda, 1 direita): a batalha o passa ao VooDeOuro.
func lado_do_voo() -> float:
	return Input.get_axis("voar_esquerda", "voar_direita")


## O visual do voo de ouro (subindo na vertical, a câmera de lado): de costas para a câmera, as
## asas abertas à vista (a virada do corpo inteiro, como a do andar), inclinado para o lado das
## teclas, as asas batendo com o clipe Subindo (nada além do clipe).
func _voar(delta: float) -> void:
	var lado := lado_do_voo()
	var suave := 1.0 - exp(-Ajustes.VIRADA_NO_VOO * delta)
	_visual.rotation.y = lerp_angle(_visual.rotation.y, PI, suave)
	_visual.rotation.z = lerpf(_visual.rotation.z, -lado * Ajustes.INCLINACAO_MAXIMA, suave)
	_visual.rotation.x = lerpf(_visual.rotation.x, 0.0, suave)
	_visual.tocar(AnimacaoDoIcaro.SUBINDO, Ajustes.ASAS_BATENDO_NO_VOO)


## Um inimigo encostou ou uma flecha inimiga acertou: um golpe (G-018, G-026), que o poder
## escudo (G-017) absorve.
func inimigo_encostou() -> void:
	if caido:
		return
	match contato.inimigo_encostou(Partida.poderes):
		Contato.Resultado.DANO:
			velocity.y = -Ajustes.EMPURRAO_PARA_BAIXO
			_perder_pena()
		Contato.Resultado.ABSORVIDO_PELO_ESCUDO:
			Sons.tocar("poder")


## Uma corrente de vento empurra para cima neste quadro (aceleração em m/s²).
func subir_no_vento(aceleracao: float) -> void:
	_vento_para_cima += aceleracao * (Ajustes.CORRENTE_COM_EOLO if Partida.bencaos.tem(Bencaos.Deus.EOLO) else 1.0)


## Uma rajada (ou a ventania) arrasta para o lado neste quadro (m/s; negativo = esquerda). Éolo
## (bênção): o vento a favor (para o lado em que Ícaro anda) empurra inteiro; o contra, pouco.
func soprar(velocidade: float) -> void:
	var contra := signf(velocidade) != _virado
	var eolo := Partida.bencaos.tem(Bencaos.Deus.EOLO)
	_vento_lateral += velocidade * (Ajustes.VENTO_CONTRA_COM_EOLO if eolo and contra else 1.0)


## Um golpe que vem do céu e que o poder escudo não segura: o raio de Zeus (subida) e a luz do
## chefe Sol fora da sombra (G-030). Não empurra.
func luz_acertou() -> void:
	if not caido and contato.golpe_sem_escudo() == Contato.Resultado.DANO:
		_perder_pena()


func _perder_pena() -> void:
	if Partida.bencaos.tem(Bencaos.Deus.POSEIDON):
		_chamar_nuvem()
	Sons.tocar("dano")
	Efeitos.tremer(Ajustes.TRAUMA_NO_DANO)
	Efeitos.flash_de_dano()
	var antes := Partida.penas.atual()
	if Partida.arrancar_pena():
		_cair()
	elif Partida.penas.atual() < antes:
		_soltar_a_pena()


## Decisão 4 de 2026-11-27: a pena arrancada fica no ar uns segundos, atrás de Ícaro (do lado
## contrário ao que ele olha); encostar a devolve (PenaRecuperavel).
func _soltar_a_pena() -> void:
	var pena: PenaRecuperavel = CENA_DA_PENA_RECUPERAVEL.instantiate()
	get_parent().add_child(pena)
	var lugar := global_position + Vector3(-_virado * Ajustes.LUGAR_DA_PENA_PERDIDA.x, Ajustes.LUGAR_DA_PENA_PERDIDA.y, Ajustes.LUGAR_DA_PENA_PERDIDA.z)
	lugar.x = clampf(lugar.x, -Ajustes.LIMITE_LATERAL + 0.5, Ajustes.LIMITE_LATERAL - 0.5)
	pena.soltar(centro(), lugar)


## Poseidon: uma nuvem acima de Ícaro (fica parada no ar); no chefe, do lado do Sol.
func _chamar_nuvem() -> void:
	var luz := LuzESombra.da_cena(self)
	var rumo := luz.rumo_ao_sol() if luz != null else Vector3.UP
	var nuvem: Node3D = CENA_DA_NUVEM.instantiate()
	get_parent().add_child(nuvem)
	nuvem.global_position = centro() + rumo / rumo.y * Ajustes.ALTURA_DA_NUVEM_DE_POSEIDON


## Sem penas: um último impulso e a queda, sem quicar.
func _cair() -> void:
	caido = true
	planando = false
	Sons.parar_loop("planar")
	velocity = Vector3(0.0, Ajustes.VELOCIDADE_DO_SALTO * 0.5, 0.0)
	controle.lancado()
	Sons.tocar("queda")


## A última plataforma segura, se ainda existir e estiver acima de `altura_minima`.
func ultima_plataforma_segura(altura_minima: float) -> Plataforma:
	if is_instance_valid(_ultima_segura) and _ultima_segura.global_position.y >= altura_minima:
		return _ultima_segura
	return null


## O fio de Ariadne puxa Ícaro até em cima da plataforma (chamado pela cena do jogo).
func puxar_pelo_fio(plataforma: Plataforma) -> void:
	Sons.tocar("fio")
	await _puxar_ate(plataforma, Ajustes.TEMPO_DO_FIO, Paleta.DOURADO, Tween.EASE_OUT)
	cargas.pousou()


## Puxão (fio ou gancho): Ícaro vai até em cima da plataforma, sem física no caminho.
func _puxar_ate(plataforma: Plataforma, tempo: float, cor: Color, curva: Tween.EaseType) -> void:
	sendo_puxado = true
	_dash_restante = 0.0
	planando = false
	Sons.parar_loop("planar")
	var destino := plataforma.global_position + Vector3(0.0, 0.6, 0.0)
	Efeitos.fio_de_ariadne(destino, self, tempo, cor)
	var puxao := create_tween()
	puxao.tween_property(self, "global_position", destino, tempo).set_trans(Tween.TRANS_QUAD).set_ease(curva)
	await puxao.finished
	velocity = Vector3.ZERO
	controle.lancado()
	sendo_puxado = false


## O meio do corpo: o ponto que o teste de sombra do chefe e o raio de Zeus usam.
func centro() -> Vector3:
	return global_position + Vector3(0.0, 0.8, 0.0)


## Onde o guarda mira (G-027): o peito, mais alto que o meio do corpo, para a flecha não raspar
## na quina da plataforma em que Ícaro está.
func peito() -> Vector3:
	return global_position + Vector3(0.0, Ajustes.ALTURA_DA_MIRA_DO_GUARDA, 0.0)


## Na batalha do chefe, durante o olhar do Sol, o sol pequeno sobre a cabeça diz que Ícaro está na luz.
func mostrar_exposicao(exposto: bool) -> void:
	_exposto.visible = exposto and Ajustes.ICONE_DE_EXPOSTO


## Ícaro pegou um item de poder (chamado pelo item).
func pegar_poder(tipo: Poderes.Tipo) -> void:
	Partida.poderes.ativar(tipo)
	Sons.tocar("poder")


## Dash (Shift), no chão ou no ar. A carga (CargasDeAsa) volta no próximo pouso.
func _usar_dash(direcao: float) -> void:
	if Input.is_action_just_pressed("dash") and cargas.usar_dash():
		_direcao_do_dash = direcao if direcao != 0.0 else _virado
		_dash_restante = Ajustes.TEMPO_DO_DASH
		planando = false
		Sons.tocar("dash")
		acao_de_asa.emit("dash")
		Efeitos.rastro_do_dash(centro(), _direcao_do_dash)
		_esticar_de_lado()


## O Espaço: pular, cortar a subida, bater as asas e planar (regras em ControleDoPulo).
func _pular_e_bater_asas(delta: float) -> void:
	# O Espaço que já vinha apertado de outra tela (segurar para pular a abertura) só vale depois
	# de soltar (bloco 7): senão Ícaro pularia sozinho ao entrar no jogo.
	if _espaco_da_tela_anterior and not Input.is_action_pressed("asas"):
		_espaco_da_tela_anterior = false
	var espaco := not caido and not _espaco_da_tela_anterior and Input.is_action_pressed("asas")
	controle.pulo_automatico = Sons.opcoes.pulo_automatico and not caido   # decisão K (opções)
	match controle.passo(delta, _no_chao, espaco, velocity.y, espaco and _pouso_previsto()):
		ControleDoPulo.Acao.PULAR:
			_saltar()
		ControleDoPulo.Acao.CORTAR:
			velocity.y *= Ajustes.CORTE_DO_PULO
		ControleDoPulo.Acao.BATER_ASAS:
			velocity.y = maxf(velocity.y, Ajustes.VELOCIDADE_DAS_ASAS)
			Sons.tocar("bater_asas")
			acao_de_asa.emit("asas")
			Efeitos.bater_de_asas(global_position + Vector3(0.0, 0.6, 0.0))
	var planava := planando
	planando = controle.planando and not caido
	if planando and not planava:
		Sons.tocar_em_loop("planar")
		acao_de_asa.emit("planar")
	elif planava and not planando:
		Sons.parar_loop("planar")


## G-028: caindo, o chão embaixo está perto o bastante para Ícaro pousar dentro da tolerância do
## pouso? Um raio para baixo dos pés, só contra as plataformas. Aí o aperto vale como pulo
## guardado, em vez de bater as asas.
func _pouso_previsto() -> bool:
	if _no_chao or velocity.y > 0.0:
		return false
	var de := global_position + Vector3(0.0, 0.05, 0.0)
	var raio := PhysicsRayQueryParameters3D.create(de, de + Vector3(0.0, -ALCANCE_DA_PREVISAO, 0.0),
		(1 << (CAMADA_DAS_PLATAFORMAS - 1)) | (1 << (CAMADA_DO_CHAO_FIRME - 1)))
	var bateu := get_world_3d().direct_space_state.intersect_ray(raio)
	if bateu.is_empty():
		return false
	return ControleDoPulo.vai_pousar(global_position.y - bateu["position"].y, velocity.y, Ajustes.GRAVIDADE, Ajustes.TOLERANCIA_DO_POUSO)


## Q e E: a engenhoca do espaço, se estiver pronta. O gancho sem plataforma ao alcance não
## gasta a recarga.
func _usar_engenhoca(espaco: int) -> void:
	if not Partida.engenhocas.pronta(espaco):
		return
	match Partida.engenhocas.no_espaco(espaco):
		Engenhocas.Tipo.GANCHO:
			var alvo := _alvo_do_gancho()
			if alvo == null:
				Sons.tocar("engenhoca_sem_alvo")
				return
			Partida.engenhocas.usar(espaco)
			_puxar_pelo_gancho(alvo)
		Engenhocas.Tipo.ESCUDO_DE_BRONZE:
			Partida.engenhocas.usar(espaco)
			var antigo := get_node_or_null("EscudoDeBronze")
			if antigo != null:
				antigo.free()
			var escudo: EscudoDeBronze = CENA_DO_ESCUDO_DE_BRONZE.instantiate()
			add_child(escudo)
			var luz := LuzESombra.da_cena(self)
			escudo.posicionar(luz.rumo_ao_sol() if luz != null else Vector3.UP)
			Sons.tocar("escudo_de_bronze")
		Engenhocas.Tipo.MOLA:
			Partida.engenhocas.usar(espaco)
			var mola: Node3D = CENA_DA_MOLA.instantiate()
			get_parent().add_child(mola)
			# No chão, a mola nasce embaixo dos pés; no ar, um pouco abaixo, para Ícaro cair nela.
			mola.global_position = global_position - Vector3(0.0, 0.05 if _no_chao else 1.0, 0.0)
			Sons.tocar("mola")
		Engenhocas.Tipo.BONECO_DE_CERA:
			Partida.engenhocas.usar(espaco)
			var boneco: Node3D = CENA_DO_BONECO.instantiate()
			get_parent().add_child(boneco)
			boneco.global_position = global_position
			Sons.tocar("boneco_de_cera")
	Partida.engenhoca_usada.emit(espaco)


## A plataforma acima mais próxima na direção do mouse, dentro do alcance e da abertura.
func _alvo_do_gancho() -> Plataforma:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return null
	var mira := _direcao_do_cursor(camera, centro())
	var melhor: Plataforma = null
	var melhor_distancia := Ajustes.ALCANCE_DO_GANCHO
	for no in get_tree().get_nodes_in_group(Cobertura.GRUPO):
		var plataforma := no.get_parent() as Plataforma
		if plataforma == null or not plataforma.segura() or not (no as Cobertura).ligada:
			continue
		var ate := plataforma.global_position - centro()
		if ate.y < 0.3 or ate.length() > melhor_distancia:
			continue
		if ate.normalized().dot(mira) < cos(deg_to_rad(Ajustes.ABERTURA_DO_GANCHO)):
			continue
		melhor = plataforma
		melhor_distancia = ate.length()
	return melhor


func _puxar_pelo_gancho(plataforma: Plataforma) -> void:
	Sons.tocar("gancho")
	_puxar_ate(plataforma, Ajustes.TEMPO_DO_GANCHO, Paleta.BRONZE, Tween.EASE_IN)


func _velocidade_do_dash() -> float:
	var hermes := Ajustes.DASH_DE_HERMES if Partida.bencaos.tem(Bencaos.Deus.HERMES) else 1.0
	return Ajustes.DISTANCIA_DO_DASH * hermes / Ajustes.TEMPO_DO_DASH


func _velocidade_lateral() -> float:
	var sandalias := Ajustes.SANDALIAS_DE_HERMES if Partida.bencaos.tem(Bencaos.Deus.SANDALIAS_DE_HERMES) else 1.0
	if Partida.poderes.ativo() == Poderes.Tipo.VELOCIDADE:
		return Ajustes.VELOCIDADE_LATERAL * Ajustes.MULTIPLICADOR_DE_VELOCIDADE * sandalias * Partida.oficina.multiplicador_da_velocidade()
	return Ajustes.VELOCIDADE_LATERAL * sandalias * Partida.oficina.multiplicador_da_velocidade()


## Pulo com o Espaço (G-027): sai do chão com o salto cheio; soltar cedo corta a subida.
func _saltar() -> void:
	velocity.y = Ajustes.VELOCIDADE_DO_SALTO * _multiplicador_do_poder()
	_no_chao = false
	_dash_restante = 0.0
	Sons.tocar("pulo")
	pulou.emit()
	_amassar_e_esticar(1.0)


## Pousou numa plataforma: ela responde (poeira, afunda, a instável começa a quebrar) e o
## pula-pula lança sozinho, mais alto.
func _pousar() -> void:
	var pula_pula := 1.0
	for i in get_slide_collision_count():
		var plataforma := get_slide_collision(i).get_collider() as Plataforma
		if plataforma != null:
			plataforma.ao_ser_pisada(global_position)
			if plataforma.segura():
				_ultima_segura = plataforma
			pula_pula = maxf(pula_pula, plataforma.multiplicador_do_salto())
	if pula_pula > 1.0:
		velocity.y = Ajustes.VELOCIDADE_DO_SALTO * pula_pula * _multiplicador_do_poder()
		controle.lancado()
		cargas.pousou()
		Sons.tocar("pulo")
		pulou.emit()
		_amassar_e_esticar(pula_pula)
		return
	Sons.tocar("pouso")
	_amassar(0.5)


## O poder "pulo alto" e a melhoria de pulo da Oficina (1 sem os dois).
func _multiplicador_do_poder() -> float:
	var poder := Ajustes.MULTIPLICADOR_DO_PULO_ALTO if Partida.poderes.ativo() == Poderes.Tipo.PULO_ALTO else 1.0
	return poder * Partida.oficina.multiplicador_do_pulo()


func _atirar() -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	_espera_do_tiro = Ajustes.INTERVALO_ENTRE_FLECHAS * Partida.oficina.multiplicador_do_intervalo_das_flechas()
	var saida := _saida_da_flecha.global_position
	var direcao := _direcao_do_cursor(camera, saida)
	var direcoes := [direcao]
	if Partida.bencaos.tem(Bencaos.Deus.ARTEMIS):
		# Ártemis: uma flecha a mais, as duas abertas para os lados da mira.
		var meia := deg_to_rad(Ajustes.ABERTURA_DAS_FLECHAS_DE_ARTEMIS / 2.0)
		direcoes = [direcao.rotated(Vector3.BACK, meia), direcao.rotated(Vector3.BACK, -meia)]
	for rumo: Vector3 in direcoes:
		var flecha: Flecha = CENA_DA_FLECHA.instantiate()
		get_parent().add_child(flecha)
		flecha.lancar(saida, rumo)
	Sons.tocar("flecha")
	atirou.emit()


## Direção da saída da flecha até o ponto do cursor no plano do jogo (z = 0).
func _direcao_do_cursor(camera: Camera3D, saida: Vector3) -> Vector3:
	var cursor := get_viewport().get_mouse_position()
	var origem := camera.project_ray_origin(cursor)
	var raio := camera.project_ray_normal(cursor)
	if is_zero_approx(raio.z):
		return Vector3.UP
	var alvo := origem + raio * (-origem.z / raio.z)
	var direcao := Vector3(alvo.x - saida.x, alvo.y - saida.y, 0.0)
	return direcao.normalized() if direcao.length() > 0.01 else Vector3.UP


## Passos descalços na pedra enquanto anda na plataforma (o tutorial ouve o começo de andar).
func _tocar_passos(andando: bool, delta: float) -> void:
	if andando and not _andando:
		andou.emit()
		_desde_o_passo = Ajustes.INTERVALO_DOS_PASSOS
	_andando = andando
	if not (_no_chao and absf(velocity.x) > Ajustes.LIMIAR_DE_ANDAR):
		return
	_desde_o_passo += delta
	if _desde_o_passo >= Ajustes.INTERVALO_DOS_PASSOS:
		_desde_o_passo = 0.0
		Sons.tocar("passo")


## O clipe pela regra de AnimacaoDoIcaro (o modelo só troca quando o clipe muda).
func _animar() -> void:
	_visual.tocar(AnimacaoDoIcaro.clipe(_no_chao, velocity.x, velocity.y, planando))


func _piscar() -> void:
	_visual.visible = not contato.invulneravel() or fmod(_tempo * 10.0, 2.0) < 1.0


## Pouso sem pulo: só amassa um pouco e volta.
func _amassar(forca: float) -> void:
	if not Ajustes.SQUASH_E_STRETCH:
		return
	if _mola != null:
		_mola.kill()
	_mola = create_tween()
	_mola.tween_property(_visual, "scale", _escala_com_volume(lerpf(1.0, Ajustes.AMASSAR_NO_POUSO, forca)), 0.05)
	_mola.tween_property(_visual, "scale", Vector3.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Squash & stretch: amassa no pouso e estica no salto (mais no pula-pula).
func _amassar_e_esticar(impulso: float) -> void:
	if not Ajustes.SQUASH_E_STRETCH:
		return
	if _mola != null:
		_mola.kill()
	var amassado := Ajustes.AMASSAR_NO_POUSO
	var esticado := 1.0 + (Ajustes.ESTICAR_NO_SALTO - 1.0) * impulso
	_mola = create_tween()
	_mola.tween_property(_visual, "scale", _escala_com_volume(amassado), 0.05)
	_mola.tween_property(_visual, "scale", _escala_com_volume(esticado), 0.1)
	_mola.tween_property(_visual, "scale", Vector3.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Dash: estica de lado por um instante.
func _esticar_de_lado() -> void:
	if not Ajustes.SQUASH_E_STRETCH:
		return
	if _mola != null:
		_mola.kill()
	_mola = create_tween()
	_mola.tween_property(_visual, "scale", Vector3(1.35, 0.8, 1.0), 0.05)
	_mola.tween_property(_visual, "scale", Vector3.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## Estica ou amassa na vertical e compensa nos lados, para o volume parecer o mesmo.
func _escala_com_volume(vertical: float) -> Vector3:
	return Vector3(1.0 / sqrt(vertical), vertical, 1.0 / sqrt(vertical))


## Inclina e vira o corpo para o lado em que anda.
func _inclinar(direcao: float, delta: float) -> void:
	if not Ajustes.INCLINACAO_E_VIRADA:
		return
	var suave := 1.0 - exp(-10.0 * delta)
	_visual.rotation.z = lerpf(_visual.rotation.z, -direcao * Ajustes.INCLINACAO_MAXIMA, suave)
	_visual.rotation.y = lerpf(_visual.rotation.y, direcao * Ajustes.VIRADA_MAXIMA, suave)


## Rastro no poder de velocidade e aura na cor do poder ativo.
func _mostrar_poder() -> void:
	var ativo := Partida.poderes.ativo()
	_rastro.emitting = Ajustes.RASTRO_NA_VELOCIDADE and ativo == Poderes.Tipo.VELOCIDADE
	_aura.visible = Ajustes.AURA_DO_PODER and ativo != Poderes.Tipo.NENHUM
	if _aura.visible:
		var cor: Color = ItemDePoder.CORES[ativo]
		(_aura.material_override as StandardMaterial3D).albedo_color = Color(cor, 0.22 + 0.08 * sin(_tempo * 6.0))
		_aura.scale = Vector3.ONE * (1.0 + 0.06 * sin(_tempo * 6.0))
