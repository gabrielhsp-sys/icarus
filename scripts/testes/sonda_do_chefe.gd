extends SceneTree
## Sonda do chefe (2026-11-16, PROPOSTA G-052): não faz parte dos testes. Um robô luta a batalha
## do Sun Lord de verdade (Ícaro com a física e as teclas do jogo, os ataques sorteados) e diz se
## venceu, em quanto tempo e quantos golpes levou. Serve para ver a direção de um ajuste do chefe:
## a meta é "mais difícil que a subida, vencível em 1 a 3 tentativas por quem chegou nele".
##   ingenuo  mira e atira na parte que leva dano, sobe a subida com o fogo, mas ignora os avisos;
##   atento   o mesmo, e respeita os avisos: sai das linhas e colunas marcadas, vai para a sombra
##            quando o Sol vai olhar, foge dos orbes e sai da laje que pisca.
## Começa com as penas cheias (5), sem bênção nem engenhoca, 1 carretel: o melhor caso de quem chega.
##   godot --headless --path . --script res://scripts/testes/sonda_do_chefe.gd -- atento 1 2 3 4 5
## Rode uma instância do Godot de cada vez.
##
## Como a fumaça, não cita os tipos do jogo: este script é compilado antes dos autoloads.

const ACELERAR := 3.0
const LIMITE := 480.0            ## segundos de jogo por batalha
const MARGEM_DA_LINHA := 0.75    ## metros além da metade da largura da linha marcada
const PERTO_DO_ORBE := 2.6

var _robo := "ingenuo"
var _arquivos: Array = []
var _golpes := 0
var _causas := {}
var _batalha: Node
var _tiro := 0.0
var _pulando := 0.0
var _lajes_piscando := {}


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	_robo = args[0] if args.size() > 0 else "ingenuo"
	var sementes := []
	for a in args.slice(1):
		sementes.append(int(a))
	if sementes.is_empty():
		sementes = [1]
	_rodar.call_deferred(sementes)


func _rodar(sementes: Array) -> void:
	var partida: Node = root.get_node("Partida")
	_arquivos = partida.usar_arquivos_de_teste("sonda_chefe")
	AudioServer.set_bus_mute(0, true)
	Engine.time_scale = ACELERAR
	Engine.physics_ticks_per_second = int(60 * ACELERAR)
	Engine.max_physics_steps_per_frame = 64
	print("[chefe] robô %s" % _robo)
	var vitorias := 0
	for semente in sementes:
		var r := await _uma_batalha(partida, semente)
		if r["venceu"]:
			vitorias += 1
		print("[chefe] semente %d: %s (%s) em %.0f s | golpes %d %s | ato final %s | vida %d/%d | partes de pé %s" % [
			semente, "VENCEU" if r["venceu"] else "perdeu", r["fim"], r["tempo"], r["golpes"], r["causas"], r["ato"], r["vida"], r["vida_cheia"], r["partes"]])
	print("[chefe] %s: venceu %d de %d" % [_robo, vitorias, sementes.size()])
	for arquivo: String in _arquivos:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(arquivo))
	Engine.time_scale = 1.0
	quit(0)


func _uma_batalha(partida: Node, semente: int) -> Dictionary:
	seed(semente)
	_golpes = 0
	_lajes_piscando = {}
	_caminho = []
	partida.nova_partida()
	_causas = {}
	var conta := func() -> void:
		_golpes += 1
		var causa := _causa_provavel()
		_causas[causa] = _causas.get(causa, 0) + 1
	partida.pena_perdida.connect(conta)
	var batalha: Node = load("res://scenes/chefe/batalha_do_sol.tscn").instantiate()
	root.add_child(batalha)
	current_scene = batalha
	_batalha = batalha
	await process_frame
	batalha._sorteio.seed = semente
	var icaro: Node3D = batalha.get_node("Icaro")
	var tempo := 0.0
	var venceu := false
	while tempo < LIMITE:
		await physics_frame
		Engine.time_scale = ACELERAR   # o hit stop do jogo devolve a escala para 1: o robô a reimpõe
		var delta := 1.0 / 60.0
		tempo += delta
		var ato: int = batalha.chefe.ato
		if ato >= 3:   # SUPERNOVA em diante: chegou ao fim da luta
			venceu = true
			break
		if batalha._acabou or partida.penas.acabaram() or not is_instance_valid(icaro):
			break
		_pilotar(batalha, icaro, delta)
	_soltar_tudo()
	var fim := "vitória" if venceu else ("tempo" if tempo >= LIMITE else ("penas" if partida.penas.acabaram() else "queda"))
	var r := {"fim": fim, "causas": _causas.duplicate(), "venceu": venceu, "tempo": tempo, "golpes": _golpes, "ato": ["arena", "subida", "alto", "supernova", "exausto", "vencido", "caiu"][batalha.chefe.ato],
		"vida": batalha.chefe.vida, "vida_cheia": batalha.chefe.vida_cheia,
		"partes": ["mao_esq", "mao_dir", "olho", "nucleo"].filter(func(p: String) -> bool: return batalha.chefe.viva(p))}
	partida.pena_perdida.disconnect(conta)
	partida.encerrar()
	batalha.queue_free()
	await process_frame
	await process_frame
	return r


## O que estava no ar quando Ícaro levou o golpe (o mais provável primeiro).
func _causa_provavel() -> String:
	if _batalha == null:
		return "?"
	if _batalha.chefe.ato == 1 and _batalha.get_node("Fogo").queima(_batalha.get_node("Icaro").global_position + Vector3(0.0, 0.3, 0.0)):
		return "fogo"
	if _batalha.get_node("LuzESombra").olhando():
		return "olhar"
	var tipos := {}
	for no in _batalha.get_node("Ataques").get_children():
		if no.has_method("nascendo"):
			tipos["orbe"] = true
		elif no.has_method("lancar"):
			tipos["lanca"] = true
	for no in _batalha.get_tree().current_scene.find_children("*", "RaioDeLuz", true, false):
		tipos["raio"] = true
	return "+".join(tipos.keys()) if not tipos.is_empty() else "outro"


# --- o piloto ------------------------------------------------------------------------------

func _pilotar(batalha: Node, icaro: Node3D, delta: float) -> void:
	_atirar(batalha, icaro, delta)
	var x: float = icaro.global_position.x
	var alvo_x := _onde_ficar(batalha, icaro)
	var pular := false
	if batalha.chefe.ato == 1:   # SUBIDA: o caminho é subir
		_soltar_tudo()
		_subir(batalha, icaro, delta)
		return
	if _robo == "atento":
		var fuga := _fugir(batalha, icaro, alvo_x)
		alvo_x = fuga[0]
		pular = pular or fuga[1]
	# só pisa nas lajes: o alvo vai para a laje mais perto; mudar de laje é com pulo
	var lajes := [-6.5, 0.0, 6.5]
	var laje_do_alvo: float = lajes[0]
	for l: float in lajes:
		if absf(l - alvo_x) < absf(laje_do_alvo - alvo_x):
			laje_do_alvo = l
	alvo_x = clampf(alvo_x, laje_do_alvo - 1.4, laje_do_alvo + 1.4)
	var laje_de_icaro: float = lajes[0]
	for l: float in lajes:
		if absf(l - x) < absf(laje_de_icaro - x):
			laje_de_icaro = l
	if laje_do_alvo != laje_de_icaro and absf(x - laje_de_icaro) > 1.2:
		pular = true
	_andar_para(x, alvo_x)
	_pular(icaro, pular, delta)


## Parado no meio da arena (ou do alto), de onde as partes ficam a tiro.
func _onde_ficar(_batalha: Node, _icaro: Node3D) -> float:
	return 0.0


## Na subida, como na sonda de dificuldade, o robô não erra pulo: vai de plataforma em plataforma
## em arcos no tempo de voo da física (Alcance), com uma pausa em cada uma. O fogo, a chuva e os
## orbes acertam do mesmo jeito. O atento espera na plataforma se a próxima está numa coluna marcada.
var _caminho: Array = []
var _passo := 0
var _no_ar := 0.0
var _parado := 0.0


func _subir(batalha: Node, icaro: Node3D, delta: float) -> void:
	icaro.contato.avancar(delta)
	if _caminho.is_empty():
		icaro.set_physics_process(false)
		icaro.velocity = Vector3.ZERO
		_caminho = [{"tipo": "fixa", "x": icaro.global_position.x, "y": 0.0}]
		_caminho.append_array(ChefeSol.plataformas_da_subida())
		_caminho.append({"tipo": "fixa", "x": 0.0, "y": batalha.ALTURA_DO_ALTO})
		_passo = 0
		_no_ar = -1.0
		_parado = 0.25
	if _passo >= _caminho.size() - 1:
		return
	var de: Dictionary = _caminho[_passo]
	var para: Dictionary = _caminho[_passo + 1]
	if _no_ar < 0.0:
		_parado -= delta
		var esperar := _robo == "atento" and _marcado(batalha, para["x"]) and not _marcado(batalha, de["x"])
		if _parado <= 0.0 and not esperar:
			_no_ar = 0.0
		return
	var voo: float = Alcance.do_jogo().tempo_de_voo(de, para)
	_no_ar = minf(voo, _no_ar + delta)
	var t := _no_ar
	icaro.global_position = Vector3(lerpf(de["x"], para["x"], t / voo), de["y"] + Ajustes.VELOCIDADE_DO_SALTO * t - Ajustes.GRAVIDADE * t * t / 2.0, 0.0)
	if t >= voo:
		_passo += 1
		_no_ar = -1.0
		_parado = 0.25
		if _passo >= _caminho.size() - 1:   # no alto: a física volta
			icaro.global_position.y += 0.3
			icaro.set_physics_process(true)


## Há uma coluna de chuva (ou feixe) marcada em `x`, na altura de Ícaro?
func _marcado(batalha: Node, x: float) -> bool:
	for aviso in batalha.get_node("Ataques").get_children():
		if aviso.has_method("pontas") and aviso.visible:
			var pontas: Array = aviso.pontas()
			if absf((pontas[0] as Vector3).x - (pontas[1] as Vector3).x) < 0.5 and absf((pontas[0] as Vector3).x - x) < aviso.largura() / 2.0 + 1.6:
				return true
	return false


## O robô atento: desvia do que está marcado. Devolve [x, pular].
func _fugir(batalha: Node, icaro: Node3D, alvo_x: float) -> Array:
	var centro: Vector3 = icaro.centro()
	var pular := false
	# a laje que pisca: ir para a do lado
	for laje in batalha._lajes_do_alto:
		var visual: Node3D = laje.get_node("Visual")
		if not visual.visible:   # piscando ou já sumida
			_lajes_piscando[laje] = 0.6
	for laje in _lajes_piscando.keys():
		_lajes_piscando[laje] -= 1.0 / 60.0
		if _lajes_piscando[laje] <= 0.0:
			_lajes_piscando.erase(laje)
		elif absf(laje.global_position.x - centro.x) < 2.2 and absf(laje.global_position.y - icaro.global_position.y) < 1.5:
			var outra: float = laje.global_position.x + (6.5 if laje.global_position.x <= 0.0 else -6.5)
			return [outra, false]   # sair da laje que vai sumir vem antes de tudo
	var luz: Node = batalha.get_node("LuzESombra")
	# o Sol vai olhar: a sombra mais perto no mesmo andar
	if luz.olhando():
		var melhor := INF
		var achou := alvo_x
		for i in range(-40, 41):
			var cx := i * 0.25
			if absf(cx) > Ajustes.LIMITE_LATERAL - 0.5:
				continue
			if luz.na_sombra(Vector3(cx, centro.y, 0.0)) and absf(cx - centro.x) < melhor:
				melhor = absf(cx - centro.x)
				achou = cx
		alvo_x = achou
		return [alvo_x, false]   # no olhar, a sombra manda (os outros ataques esperam)
	# linhas e colunas marcadas (lanças, chuva, feixes) e orbes: entre os lugares das lajes, o mais
	# perto que não está em nenhuma faixa nem perto de orbe (se o de agora já é seguro, fica).
	var faixas := []
	for aviso in batalha.get_node("Ataques").get_children():
		if aviso.has_method("pontas") and aviso.visible:
			faixas.append([aviso.pontas(), aviso.largura() / 2.0 + MARGEM_DA_LINHA])
	var orbes := []
	for no in batalha.get_node("Ataques").get_children():
		if no.has_method("nascendo"):
			orbes.append(no.global_position)
	var perigo := func(px: float) -> float:
		var p := Vector3(px, centro.y, 0.0)
		var d := 0.0
		for f: Array in faixas:
			var perto := Geometry3D.get_closest_point_to_segment(p, f[0][0], f[0][1])
			if perto.distance_to(p) < f[1] + 0.35:
				d += 10.0
		for o: Vector3 in orbes:
			var dist := o.distance_to(p)
			if dist < PERTO_DO_ORBE + 1.0:
				d += (PERTO_DO_ORBE + 1.0 - dist) * 3.0
		return d
	if not faixas.is_empty() or not orbes.is_empty():
		var melhor_x := alvo_x
		var melhor := INF
		for laje_x in [-6.5, 0.0, 6.5]:
			for i in range(-6, 7):
				var cx: float = laje_x + i * 0.25
				var custo: float = perigo.call(cx) + absf(cx - centro.x) * 0.15 + (8.0 if absf(laje_x - centro.x) > 2.2 else 0.0)
				if custo < melhor:
					melhor = custo
					melhor_x = cx
		alvo_x = melhor_x
		for o: Vector3 in orbes:
			if o.distance_to(centro) < 1.6 and o.y <= centro.y + 0.5:
				pular = true
	return [alvo_x, pular]


func _andar_para(x: float, alvo_x: float) -> void:
	Input.action_release("mover_esquerda")
	Input.action_release("mover_direita")
	if alvo_x < x - 0.25:
		Input.action_press("mover_esquerda")
	elif alvo_x > x + 0.25:
		Input.action_press("mover_direita")


func _pular(icaro: Node3D, quer: bool, delta: float) -> void:
	if _pulando > 0.0:
		_pulando -= delta
		if _pulando <= 0.0:
			Input.action_release("asas")
		return
	if quer and icaro.is_on_floor():
		Input.action_press("asas")
		_pulando = 0.6


func _soltar_tudo() -> void:
	for acao in ["mover_esquerda", "mover_direita", "asas", "atirar"]:
		Input.action_release(acao)
	_pulando = 0.0


## Atira na parte que leva dano (como quem joga com o mouse): no ritmo das flechas.
func _atirar(batalha: Node, icaro: Node3D, delta: float) -> void:
	_tiro -= delta
	var partes: Array = batalha.chefe.partes_vulneraveis()
	if _tiro > 0.0 or partes.is_empty():
		return
	_tiro = Ajustes.INTERVALO_ENTRE_FLECHAS
	var alvo: Node3D = batalha._partes[partes[0]]
	var flecha: Node3D = load("res://scenes/flecha/flecha.tscn").instantiate()
	batalha.add_child(flecha)
	var saida: Vector3 = icaro.global_position + Vector3(0.0, 1.1, 0.0)
	flecha.lancar(saida, (alvo.centro() - saida).normalized())
