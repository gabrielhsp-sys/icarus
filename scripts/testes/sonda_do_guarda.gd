extends SceneTree
## Sonda do guarda (G-029): nos pedaços de verdade de Creta e da Cidade, sem olhar do Sol e sem os
## outros inimigos, mede o que um guarda faz com Ícaro em cada lugar por perto em que dá para ficar
## (as plataformas, no meio e nas beiradas). Mostra:
##   - por que o guarda não vê: lugares vistos e não vistos, com o motivo;
##   - parado na luz: tempo até ver, tempo até acertar, taxa de acerto;
##   - se mexendo, flechas que acertaram por flechas atiradas: `andando` só anda, virando a cada
##     1,2 s; `pulando` anda e pula sem parar; `desviando` anda e, vendo a linha vermelha, pula
##     uns 0,3 s antes do disparo (como quem reage ao aviso).
## Não substitui jogar. Uso (não faz parte dos testes; uns minutos):
##   godot --headless --path . --script res://scripts/testes/sonda_do_guarda.gd -- 1 2 3
## Não grava nada (usa arquivos próprios de recorde, tutorial e relíquias, apagados no fim).
##
## Sem os tipos Icaro e Guarda aqui: citá-los compilaria esses scripts antes dos autoloads.

const ACELERAR := 4.0
const DELTA := 1.0 / 60.0
const VISTA_EM_METROS := 12.0        ## até onde entram os lugares "por perto"
const ALTURA_POR_PERTO := 6.0
const LIMITE_DO_CASO := 5.0          ## segundos de jogo esperando o acerto, parado
const TEMPO_MEXENDO := 8.0           ## segundos de jogo de cada caso se mexendo
const VIRADA_ANDANDO := 1.2
const REACAO_DO_DESVIO := 0.3        ## antes do disparo, quando o robô pula
const VAI_E_VEM := 3.0               ## metros para cada lado, se mexendo
const LUGARES_PARADO_POR_GUARDA := 3
const ARQUIVOS := ["user://sonda_recorde.cfg", "user://sonda_tutorial.cfg", "user://sonda_reliquias.cfg"]

var partida: Node
var _motivos := {}                    ## por que não vê → quantos lugares
var _exemplos := []
var _vistos := 0
var _ver := []
var _acertar := []
var _parado_casos := 0
var _parado_acertos := 0
var _mexendo := {"andando": [0, 0], "pulando": [0, 0], "desviando": [0, 0]}   ## [atiradas, acertaram]
var _mexendo_ver := {"andando": [], "pulando": [], "desviando": []}
var _mexendo_acertar := {"andando": [], "pulando": [], "desviando": []}
var _golpes := 0


func _initialize() -> void:
	var sementes := []
	for a in OS.get_cmdline_user_args():
		sementes.append(int(a))
	if sementes.is_empty():
		sementes = [1]
	_rodar.call_deferred(sementes)


func _rodar(sementes: Array) -> void:
	partida = root.get_node("Partida")
	partida.usar_arquivo_de_recorde(ARQUIVOS[0])
	partida.usar_arquivo_de_tutorial(ARQUIVOS[1])
	partida.usar_arquivo_de_reliquias(ARQUIVOS[2])
	Engine.time_scale = ACELERAR
	Engine.physics_ticks_per_second = int(60 * ACELERAR)
	Engine.max_physics_steps_per_frame = 64
	partida.pena_perdida.connect(func() -> void: _golpes += 1)
	for semente in sementes:
		await _uma_semente(semente)
	_imprimir(sementes)
	for arquivo in ARQUIVOS:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(arquivo))
	quit()


func _uma_semente(semente: int) -> void:
	var jogo: Node = load("res://scenes/jogo/jogo.tscn").instantiate()
	var plataformas: Node = jogo.get_node("Plataformas")
	plataformas.semente = semente
	jogo.reiniciar_ao_cair = false
	root.add_child(jogo)
	current_scene = jogo
	await process_frame
	var icaro: Node3D = jogo.get_node("Icaro")
	var luz: Node = jogo.get_node("LuzESombra")
	icaro.set_physics_process(false)
	luz.set_physics_process(false)
	var lugares: Array = plataformas._fases["plataformas"]
	for inimigo: Dictionary in plataformas._fases["inimigos"]:
		if inimigo["fase"] > 1 or not String(inimigo["tipo"]).begins_with("guarda"):
			continue
		await _um_guarda(plataformas, icaro, luz, inimigo, lugares)
	partida.encerrar()
	jogo.queue_free()
	await process_frame


func _um_guarda(plataformas: Node, icaro: Node3D, luz: Node, inimigo: Dictionary, lugares: Array) -> void:
	# Sobe a câmera até o pedaço do guarda, para o gerador criar as plataformas e as colunas.
	var onde := Vector3(inimigo["x"], inimigo["y"], 0.0)
	icaro.global_position = onde + Vector3(0.0, 0.3, 0.0)
	partida.registrar_altura(onde.y)
	for i in 90:
		await physics_frame
	_limpar(plataformas)
	var guarda := _novo_guarda(plataformas, inimigo, onde)
	await physics_frame
	await physics_frame
	var bons := []
	for p: Dictionary in lugares:
		if p.get("tipo") == "movel" or absf(p["y"] - onde.y) > ALTURA_POR_PERTO:
			continue
		var meia: float = p.get("largura", 3.0) / 2.0 - 0.3
		for x: float in [p["x"] - meia, p["x"], p["x"] + meia]:
			var lugar := Vector3(x, p["y"], 0.0)
			if lugar.distance_to(onde) > VISTA_EM_METROS or absf(x - onde.x) < 0.5:
				continue
			icaro.global_position = lugar
			await physics_frame
			var motivo := _por_que_nao_ve(guarda, icaro, luz, onde)
			if motivo == "":
				_vistos += 1
				bons.append(lugar)
			else:
				_motivos[motivo] = _motivos.get(motivo, 0) + 1
				if _exemplos.size() < 12 and motivo != "na sombra" and p["y"] == onde.y:
					_exemplos.append("guarda em (%.1f, %.1f), Ícaro em (%.1f, %.1f): %s" % [onde.x, onde.y, lugar.x, lugar.y, motivo])
	bons.shuffle()
	for lugar: Vector3 in bons.slice(0, LUGARES_PARADO_POR_GUARDA):
		guarda = await _trocar_guarda(plataformas, guarda, inimigo, onde)
		await _parado(guarda, icaro, lugar)
	if not bons.is_empty():
		for robo in _mexendo:
			guarda = await _trocar_guarda(plataformas, guarda, inimigo, onde)
			await _se_mexendo(plataformas, guarda, icaro, bons[0], robo)
	guarda.queue_free()
	icaro.global_position = onde + Vector3(0.0, 0.3, 0.0)
	await physics_frame


## Tira o que não interessa: áreas (outros guardas, espinhos, altares, itens, flechas no ar).
func _limpar(plataformas: Node) -> void:
	for filho in plataformas.get_children():
		if filho is Area3D:
			filho.queue_free()


func _novo_guarda(plataformas: Node, inimigo: Dictionary, onde: Vector3) -> Node3D:
	var guarda: Node3D = load("res://scenes/inimigos/guarda.tscn").instantiate()
	guarda.tipo = inimigo["tipo"]
	guarda.position = onde
	plataformas.add_child(guarda)
	return guarda


func _trocar_guarda(plataformas: Node, guarda: Node3D, inimigo: Dictionary, onde: Vector3) -> Node3D:
	guarda.queue_free()
	_limpar(plataformas)
	await physics_frame
	var novo := _novo_guarda(plataformas, inimigo, onde)
	await physics_frame
	return novo


## Vazio se o guarda vê Ícaro aqui; senão, o motivo.
func _por_que_nao_ve(guarda: Node3D, icaro: Node3D, luz: Node, onde: Vector3) -> String:
	var olho: Vector3 = onde + guarda.OLHO
	var alvo: Vector3 = icaro.peito()
	if olho.distance_to(alvo) > guarda._alcance():
		return "fora do alcance"
	var escondido: bool = luz.esconde_dos_inimigos(icaro.centro()) if luz.has_method("esconde_dos_inimigos") else luz.na_sombra(icaro.centro())
	if escondido:
		return "na sombra (na tela: %s)" % _como_parece(icaro, luz)
	if guarda.enxerga():
		return ""
	var culpados := {}
	for no in get_nodes_in_group("faz_sombra"):
		if no.ligada and no.is_inside_tree() and Sombra.visao_bloqueada(olho, alvo, [no.caixa()], Ajustes.FOLGA_DA_FLECHA_INIMIGA):
			var script: Script = no.get_parent().get_script()
			culpados[script.resource_path.get_file().get_basename() if script != null else no.get_parent().name] = true
	return "linha de visão cortada por %s" % ", ".join(culpados.keys()) if not culpados.is_empty() else "linha de visão cortada por sólido sem sombra"


## O que quem joga vê atrás de Ícaro: o fundo de luz e sombra fica atrás do plano do jogo; a câmera
## em perspectiva mostra Ícaro na frente de outro ponto do fundo. E o que faz a sombra: o mais alto
## dos que cobrem Ícaro está na tela ou acima dela.
func _como_parece(icaro: Node3D, luz: Node) -> String:
	var camera: Camera3D = current_scene.get_node("Camera")
	var centro: Vector3 = icaro.centro()
	var rumo := (centro - camera.global_position).normalized()
	var ate_o_fundo: float = (Ajustes.PROFUNDIDADE_DO_FUNDO_DE_SOMBRA - camera.global_position.z) / rumo.z
	var no_fundo := camera.global_position + rumo * ate_o_fundo
	var fundo := "sombra" if luz.na_sombra(no_fundo) else "LUZ"
	var mais_perto := INF
	for no in get_nodes_in_group("faz_sombra"):
		if no.ligada and no.is_inside_tree() and no.caixa().intersects_ray(centro, luz.rumo_ao_sol()) != null:
			mais_perto = minf(mais_perto, no.caixa().get_center().y - centro.y)
	var topo_da_tela: float = camera.project_position(Vector2(960, 0), camera.global_position.z - centro.z).y
	var dono := "de fora da tela" if centro.y + mais_perto > topo_da_tela else "de dentro da tela"
	return "%s, %s" % [fundo, dono]


func _parado(guarda: Node3D, icaro: Node3D, lugar: Vector3) -> void:
	_cuidar(icaro)
	icaro.global_position = lugar
	var golpes := _golpes
	var t := 0.0
	var viu := -1.0
	while t < LIMITE_DO_CASO and _golpes == golpes:
		await physics_frame
		t += DELTA
		_cuidar(icaro)
		icaro.velocity = Vector3.ZERO   # o golpe empurra para baixo; sem a física, ficaria assim
		if viu < 0.0 and guarda.estado == guarda.Estado.MIRANDO:
			viu = t
	_parado_casos += 1
	if viu >= 0.0:
		_ver.append(viu)
	if _golpes > golpes:
		_parado_acertos += 1
		_acertar.append(t)


func _se_mexendo(plataformas: Node, guarda: Node3D, icaro: Node3D, base: Vector3, robo: String) -> void:
	_cuidar(icaro)
	var atiradas := [0]
	var conta := func(no: Node) -> void:
		if no.get_script() != null and no.get_script().resource_path.ends_with("flecha_inimiga.gd"):
			atiradas[0] += 1
	plataformas.child_entered_tree.connect(conta)
	var golpes := _golpes
	var sentido := 1.0
	var t := 0.0
	var proxima_virada := VIRADA_ANDANDO
	var ja_atirou := 0
	var pulo_em := INF
	var x := base.x
	var altura := 0.0
	var subindo := 0.0
	var viu := -1.0
	var acertou := -1.0
	while t < TEMPO_MEXENDO:
		await physics_frame
		t += DELTA
		_cuidar(icaro)
		if viu < 0.0 and guarda.estado == guarda.Estado.MIRANDO:
			viu = t
		if acertou < 0.0 and _golpes > golpes:
			acertou = t
		var falta: float = (1.0 - guarda.mira.progresso()) * Ajustes.TEMPO_DE_MIRA
		if robo == "desviando" and guarda.estado == guarda.Estado.MIRANDO and falta <= REACAO_DO_DESVIO and atiradas[0] == ja_atirou:
			ja_atirou += 1
			pulo_em = t
		if ja_atirou < atiradas[0]:
			ja_atirou = atiradas[0]
		if t >= proxima_virada:
			sentido = -sentido
			proxima_virada = t + VIRADA_ANDANDO
		if absf(x + sentido * Ajustes.VELOCIDADE_LATERAL * DELTA - base.x) > VAI_E_VEM:
			sentido = -sentido
		x += sentido * Ajustes.VELOCIDADE_LATERAL * DELTA
		if altura <= 0.0 and (robo == "pulando" or t >= pulo_em):
			subindo = Ajustes.VELOCIDADE_DO_SALTO
			pulo_em = INF
		if subindo != 0.0 or altura > 0.0:
			subindo -= Ajustes.GRAVIDADE * DELTA
			altura += subindo * DELTA
			if altura <= 0.0:
				altura = 0.0
				subindo = 0.0
		icaro.velocity = Vector3(sentido * Ajustes.VELOCIDADE_LATERAL, subindo, 0.0)
		icaro.global_position = Vector3(x, base.y + altura, 0.0)
	icaro.velocity = Vector3.ZERO
	plataformas.child_entered_tree.disconnect(conta)
	_mexendo[robo][0] += atiradas[0]
	_mexendo[robo][1] += _golpes - golpes
	if viu >= 0.0:
		_mexendo_ver[robo].append(viu)
	if acertou >= 0.0:
		_mexendo_acertar[robo].append(acertou)


## Sem invulnerabilidade: cada flecha que acerta conta. As telas que pausam não abrem (_limpar).
func _cuidar(icaro: Node3D) -> void:
	icaro.contato = Contato.new(Ajustes.TEMPO_INVULNERAVEL, 0.0)
	while partida.repor_pena():
		pass


static func _media(lista: Array) -> float:
	var soma := 0.0
	for v: float in lista:
		soma += v
	return soma / maxf(1.0, lista.size())


static func _faixa(lista: Array) -> String:
	if lista.is_empty():
		return "—"
	var ordenada := lista.duplicate()
	ordenada.sort()
	return "%.2f s (de %.2f a %.2f)" % [_media(lista), ordenada[0], ordenada[-1]]


func _imprimir(sementes: Array) -> void:
	print("\n[sonda] sementes %s" % [sementes])
	print("[sonda] lugares por perto: %d vistos" % _vistos)
	for motivo in _motivos:
		print("[sonda]   não vê, %s: %d" % [motivo, _motivos[motivo]])
	for exemplo in _exemplos:
		print("[sonda]   ex.: %s" % exemplo)
	print("[sonda] parado na luz: ver %s; acertar %s; taxa %d de %d" % [_faixa(_ver), _faixa(_acertar), _parado_acertos, _parado_casos])
	for robo in _mexendo:
		print("[sonda] %s: ver %s; primeiro acerto %s; %d flechas, %d acertaram" % [robo, _faixa(_mexendo_ver[robo]), _faixa(_mexendo_acertar[robo]), _mexendo[robo][0], _mexendo[robo][1]])
